import 'dart:io';

import 'package:flutter/material.dart';
import 'package:gruene_app/app/constants/urls.dart';
import 'package:gruene_app/app/theme/theme.dart';
import 'package:gruene_app/app/utils/link.dart';
import 'package:gruene_app/i18n/translations.g.dart';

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
        store: inlineLink(context, text: storeName, url: storeUrl, external: true),
      ),
    );
  }
}
