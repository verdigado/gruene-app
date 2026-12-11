import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:gruene_app/app/constants/urls.dart';
import 'package:gruene_app/app/theme/theme.dart';
import 'package:gruene_app/i18n/translations.g.dart';
import 'package:url_launcher/url_launcher.dart';

class ApiUnsupportedNotice extends StatelessWidget {
  const ApiUnsupportedNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      color: ThemeColors.infoBackground,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(t.common.apiUnsupported.title, style: theme.textTheme.titleSmall),
          const ApiUnsupportedHint(),
        ],
      ),
    );
  }
}

class ApiUnsupportedHint extends StatelessWidget {
  const ApiUnsupportedHint({super.key});

  @override
  Widget build(BuildContext context) {
    final translations = t.common.apiUnsupported;
    final (storeName, storeUrl) = Platform.isIOS
        ? (translations.appStore, appStoreUrl)
        : (translations.playStore, playStoreUrl);

    return Text.rich(
      translations.hint(
        store: TextSpan(
          text: storeName,
          style: const TextStyle(color: ThemeColors.primary, decoration: TextDecoration.underline),
          recognizer: TapGestureRecognizer()
            ..onTap = () => launchUrl(Uri.parse(storeUrl), mode: LaunchMode.externalApplication),
        ),
      ),
    );
  }
}
