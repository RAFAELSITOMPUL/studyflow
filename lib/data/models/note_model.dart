class NoteModel {
  final String id;
  final String title;
  final String content;
  final String category;
  final String tags; // Comma separated
  final int color;
  final bool isFavorite;
  final String createdAt;
  final String updatedAt;
  final int syncStatus;

  NoteModel({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    required this.tags,
    required this.color,
    this.isFavorite = false,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'category': category,
      'tags': tags,
      'color': color,
      'isFavorite': isFavorite ? 1 : 0,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'syncStatus': syncStatus,
    };
  }

  factory NoteModel.fromMap(Map<String, dynamic> map) {
    return NoteModel(
      id: map['id'],
      title: map['title'],
      content: map['content'],
      category: map['category'],
      tags: map['tags'],
      color: map['color'],
      isFavorite: map['isFavorite'] == 1,
      createdAt: map['createdAt'],
      updatedAt: map['updatedAt'],
      syncStatus: map['syncStatus'] ?? 0,
    );
  }
}
