import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:gruene_app/app/services/api/profile_api_service.dart';
import 'package:gruene_app/app/utils/loading_overlay.dart';
import 'package:gruene_app/features/profiles/utils/profile_navigator.dart';
import 'package:gruene_app/i18n/translations.g.dart';
import 'package:gruene_app/swagger_generated_code/gruene_api.swagger.dart';
import 'package:mocktail/mocktail.dart';

class _MockProfileApiService extends Mock implements ProfileApiService {}

PublicProfile _profile() => PublicProfile(
  id: 'profile-1',
  userId: 'user-1',
  personalId: '4711',
  username: 'jdoe',
  firstName: 'Jane',
  lastName: 'Doe',
  phoneNumbers: const [],
  messengers: const [],
  socialMedia: const [],
  tags: const [],
  memberships: const [],
  roles: const [],
  achievements: const [],
);

void main() {
  late _MockProfileApiService profileApiService;

  /// The extra the profile route was opened with, or null if it was not opened.
  Object? openedProfile;

  setUp(() {
    profileApiService = _MockProfileApiService();
    GetIt.I.registerSingleton<ProfileApiService>(profileApiService);
    GetIt.I.registerSingleton<LoadingOverlay>(LoadingOverlay());
    openedProfile = null;
  });

  tearDown(() => GetIt.I.reset());

  /// Shows a button that opens the profile of [userId] via [ProfileNavigator] and taps it.
  Future<void> openProfile(WidgetTester tester, String userId) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: TextButton(
              onPressed: () => ProfileNavigator().openByUserId(context, userId),
              child: const Text('open'),
            ),
          ),
        ),
        GoRoute(
          path: '/profiles/:profileId',
          builder: (context, state) {
            openedProfile = state.extra;
            return Text('profile ${state.pathParameters['profileId']}');
          },
        ),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('opens the profile detail of the user', (tester) async {
    final profile = _profile();
    when(() => profileApiService.getProfileByUserId('user-1')).thenAnswer((_) async => profile);

    await openProfile(tester, 'user-1');

    expect(find.text('profile profile-1'), findsOneWidget);
    expect(openedProfile, same(profile));
  });

  testWidgets('shows a message if the profile was not found', (tester) async {
    when(() => profileApiService.getProfileByUserId('user-1')).thenAnswer((_) async => null);

    await openProfile(tester, 'user-1');

    expect(find.text(t.profiles.profileNotFound), findsOneWidget);
    expect(openedProfile, isNull);
  });

  testWidgets('shows an error if loading the profile fails', (tester) async {
    when(() => profileApiService.getProfileByUserId('user-1')).thenThrow(Exception('boom'));

    await openProfile(tester, 'user-1');

    expect(find.text(t.error.unknown), findsOneWidget);
    expect(openedProfile, isNull);
  });
}
