class Designer {
  const Designer({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.tags,
    required this.rating,
    required this.bio,
    required this.city,
  });

  final String id;
  final String name;
  final String imageUrl;
  final List<String> tags;
  final double rating;
  final String bio;
  final String city;
}

