class Article {
  String aid;
  String name;
  String title;
  List<String> content;
  bool isActive;

  Article({
    required this.aid,
    required this.name,
    required this.content,
    required this.isActive,
    required this.title,
  });

  // Setter methods
  set setTitle(String newTitle) {
    title = newTitle;
  }

  set setContent(List<String> newContent) {
    content = newContent;
  }

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      aid: json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      content: json['content'] != null
          ? List<String>.from(json['content'].map((e) => e.toString()))
          : <String>[],
      isActive: json['isActive'] == true,
    );
  }
}
