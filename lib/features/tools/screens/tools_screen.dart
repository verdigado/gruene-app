import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:gruene_app/app/screens/future_loading_screen.dart';
import 'package:gruene_app/app/screens/tab_screen.dart';
import 'package:gruene_app/app/services/api/tool_api_service.dart';
import 'package:gruene_app/app/widgets/app_bar.dart';
import 'package:gruene_app/app/widgets/tab_bar.dart';
import 'package:gruene_app/features/tools/utils/utils.dart';
import 'package:gruene_app/features/tools/widgets/tools_list.dart';
import 'package:gruene_app/i18n/translations.g.dart';

class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureLoadingScreen(
      load: GetIt.I<ToolApiService>().getTools,
      loadingLayoutBuilder: (Widget child) => Scaffold(
        appBar: MainAppBar(title: t.tools.title),
        body: child,
      ),
      buildChild: (tools, extra) {
        final tabs = tools.sortedCategories
            .map(
              (category) => TabModel(
                label: category.title,
                view: ToolsList(
                  tools: tools.where((tool) => tool.categories.contains(category)).toList(),
                  onRefresh: extra.refresh,
                ),
              ),
            )
            .toList();

        return TabScreen(
          key: ValueKey(tabs.length),
          appBarBuilder: (PreferredSizeWidget tabBar) => MainAppBar(title: t.tools.title, tabBar: tabBar),
          tabs: tabs,
        );
      },
    );
  }
}
