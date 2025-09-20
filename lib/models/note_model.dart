import 'package:note_app/models/to_do_model.dart';
import 'package:uuid/uuid.dart';

class NoteModel {
  final String id;
  final String title;
  final String subject;
  final DateTime createdAt;
  final bool isFavorite;
  final List<TodoItem>? todos;

  NoteModel({
    String? id,
    required this.title,
    required this.subject,
    required this.createdAt,
    this.isFavorite = false,
    this.todos = const [],
  }) : id = id ?? const Uuid().v4();

  NoteModel copyWith({
    String? id,
    String? title,
    String? subject,
    DateTime? createdAt,
    bool? isFavorite,
    List<TodoItem>? todos,
  }) {
    return NoteModel(
      id: id ?? this.id,
      title: title ?? this.title,
      subject: subject ?? this.subject,
      createdAt: createdAt ?? this.createdAt,
      isFavorite: isFavorite ?? this.isFavorite,
      todos: todos ?? this.todos,
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "title": title,
    "subject": subject,
    "createdAt": createdAt.toIso8601String(),
    "isFavorite": isFavorite,
    "todos": todos?.map((t) => t.toJson()).toList(),
  };

  factory NoteModel.fromJson(Map<String, dynamic> json) {
    return NoteModel(
      id: json["id"],
      title: json["title"] ?? "",
      subject: json["subject"] ?? "",
      createdAt: DateTime.tryParse(json["createdAt"] ?? "") ?? DateTime.now(),
      isFavorite: json["isFavorite"] ?? false,
      todos: json["todos"] != null
          ? (json["todos"] as List)
          .map((t) => TodoItem.fromJson(Map<String, dynamic>.from(t)))
          .toList()
          : [],
    );
  }
}
