/// Official INTERCOCINA finishes published on intercocina.com/colors
/// and on the Laca façade colour list. Swatches are the company images.
class IntercocinaColor {
  const IntercocinaColor({
    required this.name,
    required this.code,
    required this.gamme,
    required this.asset,
  });

  final String name;
  final String code;
  final String gamme;
  final String asset;

  String get label => '$name · $code · $gamme';

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return name.toLowerCase().contains(q) ||
        code.toLowerCase().contains(q) ||
        gamme.toLowerCase().contains(q);
  }
}

class IntercocinaColors {
  IntercocinaColors._();

  static const gammes = ['Toutes', 'InterMate', 'AstiMP', 'AstiPRO', 'Laca'];

  static const all = <IntercocinaColor>[
    IntercocinaColor(
      name: 'Rubens',
      code: 'A660',
      gamme: 'InterMate',
      asset: 'assets/colors/a660-rubens.png',
    ),
    IntercocinaColor(
      name: 'Rembrandt',
      code: 'A662',
      gamme: 'InterMate',
      asset: 'assets/colors/a662-rembrandt.png',
    ),
    IntercocinaColor(
      name: 'Monet',
      code: 'A656',
      gamme: 'InterMate',
      asset: 'assets/colors/a656-monet.png',
    ),
    IntercocinaColor(
      name: 'Matisse',
      code: 'A661',
      gamme: 'InterMate',
      asset: 'assets/colors/a661-matisse.png',
    ),
    IntercocinaColor(
      name: 'Klimt',
      code: 'A658',
      gamme: 'InterMate',
      asset: 'assets/colors/a658-klimt.png',
    ),
    IntercocinaColor(
      name: 'Gaudi',
      code: 'A657',
      gamme: 'InterMate',
      asset: 'assets/colors/a657-gaudi.png',
    ),
    IntercocinaColor(
      name: 'Cashmere',
      code: 'D218',
      gamme: 'AstiMP',
      asset: 'assets/colors/d218-cashmere-astimp.jpg',
    ),
    IntercocinaColor(
      name: 'Anthracite',
      code: 'D143',
      gamme: 'AstiMP',
      asset: 'assets/colors/d143-anthracite-astimp.jpg',
    ),
    IntercocinaColor(
      name: 'Ice Gris',
      code: 'D217',
      gamme: 'AstiMP',
      asset: 'assets/colors/d217-ice-gris-astimp.jpg',
    ),
    IntercocinaColor(
      name: 'Luna',
      code: 'D164',
      gamme: 'AstiPRO',
      asset: 'assets/colors/d164-luna-astipro.jpg',
    ),
    IntercocinaColor(
      name: 'Black',
      code: 'D186',
      gamme: 'AstiPRO',
      asset: 'assets/colors/d186-black-astipro.jpg',
    ),
    IntercocinaColor(
      name: 'Moonrock',
      code: 'D160',
      gamme: 'AstiMP',
      asset: 'assets/colors/d160-moonrock.jpg',
    ),
    IntercocinaColor(
      name: 'Ice gris',
      code: 'D217',
      gamme: 'AstiPRO',
      asset: 'assets/colors/d217-ice-gris-astipro.jpg',
    ),
    IntercocinaColor(
      name: 'Cashmere',
      code: 'D218',
      gamme: 'AstiPRO',
      asset: 'assets/colors/d218-cashmere-astipro.jpg',
    ),
    IntercocinaColor(
      name: 'Anthracite',
      code: 'D143',
      gamme: 'AstiPRO',
      asset: 'assets/colors/d143-anthracite-astipro.jpg',
    ),
    IntercocinaColor(
      name: 'Arctic White',
      code: 'D215',
      gamme: 'AstiPRO',
      asset: 'assets/colors/d215-arctic-white.jpg',
    ),
    IntercocinaColor(
      name: 'Latte',
      code: 'D216',
      gamme: 'AstiPRO',
      asset: 'assets/colors/d216-latte.jpg',
    ),
    IntercocinaColor(
      name: 'Luna',
      code: 'D164',
      gamme: 'AstiMP',
      asset: 'assets/colors/d164-luna-astimp.jpg',
    ),
    IntercocinaColor(
      name: 'Rustic white',
      code: 'A428',
      gamme: 'InterMate',
      asset: 'assets/colors/a428-rustic-white.jpg',
    ),
    IntercocinaColor(
      name: 'Malta',
      code: 'A442',
      gamme: 'InterMate',
      asset: 'assets/colors/a442-malta.jpg',
    ),
    IntercocinaColor(
      name: 'Acacia',
      code: 'A809',
      gamme: 'InterMate',
      asset: 'assets/colors/a809-acacia.jpg',
    ),
    IntercocinaColor(
      name: 'Richmond',
      code: 'A546',
      gamme: 'InterMate',
      asset: 'assets/colors/a546-richmond.jpg',
    ),
    IntercocinaColor(
      name: 'Lugano',
      code: 'A541',
      gamme: 'InterMate',
      asset: 'assets/colors/a541-lugano.jpg',
    ),
    IntercocinaColor(
      name: 'Cambridge',
      code: 'A545',
      gamme: 'InterMate',
      asset: 'assets/colors/a545-cambridge.jpg',
    ),
    IntercocinaColor(
      name: 'Calcutta',
      code: 'F304',
      gamme: 'InterMate',
      asset: 'assets/colors/f304-calcutta.jpg',
    ),
    IntercocinaColor(
      name: 'San Marino',
      code: 'A542',
      gamme: 'InterMate',
      asset: 'assets/colors/a542-san-marino.jpg',
    ),
    IntercocinaColor(
      name: 'Valencia',
      code: 'A543',
      gamme: 'InterMate',
      asset: 'assets/colors/a543-valencia.jpg',
    ),
    IntercocinaColor(
      name: 'Bianco',
      code: 'A415',
      gamme: 'InterMate',
      asset: 'assets/colors/a415-bianco.jpg',
    ),
    IntercocinaColor(
      name: 'Garden Oak',
      code: 'A607',
      gamme: 'InterMate',
      asset: 'assets/colors/a607-garden-oak.jpg',
    ),
    IntercocinaColor(
      name: 'Yellow ground',
      code: 'VLAA3839',
      gamme: 'Laca',
      asset: 'assets/colors/laca-vlaa3839-yellow-ground.png',
    ),
    IntercocinaColor(
      name: 'Off white',
      code: 'VLAA4099',
      gamme: 'Laca',
      asset: 'assets/colors/laca-vlaa4099-off-white.png',
    ),
    IntercocinaColor(
      name: 'Sitting plaster',
      code: 'VLAA4104',
      gamme: 'Laca',
      asset: 'assets/colors/laca-vlaa4104-sitting-plaster.png',
    ),
    IntercocinaColor(
      name: 'Gris basalto',
      code: 'VLAF2909',
      gamme: 'Laca',
      asset: 'assets/colors/laca-vlaf2909-gris-basalto.jpg',
    ),
    IntercocinaColor(
      name: 'Vison oscuro',
      code: 'VLAF2912',
      gamme: 'Laca',
      asset: 'assets/colors/laca-vlaf2912-vison-oscuro.png',
    ),
    IntercocinaColor(
      name: 'Piedra claro',
      code: 'VLAF2908',
      gamme: 'Laca',
      asset: 'assets/colors/laca-vlaf2908-piedra-claro.png',
    ),
    IntercocinaColor(
      name: "Teresa's green",
      code: 'VLAA4075',
      gamme: 'Laca',
      asset: 'assets/colors/laca-vlaa4075-teresas-green.png',
    ),
    IntercocinaColor(
      name: 'Oval room',
      code: 'VLAA3841',
      gamme: 'Laca',
      asset: 'assets/colors/laca-vlaa3841-oval-room.png',
    ),
    IntercocinaColor(
      name: 'All white',
      code: 'KKR114',
      gamme: 'Laca',
      asset: 'assets/colors/laca-kkr114-all-white.png',
    ),
    IntercocinaColor(
      name: 'Jaspermat noche',
      code: 'VLAA3142',
      gamme: 'Laca',
      asset: 'assets/colors/laca-vlaa3142-jaspermat-noche.png',
    ),
    IntercocinaColor(
      name: 'Lunar sand',
      code: 'LVEE2574',
      gamme: 'Laca',
      asset: 'assets/colors/laca-lvee2574-lunar-sand.png',
    ),
    IntercocinaColor(
      name: 'Metalizado bronze',
      code: 'VLAA3790',
      gamme: 'Laca',
      asset: 'assets/colors/laca-vlaa3790-metalizado-bronze.png',
    ),
    IntercocinaColor(
      name: 'Celadone',
      code: 'VLAA6410',
      gamme: 'Laca',
      asset: 'assets/colors/laca-vlaa6410-celadone.png',
    ),
    IntercocinaColor(
      name: 'Red Eart',
      code: 'VLAA6409',
      gamme: 'Laca',
      asset: 'assets/colors/laca-vlaa6409-red-eart.png',
    ),
    IntercocinaColor(
      name: 'Grigio Londra',
      code: 'VLAA6408',
      gamme: 'Laca',
      asset: 'assets/colors/laca-vlaa6408-grigio-londra.png',
    ),
    IntercocinaColor(
      name: 'Rosso Jaipur',
      code: 'VLAA6406',
      gamme: 'Laca',
      asset: 'assets/colors/laca-vlaa6406-rosso-jaipur.jpg',
    ),
    IntercocinaColor(
      name: 'Verde Comodoro',
      code: 'VLAA6407',
      gamme: 'Laca',
      asset: 'assets/colors/laca-vlaa6407-verde-comodoro.png',
    ),
  ];

  static List<IntercocinaColor> filtered({
    required String gamme,
    required String query,
  }) {
    return all.where((color) {
      final gammeOk = gamme == 'Toutes' || color.gamme == gamme;
      return gammeOk && color.matches(query);
    }).toList();
  }
}
