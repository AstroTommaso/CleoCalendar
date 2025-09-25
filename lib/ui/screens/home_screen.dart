import 'package:flutter/material.dart';
import 'package:organizercleo/services/notification_service.dart';
import 'package:organizercleo/ui/screens/notes_list_screen.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../app_theme.dart';
import 'calendar_screen.dart';
import 'lesson_editor_screen.dart';
import 'students_screen.dart';
import 'package:url_launcher/url_launcher.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    if (!app.ready) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('📚 Lesson Organizer'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Mia piccola Cleo, ✨ Cosa vuoi fare oggi?',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),

          _ActionBtn(
            icon: Icons.add_circle_outline,
            label: 'Aggiungere una lezione 📖',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LessonEditorScreen()),
            ),
          ),
          _ActionBtn(
            icon: Icons.calendar_month,
            label: 'Visualizzare calendario 📅',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CalendarScreen()),
            ),
          ),
          _ActionBtn(
            icon: Icons.video_call,
            label: 'Creare una Meet 🎥',
            onTap: () => launchUrl(
              Uri.parse('https://meet.google.com/new'),
              mode: LaunchMode.externalApplication,
            ),
          ),
          _ActionBtn(
            icon: Icons.language,
            label: 'Aprire tutornow.it 🌐',
            onTap: () => launchUrl(
              Uri.parse('https://www.tutornow.it'),
              mode: LaunchMode.externalApplication,
            ),
          ),
          
        _ActionBtn(
  icon: Icons.note_alt_outlined,
  label: 'Gestire note 📝',
  onTap: () => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const NotesListScreen()),
  ),
),
_ActionBtn(
   icon: Icons.note_alt_outlined,
  label: '🔔 Test notifica adesso',
  onTap: () async {
    await NotificationService.showTest();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Test notifica inviata 🚀')),
    );
  },
),

          const SizedBox(height: 30),

          FilledButton.tonalIcon(
            icon: const Icon(Icons.people_alt),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const StudentsScreen()),
            ),
            label: const Text('Gestisci studenti privati 🎨'),
          ),
          const SizedBox(height: 40),

          Center(
            child: Text(
              '🌸 Buona giornata!\nAggiungi una lezione o scrivi una nota ❤',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.pinkDark,
                fontSize: 16,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final IconData icon;
  const _ActionBtn({required this.label, required this.onTap, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: FilledButton.icon(
        onPressed: onTap,
        icon: Icon(icon, color: Colors.white),
        label: Text(label),
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          textStyle: const TextStyle(fontSize: 16),
          backgroundColor: AppTheme.blueDark,
        ),
      ),
    );
  }
}
