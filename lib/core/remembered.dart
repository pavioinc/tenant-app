import 'dart:async';
import 'dart:convert';
import 'cache_store.dart';

typedef Json = Map<String, dynamic>;

/// An answer from the server, or the copy of the last one kept on this phone.
/// [savedAt] is when the server gave that answer.
class Remembered<T> {
  const Remembered(
    this.value, {
    required this.fromSaved,
    required this.savedAt,
  });

  final T value;

  /// True for the copy kept on the phone, shown while the server is asked again.
  final bool fromSaved;
  final DateTime savedAt;

  Remembered<R> map<R>(R Function(T) change) =>
      Remembered(change(value), fromSaved: fromSaved, savedAt: savedAt);
}

/// The last answers the server gave one resident, kept so Home can draw at once and
/// then correct itself.
///
/// This is not [fetchWithCache]: that shows saved data only when the network fails.
/// Here the saved copy always comes first, so the screen is never empty on a slow
/// connection, and the fresh answer replaces it when it arrives.
///
/// Keys carry the user id, so one resident never sees what was kept for another.
/// Whatever the store does (a full disk, a missing plugin), Home still works: saving is
/// best effort and a copy that cannot be read is treated as if there were none.
class Memory {
  Memory(
    this.store,
    this.scope, {
    this.maxAge = const Duration(days: 3),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final CacheStore store;

  /// The resident these copies belong to.
  final String scope;

  /// A copy older than this is not shown: it would only be wrong.
  final Duration maxAge;
  final DateTime Function() _now;

  /// The parts of Home that are kept. Logout forgets each one.
  static const sections = [
    'invoices',
    'complaints',
    'rental',
    'documents',
    'food',
    'amenities',
    'bookings',
    'orders',
  ];

  static String _key(String scope, String name) => 'home.$scope.$name';

  /// Throws away everything kept for [scope], for logout.
  static Future<void> forget(CacheStore store, String scope) async {
    for (final name in sections) {
      try {
        await store.delete(_key(scope, name));
      } catch (_) {}
    }
  }

  /// The saved copy of [name] if there is a usable one, then the server's answer.
  ///
  /// The server is asked straight away, and its answer never waits for the saved copy to
  /// be read: if the store is slow, or stuck, the fresh answer still arrives and the
  /// saved copy is dropped. If the server fails, the saved copy (if any) goes out first
  /// and the stream then ends with that error; the caller decides what a failure means.
  ///
  /// [parse] reads both. A saved copy it cannot read (the server has since changed
  /// shape) is skipped, so an error on this stream always means the fresh answer failed.
  /// Only an answer that parses is saved.
  Stream<Remembered<T>> watch<T>(
    String name,
    Future<Json> Function() fetch,
    T Function(Json) parse,
  ) {
    final out = StreamController<Remembered<T>>();
    unawaited(_run(name, fetch, parse, out));
    return out.stream;
  }

  Future<void> _run<T>(
    String name,
    Future<Json> Function() fetch,
    T Function(Json) parse,
    StreamController<Remembered<T>> out,
  ) async {
    var answered = false;
    final reading = _read(name, parse).then((saved) {
      if (saved != null && !answered && !out.isClosed) out.add(saved);
    });
    try {
      final fresh = await fetch();
      final value = parse(fresh);
      answered = true;
      final at = _now();
      out.add(Remembered(value, fromSaved: false, savedAt: at));
      await _write(name, fresh, at);
    } catch (error, stack) {
      // Let a saved copy still being read go out before the failure does.
      await reading;
      out.addError(error, stack);
    } finally {
      await out.close();
    }
  }

  Future<Remembered<T>?> _read<T>(String name, T Function(Json) parse) async {
    try {
      final text = await store.read(_key(scope, name));
      if (text == null) return null;
      final saved = jsonDecode(text) as Map<String, dynamic>;
      final at = DateTime.parse(saved['saved_at'] as String);
      if (_now().difference(at) > maxAge) return null;
      return Remembered(
        parse(saved['data'] as Json),
        fromSaved: true,
        savedAt: at,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _write(String name, Json data, DateTime at) async {
    try {
      await store.write(
        _key(scope, name),
        jsonEncode({'data': data, 'saved_at': at.toIso8601String()}),
      );
    } catch (_) {}
  }
}
