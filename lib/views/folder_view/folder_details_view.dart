import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:note_app/core/utils/colors.dart';
import 'package:provider/provider.dart';
import '../../models/folder_model.dart';
import '../../models/note_model.dart';
import '../../providers/note_provider.dart';
import '../../providers/folder_provider.dart';
import '../add_note/add_note_view.dart';
import '../../widgets/note_card.dart';
import '../add_note/to_do_note.dart';

class FolderDetailView extends StatefulWidget {
  final FolderModel folder;

  const FolderDetailView({super.key, required this.folder});

  @override
  State<FolderDetailView> createState() => _FolderDetailViewState();
}

class _FolderDetailViewState extends State<FolderDetailView> {
  final Set<NoteModel> _selectedNotes = {};

  void _openNotesBottomSheet(BuildContext context) {
    final noteProvider = Provider.of<NoteProvider>(context, listen: false);
    final folderProvider = Provider.of<FolderProvider>(context, listen: false);
    final folderIndex = folderProvider.findFolderIndex(widget.folder);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.8,
              minChildSize: 0.5,
              maxChildSize: 0.95,
              builder: (context, scrollController) {
                return Column(
                  children: [
                    const SizedBox(height: 12),
                    Container(
                      width: 50,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey[400],
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Select Notes to Add",
                      style: GoogleFonts.abel(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: kPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ListView.builder(
                        controller: scrollController,
                        itemCount: noteProvider.notes.length,
                        itemBuilder: (context, index) {
                          final note = noteProvider.notes[index];
                          final isAlreadyInFolder =
                          widget.folder.noteIds.contains(note.id);
                          final isSelected = _selectedNotes.contains(note);

                          return Card(
                            margin: const EdgeInsets.symmetric(
                                vertical: 6, horizontal: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 2,
                            child: CheckboxListTile(
                              title: Text(note.title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              subtitle: Text(
                                note.subject,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              value: isSelected || isAlreadyInFolder,
                              onChanged: isAlreadyInFolder
                                  ? null // disable if already added
                                  : (val) {
                                setModalState(() {
                                  if (val == true) {
                                    _selectedNotes.add(note);
                                  } else {
                                    _selectedNotes.remove(note);
                                  }
                                });
                              },
                            ),
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kAccentColor,
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.check, color: Colors.white),
                        label: const Text("Add Selected Notes",
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                        onPressed: () {
                          if (folderIndex != -1) {
                            for (var note in _selectedNotes) {
                              folderProvider.addNoteToFolder(
                                  folderIndex, note.id);
                            }
                          }

                          _selectedNotes.clear();
                          Navigator.pop(context);
                        },
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  void _confirmDeleteFromFolder(String noteId) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text("Remove from Folder"),
          content: const Text(
              "Are you sure you want to remove this note from the folder?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                final folderProvider =
                Provider.of<FolderProvider>(context, listen: false);
                final folderIndex =
                folderProvider.findFolderIndex(widget.folder);

                if (folderIndex != -1) {
                  folderProvider.removeNoteFromFolder(folderIndex, noteId);
                }

                Navigator.pop(ctx);
              },
              child: const Text("Remove", style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final folderProvider = Provider.of<FolderProvider>(context);
    final noteProvider = Provider.of<NoteProvider>(context);

    final notes = folderProvider.getNotesInFolder(
        folderProvider.findFolderIndex(widget.folder), noteProvider);

    return Scaffold(
      backgroundColor: kPrimaryColor,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: Text(
          widget.folder.name,
          style: GoogleFonts.abel(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.note_add, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddNoteView(folder: widget.folder),
                ),
              ).then((_) {
                folderProvider.saveFolders();
                folderProvider.notifyListeners();
              });
            },
          ),
        ],
      ),
      body: notes.isEmpty
          ? const Center(
        child: Text(
          "No notes in this folder",
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
      )
          : GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: notes.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 2 / 2,
        ),
        itemBuilder: (context, index) {
          final note = notes[index];
          return GestureDetector(
            onLongPress: () => _confirmDeleteFromFolder(note.id),
            child: NoteCard(
              note: note,
              onFavorite: () => Provider.of<NoteProvider>(
                context,
                listen: false,
              ).toggleFavorite(note),
              onTap: () {
                // Check if this is a to-do note
                if (note.todos != null && note.todos!.isNotEmpty) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddTodoNoteView(
                        note: note,
                        index: index,
                      ),
                    ),
                  ).then((_) {
                    folderProvider.saveFolders();
                    folderProvider.notifyListeners();
                  });
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddNoteView(
                        note: note,
                        index: index,
                        folder: widget.folder,
                      ),
                    ),
                  ).then((_) {
                    folderProvider.saveFolders();
                    folderProvider.notifyListeners();
                  });
                }
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: kAccentColor,
        child: const Icon(Icons.add),
        onPressed: () => _openNotesBottomSheet(context),
      ),
    );
  }
}
