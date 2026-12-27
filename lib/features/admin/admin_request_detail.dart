import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/constants/project_status.dart';
import '../../core/utils/date_format.dart';
import '../../core/utils/fiche_summary.dart';
import '../customization/plan_sketch.dart';
import '../../core/widgets/app_button.dart';
import '../../data/local_store.dart';
import '../../models/app_notification.dart';
import '../../models/project.dart';
import '../../models/quotation.dart';

/// Team view of one client request: configuration, status, reply and quotation.
class AdminRequestDetail extends StatefulWidget {
  const AdminRequestDetail({
    super.key,
    required this.projectId,
    required this.onChanged,
  });

  final String projectId;
  final Future<void> Function() onChanged;

  @override
  State<AdminRequestDetail> createState() => _AdminRequestDetailState();
}

class _AdminRequestDetailState extends State<AdminRequestDetail> {
  final _replyController = TextEditingController();
  final _amountController = TextEditingController();
  final _quoteNoteController = TextEditingController();

  Project? _project;
  Quotation? _quotation;
  String _status = ProjectStatus.submitted;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _replyController.dispose();
    _amountController.dispose();
    _quoteNoteController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final projects = await LocalStore.loadProjects();
    final quotations = await LocalStore.loadQuotations();
    final matches = projects.where((p) => p.id == widget.projectId);
    final quoteMatches =
        quotations.where((q) => q.projectId == widget.projectId);
    if (!mounted) return;
    final project = matches.isEmpty ? null : matches.first;
    setState(() {
      _project = project;
      _quotation = quoteMatches.isEmpty ? null : quoteMatches.first;
      if (project != null) {
        _status = project.status;
        _replyController.text = project.adminReply ?? '';
      }
      _loading = false;
    });
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _saveReply() async {
    final project = _project;
    if (project == null) return;
    setState(() => _saving = true);

    final reply = _replyController.text.trim();
    final updated = project.copyWith(
      status: _status,
      progress: ProjectStatus.progressFor(_status),
      adminReply: reply,
    );
    await LocalStore.updateProject(updated);
    await LocalStore.addNotification(
      AppNotification(
        id: 'n-${DateTime.now().microsecondsSinceEpoch}',
        title: 'Mise à jour de votre projet',
        body: 'Projet « ${project.name} » : statut « $_status ».'
            '${reply.isEmpty ? '' : '\n$reply'}',
        date: 'À l\'instant',
        type: 'project',
        ownerEmail: project.ownerEmail,
      ),
    );

    await widget.onChanged();
    await _load();
    if (!mounted) return;
    setState(() => _saving = false);
    _snack('Réponse enregistrée. Le client est notifié.');
  }

  Future<void> _sendQuote() async {
    final project = _project;
    if (project == null) return;

    final amount =
        double.tryParse(_amountController.text.replaceAll(',', '.').trim());
    if (amount == null || amount <= 0) {
      _snack('Saisissez un montant valide en MAD.');
      return;
    }

    setState(() => _saving = true);

    final note = _quoteNoteController.text.trim();
    final quotation = Quotation(
      id: 'Q-${project.id}',
      projectId: project.id,
      projectName: project.name,
      status: 'Prête',
      date: formatFrenchDate(DateTime.now()),
      summary: note.isEmpty
          ? '${project.type} — ${project.widthCm?.toStringAsFixed(0) ?? '?'}×'
              '${project.heightCm?.toStringAsFixed(0) ?? '?'}×'
              '${project.depthCm?.toStringAsFixed(0) ?? '?'} cm'
          : note,
      amountLabel: '${amount.toStringAsFixed(2)} MAD',
      ownerEmail: project.ownerEmail,
    );
    await LocalStore.upsertQuotation(quotation);

    // Never move a project backwards: only advance to "Devis prêt".
    final newStatus =
        ProjectStatus.indexOf(_status) < ProjectStatus.indexOf(ProjectStatus.quoted)
            ? ProjectStatus.quoted
            : _status;
    await LocalStore.updateProject(
      project.copyWith(
        status: newStatus,
        progress: ProjectStatus.progressFor(newStatus),
        adminReply: _replyController.text.trim().isEmpty
            ? null
            : _replyController.text.trim(),
      ),
    );
    await LocalStore.addNotification(
      AppNotification(
        id: 'n-${DateTime.now().microsecondsSinceEpoch}',
        title: 'Devis disponible',
        body: 'Le devis de « ${project.name} » est prêt : '
            '${quotation.amountLabel}.',
        date: 'À l\'instant',
        type: 'quotation',
        ownerEmail: project.ownerEmail,
      ),
    );

    _amountController.clear();
    _quoteNoteController.clear();
    await widget.onChanged();
    await _load();
    if (!mounted) return;
    setState(() => _saving = false);
    _snack('Devis envoyé au client.');
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    final project = _project;
    if (project == null) {
      return const Center(child: Text('Demande introuvable.'));
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            Expanded(child: Text(project.name, style: AppTypography.title)),
            StatusChip(
              label: project.status,
              color: statusColor(project.status),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '${project.id} · ${project.ownerEmail ?? 'Client démo (exemple)'}',
          style: AppTypography.caption,
        ),
        const SizedBox(height: 16),
        _card(
          'Configuration et mesures',
          [
            ...ficheLines(project).map((line) => _line(line.$1, line.$2)),
          ],
        ),
        if (project.planSketch != null && project.planSketch!.isNotEmpty) ...[
          const SizedBox(height: 16),
          _card('Plan intérieur', [
            PlanSketchView(encoded: project.planSketch!),
          ]),
        ],
        const SizedBox(height: 16),
        _card(
          'Réponse au client',
          [
            DropdownButtonFormField<String>(
              initialValue: _status,
              decoration: const InputDecoration(labelText: 'Statut'),
              items: ProjectStatus.all
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(() => _status = v ?? _status),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _replyController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Message pour le client',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 14),
            AppButton(
              label: 'Enregistrer et notifier le client',
              loading: _saving,
              onPressed: _saveReply,
            ),
          ],
        ),
        const SizedBox(height: 16),
        _card(
          'Devis',
          [
            if (_quotation != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.request_quote_outlined,
                          color: AppColors.brandRed),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Devis envoyé : ${_quotation!.amountLabel ?? '—'} '
                          '(${_quotation!.date})',
                          style: AppTypography.subtitle,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            TextField(
              controller: _amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Montant du devis (MAD)',
                prefixIcon: Icon(Icons.payments_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _quoteNoteController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Détail / conditions (optionnel)',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Montant saisi par l\'équipe : aucun calcul automatique.',
              style: AppTypography.caption,
            ),
            const SizedBox(height: 14),
            AppButton(
              label: _quotation == null ? 'Envoyer le devis' : 'Mettre à jour le devis',
              loading: _saving,
              outlined: true,
              onPressed: _sendQuote,
            ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _card(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.subtitle),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  Widget _line(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 150, child: Text(label, style: AppTypography.caption)),
          Expanded(child: Text(value, style: AppTypography.body)),
        ],
      ),
    );
  }
}
