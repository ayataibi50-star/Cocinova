import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/fiche_summary.dart';
import '../../../core/widgets/app_button.dart';
import '../../../models/project.dart';
import '../../customization/plan_sketch.dart';

class ProjectDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> project;

  const ProjectDetailsScreen({
    super.key,
    required this.project,
  });

  @override
  Widget build(BuildContext context) {
    final double progress = (project['progress'] as num?)?.toDouble() ?? 0;
    final status = project['status']?.toString() ?? 'Inconnu';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Détails du projet'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.checkroom_outlined,
                        color: Colors.white, size: 38),
                    const SizedBox(height: 15),
                    Text(
                      project['name']?.toString() ?? 'Projet',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      project['id']?.toString() ?? '',
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 18),
                    StatusChip(label: status, color: statusColor(status)),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text('Informations', style: AppTypography.title),
              const SizedBox(height: 12),
              _card([
                _info(Icons.confirmation_number_outlined, 'Référence',
                    project['id']?.toString() ?? '—'),
                ...ficheLines(Project.fromMap(project)).map(
                  (line) => _info(Icons.chevron_right, line.$1, line.$2),
                ),
              ]),
              if (project['planSketch'] != null &&
                  project['planSketch'].toString().isNotEmpty) ...[
                const SizedBox(height: 24),
                Text('Plan intérieur', style: AppTypography.title),
                const SizedBox(height: 12),
                PlanSketchView(encoded: project['planSketch'].toString()),
              ],
              const SizedBox(height: 24),
              Text('Avancement', style: AppTypography.title),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Progression',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                        Text(
                          '${(progress * 100).round()}%',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progress.clamp(0.0, 1.0),
                        minHeight: 10,
                        backgroundColor: AppColors.border,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              if (project['adminReply'] != null &&
                  project['adminReply'].toString().isNotEmpty) ...[
                const SizedBox(height: 24),
                Text('Réponse INTERCOCINA', style: AppTypography.title),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.brandRed.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.support_agent,
                          color: AppColors.brandRed),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          project['adminReply'].toString(),
                          style: AppTypography.body,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Text('Suivi', style: AppTypography.title),
              const SizedBox(height: 12),
              _TimelineItem(
                title: 'Demande soumise',
                subtitle: 'Votre demande a été reçue.',
                completed: true,
              ),
              _TimelineItem(
                title: 'Sous revue',
                subtitle: 'Étude des besoins par INTERCOCINA.',
                completed: progress >= 0.15,
              ),
              _TimelineItem(
                title: 'Préparation / devis',
                subtitle: 'Configuration et devis en préparation.',
                completed: progress >= 0.40,
              ),
              _TimelineItem(
                title: 'Production',
                subtitle: 'Fabrication en cours.',
                completed: progress >= 0.70,
              ),
              _TimelineItem(
                title: 'Terminé',
                subtitle: 'Projet livré / terminé.',
                completed: progress >= 1.0,
                isLast: true,
              ),
              const SizedBox(height: 20),
              Text(
                'Les montants tarifaires sont communiqués uniquement via devis INTERCOCINA.',
                style: AppTypography.caption,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(children: children),
    );
  }

  Widget _info(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.primary, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTypography.caption),
                const SizedBox(height: 2),
                Text(value, style: AppTypography.subtitle),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({
    required this.title,
    required this.subtitle,
    required this.completed,
    this.isLast = false,
  });

  final String title;
  final String subtitle;
  final bool completed;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Icon(
              completed ? Icons.check_circle : Icons.radio_button_unchecked,
              color: completed ? AppColors.success : AppColors.border,
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 36,
                color: completed ? AppColors.success : AppColors.border,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.subtitle),
                Text(subtitle, style: AppTypography.caption),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
