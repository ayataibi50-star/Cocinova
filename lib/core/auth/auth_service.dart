import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'client_profile.dart';
import 'demo_admin.dart';

/// Local-only authentication (demo). Passwords are stored in clear text on the
/// device: acceptable for a local demo, NOT for production. To be replaced by a
/// real backend (hashed credentials, server-side roles).
class AuthService {
  AuthService._();

  static const _accountsKey = 'accounts';
  static const _sessionKey = 'session_email';
  static const _profilesKey = 'client_profiles';

  // In-memory session so two browser tabs (client + admin) stay independent.
  static String? _memorySession;
  static bool _sessionLoaded = false;

  // reload() so accounts created in another tab are visible here.
  static Future<SharedPreferences> get _prefs async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    return prefs;
  }

  static bool isAdmin(String? email) =>
      email != null && email.trim().toLowerCase() == DemoAdmin.email;

  static Future<Map<String, String>> _loadAccounts() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_accountsKey);
    final accounts = <String, String>{};
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      accounts.addAll(
        decoded.map((key, value) => MapEntry(key, value.toString())),
      );
    }
    // Demo admin always exists and cannot be overwritten or registered.
    accounts[DemoAdmin.email] = DemoAdmin.password;
    return accounts;
  }

  static Future<void> _saveAccounts(Map<String, String> accounts) async {
    final prefs = await _prefs;
    final toSave = Map<String, String>.from(accounts)..remove(DemoAdmin.email);
    await prefs.setString(_accountsKey, jsonEncode(toSave));
  }

  static Future<String?> register({
    required String email,
    required String password,
    String? name,
    String? phone,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final accounts = await _loadAccounts();

    if (accounts.containsKey(normalizedEmail)) {
      return 'Un compte existe déjà avec cet e-mail.';
    }

    accounts[normalizedEmail] = password;
    await _saveAccounts(accounts);
    if (name != null || phone != null) {
      await saveProfile(
        normalizedEmail,
        ClientProfile(name: name?.trim() ?? '', phone: phone?.trim() ?? ''),
      );
    }
    await _setSession(normalizedEmail);
    return null;
  }

  static Future<Map<String, ClientProfile>> _loadProfiles() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_profilesKey);
    if (raw == null || raw.isEmpty) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map(
      (key, value) => MapEntry(
        key,
        ClientProfile.fromMap(Map<String, dynamic>.from(value as Map)),
      ),
    );
  }

  static Future<ClientProfile?> profileFor(String? email) async {
    if (email == null) return null;
    final profiles = await _loadProfiles();
    return profiles[email.trim().toLowerCase()];
  }

  static Future<ClientProfile?> currentProfile() async {
    return profileFor(await currentUser());
  }

  static Future<void> saveProfile(String email, ClientProfile profile) async {
    final profiles = await _loadProfiles();
    profiles[email.trim().toLowerCase()] = profile;
    final prefs = await _prefs;
    await prefs.setString(
      _profilesKey,
      jsonEncode(profiles.map((key, value) => MapEntry(key, value.toMap()))),
    );
  }

  /// Clears the in-memory session. Used by tests.
  static void resetForTest() {
    _memorySession = null;
    _sessionLoaded = false;
  }

  static Future<String?> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final accounts = await _loadAccounts();
    final storedPassword = accounts[normalizedEmail];

    if (storedPassword == null) {
      return 'Aucun compte trouvé pour cet e-mail. Créez-en un.';
    }

    if (storedPassword != password) {
      return 'Mot de passe incorrect.';
    }

    await _setSession(normalizedEmail);
    return null;
  }

  static Future<void> _setSession(String email) async {
    final prefs = await _prefs;
    await prefs.setString(_sessionKey, email);
    _memorySession = email;
    _sessionLoaded = true;
  }

  static Future<String?> currentUser() async {
    if (_sessionLoaded) return _memorySession;
    final prefs = await _prefs;
    _memorySession = prefs.getString(_sessionKey);
    _sessionLoaded = true;
    return _memorySession;
  }

  static Future<void> logout() async {
    final prefs = await _prefs;
    await prefs.remove(_sessionKey);
    _memorySession = null;
    _sessionLoaded = true;
  }

  static Future<bool> accountExists(String email) async {
    final accounts = await _loadAccounts();
    return accounts.containsKey(email.trim().toLowerCase());
  }

  /// Local demo only — replace with secure backend reset later.
  static Future<String?> resetPasswordLocal({
    required String email,
    required String newPassword,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail == DemoAdmin.email) {
      return 'Ce compte ne peut pas être réinitialisé.';
    }
    final accounts = await _loadAccounts();
    if (!accounts.containsKey(normalizedEmail)) {
      return 'Aucun compte trouvé pour cet e-mail.';
    }
    if (newPassword.length < 6) {
      return 'Le mot de passe doit contenir au moins 6 caractères.';
    }
    accounts[normalizedEmail] = newPassword;
    await _saveAccounts(accounts);
    return null;
  }
}
