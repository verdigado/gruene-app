import 'package:flutter/material.dart';
import 'package:gruene_app/i18n/translations.g.dart';

Future<bool?> showAlertDialog(BuildContext context, {required String title, required Widget content, Widget? action}) =>
    showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: content,
        actions: action != null
            ? [
                TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(t.common.actions.cancel)),
                action,
              ]
            : [TextButton(onPressed: () => Navigator.pop(context), child: Text(t.common.actions.close))],
      ),
    );

Future<bool?> showConfirmationDialog(
  BuildContext context, {
  required String title,
  required Widget content,
  required String label,
  void Function()? onConfirmed,
}) async {
  final confirmed = await showAlertDialog(
    context,
    title: title,
    content: content,
    action: TextButton(
      onPressed: () => Navigator.of(context).pop(true),
      child: Text(label, style: TextStyle(color: Theme.of(context).colorScheme.error)),
    ),
  );
  if (confirmed == true) onConfirmed?.call();
  return confirmed;
}
