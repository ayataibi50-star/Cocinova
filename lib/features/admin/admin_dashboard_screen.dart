import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/auth/auth_service.dart';
import '../../core/constants/project_status.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/brand_logo.dart';
import '../../core/widgets/empty_state.dart';
import '../../data/local_store.dart';
import '../../models/project.dart';
import '../welcome/welcome_screen.dart';
import 'admin_request_detail.dart';

/// INTERCOCINA team dashboard (demo, local data).
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  List<Project> _all = [];
  bool _loading = true;
  String _filter = 'Tous';
  String _query = '';
  String? _selectedId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await LocalStore.loadProjects();
    if (!mounted) return;
    setState(() {
      _all = items;
      _loading = false;
    });
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      (_) => false,
    );
  }

  List<Project> get _visible {
    final q = _query.trim().toLowerCase();
    return _all.where((p) {
      final matchStatus = _filter == 'Tous' || p.status == _filter;
      final matchQuery = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.id.toLowerCase().contains(q) ||
          (p.ownerEmail ?? '').toLowerCase().contains(q);
      return matchStatus && matchQuery;
    }).toList();
  }

  int _count(bool Function(Project) test) => _all.where(test).length;

  void _open(Project project, {required bool wide}) {
    if (wide) {
      setState(() => _selectedId = project.id);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(project.name)),
          body: AdminRequestDetail(
            projectId: project.id,
            onChanged: _load,
          ),
        ),
      ),
    ).then((_) => _load());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Row(
          children: [
            const BrandLogo(height: 28),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.brandRed.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Espace équipe',
                style: TextStyle(
                  color: AppColors.brandRed,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            onPressed: _load,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Se déconnecter',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 900;
                final list = _buildList(wide);
                if (!wide) return list;
                return Row(
                  children: [
                    SizedBox(width: 440, child: list),
                    const VerticalDivider(width: 1),
                    Expanded(
                      child: _selectedId == null
                          ? const EmptyState(
                              icon: Icons.touch_app_outlined,
                              title: 'Sélectionnez une demande',
                              message:
                                  'Choisissez une demande client à gauche pour voir ses mesures et lui répondre.',
                            )
                          : AdminRequestDetail(
                              key: ValueKey(_selectedId),
                              projectId: _selectedId!,
                              onChanged: _load,
                            ),
                    ),
                  ],
                );
              },
            ),
    );
  }

  Widget _buildList(bool wide) {
    final items = _visible;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              _StatCard(
                label: 'Total',
                value: _all.length,
                color: AppColors.brandGrey,
              ),
              _StatCard(
                label: 'À traiter',
                value: _count(
                  (p) => ProjectStatus.pendingForTeam.contains(p.status),
                ),
                color: AppColors.brandRed,
              ),
              _StatCard(
                label: 'Devis prêts',
                value: _count((p) => p.status == ProjectStatus.quoted),
                color: AppColors.info,
              ),
              _StatCard(
                label: 'En prod.',
                value: _count((p) => p.status == ProjectStatus.production),
                color: AppColors.warning,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Rechercher : nom, référence, e-mail client…',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: ['Tous', ...ProjectStatus.all].map((f) {
              final selected = _filter == f;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(f),
                  selected: selected,
                  onSelected: (_) => setState(() => _filter = f),
                  selectedColor: AppColors.brandRed,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? const EmptyState(
                  icon: Icons.inbox_outlined,
                  title: 'Aucune demande',
                  message:
                      'Les demandes envoyées par les clients apparaîtront ici.',
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final p = items[index];
                      final selected = wide && p.id == _selectedId;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Material(
                          color: selected
                              ? AppColors.brandRed.withValues(alpha: 0.06)
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => _open(p, wide: wide),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.brandRed
                                      : AppColors.border,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(p.name,
                                            style: AppTypography.subtitle),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${p.id} · ${p.ownerEmail ?? 'Client démo'}',
                                          style: AppTypography.caption,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(p.date,
                                            style: AppTypography.caption),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  StatusChip(
                                    label: p.status,
                                    color: statusColor(p.status),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Text(
              '$value',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: AppTypography.caption,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
