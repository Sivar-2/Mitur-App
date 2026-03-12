class Event {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final DateTime date;
  final String location;
  final String category;

  const Event({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.date,
    required this.location,
    required this.category,
  });
}
