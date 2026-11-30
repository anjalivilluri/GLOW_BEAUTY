class Product {
  final String id;
  final String name;
  final String brand;
  final String category;
  final List<String> tags;
  final double price;
  final double? originalPrice;
  final double rating;
  final int reviewCount;
  final String imageAsset;
  final String description;
  final List<String> benefits;
  final String volume;
  final bool isBestSeller;
  final bool isNewArrival;
  final bool isFeatured;
  final bool isSpecialOffer;
  final bool isRecommended;

  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    this.tags = const [],
    required this.price,
    this.originalPrice,
    required this.rating,
    required this.reviewCount,
    required this.imageAsset,
    required this.description,
    required this.benefits,
    required this.volume,
    this.isBestSeller = false,
    this.isNewArrival = false,
    this.isFeatured = false,
    this.isSpecialOffer = false,
    this.isRecommended = false,
  });

  int get discountPercentage {
    if (originalPrice == null || originalPrice! <= price) return 0;
    return (((originalPrice! - price) / originalPrice!) * 100).round();
  }

  bool matchesCategory(String selectedCategory) {
    if (selectedCategory == 'All') return true;
    return category == selectedCategory || tags.contains(selectedCategory);
  }
}
