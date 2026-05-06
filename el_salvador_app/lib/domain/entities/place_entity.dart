/// Pure domain entity for a tourist destination.
/// No Flutter dependency. No serialization logic.
class PlaceEntity {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final List<String> images;
  final double rating;
  final String category;
  final String region;
  final String department;
  final double latitude;
  final double longitude;
  final String? foodType;
  final List<String> tags;
  final int reviewCount;
  final String difficulty;
  final List<String> activities;
  final List<String> specifications;

  const PlaceEntity({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    this.images = const [],
    required this.rating,
    required this.category,
    required this.region,
    required this.department,
    required this.latitude,
    required this.longitude,
    this.foodType,
    this.tags = const [],
    this.reviewCount = 0,
    this.difficulty = 'Easy',
    this.activities = const [],
    this.specifications = const [],
  });

  List<String> get allImages =>
      [imageUrl, ...images.where((img) => img != imageUrl)];

  PlaceEntity copyWith({
    String? id,
    String? name,
    String? description,
    String? imageUrl,
    List<String>? images,
    double? rating,
    String? category,
    String? region,
    String? department,
    double? latitude,
    double? longitude,
    String? foodType,
    List<String>? tags,
    int? reviewCount,
    String? difficulty,
    List<String>? activities,
    List<String>? specifications,
  }) {
    return PlaceEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      images: images ?? this.images,
      rating: rating ?? this.rating,
      category: category ?? this.category,
      region: region ?? this.region,
      department: department ?? this.department,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      foodType: foodType ?? this.foodType,
      tags: tags ?? this.tags,
      reviewCount: reviewCount ?? this.reviewCount,
      difficulty: difficulty ?? this.difficulty,
      activities: activities ?? this.activities,
      specifications: specifications ?? this.specifications,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is PlaceEntity && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
