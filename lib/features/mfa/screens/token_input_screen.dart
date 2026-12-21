import 'package:flutter/material.dart';
import 'package:gruene_app/app/widgets/app_bar.dart';
import 'package:gruene_app/app/widgets/expanding_scroll_view.dart';
import 'package:gruene_app/features/mfa/utils/setup_mfa.dart';
import 'package:gruene_app/i18n/translations.g.dart';

class TokenInputScreen extends StatefulWidget {
  const TokenInputScreen({super.key});

  @override
  State<TokenInputScreen> createState() => _TokenInputScreenState();
}

class _TokenInputScreenState extends State<TokenInputScreen> {
  final TextEditingController urlInput = TextEditingController();

  void onSubmit(BuildContext context) async {
    String actionTokenUrl = urlInput.text;
    setupMfa(context, actionTokenUrl);
  }

  @override
  void dispose() {
    urlInput.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: MainAppBar(title: t.mfa.title),
      body: ExpandingScrollView(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 32,
        children: [
          Text(t.mfa.setup.manual, textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
          TextField(
            controller: urlInput,
            decoration: InputDecoration(labelText: t.mfa.setup.token),
          ),
          FilledButton(
            onPressed: () => onSubmit(context),
            style: ButtonStyle(minimumSize: WidgetStateProperty.all(Size.fromHeight(56))),
            child: Text(
              t.common.actions.save,
              style: theme.textTheme.titleMedium?.apply(color: theme.colorScheme.surface),
            ),
          ),
        ],
      ),
    );
  }
}
