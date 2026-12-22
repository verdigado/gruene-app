import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:gruene_app/app/auth/bloc/auth_bloc.dart';
import 'package:gruene_app/app/screens/future_loading_screen.dart';
import 'package:gruene_app/app/screens/members_only_screen.dart';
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
    if (context.select((AuthBloc bloc) => bloc.state.isGuest)) {
      return Scaffold(appBar: MainAppBar(title: t.tools.title), body: const MembersOnlyScreen());
    }

    return FutureLoadingScreen(
      load: GetIt.I<ToolApiService>().getTools,
      loadingLayoutBuilder: (Widget child) => Scaffold(appBar: MainAppBar(title: t.tools.title), body: child),
      buildChild: (tools, _) {
        final tabs = tools.sortedCategories
            .map(
              (category) => TabModel(
                label: category.title,
                view: ToolsList(tools: tools.where((tool) => tool.categories.contains(category)).toList()),
              ),
            )
            .toList();

        return TabScreen(
          appBarBuilder: (PreferredSizeWidget tabBar) => MainAppBar(title: t.tools.title, tabBar: tabBar),
          tabs: tabs,
        );
      },
    );
  }
}
