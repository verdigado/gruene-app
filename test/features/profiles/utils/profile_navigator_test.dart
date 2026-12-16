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

  /// Builds a screen with a button that opens the profile of [userId] via [ProfileNavigator].
  Widget openButton(String userId) => Builder(
    builder: (context) => Scaffold(
      body: TextButton(onPressed: () => ProfileNavigator().openByUserId(context, userId), child: const Text('open')),
    ),
  );

  /// Builds a route that records the extra it was opened with and shows [label] with the profile id.
  GoRoute profileRoute(String path, String label) => GoRoute(
    path: path,
    builder: (context, state) {
      openedProfile = state.extra;
      return Text('$label ${state.pathParameters['profileId']}');
    },
  );

  /// Shows a button that opens the profile of [userId] via [ProfileNavigator] and taps it.
  /// If [insideShell], the button is shown inside a shell route, otherwise on the root navigator.
  Future<void> openProfile(WidgetTester tester, String userId, {bool insideShell = true}) async {
    final router = GoRouter(
      initialLocation: insideShell ? '/shell' : '/root',
      routes: [
        GoRoute(path: '/root', builder: (context, state) => openButton(userId)),
        profileRoute('/profile/:profileId', 'root profile'),
        ShellRoute(
          builder: (context, state, child) => child,
          routes: [
            GoRoute(path: '/shell', builder: (context, state) => openButton(userId)),
            profileRoute('/profiles/:profileId', 'profile'),
          ],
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

  testWidgets('opens the root-level profile detail if opened outside the shell', (tester) async {
    final profile = _profile();
    when(() => profileApiService.getProfileByUserId('user-1')).thenAnswer((_) async => profile);

    await openProfile(tester, 'user-1', insideShell: false);

    expect(find.text('root profile profile-1'), findsOneWidget);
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
