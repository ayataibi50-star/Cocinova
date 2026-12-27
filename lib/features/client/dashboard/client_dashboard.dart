import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/auth/auth_service.dart';
import '../../../core/constants/brand.dart';
import '../../../core/widgets/brand_logo.dart';
import '../../../core/widgets/app_button.dart';
import '../../../data/local_store.dart';
import '../../../models/project.dart';
import '../../catalog/catalog_screen.dart';
import '../../customization/customization_wizard_screen.dart';
import '../../welcome/welcome_screen.dart';
import '../notifications/notifications_screen.dart';
import '../profile/profile_screen.dart';
import '../projects/project_details_screen.dart';
import '../projects/projects_screen.dart';
import '../quotations/quotations_screen.dart';

class ClientDashboard extends StatefulWidget {
  const ClientDashboard({super.key});

  @override
  State<ClientDashboard> createState() => _ClientDashboardState();
}

class _ClientDashboardState extends State<ClientDashboard> {
  int _tab = 0;
  String? _email;
  String? _name;
  List<Project> _projects = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final email = await AuthService.currentUser();
    await LocalStore.ensureSeedData();
    final projects = await LocalStore.loadProjectsFor(email);
    final profile = await AuthService.profileFor(email);
    if (!mounted) return;
    setState(() {
      _email = email;
      _name = profile?.name;
      _projects = projects;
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

  @override
  Widget build(BuildContext context) {
    final pages = [
      _DashboardHome(
        email: _email,
        name: _name,
        projects: _projects,
        onRefresh: _load,
        onOpenProjects: () => setState(() => _tab = 1),
        onOpenCatalog: () => setState(() => _tab = 2),
        onOpenProfile: () => setState(() => _tab = 3),
      ),
      const ProjectsScreen(),
      const CatalogScreen(),
      ProfileScreen(onLogout: _logout),
    ];

    return Scaffold(
      body: pages[_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) {
          setState(() => _tab = i);
          if (i == 0) _load();
        },
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.sand.withValues(alpha: 0.35),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Accueil',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_outlined),
            selectedIcon: Icon(Icons.folder),
            label: 'Projets',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view),
            label: 'Catalogue',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class _DashboardHome extends StatelessWidget {
  const _DashboardHome({
    required this.email,
    required this.name,
    required this.projects,
    required this.onRefresh,
    required this.onOpenProjects,
    required this.onOpenCatalog,
    required this.onOpenProfile,
  });

  final String? email;
  final String? name;
  final List<Project> projects;
  final Future<void> Function() onRefresh;
  final VoidCallback onOpenProjects;
  final VoidCallback onOpenCatalog;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final recent = projects.take(3).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const BrandLogo(height: 28),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
              );
            },
            icon: const Icon(Icons.notifications_outlined),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
          children: [
            Text(
              (name != null && name!.trim().isNotEmpty)
                  ? 'Bonjour ${name!.trim()},'
                  : 'Bonjour,',
              style: AppTypography.display.copyWith(fontSize: 26),
            ),
            Text(
              Brand.appName,
              style: AppTypography.caption.copyWith(color: AppColors.brandRed),
            ),
            const SizedBox(height: 8),
            Text(
              Brand.tagline,
              style: AppTypography.caption,
            ),
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: AspectRatio(
                aspectRatio: 16 / 10,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(Brand.heroAsset, fit: BoxFit.cover),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.65),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                    const Positioned(
                      left: 18,
                      right: 18,
                      bottom: 18,
                      child: Text(
                        'Dressings et placards sur mesure',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CustomizationWizardScreen(),
                    ),
                  );
                  await onRefresh();
                },
                icon: const Icon(Icons.add),
                label: const Text('Nouvelle demande'),
              ),
            ),
            const SizedBox(height: 22),
            Text('Accès rapide', style: AppTypography.title),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _QuickCard(
                    icon: Icons.grid_view_outlined,
                    label: 'Catalogue',
                    onTap: onOpenCatalog,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickCard(
                    icon: Icons.request_quote_outlined,
                    label: 'Mes devis',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const QuotationsScreen(),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickCard(
                    icon: Icons.folder_open_outlined,
                    label: 'Projets',
                    onTap: onOpenProjects,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(child: Text('Projets récents', style: AppTypography.title)),
                TextButton(onPressed: onOpenProjects, child: const Text('Voir tout')),
              ],
            ),
            if (recent.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Text('Aucun projet pour le moment.'),
              )
            else
              ...recent.map(
                (p) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProjectDetailsScreen(project: p.toMap()),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.checkroom_outlined),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(p.name, style: AppTypography.subtitle),
                                  const SizedBox(height: 4),
                                  Text(p.id, style: AppTypography.caption),
                                ],
                              ),
                            ),
                            StatusChip(
                              label: p.status,
                              color: statusColor(p.status),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: onOpenProfile,
              child: const Text('Mon profil'),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickCard extends StatelessWidget {
  const _QuickCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Icon(icon, color: AppColors.primary),
              const SizedBox(height: 10),
              Text(
                label,
                textAlign: TextAlign.center,
                style: AppTypography.caption.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
