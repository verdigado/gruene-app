import 'package:flutter_test/flutter_test.dart';
import 'package:gruene_app/app/utils/divisions.dart';
import 'package:gruene_app/swagger_generated_code/gruene_api.swagger.dart';

Division _division(String divisionKey, HierarchyLevel level, {HierarchyType hierarchy = HierarchyType.gr}) => Division(
  hierarchy: hierarchy,
  level: level,
  urls: const [],
  id: divisionKey,
  divisionKey: divisionKey,
  name1: 'Name',
  name2: divisionKey,
  shortName: divisionKey,
  emails: const [],
);

void main() {
  group('ancestorDivisionKeys', () {
    test('contains the BV, LV and KV of an Ortsverband', () {
      final keys = _division('11005401', HierarchyLevel.ov).ancestorDivisionKeys;
      expect(keys, ['10000000', '11000000', '11005400']);
    });

    test('contains the BV and LV of a Kreisverband', () {
      final keys = _division('11005400', HierarchyLevel.kv).ancestorDivisionKeys;
      expect(keys, ['10000000', '11000000']);
    });

    test('contains the BV of a Landesverband', () {
      final keys = _division('11000000', HierarchyLevel.lv).ancestorDivisionKeys;
      expect(keys, ['10000000']);
    });

    test('is empty for the Bundesverband', () {
      final keys = _division('10000000', HierarchyLevel.bv).ancestorDivisionKeys;
      expect(keys, isEmpty);
    });

    test('stays within the hierarchy of Grüne Jugend', () {
      final keys = _division('21005400', HierarchyLevel.kv, hierarchy: HierarchyType.gj).ancestorDivisionKeys;
      expect(keys, ['20000000', '21000000']);
    });

    test('stays within the hierarchy of KPV', () {
      final keys = _division('31000000', HierarchyLevel.lv, hierarchy: HierarchyType.kpv).ancestorDivisionKeys;
      expect(keys, ['30000000']);
    });
  });
}
