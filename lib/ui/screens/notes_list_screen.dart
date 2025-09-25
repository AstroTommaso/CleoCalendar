import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../models.dart';
import '../../services/id.dart';
import '../../app_theme.dart';
import 'note_editor_screen.dart';

class NotesListScreen extends StatelessWidget {
  const NotesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('📝 Le mie note')),
      body: ListView.builder(
        itemCount: app.notes.length,
        itemBuilder: (_, i) {
          final n = app.notes[i];
          return ListTile(
            leading: const Icon(Icons.note, color: AppTheme.blueDark),
            title: Text(n.title.isEmpty ? 'Senza titolo' : n.title),
            subtitle: Text(
              n.content,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => NoteEditorScreen(existing: n, isNew: false),
              ),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: AppTheme.pinkDark),
              onPressed: () => app.deleteNote(n.id),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.peach,
        onPressed: () {
          final newNote = Note(id: rid(), title: '', content: '');
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => NoteEditorScreen(existing: newNote, isNew: true),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
