import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/colors.dart';
import '../../models/folder_model.dart';
import '../../models/note_model.dart';
import '../../models/to_do_model.dart';
import '../../providers/folder_provider.dart';
import '../../providers/note_provider.dart';

class AddNoteView extends StatefulWidget {
  final NoteModel? note;
  final int? index;
  final FolderModel? folder;
  final bool isTodoNote;

  const AddNoteView({
    super.key,
    this.note,
    this.index,
    this.folder,
    this.isTodoNote = false,
  });

  @override
  State<AddNoteView> createState() => _AddNoteViewState();
}

class _AddNoteViewState extends State<AddNoteView> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _subjectController = TextEditingController();
  final List<Map<String, dynamic>> _todos = [];
  final List<TextEditingController> _todoControllers = [];

  @override
  void initState() {
    super.initState();
    if (widget.note != null) {
      _titleController.text = widget.note!.title;
      _subjectController.text = widget.note!.subject;

      // Initialize todos if this is a todo note
      if (widget.isTodoNote && widget.note!.todos != null) {
        for (var t in widget.note!.todos!) {
          _todos.add({"text": t.text, "done": t.done});
          _todoControllers.add(TextEditingController(text: t.text));
        }
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subjectController.dispose();
    for (var c in _todoControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _addTodoItem() {
    if (!widget.isTodoNote) return;

    setState(() {
      _todos.add({"text": "", "done": false});
      _todoControllers.add(TextEditingController());
    });
  }

  void _saveNote() {
    if (_titleController.text.trim().isEmpty) {
      _titleController.text = "Untitled";
    }

    final noteProvider = Provider.of<NoteProvider>(context, listen: false);
    final folderProvider = Provider.of<FolderProvider>(context, listen: false);

    if (widget.isTodoNote) {
      for (int i = 0; i < _todos.length; i++) {
        _todos[i]["text"] = _todoControllers[i].text;
      }
    }

    final updatedNote = NoteModel(
      id: widget.note?.id,
      title: _titleController.text,
      subject: widget.isTodoNote ? "" : _subjectController.text,
      createdAt: widget.note?.createdAt ?? DateTime.now(),
      isFavorite: widget.note?.isFavorite ?? false,
      todos: widget.isTodoNote
          ? _todos
          .map((t) => TodoItem(text: t["text"] ?? "", done: t["done"] ?? false))
          .toList()
          : null,
    );

    if (widget.note == null) {
      noteProvider.addNote(updatedNote);

      if (widget.folder != null) {
        final folderIndex = folderProvider.findFolderIndex(widget.folder!);
        if (folderIndex != -1) {
          folderProvider.addNoteToFolder(folderIndex, updatedNote.id!);
        }
      }
    } else {
      noteProvider.updateNoteById(widget.note!.id, updatedNote);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPrimaryColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                // Top Row with back + save
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    IconButton(
                      icon: const Icon(Icons.check, color: Colors.white),
                      onPressed: _saveNote,
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Title
                TextFormField(
                  controller: _titleController,
                  style: const TextStyle(color: Colors.white, fontSize: 20),
                  decoration: const InputDecoration(
                    hintText: "Untitled",
                    hintStyle: TextStyle(color: Colors.white54),
                    border: InputBorder.none,
                  ),
                ),
                const SizedBox(height: 10),

                // Content (only for regular notes)
                if (!widget.isTodoNote) Expanded(
                  child: TextFormField(
                    controller: _subjectController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: "Note content...",
                      hintStyle: TextStyle(color: Colors.white54),
                      border: InputBorder.none,
                    ),
                    maxLines: null,
                    keyboardType: TextInputType.multiline,
                  ),
                ),

                // To-Do List (only for todo notes)
                if (widget.isTodoNote) Expanded(
                  child: ListView.builder(
                    itemCount: _todos.length,
                    itemBuilder: (context, index) {
                      return Row(
                        children: [
                          Checkbox(
                            value: _todos[index]["done"],
                            onChanged: (val) {
                              setState(() {
                                _todos[index]["done"] = val ?? false;
                              });
                            },
                            checkColor: Colors.white,
                            activeColor: kAccentColor,
                          ),
                          Expanded(
                            child: TextField(
                              controller: _todoControllers[index],
                              style: const TextStyle(color: Colors.white),
                              decoration: const InputDecoration(
                                hintText: "Task...",
                                hintStyle: TextStyle(color: Colors.white70),
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.redAccent),
                            onPressed: () {
                              setState(() {
                                _todos.removeAt(index);
                                _todoControllers.removeAt(index).dispose();
                              });
                            },
                          ),
                        ],
                      );
                    },
                  ),
                ),

                // Add todo button (only for todo notes)
                if (widget.isTodoNote) FloatingActionButton(
                  backgroundColor: kAccentColor,
                  onPressed: _addTodoItem,
                  child: const Icon(Icons.add),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}