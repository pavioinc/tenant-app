import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pavio_tenant_app/core/api_client.dart';
import 'package:pavio_tenant_app/core/cache_store.dart';
import 'package:pavio_tenant_app/core/file_picker_service.dart';
import 'package:pavio_tenant_app/core/session_store.dart';
import 'package:pavio_tenant_app/core/share_service.dart';
import 'package:pavio_tenant_app/features/auth/auth_repository.dart';
import 'package:pavio_tenant_app/features/documents/documents_repository.dart';
import 'package:pavio_tenant_app/features/documents/documents_screen.dart';
import 'package:pavio_tenant_app/l10n/l10n.dart';
import 'package:pavio_tenant_app/theme/pavio_theme.dart';

import '../../helpers/l10n.dart';

class _Picker implements FilePickerService {
  @override
  Future<PickedFile?> pickDocument() async =>
      PickedFile(name: 'aadhaar.pdf', contentType: 'application/pdf', bytes: Uint8List.fromList([1, 2, 3]));
}

class _NothingShares implements ShareService {
  @override
  Future<void> shareUrl(String url) async => throw Exception('no share sheet');
}

class _InMemorySecureStore implements SecureStore {
  final _values = <String, String>{};

  @override
  Future<void> write(String key, String value) async => _values[key] = value;
  @override
  Future<String?> read(String key) async => _values[key];
  @override
  Future<void> delete(String key) async => _values.remove(key);
}

class _InMemoryCacheStore implements CacheStore {
  final _values = <String, String>{};

  @override
  Future<void> write(String key, String value) async => _values[key] = value;
  @override
  Future<String?> read(String key) async => _values[key];
  @override
  Future<void> delete(String key) async => _values.remove(key);
}

http.Response _json(Map<String, dynamic> body, int status) =>
    http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});

Future<AuthRepository> _connectedAuth() async {
  final store = _InMemorySecureStore();
  await store.write('pavio.access_token', 'access-token');
  await store.write('pavio.refresh_token', 'refresh-token');
  await store.write('pavio.access_token_expires_at', DateTime.now().add(const Duration(minutes: 30)).toIso8601String());
  await store.write(
    'pavio.user',
    jsonEncode({'user_id': 'account-1', 'name': 'Amit Kumar', 'role': 'tenant', 'connected': true}),
  );
  return AuthRepository(sessionStore: SessionStore(storage: store));
}

Map<String, dynamic> _document(String id, String label, String status, {String? note, int? size = 245760}) => {
  'document_id': id,
  'label': label,
  'content_type': 'application/pdf',
  'uploaded_at': '2026-03-04T00:00:00Z',
  'status': status,
  'file_size_bytes': size,
  'review_note': note,
};

final _documents = [
  _document('d1', 'Passport scan', 'rejected', note: 'Too blurry'),
  _document('d2', 'College letter', 'rejected'),
  _document('d3', 'Rent agreement', 'verified', size: null),
];

const _data = ['Passport scan', 'College letter', 'Rent agreement', 'Too blurry'];

Future<void> _pump(WidgetTester tester, String code, Future<http.Response> Function(http.Request) handler) async {
  tester.view.physicalSize = const Size(360, 690);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final screen = DocumentsScreen(
    authRepository: await _connectedAuth(),
    documentsRepository: DocumentsRepository(apiClient: ApiClient(httpClient: MockClient(handler))),
    cacheStore: _InMemoryCacheStore(),
    filePicker: _Picker(),
    shareService: _NothingShares(),
  );
  await pumpInLanguage(tester, Theme(data: PavioTheme.light(), child: screen), code);
  await tester.pumpAndSettle();
}

Future<void> _openMenu(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.more_vert).first);
  await tester.pumpAndSettle();
}

/// Checks the snack bar, then lets it go so it does not cover what comes next.
Future<void> _expectSnackBar(WidgetTester tester, String message) async {
  await tester.pumpAndSettle();
  expect(find.text(message), findsOneWidget);
  expect(latinLeftovers(tester, data: _data), isEmpty);
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

void main() {
  for (final code in ['ml', 'ta', 'hi', 'te']) {
    final words = lookupAppLocalizations(Locale(code));

    testWidgets('$code: the list, its menu, the remove dialog and every failure', (tester) async {
      var urlFails = true;
      final upload = Completer<void>();
      await _pump(tester, code, (request) async {
        if (request.method == 'POST') {
          await upload.future;
          throw Exception('offline');
        }
        if (request.method == 'DELETE') throw Exception('offline');
        if (request.url.path.endsWith('/download')) {
          if (urlFails) throw Exception('offline');
          return _json({'download_url': 'https://example.com/d1'}, 200);
        }
        return _json({'documents': _documents}, 200);
      });
      expect(find.text(words.documentsTitle), findsOneWidget);
      expect(find.text(words.documentsRejectedWithNote('Too blurry')), findsOneWidget);
      expect(find.text(words.documentsRejected), findsOneWidget);
      expect(find.text(words.documentsVisibility), findsOneWidget);
      expect(latinLeftovers(tester, data: _data), isEmpty);

      await _openMenu(tester);
      expect(find.text(words.documentsShare), findsOneWidget);
      expect(find.text(words.documentsDelete), findsOneWidget);
      expect(latinLeftovers(tester, data: _data), isEmpty);
      await tester.tap(find.text(words.documentsDownload));
      await _expectSnackBar(tester, words.documentsOpenFailed);

      urlFails = false;
      await _openMenu(tester);
      await tester.tap(find.text(words.documentsShare));
      await _expectSnackBar(tester, words.documentsShareFailed);

      await _openMenu(tester);
      await tester.tap(find.text(words.documentsDelete));
      await tester.pumpAndSettle();
      expect(find.text(words.documentsRemoveTitle), findsOneWidget);
      expect(find.text(words.documentsRemoveBody('Passport scan')), findsOneWidget);
      expect(latinLeftovers(tester, data: _data), isEmpty);
      await tester.tap(find.text(words.documentsRemove));
      await _expectSnackBar(tester, words.profileRemoveFailed);

      await tester.tap(find.text(words.documentsUpload));
      await tester.pump();
      expect(find.text(words.documentsUploading), findsOneWidget);
      expect(latinLeftovers(tester, data: _data), isEmpty);
      upload.complete();
      await _expectSnackBar(tester, words.documentsUploadFailed);
    });

    testWidgets('$code: no documents, and a list that could not be loaded', (tester) async {
      await _pump(tester, code, (_) async => _json({'documents': []}, 200));
      expect(find.text(words.documentsEmpty), findsOneWidget);
      expect(find.text(words.documentsUpload), findsOneWidget);
      expect(latinLeftovers(tester), isEmpty);

      await tester.pumpWidget(const SizedBox());
      await _pump(tester, code, (_) async => throw Exception('offline'));
      expect(find.text(words.documentsLoadFailed), findsOneWidget);
      expect(latinLeftovers(tester), isEmpty);
    });
  }
}
