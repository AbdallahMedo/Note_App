import 'package:flutter/material.dart';

import '../core/utils/colors.dart';

class ExpandableFab extends StatefulWidget {
  final VoidCallback onAddNote;
  final VoidCallback onAddTodo;
  final VoidCallback onCreateFolder;
  final int tabIndex;

  const ExpandableFab({
    super.key,
    required this.onAddNote,
    required this.onAddTodo,
    required this.onCreateFolder,
    required this.tabIndex,
  });

  @override
  State<ExpandableFab> createState() => _ExpandableFabState();
}

class _ExpandableFabState extends State<ExpandableFab> {
  bool _isOpen = false;

  void _toggle() {
    setState(() => _isOpen = !_isOpen);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_isOpen && widget.tabIndex == 0) ...[
          // ✅ Todo Note FAB
          FloatingActionButton(
            heroTag: "todoFab",
            mini: true,
            backgroundColor: Colors.teal,
            onPressed: () {
              _toggle();
              widget.onAddTodo();
            },
            child: const Icon(Icons.checklist),
          ),
          const SizedBox(height: 12),

          // ✅ Note FAB
          FloatingActionButton(
            heroTag: "noteFab",
            mini: true,
            backgroundColor: Colors.blue,
            onPressed: () {
              _toggle();
              widget.onAddNote();
            },
            child: const Icon(Icons.note_add),
          ),
          const SizedBox(height: 12),
        ],

        // ✅ Main FAB
        FloatingActionButton(
          heroTag: "mainFab",
          backgroundColor: kAccentColor,
          onPressed: () {
            if (widget.tabIndex == 0) {
              _toggle();
            } else {
              widget.onCreateFolder();
            }
          },
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, anim) =>
                RotationTransition(turns: anim, child: child),
            child: Icon(
              widget.tabIndex == 0
                  ? (_isOpen ? Icons.close : Icons.add)
                  : Icons.create_new_folder,
              color: Colors.white,
              key: ValueKey("${widget.tabIndex}_$_isOpen"),
            ),
          ),
        ),
      ],
    );
  }
}
