import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/auth/auth_service.dart';
import '../../../core/auth/client_profile.dart';
import '../../../core/constants/brand.dart';
import '../../../core/widgets/brand_logo.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.onLogout});

  final Future<void> Function()? onLogout;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? email;
  ClientProfile? profile;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final user = await AuthService.currentUser();
    final saved = await AuthService.profileFor(user);
    if (!mounted) return;
    setState(() {
      email = user;
      profile = saved;
    });
  }

  Future<void> _editProfile() async {
    final name = TextEditingController(text: profile?.name ?? '');
    final phone = TextEditingController(text: profile?.phone ?? '');
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mes coordonnées'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Nom'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Téléphone'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    if (saved == true && email != null) {
      await AuthService.saveProfile(
        email!,
        ClientProfile(name: name.text.trim(), phone: phone.text.trim()),
      );
      await _load();
    }
    name.dispose();
    phone.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Center(child: BrandLogo(height: 40)),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 34,
                  backgroundColor: AppColors.background,
                  child: Icon(Icons.person_outline, size: 36),
                ),
                const SizedBox(height: 12),
                Text(
                  (profile?.name.trim().isNotEmpty ?? false)
                      ? profile!.name
                      : (email ?? 'Client Cocinova'),
                  style: AppTypography.subtitle,
                ),
                const SizedBox(height: 4),
                Text(email ?? '', style: AppTypography.caption),
                if (profile?.phone.trim().isNotEmpty ?? false)
                  Text(profile!.phone, style: AppTypography.caption),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ListTile(
            leading: const Icon(Icons.badge_outlined),
            title: const Text('Mes coordonnées'),
            subtitle: const Text('Nom et téléphone repris sur vos fiches'),
            onTap: _editProfile,
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: const Text('Langue'),
            subtitle: const Text('Français (AR / EN bientôt)'),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Multilingue prévu pour une prochaine version.'),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.notifications_outlined),
            title: const Text('Notifications'),
            subtitle: const Text('Alertes projets et devis'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.phone_outlined),
            title: const Text('Contacter INTERCOCINA'),
            subtitle: Text('${Brand.phone}\n${Brand.email}'),
            isThreeLine: true,
          ),
          ListTile(
            leading: const Icon(Icons.public),
            title: const Text('Site officiel'),
            subtitle: Text(Brand.website),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: widget.onLogout,
            icon: const Icon(Icons.logout),
            label: const Text('Se déconnecter'),
          ),
          const SizedBox(height: 12),
          Text(
            'Données stockées localement sur cet appareil. Intégration cloud prévue.',
            style: AppTypography.caption,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
