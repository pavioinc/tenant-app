import '../../core/api_client.dart';
import '../../l10n/l10n.dart';

/// What to call a contact's role. A role this app does not know is shown as it came.
String contactRoleLabel(String role, AppLocalizations l10n) => switch (role) {
  'owner' => l10n.contactsRoleOwner,
  'manager' => l10n.contactsRoleManager,
  _ => role,
};

class Contact {
  const Contact({
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
  });

  final String name;
  final String? email;
  final String? phone;
  final String role;

  factory Contact.fromJson(Map<String, dynamic> json) => Contact(
    name: json['name'] as String,
    email: json['email'] as String?,
    phone: json['phone'] as String?,
    role: json['role'] as String,
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': ?email,
    'phone': ?phone,
    'role': role,
  };
}

/// tenant-service's `/tenant/me/contacts` — the org's own managers/owners, read from
/// `users` directly (not a tenant-owned record, so no per-tenant scoping beyond org).
class ContactsRepository {
  ContactsRepository({ApiClient? apiClient}) : _api = apiClient ?? ApiClient();

  final ApiClient _api;

  Future<List<Contact>> list(String token) async {
    final body = await _api.get(
      '/api/tenants/v1/tenant/me/contacts',
      token: token,
    );
    final contacts = body['contacts'] as List;
    return contacts
        .map((c) => Contact.fromJson(c as Map<String, dynamic>))
        .toList();
  }
}
