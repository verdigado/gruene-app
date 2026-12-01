part of '../mixins.dart';

mixin MapContainerActionAreaMixin {
  Future<void> removeLayerSource(String layerSourceId);

  Future<void> onActionAreaClick(
    dynamic feature,
    OnShowBottomDetailSheet showBottomDetailSheet,
    void Function(bool) setFocusMode,
    MapLibreMapController? Function() getMapLibreMapController,
    MapController Function() getMapController,
  ) async {
    var actionAreaFeature = turf.Feature.fromJson(feature as Map<String, dynamic>);
    try {
      await _setFocusToActionArea(actionAreaFeature.toJson(), setFocusMode, getMapLibreMapController);
      var actionAreaDetail = await _getActionAreaDetailWidget(actionAreaFeature, getMapController());
      await showBottomDetailSheet<bool>(actionAreaDetail);
    } finally {
      // also when loading the action area fails, otherwise the add_marker stays hidden
      await _unsetFocusToActionArea(setFocusMode, getMapLibreMapController);
    }
  }

  Future<void> _setFocusToActionArea(
    Map<String, dynamic> feature,
    void Function(bool) setFocusMode,
    MapLibreMapController? Function() getMapController,
  ) async {
    // removes the add_marker
    setFocusMode(true);

    // align map to show feature in center area
    // TODO determine boundary of area and move map
    // final coord = MapHelper.extractLatLngFromFeature(feature);
    // await moveMapIfItemIsOnBorder(coord, Size(150, 150));

    // set data for '_selected layer'
    var featureObject = turf.Feature<turf.Polygon>.fromJson(feature);
    turf.FeatureCollection collection = turf.FeatureCollection(features: [featureObject]);
    await getMapController()!.setGeoJsonSource(CampaignConstants.actionAreaSelectedSourceName, collection.toJson());
  }

  Future<void> _unsetFocusToActionArea(
    void Function(bool) setFocusMode,
    MapLibreMapController? Function() getMapController,
  ) async {
    setFocusMode(false);

    await removeLayerSource(CampaignConstants.actionAreaSelectedSourceName);
  }

  Future<Widget> _getActionAreaDetailWidget(turf.Feature actionAreaFeature, MapController mapController) async {
    final isCached = MapHelper.extractIsCachedFromFeature(actionAreaFeature.toJson());
    var getFromCacheOrApi = isCached ? _getCachedActionArea : _getActionArea;

    return ActionAreaDetail(
      actionAreaDetail: await getFromCacheOrApi(actionAreaFeature.id.toString()),
      mapController: mapController,
    );
  }

  Future<ActionAreaDetailModel> _getActionArea(String actionAreaId) async {
    var actionAreaService = GetIt.I<ActionAreaApiService>();
    return (await actionAreaService.getActionArea(actionAreaId)).toActionAreaDetail();
  }

  Future<ActionAreaDetailModel> _getCachedActionArea(String actionAreaId) {
    return GetIt.I<CampaignActionCache>().getLatestActionAreaDetail(actionAreaId);
  }
}
