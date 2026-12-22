class RouteLocations {
  static const String start = '/';
  static const String campaigns = 'campaigns';
  static const String profiles = 'profiles';
  static const String news = 'news';
  static const String mfa = 'mfa';
  static const String events = 'events';
  static const String tools = 'tools';
  static const String mfaLogin = 'mfa-login';
  static const String login = 'login';
  static const String settings = 'settings';

  static const String tokenInput = 'token-input';
  static const String tokenScan = 'token-scan';
  static const String pushNotifications = 'push-notifications';
  static const String membershipCard = 'membership-card';
  static const String profileSearch = 'profile-search';
  static const String guestOnboarding = 'guest-onboarding';
  static const String guests = 'guests';
  static const String guestInvite = 'invite';
  static const String guestInvitations = 'invitations';

  static const String campaignDoorDetail = 'door';
  static const String campaignPosterDetail = 'poster';
  static const String campaignStandDetail = 'stand';
  static const String campaignTeamDetail = 'team';
  static const String campaignChallengesDetail = 'challenges';
  static const String campaignStatisticsDetail = 'statistics';

  static String getRoute(Iterable<String> locations) {
    return '/${locations.join('/')}';
  }
}
