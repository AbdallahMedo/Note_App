import 'package:flutter/material.dart';

class FolderModel {
  final String name;
  final Color color;
  final List<String> noteIds;

  FolderModel({
    required this.name,
    this.color = Colors.blue,
    List<String>? noteIds,
  }) : noteIds = noteIds ?? [];

  FolderModel copyWith({
    String? name,
    Color? color,
    List<String>? noteIds,
  }) {
    return FolderModel(
      name: name ?? this.name,
      color: color ?? this.color,
      noteIds: noteIds ?? List.from(this.noteIds),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "color": color.value,
      "noteIds": noteIds,
    };
  }

  factory FolderModel.fromJson(Map<String, dynamic> json) {
    return FolderModel(
      name: (json["name"] ?? "").toString(),
      color: Color(json["color"] ?? Colors.blue.value),
      noteIds: List<String>.from(json["noteIds"] ?? []),
    );
  }
}
