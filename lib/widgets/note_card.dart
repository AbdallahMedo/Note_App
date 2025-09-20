import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/note_model.dart';
import '../core/utils/colors.dart';
import '../models/to_do_model.dart';

class NoteCard extends StatelessWidget {
  final NoteModel note;
  final VoidCallback onFavorite;
  final VoidCallback onTap;

  const NoteCard({
    super.key,
    required this.note,
    required this.onFavorite,
    required this.onTap,
  });

  String _getDisplayContent() {
    // For to-do notes, show the todo items
    if (note.todos != null && note.todos!.isNotEmpty) {
      final completedCount = note.todos!.where((todo) => todo.done).length;
      final totalCount = note.todos!.length;

      if (totalCount == 0) return "No tasks";

      // Show progress and first task
      final firstUncompleted = note.todos!.firstWhere(
            (todo) => !todo.done && todo.text.isNotEmpty,
        orElse: () => TodoItem(text: "", done: false),
      );

      if (firstUncompleted.text.isNotEmpty) {
        return "${firstUncompleted.text.substring(0, firstUncompleted.text.length > 30 ? 30 : firstUncompleted.text.length)}${firstUncompleted.text.length > 30 ? '...' : ''}";
      }

      // If all completed, show first task
      final firstTask = note.todos!.first.text;
      if (firstTask.isNotEmpty) {
        return "${firstTask.substring(0, firstTask.length > 30 ? 30 : firstTask.length)}${firstTask.length > 30 ? '...' : ''}";
      }

      return "$completedCount/$totalCount tasks completed";
    }

    // For regular notes, show the subject
    return note.subject.trim().isNotEmpty ? note.subject : "No content";
  }

  String _getDisplayTitle() {
    return note.title.trim().isNotEmpty ? note.title : "Untitled";
  }

  Widget _buildTodoIndicator() {
    if (note.todos == null || note.todos!.isEmpty) return const SizedBox();

    final completedCount = note.todos!.where((todo) => todo.done).length;
    final totalCount = note.todos!.length;

    return Row(
      children: [
        Icon(Icons.check_circle, size: 12, color: totalCount == completedCount ? Colors.green : Colors.grey),
        const SizedBox(width: 4),
        Text(
          "$completedCount/$totalCount",
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayTitle = _getDisplayTitle();
    final displayContent = _getDisplayContent();

    return Card(
      color: kCardColor,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        onTap: onTap,
        title: Text(
          displayTitle,
          style: GoogleFonts.abel(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              displayContent,
              style: GoogleFonts.abel(fontSize: 14, color: Colors.grey[600]),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            _buildTodoIndicator(),
          ],
        ),
        trailing: IconButton(
          onPressed: onFavorite,
          icon: Icon(
            note.isFavorite ? Icons.favorite : Icons.favorite_border,
            color: kAccentColor,
          ),
        ),
      ),
    );
  }
}