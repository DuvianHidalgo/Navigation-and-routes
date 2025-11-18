// ...existing code...
import 'package:flutter/material.dart';
import 'edit_item.dart';

class TaskItem extends StatelessWidget {
  final String text;
  final bool completed;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final ValueChanged<String>? onEdit; // callback al guardar edición

  const TaskItem({
    super.key,
    required this.text,
    required this.completed,
    required this.onToggle,
    required this.onDelete,
    this.onEdit,
  });

  Future<void> _openEdit(BuildContext context) async {
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => EditItemScreen(initialText: text),
      ),
    );
    if (result != null && result.trim().isNotEmpty) {
      onEdit?.call(result.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: completed ? Colors.green[100] : Colors.white,
        borderRadius: BorderRadius.circular(completed ? 30 : 10),
        border: Border.all(
          color: completed ? Colors.green : Colors.grey.shade300,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: completed ? Colors.green.shade100 : Colors.grey.shade200,
            blurRadius: completed ? 10 : 4,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        title: Text(
          text,
          style: TextStyle(
            decoration: completed ? TextDecoration.lineThrough : null,
            fontWeight: completed ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        leading: Icon(
          completed ? Icons.check_circle : Icons.circle_outlined,
          color: completed ? Colors.green : Colors.grey,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => _openEdit(context),
              tooltip: 'Editar',
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: onDelete,
              tooltip: 'Eliminar',
            ),
          ],
        ),
        onTap: onToggle,
      ),
    );
  }
}
// ...existing code...