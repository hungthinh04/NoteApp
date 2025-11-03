import 'tag_model.dart';

class NoteModel {
  final String id;
  final String title;
  final String content;
  final String contentPreview;
  final List<TagModel> tags;
  final bool isPinned;
  final bool isDeleted;
  final DateTime? deletedAt;
  final int wordCount;
  final DateTime lastEdited;
  final DateTime createdAt;
  final DateTime updatedAt;

  NoteModel({
    required this.id,
    required this.title,
    required this.content,
    required this.contentPreview,
    required this.tags,
    required this.isPinned,
    required this.isDeleted,
    this.deletedAt,
    required this.wordCount,
    required this.lastEdited,
    required this.createdAt,
    required this.updatedAt,
  });

  factory NoteModel.fromJson(Map<String, dynamic> json) {
    return NoteModel(
      id: json['_id'] ?? json['id'] ?? '',
      title: json['title'] ?? 'Untitled',
      content: json['content'] ?? '',
      contentPreview: json['contentPreview'] ?? '',
      tags: (json['tags'] as List<dynamic>?)
              ?.map((tag) => TagModel.fromJson(tag))
              .toList() ??
          [],
      isPinned: json['isPinned'] ?? false,
      isDeleted: json['isDeleted'] ?? false,
      deletedAt: json['deletedAt'] != null
          ? DateTime.parse(json['deletedAt'])
          : null,
      wordCount: json['wordCount'] ?? 0,
      lastEdited: json['lastEdited'] != null
          ? DateTime.parse(json['lastEdited'])
          : DateTime.now(),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'content': content,
      'tags': tags.map((tag) => tag.name).toList(),
    };
  }
}

