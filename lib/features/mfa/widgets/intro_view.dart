import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:gruene_app/app/constants/routes.dart';
import 'package:gruene_app/app/constants/urls.dart';
import 'package:gruene_app/app/theme/theme.dart';
import 'package:gruene_app/app/utils/open_url.dart';
import 'package:gruene_app/app/utils/utils.dart';
import 'package:gruene_app/app/widgets/expanding_scroll_view.dart';
import 'package:gruene_app/features/mfa/utils/setup_mfa.dart';
import 'package:gruene_app/i18n/translations.g.dart';

class IntroView extends StatelessWidget {
  const IntroView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ExpandingScrollView(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 32,
      children: [
        Text(t.mfa.setup.title, textAlign: TextAlign.center, style: theme.textTheme.displayMedium),
        Text.rich(
          t.mfa.setup.text(
            openAccountSettings: (text) => TextSpan(
              text: text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: ThemeColors.primary,
                decoration: TextDecoration.underline,
              ),
              recognizer: TapGestureRecognizer()..onTap = () => openUrl(mfaSettingsUrl, context),
            ),
            openMfaInformation: (text) => TextSpan(
              text: text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: ThemeColors.primary,
                decoration: TextDecoration.underline,
              ),
              recognizer: TapGestureRecognizer()..onTap = () => openUrl(mfaInformationUrl, context),
            ),
          ),
        ),
        FilledButton(
          onPressed: () => openMfaSetup(context),
          style: ButtonStyle(minimumSize: WidgetStateProperty.all(Size.fromHeight(56))),
          child: Text(t.mfa.setup.label, style: theme.textTheme.titleMedium?.apply(color: theme.colorScheme.surface)),
        ),
        OutlinedButton(
          onPressed: () => context.pushNested(Routes.mfaTokenScan.path),
          style: ButtonStyle(minimumSize: WidgetStateProperty.all(Size.fromHeight(56))),
          child: Text(t.mfa.setup.scan, style: theme.textTheme.titleMedium?.apply(color: theme.colorScheme.tertiary)),
        ),
        TextButton(
          onPressed: () => context.pushNested(Routes.mfaTokenInput.path),
          child: Text(
            t.mfa.setup.manual,
            style: theme.textTheme.bodyMedium?.apply(decoration: TextDecoration.underline, color: theme.primaryColor),
          ),
        ),
      ],
    );
  }
}
