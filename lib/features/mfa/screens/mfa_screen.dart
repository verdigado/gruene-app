import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gruene_app/app/api_version/bloc/api_version_cubit.dart';
import 'package:gruene_app/app/api_version/widgets/api_unsupported_notice.dart';
import 'package:gruene_app/app/utils/error.dart';
import 'package:gruene_app/app/utils/show_snack_bar.dart';
import 'package:gruene_app/app/widgets/app_bar.dart';
import 'package:gruene_app/features/mfa/bloc/mfa_bloc.dart';
import 'package:gruene_app/features/mfa/bloc/mfa_state.dart';
import 'package:gruene_app/features/mfa/widgets/intro_view.dart';
import 'package:gruene_app/features/mfa/widgets/ready_view.dart';
import 'package:gruene_app/features/mfa/widgets/verify_view.dart';
import 'package:gruene_app/i18n/translations.g.dart';

class MfaScreen extends StatelessWidget {
  const MfaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isApiUnsupported = context.watch<ApiVersionCubit>().state == ApiVersionStatus.unsupported;

    return Scaffold(
      appBar: MainAppBar(title: t.mfa.title, showSettings: !isApiUnsupported),
      body: SafeArea(
        child: Column(
          children: [
            if (isApiUnsupported) const ApiUnsupportedNotice(),
            Expanded(
              child: BlocConsumer<MfaBloc, MfaState>(
                listener: (context, state) {
                  final error = state.error;
                  if (error != null) {
                    showSnackBar(context: context, text: getErrorMessage(error));
                  }
                },
                builder: (context, state) {
                  switch (state.status) {
                    case MfaStatus.setup:
                      return const IntroView();
                    case MfaStatus.ready:
                      return const ReadyView();
                    case MfaStatus.verify:
                      return const VerifyView();
                    case MfaStatus.init:
                      return const _InitView();
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InitView extends StatefulWidget {
  const _InitView();

  @override
  State<_InitView> createState() => _InitViewState();
}

class _InitViewState extends State<_InitView> {
  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
