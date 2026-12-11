import 'package:gruene_app/app/services/api/base_api_service.dart';

class VersionApiService extends BaseApiService {
  Future<String> getVersion() async => send(request: (api) => api.get(), map: (data) => data.version);
}
