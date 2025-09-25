import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import '../../state/app_state.dart';
import '../../models.dart';
import '../../app_theme.dart';

class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key});
  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  final nameCtrl = TextEditingController();
  Color current = AppTheme.peach;

  @override
  void dispose() {
    nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _editStudentSheet(BuildContext context, Student student) async {
    final ctrl = TextEditingController(text: student.name);
    Color tempColor = student.color;

    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        builder: (_, scrollController) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 16,
          ),
          child: Column(
            children: [
              Text('Modifica studente',
                  style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                decoration: const InputDecoration(labelText: 'Nome'),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: BlockPicker(
                    pickerColor: tempColor,
                    onColorChanged: (c) => tempColor = c,
                    availableColors: AppTheme.palette,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SafeArea(
                top: false,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Annulla'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        student.name = ctrl.text.trim().isEmpty
                            ? student.name
                            : ctrl.text.trim();
                        student.color = tempColor;
                        Navigator.pop(ctx, true);
                      },
                      child: const Text('Salva'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (result == true && context.mounted) {
      final app = context.read<AppState>();
      await app.storage.saveAll(
        students: app.students,
        lessons: app.lessons,
        notes: app.notes,
      );
      app.notifyListeners();
    }
  }

  Future<void> _deleteStudent(BuildContext context, Student student) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Elimina studente'),
        content: Text(
          'Vuoi eliminare "${student.name}"?\n'
          'Le lezioni collegate perderanno il riferimento.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Annulla'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Elimina'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final app = context.read<AppState>();
      app.students.removeWhere((s) => s.id == student.id);
      await app.storage.saveAll(
        students: app.students,
        lessons: app.lessons,
        notes: app.notes,
      );
      if (mounted) {
        app.notifyListeners();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Studente "${student.name}" eliminato')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Studenti')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: nameCtrl,
            decoration: const InputDecoration(labelText: 'Nome studente'),
          ),
          const SizedBox(height: 8),
          BlockPicker(
            pickerColor: current,
            onColorChanged: (c) => setState(() => current = c),
            availableColors: AppTheme.palette,
          ),
          FilledButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isEmpty) return;
              await app.addStudent(nameCtrl.text.trim(), current);
              nameCtrl.clear();
            },
            child: const Text('Aggiungi studente'),
          ),
          const Divider(),
          ...app.students.map(
            (s) => ListTile(
              leading: CircleAvatar(backgroundColor: s.color),
              title: Text(s.name),
              trailing: PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') {
                    _editStudentSheet(context, s);
                  } else if (value == 'delete') {
                    _deleteStudent(context, s);
                  }
                },
                itemBuilder: (ctx) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit, size: 18),
                        SizedBox(width: 8),
                        Text('Modifica'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, size: 18),
                        SizedBox(width: 8),
                        Text('Elimina'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
