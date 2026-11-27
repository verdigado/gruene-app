import 'package:flutter/material.dart';
import 'package:gruene_app/app/utils/campaign.dart';
import 'package:gruene_app/app/widgets/modal_bottom_sheet.dart';
import 'package:gruene_app/features/campaigns/domain/shared/widgets/campaign_select_widget.dart';
import 'package:gruene_app/features/campaigns/helper/enums.dart';

Future<void> showCampaignSelectDialog(BuildContext context, {bool enforceSelect = false}) async {
  if (CampaignSelectWidget.showCounter > 0) {
    // Prevent multiple dialogs from being opened at the same time
    return;
  }

  var selectCampaignResult = await showSheet<CampaignSelectResult>(
    context,
    isDismissible: !enforceSelect,
    builder: (context) => CampaignSelectWidget(
      mode: enforceSelect ? CampaignSelectMode.enforceSelect : CampaignSelectMode.normal,
      storeRecentSeenCampaigns: true,
    ),
  );
  if (selectCampaignResult != null && selectCampaignResult.success) {
    // apply selection
    if (!context.mounted) return;
    switchCampaign(selectCampaignResult.campaign, context);
  }
}

Future<String?> showCampaignSelectDialogForStatistics(
  BuildContext context,
  String? Function() getCurrentContextCampaignId,
) async {
  var selectCampaignResult = await showSheet<CampaignSelectResult>(
    context,
    builder: (context) => CampaignSelectWidget(
      mode: CampaignSelectMode.statistics,
      getCurrentContextCampaignId: getCurrentContextCampaignId,
    ),
  );
  if (selectCampaignResult != null && selectCampaignResult.success) {
    return selectCampaignResult.campaign?.id;
  }
  return null;
}
