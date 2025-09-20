import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note_model.dart';

class NoteRepository {
  static const _notesKey = "notes_key";

  List<NoteModel> _notes = [];

  Future<void> loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList(_notesKey) ?? [];
    _notes = data.map((e) => NoteModel.fromJson(jsonDecode(e))).toList();
  }

  Future<void> _saveNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final data = _notes.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList(_notesKey, data);
  }

  List<NoteModel> getNotes() => _notes;

  Future<void> addNote(NoteModel note) async {
    _notes.add(note);
    await _saveNotes();
  }

  Future<void> updateNote(int index, NoteModel note) async {
    _notes[index] = note;
    await _saveNotes();
  }

  Future<void> deleteNote(int index) async {
    _notes.removeAt(index);
    await _saveNotes();
  }

  Future<void> toggleFavorite(NoteModel note) async {
    final index = _notes.indexOf(note);
    if (index != -1) {
      _notes[index] = _notes[index].copyWith(
        isFavorite: !_notes[index].isFavorite,
      );
      await _saveNotes();
    }
  }
}
