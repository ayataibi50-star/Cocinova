class CatalogProduct {
  const CatalogProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.imageAsset,
    required this.finishes,
    required this.features,
  });

  final String id;
  final String name;
  final String category;
  final String description;
  final String imageAsset;
  final List<String> finishes;
  final List<String> features;
}
