import 'package:dressing_manager/core/constants/fiche_options.dart';
import 'package:dressing_manager/core/constants/intercocina_colors.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('dressing only offers sans porte and porte vitrine', () {
    expect(
      FicheOptions.modelsFor(FicheOptions.dressing),
      ['Dressing sans porte', 'Dressing porte vitrine'],
    );
  });

  test('placard offers coulissantes, abattable and vitrine', () {
    expect(
      FicheOptions.modelsFor(FicheOptions.placard),
      [
        'Placard portes coulissantes',
        'Placard abattable',
        'Placard porte vitrine',
      ],
    );
  });

  test('nuancier INTERCOCINA lists the published finishes', () {
    expect(IntercocinaColors.all.length, 46);
    expect(
      IntercocinaColors.all.map((c) => c.asset).toSet().length,
      IntercocinaColors.all.length,
    );
    expect(
      IntercocinaColors.filtered(gamme: 'Laca', query: 'VLAA3839').single.name,
      'Yellow ground',
    );
  });
}
