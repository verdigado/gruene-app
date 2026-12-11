import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:gruene_app/app/services/api/team_api_service.dart';
import 'package:gruene_app/app/theme/theme.dart';
import 'package:gruene_app/app/utils/extensions.dart';
import 'package:gruene_app/app/utils/logger.dart';
import 'package:gruene_app/app/utils/show_snack_bar.dart';
import 'package:gruene_app/app/widgets/icon.dart';
import 'package:gruene_app/features/campaigns/domain/shared/mixins.dart';
import 'package:gruene_app/features/campaigns/domain/shared/widgets/close_save_widget.dart';
import 'package:gruene_app/features/campaigns/helper/profile_search_helper.dart';
import 'package:gruene_app/features/campaigns/helper/search_action_state.dart';
import 'package:gruene_app/i18n/translations.g.dart';
import 'package:gruene_app/swagger_generated_code/gruene_api.swagger.dart';

class EditTeamMembersWidget extends StatefulWidget {
  final Team team;
  final UserRbacStructure currentUser;

  const EditTeamMembersWidget({super.key, required this.team, required this.currentUser});

  @override
  State<EditTeamMembersWidget> createState() => _EditTeamMembersWidgetState();
}

class _EditTeamMembersWidgetState extends State<EditTeamMembersWidget> with ConfirmDelete {
  late List<TeamMembership> _activeMemberships;

  @override
  void initState() {
    _activeMemberships = _getActiveMemberships(widget.team.memberships);

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 300,
      child: Container(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            CloseSaveWidget(onClose: onClose),
            Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(t.campaigns.team.editMembers.title, style: theme.textTheme.titleMedium),
                ),
                SizedBox(height: 16),

                SizedBox(
                  height: 200,
                  child: SingleChildScrollView(
                    child: Column(children: [..._getMembersWidget(), _getAddTeamMemberAction()]),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void onClose() {
    var currentData = _activeMemberships.map((m) => m.toJson().toString()).join(',');
    var oldData = _getActiveMemberships(widget.team.memberships).map((m) => m.toJson().toString()).join(',');
    var dataChanged = currentData != oldData;
    Navigator.pop(context, dataChanged);
  }

  List<Widget> _getMembersWidget() {
    return _activeMemberships.map((m) => _getMemberWidget(m)).toList();
  }

  Widget _getMemberWidget(TeamMembership teamMembership) {
    var theme = Theme.of(context);

    var actions = <Widget>[];
    if (teamMembership.userId != widget.currentUser.userId) {
      if (teamMembership.status == TeamMembershipStatus.accepted) {
        if (teamMembership.type == TeamMembershipType.member) {
          actions.add(
            _getActionLink(t.campaigns.team.appointAsTeamLead, () => _confirmAppointAsTeamLead(teamMembership)),
          );
        }
        actions.add(_getActionLink(t.common.actions.remove, () => _confirmRemoveFromTeam(teamMembership)));
      } else if (teamMembership.status == TeamMembershipStatus.pending) {
        actions.add(_getActionLink(t.campaigns.team.cancelInvitation, () => _confirmCancelInvitation(teamMembership)));
      }
    }
    // Insert in between each action some spacing
    for (var i = actions.length - 1; i > 0; i--) {
      actions.insert(i, SizedBox(width: 8));
    }

    return Container(
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(width: 0.5, color: ThemeColors.textLight)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              teamMembership.type == TeamMembershipType.lead
                  ? Padding(
                      padding: EdgeInsetsGeometry.only(right: 4),
                      child: CustomIcon(path: 'assets/icons/chess_queen.svg', color: ThemeColors.textDark),
                    )
                  : SizedBox.shrink(),
              Text(
                teamMembership.userName.safe(),
                style: theme.textTheme.bodyLarge?.apply(
                  color: teamMembership.status != TeamMembershipStatus.pending
                      ? ThemeColors.textDark
                      : ThemeColors.textDisabled,
                ),
              ),
            ],
          ),
          Row(children: actions),
        ],
      ),
    );
  }

  List<TeamMembership> _getActiveMemberships(List<TeamMembership> memberships) {
    return memberships
        .where((m) => [TeamMembershipStatus.pending, TeamMembershipStatus.accepted].contains(m.status))
        .toList();
  }

  Widget _getActionLink(String text, void Function() action) {
    var theme = Theme.of(context);
    return GestureDetector(
      onTap: () => action(),
      child: Text(
        text,
        style: theme.textTheme.labelSmall?.apply(color: ThemeColors.textDark, decoration: TextDecoration.underline),
      ),
    );
  }

  void _confirmAppointAsTeamLead(TeamMembership teamMembership) {
    confirmDelete(
      context,
      onDeletePressed: () => _appointAsTeamLead(teamMembership),
      title: t.campaigns.team.appointAsTeamLead,
      confirmationDialogText: t.campaigns.team.editMembers.appointAsTeamLead.confirmation(
        name: teamMembership.userName.safe(),
      ),
      actionTitle: t.common.actions.confirm,
    );
  }

  void _confirmRemoveFromTeam(TeamMembership teamMembership) {
    confirmDelete(
      context,
      onDeletePressed: () => _removeFromTeam(teamMembership),
      title: t.campaigns.team.editMembers.removeMember.title,
      confirmationDialogText: t.campaigns.team.editMembers.removeMember.confirmation(
        name: teamMembership.userName.safe(),
      ),
      actionTitle: t.common.actions.remove,
    );
  }

  void _confirmCancelInvitation(TeamMembership teamMembership) {
    confirmDelete(
      context,
      onDeletePressed: () => _removeFromTeam(teamMembership),
      title: t.campaigns.team.cancelInvitation,
      confirmationDialogText: t.campaigns.team.editMembers.cancelInvitation.confirmation(
        name: teamMembership.userName.safe(),
      ),
      actionTitle: t.common.actions.confirm,
    );
  }

  Future<void> _appointAsTeamLead(TeamMembership teamMembership) => _updateMemberships(
    (teamsService) => teamsService.updateTeamMembership(
      teamId: widget.team.id,
      userId: teamMembership.userId,
      membershipType: TeamMembershipType.lead,
    ),
  );

  Future<void> _removeFromTeam(TeamMembership teamMembership) => _updateMemberships(
    (teamsService) => teamsService.removeTeamMembership(teamId: widget.team.id, userId: teamMembership.userId),
  );

  Future<void> _addNewTeamMember() async {
    final newTeamMember = await ProfileSearchHelper.searchProfile(context, _getActionStateAndText);

    if (newTeamMember != null) {
      if (!_activeMemberships.map((m) => m.userId).contains(newTeamMember.userId)) {
        await _updateMemberships(
          (teamsService) => teamsService.addTeamMembership(teamId: widget.team.id, userId: newTeamMember.userId),
        );
      }
    }
  }

  /// Sends a membership change and shows the team as the API returns it.
  /// A failed request leaves the list unchanged and tells the user; the sheet may have been closed meanwhile.
  Future<void> _updateMemberships(Future<Team> Function(TeamApiService teamsService) request) async {
    final Team updatedTeam;
    try {
      updatedTeam = await request(GetIt.I<TeamApiService>());
    } catch (e, stackTrace) {
      logger.e('Changing the members of team ${widget.team.id} failed', error: e, stackTrace: stackTrace);
      if (mounted) showToastError(context, t.campaigns.team.editMembers.updateFailed);
      return;
    }
    if (!mounted) return;

    setState(() {
      _activeMemberships = _getActiveMemberships(updatedTeam.memberships);
    });
  }

  Widget _getAddTeamMemberAction() {
    var theme = Theme.of(context);
    if (_activeMemberships.length < 10) {
      return GestureDetector(
        onTap: () => _addNewTeamMember(),
        child: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(width: 0.5, color: ThemeColors.textLight)),
          ),
          child: Stack(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(t.campaigns.team.addTeamMember, style: theme.textTheme.bodyLarge),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Icon(Icons.chevron_right, color: theme.textTheme.bodyLarge?.color),
              ),
            ],
          ),
        ),
      );
    } else {
      return SizedBox.shrink();
    }
  }

  SearchActionState _getActionStateAndText(String userId) {
    var activeUserMemberships = _activeMemberships.where((m) => m.userId == userId);
    if (activeUserMemberships.length == 1) {
      var activeUserMembership = activeUserMemberships.single;
      if (activeUserMembership.status == TeamMembershipStatus.accepted) {
        return SearchActionState.disabled(actionText: t.campaigns.team.teamMember);
      } else if (activeUserMembership.status == TeamMembershipStatus.pending) {
        return SearchActionState.disabled(actionText: t.campaigns.team.invitationPending);
      }
    }
    return SearchActionState.enabled(actionText: t.campaigns.team.selectTeamMembers.action);
  }
}
