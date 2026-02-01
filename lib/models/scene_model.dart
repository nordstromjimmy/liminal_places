class Scene {
  final String id;
  final String title;
  final String description;
  final String imagePath;
  final bool isFavorite;
  final String? author;
  final String? link;

  const Scene({
    required this.id,
    required this.title,
    required this.description,
    required this.imagePath,
    required this.isFavorite,
    this.author,
    this.link,
  });

  // Create from JSON
  factory Scene.fromJson(Map<String, dynamic> json) {
    return Scene(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      imagePath: json['imagePath'] as String,
      isFavorite: json['isFavorite'] as bool? ?? false,
      author: json['author'] as String?,
      link: json['link'] as String?,
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'imagePath': imagePath,
      'isFavorite': isFavorite,
      if (author != null) 'author': author,
      if (link != null) 'link': link,
    };
  }

  // Create a copy with some fields changed (useful for toggling favorite)
  Scene copyWith({
    String? id,
    String? title,
    String? description,
    String? imagePath,
    bool? isFavorite,
    String? author,
    String? link,
  }) {
    return Scene(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      imagePath: imagePath ?? this.imagePath,
      isFavorite: isFavorite ?? this.isFavorite,
      author: author ?? this.author,
      link: link ?? this.link,
    );
  }
}
