import '../models/folder_model.dart';

class FolderRepository {
  final List<FolderModel> _folders = [];

  List<FolderModel> getFolders() => _folders;

  void addFolder(FolderModel folder) {
    _folders.add(folder);
  }

  void deleteFolder(int index) {
    _folders.removeAt(index);
  }

  void addNoteToFolder(int index, note) {
    _folders[index].noteIds.add(note);
  }
}
