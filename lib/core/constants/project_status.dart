/// Project workflow statuses (client request -> delivery).
class ProjectStatus {
  ProjectStatus._();

  static const draft = 'Brouillon';
  static const submitted = 'Soumis';
  static const review = 'Sous revue';
  static const quoted = 'Devis prêt';
  static const approved = 'Approuvé';
  static const production = 'En production';
  static const done = 'Terminé';

  static const all = [
    draft,
    submitted,
    review,
    quoted,
    approved,
    production,
    done,
  ];

  /// Statuses the INTERCOCINA team still has to handle.
  static const pendingForTeam = [submitted, review];

  static int indexOf(String status) {
    final i = all.indexOf(status);
    return i < 0 ? 0 : i;
  }

  static double progressFor(String status) {
    switch (status) {
      case draft:
        return 0.05;
      case submitted:
        return 0.10;
      case review:
        return 0.25;
      case quoted:
        return 0.45;
      case approved:
        return 0.60;
      case production:
        return 0.80;
      case done:
        return 1.0;
      default:
        return 0.0;
    }
  }
}
