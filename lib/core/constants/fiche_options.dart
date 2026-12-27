/// Choices taken from the INTERCOCINA paper form "Fiche client — Placard / Dressing".
class FicheOptions {
  FicheOptions._();

  static const placard = 'Placard';
  static const dressing = 'Dressing';
  static const families = [placard, dressing];

  /// Door models allowed for each project family.
  /// Dressing: sans porte, porte vitrine.
  /// Placard: portes coulissantes, abattable (battantes), porte vitrine.
  static const modelsByFamily = <String, List<String>>{
    dressing: [
      'Dressing sans porte',
      'Dressing porte vitrine',
    ],
    placard: [
      'Placard portes coulissantes',
      'Placard abattable',
      'Placard porte vitrine',
    ],
  };

  static List<String> modelsFor(String? family) =>
      modelsByFamily[family] ?? const [];

  static String doorLabel(String model) {
    switch (model) {
      case 'Dressing sans porte':
        return 'Sans porte';
      case 'Dressing porte vitrine':
      case 'Placard porte vitrine':
        return 'Vitrine';
      case 'Placard portes coulissantes':
        return 'Coulissante';
      case 'Placard abattable':
        return 'Battantes';
      default:
        return model;
    }
  }

  static const installations = ['Encastré', 'Pose libre'];

  static const tapajunta = ['70 mm', '90 mm'];
}
