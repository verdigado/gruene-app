import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:gruene_app/app/services/api/team_api_service.dart';
import 'package:gruene_app/app/utils/extensions.dart';
import 'package:gruene_app/app/utils/show_snack_bar.dart';
import 'package:gruene_app/app/widgets/modal_bottom_sheet.dart';
import 'package:gruene_app/app/widgets/text_input_field.dart';
import 'package:gruene_app/features/campaigns/domain/shared/widgets/multiline_text_input_field.dart';
import 'package:gruene_app/features/campaigns/helper/team_helper.dart';
import 'package:gruene_app/i18n/translations.g.dart';
import 'package:gruene_app/swagger_generated_code/gruene_api.swagger.dart';

class EditTeamBasicInfoWidget extends StatefulWidget {
  final Team team;

  const EditTeamBasicInfoWidget({super.key, required this.team});

  @override
  State<EditTeamBasicInfoWidget> createState() => _EditTeamBasicInfoWidgetState();
}

class _EditTeamBasicInfoWidgetState extends State<EditTeamBasicInfoWidget> {
  TextEditingController teamNameTextController = TextEditingController();
  TextEditingController teamDescriptionTextController = TextEditingController();
  bool selfJoin = true;

  @override
  void dispose() {
    teamNameTextController.dispose();
    teamDescriptionTextController.dispose();

    super.dispose();
  }

  @override
  void initState() {
    teamNameTextController.text = widget.team.name;
    teamDescriptionTextController.text = widget.team.description.safe();

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ModalBottomSheet(
      title: t.campaigns.team.edit.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextInputField(labelText: t.campaigns.team.nameLabel, textController: teamNameTextController),
          MultiLineTextInputField(
            labelText: t.campaigns.team.descriptionLabel,
            textController: teamDescriptionTextController,
            hint: '',
            maxLength: 400,
          ),
          SizedBox(height: 16),
          FilledButton(
            onPressed: onSave,
            child: Text(
              t.common.actions.save,
              style: theme.textTheme.titleMedium?.apply(color: theme.colorScheme.surface),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> onSave() async {
    try {
      TeamHelper.validateTeamName(teamNameTextController.text);
    } on ValidationError catch (e) {
      showToastAsSnack(context, e.getMessage());
      return;
    }

    var teamsService = GetIt.I<TeamApiService>();
    var updatedTeam = await teamsService.updateTeam(
      teamId: widget.team.id,
      teamName: teamNameTextController.text,
      teamDescription: teamDescriptionTextController.text,
    );

    if (mounted) Navigator.pop(context, updatedTeam);
  }
}
