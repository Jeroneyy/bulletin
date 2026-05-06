import 'package:flutter/material.dart';
import '../../config/app_theme.dart';

class ConfirmDialog extends StatelessWidget {
  final String title;
  final String message;
  final String confirmLabel;
  final Color? confirmColor;
  final VoidCallback onConfirm;

  const ConfirmDialog({super.key, required this.title, required this.message, this.confirmLabel = 'Delete', this.confirmColor, required this.onConfirm});

  static Future<bool?> show(BuildContext context, {required String title, required String message, String confirmLabel = 'Delete', Color? confirmColor}) {
    return showDialog<bool>(context: context, builder: (_) => ConfirmDialog(title: title, message: message, confirmLabel: confirmLabel, confirmColor: confirmColor, onConfirm: () => Navigator.of(context).pop(true)));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: Text(message, style: Theme.of(context).textTheme.bodyMedium),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: onConfirm,
          style: ElevatedButton.styleFrom(backgroundColor: confirmColor ?? AppTheme.tertiary),
          child: Text(confirmLabel),
        ),
      ],
    );
  }
}
