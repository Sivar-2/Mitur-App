class Place {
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

  const Place({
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

  /// Returns all available images (main + extras).
  List<String> get allImages =>
      [imageUrl, ...images.where((img) => img != imageUrl)];

  Place copyWith({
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
    return Place(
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

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'imageUrl': imageUrl,
        'images': images,
        'rating': rating,
        'category': category,
        'region': region,
        'department': department,
        'latitude': latitude,
        'longitude': longitude,
        'foodType': foodType,
        'tags': tags,
        'reviewCount': reviewCount,
        'difficulty': difficulty,
        'activities': activities,
        'specifications': specifications,
      };

  factory Place.fromJson(Map<String, dynamic> json) => Place(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String,
        imageUrl: json['imageUrl'] as String,
        images: (json['images'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            [],
        rating: (json['rating'] as num).toDouble(),
        category: json['category'] as String,
        region: json['region'] as String,
        department: json['department'] as String,
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        foodType: json['foodType'] as String?,
        tags: (json['tags'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            [],
        reviewCount: json['reviewCount'] as int? ?? 0,
        difficulty: json['difficulty'] as String? ?? 'Easy',
        activities: (json['activities'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            [],
        specifications: (json['specifications'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            [],
      );
}
