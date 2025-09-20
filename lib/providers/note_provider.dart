import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../models/note_model.dart';
import '../models/to_do_model.dart';
import '../repositories/note_repository.dart';
import 'folder_provider.dart';

class NoteProvider with ChangeNotifier {
  final NoteRepository _repo = NoteRepository();

  NoteProvider() {
    _init();

  }

  List<NoteModel> get notes => _repo.getNotes();
  List<NoteModel> get favorites =>
      _repo.getNotes().where((n) => n.isFavorite).toList();

  Future<void> _init() async {
    await loadNotes();
  }

  Future<void> loadNotes() async {
    await _repo.loadNotes();
    notifyListeners();
  }

  Future<void> addNote(NoteModel note) async {
    await _repo.addNote(note);
    notifyListeners();
  }

  Future<void> updateNote(int index, NoteModel note) async {
    await _repo.updateNote(index, note);
    notifyListeners();
  }

  Future<void> deleteNote(BuildContext context, int index) async {
    final currentNotes = _repo.getNotes();

    if (index < 0 || index >= currentNotes.length) return;

    final noteId = currentNotes[index].id; // capture ID before deletion

    await _repo.deleteNote(index);

    // Clean orphaned IDs from all folders
    final folderProvider = Provider.of<FolderProvider>(context, listen: false);
    folderProvider.removeNoteIdFromAllFolders(noteId);

    notifyListeners();
  }

  Future<void> toggleFavorite(NoteModel note) async {
    await _repo.toggleFavorite(note);
    notifyListeners();
  }
  Future<void> toggleTodoItem(String noteId, int todoIndex) async {
    final index = _repo.getNotes().indexWhere((n) => n.id == noteId);
    if (index != -1) {
      final note = _repo.getNotes()[index];
      if (note.todos != null && todoIndex < note.todos!.length) {
        final updatedTodos = List<TodoItem>.from(note.todos!);
        updatedTodos[todoIndex] =
            TodoItem(text: updatedTodos[todoIndex].text, done: !updatedTodos[todoIndex].done);

        final updatedNote = note.copyWith(todos: updatedTodos);
        await _repo.updateNote(index, updatedNote);
        notifyListeners();
      }
    }
  }

  Future<void> updateNoteById(String id, NoteModel updatedNote) async {
    final index = _repo.getNotes().indexWhere((n) => n.id == id);
    if (index != -1) {
      await _repo.updateNote(index, updatedNote);
      notifyListeners();
    }
  }

  Future<String> downloadNote(NoteModel note) async {
    final downloadsPath = Directory('/storage/emulated/0/Download');

    if (!await downloadsPath.exists()) {
      await downloadsPath.create(recursive: true);
    }

    final filePath = '${downloadsPath.path}/${note.title}.txt';

    final file = File(filePath);
    await file.writeAsString(
      '${note.title}\n\n${note.subject}\n\nCreated at: ${note.createdAt}',
    );

    return filePath;
  }
}
