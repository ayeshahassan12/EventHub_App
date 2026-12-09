import 'package:flutter/material.dart';

enum EventMenuAction { edit, delete }

class EventActions extends StatelessWidget {
  const EventActions({
    super.key,
    required this.onEdit,
    required this.onDelete,
  });

  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<EventMenuAction>(
      tooltip: 'Event options',
      onSelected: (action) {
        switch (action) {
          case EventMenuAction.edit:
            onEdit();
            break;
          case EventMenuAction.delete:
            onDelete();
            break;
        }
      },
      itemBuilder: (_) => const [
        PopupMenuItem(
          value: EventMenuAction.edit,
          child: Text('Edit'),
        ),
        PopupMenuItem(
          value: EventMenuAction.delete,
          child: Text('Delete'),
        ),
      ],
    );
  }
}