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

  factory Designer.fromJson(Map<String, dynamic> json) {
    // Parse styles/tags - could be comma-separated string or array
    final stylesRaw = json['Styles'] ?? json['styles'] ?? '';
    final tags = stylesRaw is String
        ? stylesRaw.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList()
        : (stylesRaw as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [];

    // Handle portfolioUrl from AI chat response
    final portfolioUrl = json['portfolioUrl'] ?? json['PortfolioUrl'] ?? '';

    // Extract ID from portfolioUrl if available (e.g., "ProfileDetails.aspx?serviceID=1")
    String id = (json['Id'] ?? json['id'] ?? json['ID'] ?? '').toString();
    if (id.isEmpty && portfolioUrl.isNotEmpty) {
      final match = RegExp(r'serviceID=(\d+)').firstMatch(portfolioUrl);
      if (match != null) {
        id = match.group(1) ?? '';
      }
    }

    return Designer(
      id: id,
      name: (json['Name'] ?? json['name'] ?? '').toString(),
      imageUrl: (json['Image'] ?? json['image'] ?? json['ImageUrl'] ?? json['imageUrl'] ?? '').toString(),
      tags: tags.isEmpty ? ['Interior Design'] : tags,
      rating: (json['Rating'] ?? json['rating'] ?? 4.5) is double
          ? (json['Rating'] ?? json['rating'] ?? 4.5) as double
          : ((json['Rating'] ?? json['rating'] ?? 4.5) as num).toDouble(),
      bio: (json['About'] ?? json['about'] ?? json['Bio'] ?? json['bio'] ?? '').toString(),
      city: (json['City'] ?? json['city'] ?? json['location'] ?? json['Location'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'Id': id,
        'Name': name,
        'ImageUrl': imageUrl,
        'Styles': tags.join(','),
        'Rating': rating,
        'About': bio,
        'City': city,
      };
}

