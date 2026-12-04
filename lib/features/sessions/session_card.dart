import 'package:material_ui/material_ui.dart';

import 'study_session.dart';

class SessionCard extends StatelessWidget {
  const SessionCard({
    required this.session,
    required this.isDeleting,
    required this.onDelete,
    required this.onEdit,
    super.key,
  });

  final StudySession session;
  final bool isDeleting;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final bookTitle = session.book?.title;
    final linkedBook = bookTitle == null ? '' : 'Book: $bookTitle · ';
    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.event_available)),
        title: Text(session.title),
        subtitle: Text(
          '${session.subject}\n$linkedBook${session.startsAt.toLocal().toString().substring(0, 16)} · ${session.durationMinutes} min',
        ),
        isThreeLine: true,
        onTap: onEdit,
        trailing: IconButton(
          tooltip: 'Delete session',
          onPressed: isDeleting ? null : onDelete,
          icon: isDeleting
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.delete_outline),
        ),
      ),
    );
  }
}
