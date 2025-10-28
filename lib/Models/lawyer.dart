class Lawyer {
  final String id;
  final String name;
  final String specialty;
  final String contact;
  final double rating;
  final String imageUrl;
  final String experience;
  final String languages;
  final String location;

  Lawyer({
    required this.id,
    required this.name,
    required this.specialty,
    required this.contact,
    required this.rating,
    required this.imageUrl,
    required this.experience,
    required this.languages,
    required this.location,
  });

  factory Lawyer.fromJson(Map<String, dynamic> json) {
    return Lawyer(
      id: json['id'],
      name: json['name'],
      specialty: json['specialty'],
      contact: json['contact'],
      rating: json['rating'].toDouble(),
      imageUrl: json['imageUrl'],
      experience: json['experience'],
      languages: json['languages'],
      location: json['location'],
    );
  }
}