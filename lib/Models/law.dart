class Law {
  final String id;
  final String title;
  final String category;
  final String content;
  final String pdfPath;
  final DateTime lastUpdated;

  Law({
    required this.id,
    required this.title,
    required this.category,
    required this.content,
    required this.pdfPath,
    required this.lastUpdated,
  });

  factory Law.fromJson(Map<String, dynamic> json) {
    return Law(
      id: json['id'],
      title: json['title'],
      category: json['category'],
      content: json['content'],
      pdfPath: json['pdfPath'],
      lastUpdated: DateTime.parse(json['lastUpdated']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'content': content,
      'pdfPath': pdfPath,
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }
}