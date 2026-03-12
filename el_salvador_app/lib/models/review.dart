class Review {
  final String id;
  final String authorName;
  final String authorAvatarUrl;
  final String date;
  final String text;
  final String? photoUrl;
  final String countryFlag;
  final bool isLocal;
  final double rating;

  const Review({
    required this.id,
    required this.authorName,
    required this.authorAvatarUrl,
    required this.date,
    required this.text,
    this.photoUrl,
    required this.countryFlag,
    required this.isLocal,
    required this.rating,
  });
}
