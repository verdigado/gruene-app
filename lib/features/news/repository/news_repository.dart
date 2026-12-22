import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:gruene_app/app/constants/secure_storage_keys.dart';
import 'package:gruene_app/app/services/api/division_api_service.dart';
import 'package:gruene_app/app/services/api/profile_api_service.dart';
import 'package:gruene_app/app/utils/divisions.dart';
import 'package:gruene_app/app/utils/profiles.dart';
import 'package:gruene_app/app/utils/utils.dart';
import 'package:gruene_app/swagger_generated_code/gruene_api.swagger.dart';

Future<List<String>?> _readDivisionFilterKeys() async {
  final secureStorage = GetIt.instance<FlutterSecureStorage>();
  final json = await secureStorage.read(key: SecureStorageKeys.newsDivisionFilters);
  if (json == null) {
    return null;
  }
  return (jsonDecode(json) as List<dynamic>).map((item) => item as String).toList();
}

Future<void> writeDivisionFilterKeys(List<Division> divisions) async {
  final secureStorage = GetIt.instance<FlutterSecureStorage>();
  final divisionKeys = divisions.map((it) => it.divisionKey).toList();
  final json = jsonEncode(divisionKeys);
  await secureStorage.write(key: SecureStorageKeys.newsDivisionFilters, value: json);
}

Future<void> deleteDivisionFilterKeys() async {
  final secureStorage = GetIt.instance<FlutterSecureStorage>();
  await secureStorage.delete(key: SecureStorageKeys.newsDivisionFilters);
}

Future<({List<Division> defaults, List<Division> initial})> loadDivisionFilter() async {
  final storedKeys = await _readDivisionFilterKeys();
  final profile = await GetIt.I<ProfileApiService>().getSelf();
  final partyDivision = profile.partyDivision;
  final userDivisionKeys = {
    bundesverbandDivisionKey,
    ...?partyDivision?.ancestorDivisionKeys,
    ?partyDivision?.divisionKey,
  }.toList();

  final keys = {...userDivisionKeys, ...?storedKeys}.toList();
  final divisions = await GetIt.I<DivisionApiService>().getDivisions(divisionKeys: keys, limit: keys.length);
  List<Division> resolve(List<String> keys) =>
      keys.map((key) => divisions.firstWhereOrNull((division) => division.divisionKey == key)).nonNulls.toList();

  final userDivisions = resolve(userDivisionKeys);
  final stored = resolve(storedKeys ?? []);
  return (defaults: userDivisions, initial: stored.isEmpty ? userDivisions : stored);
}
