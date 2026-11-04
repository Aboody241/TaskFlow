import 'package:flutter/material.dart';

/// Dialog implementing PRD 5.2: Project deletion decision (Option A vs Option B).
class DeleteProjectDialog extends StatefulWidget {
  const DeleteProjectDialog({required this.projectName, super.key});

  final String projectName;

  @override
  State<DeleteProjectDialog> createState() => _DeleteProjectDialogState();
}

class _DeleteProjectDialogState extends State<DeleteProjectDialog> {
  String _selectedAction = 'keep';

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Delete "${widget.projectName}"?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'This project may have associated tasks. Please select how to handle them:',
            style: TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 16),
          RadioGroup<String>(
            groupValue: _selectedAction,
            onChanged: (val) {
              if (val != null) setState(() => _selectedAction = val);
            },
            child: Column(
              children: [
                RadioListTile<String>(
                  title: const Text('Keep tasks (Option B)'),
                  subtitle: const Text(
                    'Tasks will be preserved as independent tasks without a project.',
                  ),
                  value: 'keep',
                ),
                RadioListTile<String>(
                  title: const Text('Delete tasks (Option A)'),
                  subtitle: const Text(
                    'All tasks belonging to this project will be permanently deleted.',
                  ),
                  value: 'delete',
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(null),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          onPressed: () => Navigator.of(context).pop(_selectedAction),
          child: const Text('Delete Project'),
        ),
      ],
    );
  }
}
