import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/colors.dart';
import '../../models/note_model.dart';
import '../../models/to_do_model.dart';
import '../../providers/note_provider.dart';

class AddTodoNoteView extends StatefulWidget {
  final NoteModel? note;
  final int? index;

  const AddTodoNoteView({super.key, this.note, this.index});

  @override
  State<AddTodoNoteView> createState() => _AddTodoNoteViewState();
}

class _AddTodoNoteViewState extends State<AddTodoNoteView> {
  final _titleController = TextEditingController();
  final List<Map<String, dynamic>> _todos = [];
  final List<TextEditingController> _controllers = []; // store controllers
  final List<FocusNode> _focusNodes = []; // store focus nodes

  @override
  void initState() {
    super.initState();
    if (widget.note != null) {
      _titleController.text = widget.note!.title;
      // Check if todos exists and is not empty
      if (widget.note!.todos != null && widget.note!.todos!.isNotEmpty) {
        for (var t in widget.note!.todos!) {
          _todos.add({"text": t.text, "done": t.done});
          _controllers.add(TextEditingController(text: t.text));
          _focusNodes.add(FocusNode());
        }
      }
    }
  }

  void _addTodoItem() {
    setState(() {
      _todos.add({"text": "", "done": false});
      _controllers.add(TextEditingController());
      _focusNodes.add(FocusNode());
    });

    // Focus on the new text field after it's built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_focusNodes.isNotEmpty) {
        _focusNodes.last.requestFocus();
      }
    });
  }

  void _saveNote() async {
    // sync controllers text back into todos
    for (int i = 0; i < _todos.length; i++) {
      _todos[i]["text"] = _controllers[i].text;
    }

    final note = NoteModel(
      id: widget.note?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.isNotEmpty
          ? _titleController.text
          : "Untitled",
      subject: "",
      createdAt: widget.note?.createdAt ?? DateTime.now(),
      isFavorite: widget.note?.isFavorite ?? false,
      todos: _todos
          .map((t) => TodoItem(text: t["text"] ?? "", done: t["done"] ?? false))
          .toList(),
    );

    final noteProvider = Provider.of<NoteProvider>(context, listen: false);

    if (widget.note == null) {
      await noteProvider.addNote(note);
    } else {
      await noteProvider.updateNoteById(note.id, note);
    }

    Navigator.pop(context);
  }

  @override
  void dispose() {
    _titleController.dispose();
    for (var c in _controllers) {
      c.dispose();
    }
    for (var f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPrimaryColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.check, color: Colors.white),
            onPressed: _saveNote,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: kAccentColor,
        onPressed: _addTodoItem,
        child: const Icon(Icons.add),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Title
            TextField(
              controller: _titleController,
              style: const TextStyle(color: Colors.white, fontSize: 20),
              decoration: const InputDecoration(
                hintText: "Title",
                hintStyle: TextStyle(color: Colors.white70),
                border: InputBorder.none,
              ),
            ),
            const SizedBox(height: 16),

            // To-Do List
            Expanded(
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
                          controller: _controllers[index],
                          focusNode: _focusNodes[index],
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(
                            hintText: "Task...",
                            hintStyle: TextStyle(color: Colors.white70),
                            border: InputBorder.none,
                          ),
                          keyboardType: TextInputType.multiline,
                          maxLines: null, // allows the field to expand vertically
                          onChanged: (val) {
                            _todos[index]["text"] = val;
                          },
                        ),

                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () {
                          setState(() {
                            _todos.removeAt(index);
                            _controllers.removeAt(index).dispose();
                            _focusNodes.removeAt(index).dispose();
                          });
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}