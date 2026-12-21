import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import 'chat_dialog_style.dart';

Future<String?> showPasswordDialog(
  BuildContext context, {
  required String title,
  required String confirmLabel,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => PasswordDialog(title: title, confirmLabel: confirmLabel),
  );
}

class PasswordDialog extends StatefulWidget {
  const PasswordDialog({
    required this.title,
    required this.confirmLabel,
    super.key,
  });

  final String title;
  final String confirmLabel;

  @override
  State<PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<PasswordDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return chatDialogThemeChild(
      context,
      AlertDialog(
        backgroundColor: Colors.white,
        title: Text(
          widget.title,
          style: const TextStyle(
            color: AppColors.ink,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: TextField(
          controller: _controller,
          obscureText: true,
          autofocus: true,
          style: const TextStyle(color: AppColors.ink),
          decoration: const InputDecoration(
            labelText: 'Password',
            border: OutlineInputBorder(),
            filled: true,
            fillColor: Color(0xFFF9F8F6),
          ),
          onSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(_controller.text),
            child: Text(widget.confirmLabel),
          ),
        ],
      ),
    );
  }
}
