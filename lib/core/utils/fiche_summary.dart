import '../../models/project.dart';

String _ouiNon(bool? value) {
  if (value == null) return '—';
  return value ? 'Oui' : 'Non';
}

/// Lines describing a request, for the client detail and the team screen.
/// Older requests without fiche fields still show their previous fields.
List<(String, String)> ficheLines(Project project) {
  final lines = <(String, String)>[
    ('Type', project.model ?? project.type),
    if (project.family != null) ('Famille', project.family!),
    ('Date de la demande', project.date),
  ];

  if (project.clientNumber != null && project.clientNumber!.isNotEmpty) {
    lines.add(('N° du client', project.clientNumber!));
  }
  if (project.clientPhone != null && project.clientPhone!.isNotEmpty) {
    lines.add(('Téléphone', project.clientPhone!));
  }

  lines.add((
    'Dimensions (H × L × P)',
    project.heightCm == null
        ? '—'
        : '${project.heightCm!.toStringAsFixed(0)} × '
            '${project.widthCm?.toStringAsFixed(0) ?? '?'} × '
            '${project.depthCm?.toStringAsFixed(0) ?? '?'} cm',
  ));

  if (project.installation != null) {
    lines.add(('Installation', project.installation!));
  }
  if (project.doorType != null) {
    lines.add(('Porte', project.doorType!));
  }
  if (project.doors != null) {
    lines.add((
      'Nombre de portes',
      project.doors == 0 ? 'Sans porte' : '${project.doors}',
    ));
  }

  if (project.colorInterior != null || project.colorExterior != null) {
    lines.add(('Couleur intérieur', project.colorInterior ?? '—'));
    lines.add(('Couleur extérieur', project.colorExterior ?? '—'));
  } else if (project.finish != null || project.color != null) {
    lines.add(('Finition / couleur', '${project.finish ?? '—'} · ${project.color ?? '—'}'));
  }

  if (project.led != null) lines.add(('LED', _ouiNon(project.led)));
  if (project.tapajunta != null) lines.add(('Tapajunta', project.tapajunta!));
  if (project.debord != null) {
    final extra = project.debord == true &&
            project.debordCombien != null &&
            project.debordCombien!.isNotEmpty
        ? ' — ${project.debordCombien}'
        : '';
    lines.add(('Débord', '${_ouiNon(project.debord)}$extra'));
  }
  if (project.socalo != null) {
    final extra = project.socalo == true &&
            project.socaloCm != null &&
            project.socaloCm!.isNotEmpty
        ? ' — ${project.socaloCm} cm'
        : '';
    lines.add(('Socalo', '${_ouiNon(project.socalo)}$extra'));
  }

  final extras = <String>[
    if (project.cajon == true) 'Cajón',
    if (project.oculta == true) 'Oculta',
    if (project.sola == true) 'Sola',
  ];
  if (project.cajon != null || project.oculta != null || project.sola != null) {
    lines.add(('Cajón / oculta / sola', extras.isEmpty ? 'Aucun' : extras.join(', ')));
  }

  if (project.notes != null && project.notes!.isNotEmpty) {
    lines.add(('Remarques', project.notes!));
  }
  return lines;
}
