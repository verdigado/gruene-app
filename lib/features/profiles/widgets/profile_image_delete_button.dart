import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:gruene_app/app/services/api/profile_api_service.dart';
import 'package:gruene_app/app/utils/loading_overlay.dart';
import 'package:gruene_app/i18n/translations.g.dart';
import 'package:gruene_app/swagger_generated_code/gruene_api.swagger.dart';

class ProfileImageDeleteButton extends StatelessWidget {
  final void Function(Profile profile) update;
  final void Function(bool processing) setLoading;
  final Profile profile;

  const ProfileImageDeleteButton({super.key, required this.profile, required this.update, required this.setLoading});

  Future<void> _deleteProfileImage(BuildContext context) async {
    final confirmed = await showConfirmationDialog(context);
    if (confirmed != true || !context.mounted) return;

    await tryAndNotify(
      function: () async => update(await GetIt.I<ProfileApiService>().deleteProfileImage(profileId: profile.id)),
      context: context,
      errorMessage: t.profiles.profileImage.deleteError,
      setLoading: setLoading,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextButton(
      onPressed: () => _deleteProfileImage(context),
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        t.profiles.profileImage.delete,
        style: theme.textTheme.bodyMedium!.apply(decoration: TextDecoration.underline),
      ),
    );
  }
}

Future<bool?> showConfirmationDialog(BuildContext context) => showDialog<bool>(
  context: context,
  builder: (context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(t.profiles.profileImage.confirmDelete.title, style: theme.textTheme.titleLarge),
      content: Text(t.profiles.profileImage.confirmDelete.text),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
      contentPadding: EdgeInsets.fromLTRB(24, 20, 24, 8),
      actionsPadding: EdgeInsets.all(8),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(t.common.actions.cancel)),
        TextButton(onPressed: () => Navigator.of(context).pop(true), child: Text(t.common.actions.delete)),
      ],
    );
  },
);
