import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/utils/colors.dart';
import '../../providers/note_provider.dart';
import '../../widgets/note_card.dart';
import '../add_note/add_note_view.dart';
import '../add_note/to_do_note.dart';

class FavoritesView extends StatelessWidget {
  const FavoritesView({super.key});

  void _navigateToEditNote(BuildContext context, note, int index) {
    // Check if this is a to-do note
    if (note.todos != null && note.todos!.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AddTodoNoteView(note: note, index: index),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AddNoteView(note: note, index: index),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<NoteProvider>(context);

    return Scaffold(
      backgroundColor: kPrimaryColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text("Favorites", style: GoogleFonts.abel(color: Colors.white)),
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
      ),
      body: provider.favorites.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.favorite_border,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              "No favorites yet",
              style: TextStyle(
                color: Colors.grey,
                fontSize: 18,
              ),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: provider.favorites.length,
        itemBuilder: (context, index) {
          final note = provider.favorites[index];
          return NoteCard(
            note: note,
            onFavorite: () => provider.toggleFavorite(note),
            onTap: () => _navigateToEditNote(context, note, index),
          );
        },
      ),
    );
  }
}