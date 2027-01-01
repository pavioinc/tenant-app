import 'package:file_picker/file_picker.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What the app keeps on the phone about a resident, and how it goes away.
///
/// Everything saved for one resident is kept under a key that carries their user id,
/// so another resident's screens never look it up. [purge] removes it. The app's own
/// preferences, such as the language, are not under these keys and stay.
class ResidentData {
  const ResidentData();

  /// The prefix both cache stores put on every key (see cache_store.dart).
  static const _stored = 'pavio.cache.';

  /// The cache key for a screen's saved copy of [name].
  static String key(String residentId, String name) => 'u.$residentId.$name';

  /// Residents whose session ended while this run of the app was going.
  static final _signedOut = <String>{};

  /// Called when [residentId]'s session ends: an answer that arrives after this is
  /// not saved.
  static void sessionEnded(String residentId) => _signedOut.add(residentId);

  static void sessionStarted(String residentId) =>
      _signedOut.remove(residentId);

  static bool maySave(String residentId) => !_signedOut.contains(residentId);

  /// Removes every saved copy except [keep]'s, including copies saved by earlier
  /// versions of the app under keys with no user id, and the temporary copies of files
  /// picked for upload. Best effort: each part is tried whatever happens to the others,
  /// and a copy that cannot be removed is still never shown to another resident.
  Future<void> purge({String? keep}) => Future.wait([
    _purgePreferences(keep),
    _purgeSecureStorage(keep),
    _purgePickedFiles(),
  ]);

  static bool _goes(String storedKey, String? keep) {
    if (!storedKey.startsWith(_stored)) return false;
    if (keep == null) return true;
    final name = storedKey.substring(_stored.length);
    // `home.` is what Home keeps (see remembered.dart).
    return !name.startsWith(key(keep, '')) && !name.startsWith('home.$keep.');
  }

  static Future<void> _purgePreferences(String? keep) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      for (final storedKey in preferences.getKeys().toList()) {
        if (_goes(storedKey, keep)) await preferences.remove(storedKey);
      }
    } catch (_) {}
  }

  static Future<void> _purgeSecureStorage(String? keep) async {
    try {
      const storage = FlutterSecureStorage();
      final saved = await storage.readAll();
      for (final storedKey in saved.keys.toList()) {
        if (_goes(storedKey, keep)) await storage.delete(key: storedKey);
      }
    } catch (_) {}
  }

  static Future<void> _purgePickedFiles() async {
    try {
      await FilePicker.platform.clearTemporaryFiles();
    } catch (_) {}
  }
}
