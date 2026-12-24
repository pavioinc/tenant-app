import 'package:material_ui/material_ui.dart';

/// Asks what is missing or damaged. Returns the words, or null if the resident backed out.
Future<String?> askWhatIsWrong(BuildContext context) =>
    showDialog<String>(context: context, builder: (_) => const _ReportDialog());

class _ReportDialog extends StatefulWidget {
  const _ReportDialog();

  @override
  State<_ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<_ReportDialog> {
  final _message = TextEditingController();

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('What is wrong?'),
    content: TextField(
      controller: _message,
      autofocus: true,
      maxLength: 500,
      minLines: 2,
      maxLines: 4,
      onChanged: (_) => setState(() {}),
      decoration: const InputDecoration(
        hintText: 'For example, one shirt is missing',
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Not now'),
      ),
      TextButton(
        onPressed: _message.text.trim().isEmpty
            ? null
            : () => Navigator.of(context).pop(_message.text.trim()),
        child: const Text('Send'),
      ),
    ],
  );
}
