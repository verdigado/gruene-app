import 'package:flutter/material.dart';
import 'package:gruene_app/app/theme/theme.dart';
import 'package:gruene_app/app/utils/error.dart';
import 'package:gruene_app/app/utils/loading_exception.dart';
import 'package:gruene_app/i18n/translations.g.dart';

class ErrorScreen extends StatelessWidget {
  final Object? error;
  final String? errorMessage;
  final IconData? icon;
  final void Function()? retry;

  const ErrorScreen({super.key, this.retry, this.error, this.errorMessage, this.icon})
    : assert((error == null) != (errorMessage == null) && error is! String);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final error = this.error;
    final close = error is LoadingException && error.close;
    final action = close ? () => Navigator.of(context).maybePop() : retry;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 16,
          children: [
            Icon(icon, color: ThemeColors.grey200, size: 48),
            Text(
              errorMessage ?? getErrorMessage(error!),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            if (action != null)
              TextButton(
                onPressed: action,
                style: ButtonStyle(
                  foregroundColor: WidgetStatePropertyAll(ThemeColors.text),
                  textStyle: WidgetStatePropertyAll(
                    theme.textTheme.labelLarge!.apply(decoration: TextDecoration.underline),
                  ),
                ),
                child: Text(close ? t.common.actions.close : t.error.retry),
              ),
          ],
        ),
      ),
    );
  }
}
