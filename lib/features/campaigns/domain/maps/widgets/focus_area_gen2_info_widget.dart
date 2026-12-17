import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_xlider/flutter_xlider.dart';
import 'package:get_it/get_it.dart';
import 'package:gruene_app/app/services/api/campaign_api_service.dart';
import 'package:gruene_app/app/services/api/enums.dart';
import 'package:gruene_app/app/theme/theme.dart';
import 'package:gruene_app/app/utils/extensions.dart';
import 'package:gruene_app/features/campaigns/domain/shared/widgets/close_save_widget.dart';
import 'package:gruene_app/features/campaigns/helper/campaign_constants.dart';
import 'package:gruene_app/i18n/translations.g.dart';
import 'package:gruene_app/swagger_generated_code/gruene_api.swagger.dart';
import 'package:step_progress_indicator/step_progress_indicator.dart';

class FocusAreaGen2InfoWidget extends StatelessWidget {
  final FocusArea focusArea;
  final PoiServiceType poiType;

  const FocusAreaGen2InfoWidget({super.key, required this.focusArea, required this.poiType});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Column(
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              CloseSaveWidget(onClose: () => Navigator.pop(context)),
              Row(
                children: [
                  Icon(Icons.radar, size: 24),
                  SizedBox(width: 8),
                  Text(focusArea.description ?? '', style: theme.textTheme.titleMedium),
                ],
              ),
              Row(
                children: [
                  Text(
                    _getSubHeadline(focusArea),
                    style: theme.textTheme.labelMedium?.apply(color: ThemeColors.textDisabled),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            scrollDirection: Axis.vertical,
            child: Column(
              children: [
                _getRecommendationWidget(theme),
                _getMilieuWidget(theme),
                _getSpecialCompetitionWidget(theme),
                _getMetaInfoWidget(theme),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _getRecommendationWidget(ThemeData theme) {
    // Translations are accessed by their full path (not via a local variable), so `slang analyze` sees them as used.
    final content = switch (poiType) {
      // Flyers are no longer an activity of their own, so older focus areas show their flyer advice below the
      // door advice. Newer focus areas carry no flyer values and show only the door part.
      PoiServiceType.door => _joinActivitySections([
        _getActivitySection(
          theme,
          t.campaigns.focusArea.activities.door.label,
          t.campaigns.focusArea.activities.door.recommendation,
          1,
        ),
        _getActivitySection(
          theme,
          t.campaigns.focusArea.activities.flyer.label,
          t.campaigns.focusArea.activities.flyer.recommendation,
          3,
        ),
      ]),
      PoiServiceType.poster => _getActivitySection(
        theme,
        t.campaigns.focusArea.activities.poster.label,
        t.campaigns.focusArea.activities.poster.recommendation,
        2,
      ),
      // The stand tab shows no focus areas
      PoiServiceType.stand => const <Widget>[],
    };
    if (content.isEmpty) return SizedBox.shrink();

    return Container(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        alignment: Alignment.centerLeft,
        decoration: boxShadowDecoration,
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.campaign_outlined),
                SizedBox(width: 8),
                Text(t.campaigns.focusArea.intensityRecommendation, style: theme.textTheme.titleSmall),
              ],
            ),
            ...content,
          ],
        ),
      ),
    );
  }

  /// Joins the non-empty [sections], separated by a divider.
  List<Widget> _joinActivitySections(List<List<Widget>> sections) {
    final result = <Widget>[];
    for (final section in sections.where((section) => section.isNotEmpty)) {
      if (result.isNotEmpty) result.addAll([SizedBox(height: 8), Divider(height: 1)]);
      result.addAll(section);
    }
    return result;
  }

  /// The intensity and recommendation of one activity, or an empty list if the focus area has neither.
  List<Widget> _getActivitySection(
    ThemeData theme,
    String labelActivityType,
    String labelActivityRecommendation,
    int activityKey,
  ) {
    var activityValue = int.tryParse(
      _getAttribute('${CampaignConstants.focusAreaAttributeActivityBase}$activityKey') ?? '',
    );
    var activityRecommendationValue = _getAttribute(
      CampaignConstants.focusAreaAttributeActivityRecommendation(activityKey),
    );

    var content = <Widget>[];
    if (activityValue != null) {
      content.addAll([
        SizedBox(height: 8),
        Row(
          children: [
            SizedBox(
              width: 140,
              child: Text(labelActivityType, style: theme.textTheme.bodyMedium?.apply(fontWeightDelta: 2)),
            ),
            Expanded(
              child: StepProgressIndicator(
                totalSteps: 3,
                currentStep: activityValue,
                size: 10,
                selectedColor: ThemeColors.primary,
                unselectedColor: ThemeColors.textLight,
              ),
            ),
          ],
        ),
      ]);
    }
    if (!activityRecommendationValue.isNullOrEmpty()) {
      content.addAll([
        SizedBox(height: 8),
        Row(
          children: [Text(labelActivityRecommendation, style: theme.textTheme.bodyMedium?.apply(fontWeightDelta: 2))],
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                _replaceUnicode(activityRecommendationValue!),
                style: theme.textTheme.bodySmall?.apply(color: ThemeColors.textDark),
                softWrap: true,
              ),
            ),
          ],
        ),
      ]);
    }

    return content;
  }

  Widget _getMilieuWidget(ThemeData theme) {
    final milieuValueImages = ['left', 'mid-left', 'mid', 'mid-right', 'right'];

    var milieuValue = int.tryParse(_getAttribute(CampaignConstants.focusAreaAttributeMilieuIndicator) ?? '');
    if (milieuValue != null && milieuValue == 6) {
      milieuValue = 3;
    }
    milieuValue = milieuValue != null && milieuValue >= 1 && milieuValue <= 5 ? milieuValue : null;
    var milieuShortDescription = _getAttribute(CampaignConstants.focusAreaAttributeMilieuShortDescription);
    var milieuLongDescription = _getAttribute(CampaignConstants.focusAreaAttributeMilieuLongDescription);
    var milieuAddOnAgeLabel = _getAttribute(CampaignConstants.focusAreaAttributeMilieuAddOnAgeLabel);
    if (!milieuAddOnAgeLabel.isNullOrEmpty()) milieuLongDescription = '$milieuLongDescription $milieuAddOnAgeLabel';
    if ([milieuValue, milieuShortDescription, milieuLongDescription].every((x) => x == null)) return SizedBox.shrink();

    var content = <Widget>[];
    if (milieuValue != null) {
      content.addAll([
        SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Stack(
                children: [
                  FlutterSlider(
                    values: [milieuValue.toDouble()],
                    max: 5,
                    min: 1,
                    handlerHeight: 25,
                    handler: FlutterSliderHandler(
                      decoration: BoxDecoration(),
                      child: SizedBox(
                        width: 5,
                        height: 20,
                        child: SvgPicture.asset('assets/symbols/focus_areas/milieu_indicator.svg'),
                      ),
                    ),
                    jump: true,
                    step: FlutterSliderStep(isPercentRange: false),
                    trackBar: FlutterSliderTrackBar(
                      activeTrackBar: BoxDecoration(color: Colors.transparent),
                      activeDisabledTrackBarColor: Colors.transparent,
                    ),
                    disabled: true,
                    tooltip: FlutterSliderTooltip(disabled: true),
                    hatchMark: FlutterSliderHatchMark(
                      density: 0.04,
                      displayLines: true,
                      linesDistanceFromTrackBar: -8,
                      bigLine: FlutterSliderSizedBox(
                        height: 12,
                        width: 2,
                        decoration: BoxDecoration(color: ThemeColors.textDisabled),
                      ),
                      smallLine: FlutterSliderSizedBox(
                        height: 10,
                        width: 2,
                        decoration: BoxDecoration(color: ThemeColors.textDisabled),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    child: Text(
                      t.campaigns.focusArea.progressive,
                      style: theme.textTheme.labelMedium?.apply(color: ThemeColors.textDisabled),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Text(
                      t.campaigns.focusArea.conservative,
                      style: theme.textTheme.labelMedium?.apply(color: ThemeColors.textDisabled),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ]);
    }

    if ([milieuValue, milieuShortDescription].every((x) => x != null)) {
      content.addAll([
        SizedBox(height: 8),

        Container(
          padding: EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(color: ThemeColors.sun),
          child: Row(
            children: [
              SvgPicture.asset(
                'assets/symbols/focus_areas/milieu_indicator_${milieuValueImages[milieuValue! - 1]}.svg',
                height: 16,
                width: 16,
              ),
              SizedBox(width: 8),
              Text(
                milieuShortDescription ?? '',
                style: theme.textTheme.labelMedium?.apply(color: ThemeColors.textDark),
              ),
            ],
          ),
        ),
      ]);
    }

    if ([milieuLongDescription].every((x) => x != null)) {
      content.addAll([
        SizedBox(height: 8),

        Row(
          children: [
            Expanded(
              child: Text(
                milieuLongDescription!,
                style: theme.textTheme.bodySmall?.apply(color: ThemeColors.textDark),
                softWrap: true,
              ),
            ),
          ],
        ),
      ]);
    }

    return Container(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        alignment: Alignment.centerLeft,
        decoration: boxShadowDecoration,
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.speed_outlined),
                SizedBox(width: 8),
                Text(t.campaigns.focusArea.milieu, style: theme.textTheme.titleSmall),
              ],
            ),
            ...content,
          ],
        ),
      ),
    );
  }

  Widget _getSpecialCompetitionWidget(ThemeData theme) {
    var specialPoliticalSituationLabel = [
      _getAttribute(CampaignConstants.focusAreaAttributeSpecialPoliticalSituationLabel(1)),
      _getAttribute(CampaignConstants.focusAreaAttributeSpecialPoliticalSituationLabel(2)),
    ].where((x) => !x.isNullOrEmpty()).join(' ').trim();

    if ([specialPoliticalSituationLabel].every((x) => x.isNullOrEmpty())) return SizedBox.shrink();
    var content = <Widget>[];

    if ([specialPoliticalSituationLabel].every((x) => !x.isNullOrEmpty())) {
      content.addAll([
        SizedBox(height: 8),

        Row(
          children: [
            Expanded(
              child: Text(
                specialPoliticalSituationLabel,
                style: theme.textTheme.bodySmall?.apply(color: ThemeColors.textDark),
                softWrap: true,
              ),
            ),
          ],
        ),
      ]);
    }

    return Container(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        alignment: Alignment.centerLeft,
        decoration: boxShadowDecoration,
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.error_outlined),
                SizedBox(width: 8),
                Text(t.campaigns.focusArea.specialCompetition, style: theme.textTheme.titleSmall),
              ],
            ),
            ...content,
          ],
        ),
      ),
    );
  }

  Widget _getMetaInfoWidget(ThemeData theme) {
    return FutureBuilder(
      future: _getCampaignData(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) return CircularProgressIndicator();
        return Text(
          t.campaigns.focusArea.metaInfo(
            campaign: snapshot.data!.name,
            updatedAt: focusArea.createdAt.toLocalDateString(),
            focusAreaId: focusArea.key,
          ),
          style: theme.textTheme.labelMedium?.apply(color: ThemeColors.textDisabled),
        );
      },
    );
  }

  String _getSubHeadline(FocusArea focusArea) {
    var locationKV = _getAttribute(CampaignConstants.focusAreaAttributeLocationKV);
    var textItems = [
      _getAttribute(CampaignConstants.focusAreaAttributeLocationMunicipality),
      locationKV != null ? t.campaigns.focusArea.locationKv(name: locationKV) : null,
    ];
    return textItems.where((x) => x != null).join(', ');
  }

  String? _getAttribute(String key) {
    var attr = focusArea.attributes as Map<String, dynamic>;
    if (attr.containsKey(key)) {
      return attr[key] as String;
    } else {
      return null;
    }
  }

  String _replaceUnicode(String inputText) {
    final Pattern unicodePattern = RegExp(r'U\+([0-9A-Fa-f]{4,6})');
    final String newStr = inputText.replaceAllMapped(unicodePattern, (Match unicodeMatch) {
      final int hexCode = int.parse(unicodeMatch.group(1)!, radix: 16);
      final unicode = String.fromCharCode(hexCode);
      return unicode;
    });
    return newStr;
  }

  Future<Campaign> _getCampaignData() async {
    var campaignService = GetIt.I<CampaignApiService>();
    return await campaignService.getCampaign(focusArea.campaignId);
  }
}
