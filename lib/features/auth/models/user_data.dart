class UserData {
  const UserData({
    required this.id,
    required this.name,
    required this.mobile,
    this.email,
    this.imageUrl,
    this.city,
    // Designer specific fields
    this.companyName,
    this.styles,
    this.minBudget,
    this.maxBudget,
    this.experienceYears,
    this.about,
    this.userRoles,
  });

  final String id;
  final String name;
  final String mobile;
  final String? email;
  final String? imageUrl;
  final String? city;
  // Designer specific
  final String? companyName;
  final String? styles;
  final int? minBudget;
  final int? maxBudget;
  final int? experienceYears;
  final String? about;
  final String? userRoles;

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      id: (json['Id'] ?? json['id'] ?? json['ID'] ?? '').toString(),
      name: (json['Name'] ?? json['name'] ?? '').toString(),
      email: json['Email'] ?? json['email'],
      mobile: (json['Mobile'] ?? json['mobile'] ?? '').toString(),
      imageUrl: json['ImageUrl'] ?? json['imageUrl'] ?? json['Image'],
      city: json['City'] ?? json['city'],
      companyName: json['CompanyName'] ?? json['companyName'],
      styles: json['Styles'] ?? json['styles'],
      minBudget: json['MinBudget'] ?? json['minBudget'],
      maxBudget: json['MaxBudget'] ?? json['maxBudget'],
      experienceYears: json['ExperienceYears'] ?? json['experienceYears'],
      about: json['About'] ?? json['about'],
      userRoles: json['UserRoles'] ?? json['userRoles'],
    );
  }

  Map<String, dynamic> toJson() => {
        'Id': id,
        'Name': name,
        'Email': email,
        'Mobile': mobile,
        'ImageUrl': imageUrl,
        'City': city,
        'CompanyName': companyName,
        'Styles': styles,
        'MinBudget': minBudget,
        'MaxBudget': maxBudget,
        'ExperienceYears': experienceYears,
        'About': about,
        'UserRoles': userRoles,
      };
}

