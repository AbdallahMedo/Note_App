import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/utils/colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/folder_provider.dart';
import '../../providers/note_provider.dart';
import '../../widgets/expandable_fab.dart';
import '../../widgets/note_card.dart';
import '../add_note/add_note_view.dart';
import '../add_note/to_do_note.dart';
import '../favorite_view/favorite_view.dart';
import '../folder_view/folder_details_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String query = "";
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // 🔹 Listen for tab changes so FAB icon updates
    _tabController.addListener(() {
      setState(() {});
    });

    // Load folders on startup
    Future.microtask(() {
      Provider.of<FolderProvider>(context, listen: false).loadFolders();
    });
  }

  void _showCreateFolderDialog(BuildContext context) {
    final nameController = TextEditingController();
    Color selectedColor = Colors.blue;

    final availableColors = [
      Colors.blue,
      Colors.green,
      Colors.red,
      Colors.orange,
      Colors.purple,
      Colors.teal,
      Colors.yellow,
      Colors.pink,
      Colors.brown,
      Colors.cyan,
    ];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Text("Create Folder"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: "Folder Name"),
                  ),
                  const SizedBox(height: 16),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Choose Color:",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: availableColors.map((color) {
                      return GestureDetector(
                        onTap: () {
                          setState(() => selectedColor = color);
                        },
                        child: CircleAvatar(
                          backgroundColor: color,
                          radius: 18,
                          child: selectedColor == color
                              ? const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 18,
                                )
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (nameController.text.isNotEmpty) {
                      Provider.of<FolderProvider>(
                        context,
                        listen: false,
                      ).createFolder(nameController.text, color: selectedColor);
                    }
                    Navigator.pop(context);
                  },
                  child: const Text("Create"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final noteProvider = Provider.of<NoteProvider>(context);
    final folderProvider = Provider.of<FolderProvider>(context);

    final filteredNotes = noteProvider.notes
        .where((n) => n.title.toLowerCase().contains(query.toLowerCase()))
        .toList();

    final filteredFolders = folderProvider.folders
        .where((f) => f.name.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return Scaffold(
      backgroundColor: kPrimaryColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, color: Colors.white),
          color: kPrimaryColor, // 🔹 menu background color
          onSelected: (value) async {
            if (value == 'logout') {
              final authProvider = Get.find<AuthProvider>();
              await authProvider.logout();
              Get.offAllNamed('/login');
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'logout',
              child: Text(
                'Logout',
                style: TextStyle(color: Colors.white), // 🔹 text color
              ),
            ),
          ],
        ),
        title: _isSearching
            ? TextField(
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: "Search...",
                  hintStyle: TextStyle(color: Colors.white70),
                  border: InputBorder.none,
                ),
                onChanged: (val) {
                  setState(() => query = val);
                },
              )
            : Text(
                'Notes',
                style: GoogleFonts.abel(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  _isSearching = false;
                  query = "";
                } else {
                  _isSearching = true;
                }
              });
            },
          ),
          if (_tabController.index == 0)
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) =>
                  RotationTransition(turns: animation, child: child),
              child: IconButton(
                key: ValueKey<bool>(noteProvider.favorites.isNotEmpty),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const FavoritesView()),
                  );
                },
                icon: Icon(
                  Icons.favorite,
                  color: noteProvider.favorites.isNotEmpty
                      ? Colors.red
                      : Colors.white,
                ),
              ),
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.transparent,
          labelColor: kAccentColor,
          unselectedLabelColor: Colors.white70,
          dividerColor: Colors.transparent,
          tabs: const [
            Tab(text: "All"),
            Tab(text: "Folders"),
          ],
        ),
      ),

      body: TabBarView(
        controller: _tabController,
        children: [
          // ---- Notes Tab ----
          filteredNotes.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset(
                        "assets/images/notes-svgrepo-com.svg",
                        height: 100,
                        width: 100,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        "No Notes Yet",
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredNotes.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 1,
                    childAspectRatio: 2 / 2,
                  ),
                  itemBuilder: (context, index) {
                    final note = filteredNotes[index];
                    return InkWell(
                      borderRadius: BorderRadius.circular(12),
                      splashColor: Colors.blue.withOpacity(0.2),
                      highlightColor: Colors.blue.withOpacity(0.1),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                AddNoteView(note: note, index: index),
                          ),
                        );
                      },
                      onLongPress: () {
                        showModalBottomSheet(
                          context: context,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(20),
                            ),
                          ),
                          backgroundColor: Colors.grey[100],
                          builder: (context) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 20,
                                horizontal: 16,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    height: 4,
                                    width: 40,
                                    margin: const EdgeInsets.only(bottom: 16),
                                    decoration: BoxDecoration(
                                      color: Colors.grey[400],
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                  ListTile(
                                    leading: const Icon(
                                      Icons.download,
                                      color: Colors.blue,
                                    ),
                                    title: const Text("Download Note"),
                                    onTap: () async {
                                      final filePath = await noteProvider
                                          .downloadNote(note);
                                      Navigator.pop(context);

                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            "Note saved to: $filePath",
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                  ListTile(
                                    leading: const Icon(
                                      Icons.share,
                                      color: Colors.green,
                                    ),
                                    title: const Text("Share Note"),
                                    onTap: () async {
                                      final text =
                                          '${note.title}\n\n${note.subject}';
                                      await Share.share(
                                        text,
                                        subject: note.title,
                                      );
                                      Navigator.pop(context);
                                    },
                                  ),
                                  ListTile(
                                    leading: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                    title: const Text("Delete Note"),
                                    onTap: () {
                                      noteProvider.deleteNote(context, index);
                                      Navigator.pop(context);
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                      child: NoteCard(
                        note: note,
                        onFavorite: () => noteProvider.toggleFavorite(note),
                        onTap: () {
                          // Check if this is a to-do note (has todos)
                          if (note.todos != null && note.todos!.isNotEmpty) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    AddTodoNoteView(note: note, index: index),
                              ),
                            );
                          } else {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    AddNoteView(note: note, index: index),
                              ),
                            );
                          }
                        },
                      ),
                    );
                  },
                ),
          // ---- Folders Tab ----
          filteredFolders.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset(
                        'assets/images/folder-open-svgrepo-com.svg',
                        height: 100,
                        width: 100,
                        color: Colors.grey[600],
                      ),
                      SizedBox(height: 12),
                      Text(
                        "No Folders Yet",
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredFolders.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, // number of columns
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.2, // adjust card height/width
                  ),
                  itemBuilder: (context, index) {
                    final folder = filteredFolders[index];
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => FolderDetailView(folder: folder),
                          ),
                        );
                      },
                      onLongPress: () {
                        showModalBottomSheet(
                          context: context,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(20),
                            ),
                          ),
                          backgroundColor: Colors.grey[100],
                          builder: (context) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 20,
                                horizontal: 16,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    height: 4,
                                    width: 40,
                                    margin: const EdgeInsets.only(bottom: 16),
                                    decoration: BoxDecoration(
                                      color: Colors.grey[400],
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),

                                  ListTile(
                                    leading: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                    title: const Text("Delete Note"),
                                    onTap: () {
                                      folderProvider.deleteFolder(index);
                                      Navigator.pop(context);
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                      child: Card(
                        color: folder.color.withOpacity(0.2),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              backgroundColor: folder.color,
                              child: const Icon(
                                Icons.folder,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              folder.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "${folder.noteIds.length} notes",
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ],
      ),
      floatingActionButton: ExpandableFab(
        tabIndex: _tabController.index,
        onAddNote: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddNoteView()),
          );
        },
        onAddTodo: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddTodoNoteView()),
          );
        },
        onCreateFolder: () {
          _showCreateFolderDialog(context);
        },
      ),
    );
  }
}
