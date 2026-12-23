import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:pavio_tenant_app/core/cache_store.dart';
import 'package:pavio_tenant_app/core/remembered.dart';

class _Store implements CacheStore {
  final values = <String, String>{};

  /// When set, reads wait for it: a store that is slow, or stuck.
  Completer<void>? stuck;
  bool failWrites = false;

  @override
  Future<void> write(String key, String value) async {
    if (failWrites) throw StateError('disk full');
    values[key] = value;
  }

  @override
  Future<String?> read(String key) async {
    await stuck?.future;
    return values[key];
  }

  @override
  Future<void> delete(String key) async => values.remove(key);
}

String _word(Json json) => json['word'] as String;

final _noon = DateTime.utc(2027, 1, 9, 12);

/// What was kept for [word], as the store holds it.
String _kept(String word, DateTime at) => jsonEncode({
  'data': {'word': word},
  'saved_at': at.toIso8601String(),
});

Memory _memory(_Store store, {String scope = 'u1', DateTime? now}) =>
    Memory(store, scope, now: () => now ?? _noon);

/// Everything the stream says, as "saved:x", "fresh:x" or "error".
Future<List<String>> _events(Stream<Remembered<String>> stream) async {
  final seen = <String>[];
  await stream
      .map((r) => '${r.fromSaved ? 'saved' : 'fresh'}:${r.value}')
      .handleError((Object _) => seen.add('error'))
      .forEach(seen.add);
  return seen;
}

void main() {
  test('says only what the server said when nothing is kept', () async {
    final store = _Store();
    final seen = await _events(
      _memory(store).watch('a', () async => {'word': 'new'}, _word),
    );

    expect(seen, ['fresh:new']);
  });

  test('keeps the answer, so the next time it can be shown first', () async {
    final store = _Store();
    await _events(
      _memory(store).watch('a', () async => {'word': 'one'}, _word),
    );

    expect(store.values.keys, ['home.u1.a']);
    final seen = await _events(
      _memory(store).watch('a', () async => {'word': 'two'}, _word),
    );
    expect(seen, ['saved:one', 'fresh:two']);
  });

  test('shows the kept copy even while the server is still thinking', () async {
    final store = _Store()..values['home.u1.a'] = _kept('old', _noon);
    final server = Completer<Json>();
    final seen = <String>[];
    final done = _memory(store)
        .watch('a', () => server.future, _word)
        .forEach(
          (r) => seen.add('${r.fromSaved ? 'saved' : 'fresh'}:${r.value}'),
        );

    await pumpEventQueue();
    expect(seen, ['saved:old']);

    server.complete({'word': 'new'});
    await done;
    expect(seen, ['saved:old', 'fresh:new']);
  });

  test('a store that never answers does not hold up the server', () async {
    final store = _Store()..stuck = Completer<void>();
    final seen = <String>[];
    await _memory(store)
        .watch('a', () async => {'word': 'new'}, _word)
        .forEach(
          (r) => seen.add('${r.fromSaved ? 'saved' : 'fresh'}:${r.value}'),
        );

    expect(seen, ['fresh:new']);
  });

  test('a late kept copy never replaces a fresher answer', () async {
    final store = _Store()
      ..values['home.u1.a'] = _kept('old', _noon)
      ..stuck = Completer<void>();
    final seen = <String>[];
    final done = _memory(store)
        .watch('a', () async => {'word': 'new'}, _word)
        .forEach(
          (r) => seen.add('${r.fromSaved ? 'saved' : 'fresh'}:${r.value}'),
        );
    await done;

    store.stuck!.complete();
    await pumpEventQueue();
    expect(seen, ['fresh:new']);
  });

  test(
    'a server failure comes after the kept copy, which is still shown',
    () async {
      final store = _Store()..values['home.u1.a'] = _kept('old', _noon);
      final seen = await _events(
        _memory(
          store,
        ).watch('a', () async => throw StateError('offline'), _word),
      );

      expect(seen, ['saved:old', 'error']);
    },
  );

  test('a server failure with nothing kept is only the failure', () async {
    final seen = await _events(
      _memory(
        _Store(),
      ).watch('a', () async => throw StateError('offline'), _word),
    );

    expect(seen, ['error']);
  });

  test('a kept copy older than the limit is not shown', () async {
    final store = _Store()
      ..values['home.u1.a'] = _kept(
        'old',
        _noon.subtract(const Duration(days: 4)),
      );
    final seen = await _events(
      _memory(store).watch('a', () async => {'word': 'new'}, _word),
    );

    expect(seen, ['fresh:new']);
  });

  test(
    'a kept copy the app can no longer read is skipped, not reported',
    () async {
      final store = _Store()
        ..values['home.u1.a'] = jsonEncode({
          'data': {'other': 1},
          'saved_at': _noon.toIso8601String(),
        });
      final seen = await _events(
        _memory(store).watch('a', () async => {'word': 'new'}, _word),
      );

      expect(seen, ['fresh:new']);
    },
  );

  test('a kept copy that is not even JSON is skipped', () async {
    final store = _Store()..values['home.u1.a'] = 'not json';
    final seen = await _events(
      _memory(store).watch('a', () async => {'word': 'new'}, _word),
    );

    expect(seen, ['fresh:new']);
  });

  test('an answer the app cannot read is an error and is not kept', () async {
    final store = _Store();
    final seen = await _events(
      _memory(store).watch('a', () async => {'other': 1}, _word),
    );

    expect(seen, ['error']);
    expect(store.values, isEmpty);
  });

  test('never shows what was kept for another resident', () async {
    final store = _Store()
      ..values['home.someone-else.a'] = _kept('theirs', _noon);
    final seen = await _events(
      _memory(store).watch('a', () async => {'word': 'mine'}, _word),
    );

    expect(seen, ['fresh:mine']);
  });

  test('a store that cannot save does not stop the answer', () async {
    final store = _Store()..failWrites = true;
    final seen = await _events(
      _memory(store).watch('a', () async => {'word': 'new'}, _word),
    );

    expect(seen, ['fresh:new']);
  });

  test('forgets every part kept for one resident and no one else', () async {
    final store = _Store();
    for (final name in Memory.sections) {
      store.values['home.u1.$name'] = _kept(name, _noon);
      store.values['home.u2.$name'] = _kept(name, _noon);
    }

    await Memory.forget(store, 'u1');

    expect(store.values.keys.every((k) => k.startsWith('home.u2.')), isTrue);
    expect(store.values.length, Memory.sections.length);
  });
}
