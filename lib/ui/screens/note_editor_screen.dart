import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../models.dart';
import '../../app_theme.dart';

class NoteEditorScreen extends StatefulWidget {
  final Note existing;
  final bool isNew;

  const NoteEditorScreen({super.key, required this.existing, this.isNew = false});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late TextEditingController titleCtrl;
  late TextEditingController contentCtrl;

  @override
  void initState() {
    super.initState();
    titleCtrl = TextEditingController(text: widget.existing.title);
    contentCtrl = TextEditingController(text: widget.existing.content);
  }

  @override
  void dispose() {
    titleCtrl.dispose();
    contentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppState>();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isNew ? 'Nuova nota' : 'Modifica nota'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Titolo'),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: TextField(
                controller: contentCtrl,
                maxLines: null,
                expands: true,
                decoration: const InputDecoration(
                  hintText: 'Scrivi qui il contenuto...',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.blueDark,
        icon: const Icon(Icons.save),
        label: const Text('Salva'),
        onPressed: () async {
          widget.existing.title = titleCtrl.text.trim();
          widget.existing.content = contentCtrl.text.trim();

          if (widget.isNew) {
            await app.addNote(widget.existing);
          } else {
            await app.updateNote(widget.existing);
          }

          if (!mounted) return;
          Navigator.pop(context);
        },
      ),
    );
  }
}
