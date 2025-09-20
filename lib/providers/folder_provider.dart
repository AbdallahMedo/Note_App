import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/folder_model.dart';
import '../models/note_model.dart';
import 'note_provider.dart';

class FolderProvider with ChangeNotifier {
  List<FolderModel> _folders = [];

  List<FolderModel> get folders => _folders;

  Future<void> loadFolders() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('folders') ?? [];
    _folders = saved
        .map((f) => FolderModel.fromJson(jsonDecode(f)))
        .toList();
    notifyListeners();
  }

  Future<void> saveFolders() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = _folders.map((f) => jsonEncode(f.toJson())).toList();
    await prefs.setStringList('folders', encoded);
  }

  Future<void> createFolder(String name, {Color color = Colors.blue}) async {
    final folder = FolderModel(name: name, color: color);
    _folders.add(folder);
    await saveFolders();
    notifyListeners();
  }

  Future<void> deleteFolder(int index) async {
    _folders.removeAt(index);
    await saveFolders();
    notifyListeners();
  }

  Future<void> addNoteToFolder(int folderIndex, String noteId) async {
    if (!_folders[folderIndex].noteIds.contains(noteId)) {
      _folders[folderIndex].noteIds.add(noteId);
    }
    await saveFolders();
    notifyListeners();
  }

  Future<void> removeNoteFromFolder(int folderIndex, String noteId) async {
    _folders[folderIndex].noteIds.remove(noteId);
    await saveFolders();
    notifyListeners();
  }
  void removeNoteIdFromAllFolders(String noteId) {
    for (var folder in _folders) {
      folder.noteIds.remove(noteId);
    }
    saveFolders();
    notifyListeners();
  }

  List<NoteModel> getNotesInFolder(int folderIndex, NoteProvider noteProvider) {
    final ids = _folders[folderIndex].noteIds;
    return noteProvider.notes.where((n) => ids.contains(n.id)).toList();
  }

  int findFolderIndex(FolderModel folder) {
    return _folders.indexWhere((f) => f.name == folder.name);
  }
}
