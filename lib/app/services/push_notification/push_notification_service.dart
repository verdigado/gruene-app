import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:gruene_app/app/auth/repository/auth_repository.dart';
import 'package:gruene_app/app/constants/secure_storage_keys.dart';
import 'package:gruene_app/app/enums/push_notification_topic_enum.dart';
import 'package:gruene_app/app/models/push_notification_settings_model.dart';
import 'package:gruene_app/app/services/api/user_api_service.dart';
import 'package:gruene_app/app/utils/divisions.dart';
import 'package:gruene_app/app/utils/logger.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

class PushNotificationService {
  PushNotificationSettingsModel _settings = PushNotificationSettingsModel(enabled: true, topics: {});
  final FlutterSecureStorage _secureStorage = GetIt.I<FlutterSecureStorage>();
  final _authRepo = AuthRepository();

  var _firebaseInitialized = false;

  Future<void> initialize() async {
    try {
      _settings = await _loadSettings();
    } catch (e) {
      logger.e('Failed to load push notification settings', error: e);
    }

    try {
      await Firebase.initializeApp();
      await FirebaseMessaging.instance.requestPermission();
      _firebaseInitialized = true;
      FirebaseMessaging.instance.onTokenRefresh.listen(_registerDeviceToken);
    } catch (e) {
      logger.e('Failed to initialize Firebase Messaging: $e');
    }
  }

  Future<void> _registerDeviceToken(String token) async {
    try {
      if (!(await _authRepo.isTokenValid())) {
        return;
      }
      await GetIt.I<UserApiService>().addDeviceToken(token);
    } catch (e) {
      logger.w('Failed to register device token for push notifications: $e');
    }
  }

  /// Load Push Notification settings from secure storage
  PushNotificationSettingsModel getSettings() {
    return _settings;
  }

  /// Load Push Notification settings from secure storage
  Future<PushNotificationSettingsModel> _loadSettings() async {
    final enabledJson = await _secureStorage.read(key: SecureStorageKeys.pushNotificationsEnabled);
    final enabled = enabledJson != null ? jsonDecode(enabledJson) as bool : true;

    final topicMapJson = await _secureStorage.read(key: SecureStorageKeys.pushNotificationsTopicMap);
    final Map<String, dynamic> topicMap = topicMapJson != null
        ? (jsonDecode(topicMapJson) as Map<String, dynamic>)
        : const {};

    // initialize all unset topics with true
    final Map<PushNotificationTopic, bool> topics = {};
    for (final topic in PushNotificationTopic.values) {
      topics[topic] = topicMap[topic.name] as bool? ?? true;
    }

    return PushNotificationSettingsModel(enabled: enabled, topics: topics);
  }

  /// Save Push Notification settings to secure storage
  Future<void> _saveSettings(PushNotificationSettingsModel model) async {
    await _secureStorage.write(key: SecureStorageKeys.pushNotificationsEnabled, value: jsonEncode(model.enabled));
    final Map<String, bool> topicMap = {};
    for (final entry in model.topics.entries) {
      topicMap[entry.key.name] = entry.value;
    }

    await _secureStorage.write(key: SecureStorageKeys.pushNotificationsTopicMap, value: jsonEncode(topicMap));
  }

  // get fcm topic subscriptions stored in secure storage
  Future<List<String>> _loadSubscribedFcmTopics() async {
    final topicsVal = await _secureStorage.read(key: SecureStorageKeys.pushNotificationsFcmTopics);
    if (topicsVal == null) {
      return const [];
    }
    try {
      final topics = jsonDecode(topicsVal) as List<dynamic>;
      return topics.map((e) => e.toString()).toList();
    } catch (e) {
      return const [];
    }
  }

  Future<void> updateSettings(PushNotificationSettingsModel settings) async {
    _settings = settings;
    _saveSettings(settings);
    await updateSubscriptions();
  }

  Future<void> updateSubscriptions() async {
    if (!_firebaseInitialized) {
      return;
    }

    if (!(await _authRepo.isTokenValid())) {
      await _unsubscribeAll();
      return;
    }

    final firebase = FirebaseMessaging.instance;

    try {
      final firebaseToken = await firebase.getToken();
      if (firebaseToken != null) {
        await _registerDeviceToken(firebaseToken);
      }
    } catch (e) {
      // e.g. "FCM Registration failed" / SERVICE_NOT_AVAILABLE when Google Play services
      // are not ready or the network is unavailable. Must not break the auth flow.
      // A token obtained later is registered via onTokenRefresh.
      logger.w('Failed to get FCM token: $e');
    }

    final newTopics = await _getFcmTopics();
    final previousTopics = (await _loadSubscribedFcmTopics()).toSet();
    final subscribedTopics = Set<String>.of(previousTopics);

    final topicsToSubscribe = newTopics.difference(previousTopics);
    for (final topic in topicsToSubscribe) {
      try {
        await firebase.subscribeToTopic(topic);
        subscribedTopics.add(topic);
        logger.d('Subscribed to topic: $topic');
      } catch (e) {
        logger.w('Error subscribing to topic $topic: $e');
      }
    }

    final topicsToUnsubscribe = previousTopics.difference(newTopics);
    for (final topic in topicsToUnsubscribe) {
      try {
        await firebase.unsubscribeFromTopic(topic);
        subscribedTopics.remove(topic);
        logger.d('Unsubscribed from topic: $topic');
      } catch (e) {
        logger.w('Error unsubscribing from topic $topic: $e');
      }
    }

    await _saveSubscribedFcmTopics(subscribedTopics);
  }

  /// Calculate the new list of all topics the user should be subscribed to
  /// based on the users oidc groups and user settings
  Future<Set<String>> _getFcmTopics() async {
    final Set<String> topics = {};

    if (!_settings.enabled) {
      return topics;
    }

    topicEnabled(PushNotificationTopic topic) => _settings.topics[topic] ?? true;

    topics.addAll(await _getNewsTopics(topicEnabled));

    return topics;
  }

  Future<Iterable<String>> _getNewsTopics(bool Function(PushNotificationTopic topic) topicEnabled) async {
    String? accessToken = await _authRepo.getAccessToken();
    if (accessToken == null) {
      return [];
    }
    final token = JwtDecoder.decode(accessToken);
    List<String> groups = [];
    if (token['groups'] != null) {
      groups = (token['groups'] as List<dynamic>).map((v) => v.toString()).toList();
    }
    final topics = <String>[];
    // Any user that is able to authenticate is allowed to receive
    // news on level Bundesverband
    if (topicEnabled(PushNotificationTopic.newsBv)) {
      topics.add('news.$bundesverbandDivisionKey');
    }

    for (final group in groups) {
      // Filter out roles in the format `{group}_{role}`.
      // We only want division memberships.
      if (group.contains('_')) {
        continue;
      }

      // Subscribe to news on level Landesverband.
      // If the user has a membership in Grüne Jugend, use the division from Bundesverband
      // by swapping the 2 prefix with 1.
      if (group.length == 3 && topicEnabled(PushNotificationTopic.newsLv)) {
        final divisionKey = group.replaceFirst(RegExp(r'^2'), '1').padRight(8, '0');
        topics.add('news.$divisionKey');
      }

      // Subscribe to news on level Kreisverband.
      // For direct memberships, the unshortened division key is added.
      // To always subscribe to the KV level, we need to replace the last digits with '00'.
      // Use same logic for Grüne Jugend memberships as for level Landesverband
      if (group.length == 8 && topicEnabled(PushNotificationTopic.newsKv)) {
        final divisionKey = group.substring(0, 6).replaceFirst(RegExp(r'^2'), '1').padRight(8, '0');
        topics.add('news.$divisionKey');
      }
    }
    return topics;
  }

  // unsubscribe from all fcm topics, this does not clear the topic settings
  Future<void> _unsubscribeAll() async {
    if (!_firebaseInitialized) {
      return;
    }
    final firebase = FirebaseMessaging.instance;
    final previousTopics = await _loadSubscribedFcmTopics();
    final subscribedTopics = Set<String>.of(previousTopics);

    for (final topic in previousTopics) {
      try {
        await firebase.unsubscribeFromTopic(topic);
        subscribedTopics.remove(topic);
      } catch (e) {
        logger.w('Error unsubscribing from topic $topic: $e');
      }
    }

    await _saveSubscribedFcmTopics(subscribedTopics);
  }

  Future<void> _saveSubscribedFcmTopics(Iterable<String> topics) async {
    await _secureStorage.write(key: SecureStorageKeys.pushNotificationsFcmTopics, value: jsonEncode(topics.toList()));
  }
}
