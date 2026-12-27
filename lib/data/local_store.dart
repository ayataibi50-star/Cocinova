import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_notification.dart';
import '../models/project.dart';
import '../models/quotation.dart';

/// Local-only persistence. Designed to be swapped for a shared backend later
/// (Firebase / API) without touching the screens.
class LocalStore {
  LocalStore._();

  static const _projectsKey = 'local_projects';
  static const _quotationsKey = 'local_quotations';
  static const _notificationsKey = 'local_notifications';
  static const _seededKey = 'local_seeded_v1';

  // reload() so a second browser tab (e.g. admin) sees the other tab's writes.
  static Future<SharedPreferences> get _prefs async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    return prefs;
  }

  /// Items without owner are shared demo samples, visible to every client.
  static bool _visibleTo(String? owner, String? email) =>
      owner == null || owner == email;

  static Future<void> ensureSeedData() async {
    final prefs = await _prefs;
    if (prefs.getBool(_seededKey) == true) return;

    final projects = [
      const Project(
        id: 'IC-2026-001',
        name: 'Dressing chambre parentale',
        type: 'Dressing porte vitrine',
        status: 'En production',
        progress: 0.80,
        date: '20 novembre 2026',
        widthCm: 280,
        heightCm: 240,
        depthCm: 60,
        doors: 3,
        doorType: 'Vitrine',
        family: 'Dressing',
        model: 'Dressing porte vitrine',
        installation: 'Pose libre',
        adminReply: 'Fabrication lancée, livraison estimée sous 3 semaines.',
      ),
      const Project(
        id: 'IC-2026-002',
        name: 'Placard entrée coulissant',
        type: 'Placard portes coulissantes',
        status: 'Soumis',
        progress: 0.10,
        date: '22 novembre 2026',
        widthCm: 180,
        heightCm: 220,
        depthCm: 55,
        doors: 2,
        doorType: 'Coulissante',
        family: 'Placard',
        model: 'Placard portes coulissantes',
        installation: 'Encastré',
      ),
      const Project(
        id: 'IC-2026-003',
        name: 'Placard abattable',
        type: 'Placard abattable',
        status: 'Terminé',
        progress: 1.0,
        date: '15 octobre 2026',
        widthCm: 200,
        heightCm: 240,
        depthCm: 58,
        doors: 2,
        doorType: 'Battantes',
        family: 'Placard',
        model: 'Placard abattable',
        installation: 'Pose libre',
      ),
    ];

    const quotations = [
      Quotation(
        id: 'Q-IC-2026-001',
        projectId: 'IC-2026-001',
        projectName: 'Dressing chambre parentale',
        status: 'Prête',
        date: '25 novembre 2026',
        summary: 'Dressing porte vitrine 280×240×60 cm',
        amountLabel: 'Exemple de démonstration',
      ),
    ];

    const notifications = [
      AppNotification(
        id: 'n1',
        title: 'Projet en production',
        body: 'Votre dressing IC-2026-001 est passé en production.',
        date: 'Exemple',
        type: 'project',
      ),
      AppNotification(
        id: 'n3',
        title: 'Bienvenue sur Cocinova',
        body:
            'Suivez vos projets dressings et placards depuis cette application.',
        date: 'Cette semaine',
        type: 'info',
        read: true,
      ),
    ];

    await saveProjects(projects);
    await saveQuotations(quotations);
    await saveNotifications(notifications);
    await prefs.setBool(_seededKey, true);
  }

  // ---------------------------------------------------------------- Projects

  /// All projects (team view).
  static Future<List<Project>> loadProjects() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_projectsKey);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => Project.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  /// Projects of one client (client view).
  static Future<List<Project>> loadProjectsFor(String? email) async {
    final all = await loadProjects();
    return all.where((p) => _visibleTo(p.ownerEmail, email)).toList();
  }

  static Future<void> saveProjects(List<Project> projects) async {
    final prefs = await _prefs;
    await prefs.setString(
      _projectsKey,
      jsonEncode(projects.map((e) => e.toMap()).toList()),
    );
  }

  static Future<void> addProject(Project project) async {
    final projects = await loadProjects();
    projects.insert(0, project);
    await saveProjects(projects);
  }

  static Future<void> updateProject(Project updated) async {
    final projects = await loadProjects();
    final index = projects.indexWhere((p) => p.id == updated.id);
    if (index < 0) return;
    projects[index] = updated;
    await saveProjects(projects);
  }

  // -------------------------------------------------------------- Quotations

  static Future<List<Quotation>> loadQuotations() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_quotationsKey);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => Quotation.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  static Future<List<Quotation>> loadQuotationsFor(String? email) async {
    final all = await loadQuotations();
    return all.where((q) => _visibleTo(q.ownerEmail, email)).toList();
  }

  static Future<void> saveQuotations(List<Quotation> items) async {
    final prefs = await _prefs;
    await prefs.setString(
      _quotationsKey,
      jsonEncode(items.map((e) => e.toMap()).toList()),
    );
  }

  static Future<void> upsertQuotation(Quotation quotation) async {
    final items = await loadQuotations();
    final index = items.indexWhere((q) => q.id == quotation.id);
    if (index < 0) {
      items.insert(0, quotation);
    } else {
      items[index] = quotation;
    }
    await saveQuotations(items);
  }

  // ----------------------------------------------------------- Notifications

  static Future<List<AppNotification>> loadNotifications() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_notificationsKey);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) =>
            AppNotification.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  static Future<List<AppNotification>> loadNotificationsFor(
    String? email,
  ) async {
    final all = await loadNotifications();
    return all.where((n) => _visibleTo(n.ownerEmail, email)).toList();
  }

  static Future<void> saveNotifications(List<AppNotification> items) async {
    final prefs = await _prefs;
    await prefs.setString(
      _notificationsKey,
      jsonEncode(items.map((e) => e.toMap()).toList()),
    );
  }

  static Future<void> addNotification(AppNotification notification) async {
    final items = await loadNotifications();
    items.insert(0, notification);
    await saveNotifications(items);
  }

  static Future<void> markNotificationRead(String id) async {
    final items = await loadNotifications();
    final updated =
        items.map((n) => n.id == id ? n.copyWith(read: true) : n).toList();
    await saveNotifications(updated);
  }
}
