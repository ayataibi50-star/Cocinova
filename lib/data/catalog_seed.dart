import '../core/constants/brand.dart';
import '../models/catalog_product.dart';

class CatalogSeed {
  CatalogSeed._();

  static const categories = [
    'Tous',
    'Dressings',
    'Placards coulissants',
    'Placards abattables',
    'Placards vitrine',
  ];

  static const products = <CatalogProduct>[
    CatalogProduct(
      id: 'dressing-sans-porte',
      name: 'Dressing sans porte',
      category: 'Dressings',
      description:
          'Dressing ouvert, sans porte. Les mesures et les options se remplissent sur la fiche client.',
      imageAsset: Brand.dressingAsset,
      finishes: [],
      features: [
        'Sans porte',
        'Sur mesure',
        'Aménagement intérieur selon la fiche',
      ],
    ),
    CatalogProduct(
      id: 'dressing-vitrine',
      name: 'Dressing porte vitrine',
      category: 'Dressings',
      description:
          'Dressing avec porte vitrine. Couleurs intérieur et extérieur indiquées par le client.',
      imageAsset: Brand.vitrineAsset,
      finishes: [],
      features: [
        'Porte vitrine',
        'Sur mesure',
        'Couleur intérieur et extérieur',
      ],
    ),
    CatalogProduct(
      id: 'placard-coulissant',
      name: 'Placard portes coulissantes',
      category: 'Placards coulissants',
      description:
          'Placard à portes coulissantes, sur mesure.',
      imageAsset: Brand.slidingAsset,
      finishes: [],
      features: [
        'Portes coulissantes',
        'Encastré ou pose libre',
        'Sur mesure',
      ],
    ),
    CatalogProduct(
      id: 'placard-abattable',
      name: 'Placard abattable',
      category: 'Placards abattables',
      description:
          'Placard à portes battantes, sur mesure.',
      imageAsset: Brand.hingedAsset,
      finishes: [],
      features: [
        'Portes battantes',
        'Encastré ou pose libre',
        'Sur mesure',
      ],
    ),
    CatalogProduct(
      id: 'placard-vitrine',
      name: 'Placard porte vitrine',
      category: 'Placards vitrine',
      description:
          'Placard avec porte vitrine, sur mesure.',
      imageAsset: Brand.vitrineAsset,
      finishes: [],
      features: [
        'Porte vitrine',
        'Encastré ou pose libre',
        'Sur mesure',
      ],
    ),
  ];
}
