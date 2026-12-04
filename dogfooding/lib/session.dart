import 'dart:async';

import 'package:stream_chat_jaspr/stream_chat_jaspr.dart' as sc;
import 'package:stream_video_jaspr/stream_video_jaspr.dart';
import 'package:universal_web/web.dart' as web;

import 'environment.dart';

/// A signed in user, with a video client and a chat client on the same app.
class Session {
  Session._({
    required this.environment,
    required this.user,
    required this.video,
    required this.chat,
  });


  /// The environment signed in to.
  final AppEnvironment environment;

  /// The signed in user.
  final User user;

  /// The video client, also installed as `StreamVideo.instance`.
  final StreamVideo video;

  /// The chat client.
  final sc.StreamChatClient chat;

  static const _userIdKey = 'dogfooding.userId';
  static const _userNameKey = 'dogfooding.userName';
  static const _environmentKey = 'dogfooding.environment';

  /// The last signed in user, to sign in again after a reload.
  static ({String userId, String? name, AppEnvironment environment})?
      get remembered {
    try {
      final storage = web.window.localStorage;
      final userId = storage.getItem(_userIdKey);
      if (userId == null || userId.isEmpty) return null;
      final environment = AppEnvironment.values.firstWhere(
        (it) => it.name == storage.getItem(_environmentKey),
        orElse: () => AppEnvironment.pronto,
      );
      return (
        userId: userId,
        name: storage.getItem(_userNameKey),
        environment: environment,
      );
    } catch (_) {
      // Storage can be unavailable, for example in a private window.
      return null;
    }
  }

  /// Connects [userId] to video and chat on [environment].
  static Future<Session> connect({
    required String userId,
    required AppEnvironment environment,
    String? name,
  }) async {
    final first = await environment.loadToken(userId);
    Future<String> loadToken(String id) =>
        environment.loadToken(id).then((it) => it.token);

    JasprVideoPlatform.ensureRegistered();
    final user = User(id: userId, name: name);
    final video = StreamVideo(
      first.apiKey,
      user: user,
      userToken: first.token,
      tokenLoader: loadToken,
      options: StreamVideoOptions(logPriority: Priority.warning),
      onInstanceReplaced: (previous) => previous.dispose(),
    );

    final chatClient = sc.StreamChatClient(
      first.apiKey,
      logLevel: sc.Level.WARNING,
    );

    try {
      final result = await video.connect();
      if (result.getErrorOrNull() case final error?) throw error;
      await chatClient.connectUserWithProvider(
        sc.User(id: userId, name: name),
        loadToken,
      );
    } catch (_) {
      unawaited(StreamVideo.reset(disconnect: true));
      unawaited(chatClient.dispose());
      rethrow;
    }

    _remember(userId: userId, name: name, environment: environment);
    return Session._(
      environment: environment,
      user: user,
      video: video,
      chat: chatClient,
    );
  }

  /// Disconnects both clients and forgets the user.
  Future<void> close() async {
    _forget();
    await StreamVideo.reset(disconnect: true);
    await chat.disconnectUser();
    await chat.dispose();
  }

  static void _remember({
    required String userId,
    required String? name,
    required AppEnvironment environment,
  }) {
    try {
      web.window.localStorage
        ..setItem(_userIdKey, userId)
        ..setItem(_userNameKey, name ?? '')
        ..setItem(_environmentKey, environment.name);
    } catch (_) {}
  }

  static void _forget() {
    try {
      web.window.localStorage
        ..removeItem(_userIdKey)
        ..removeItem(_userNameKey)
        ..removeItem(_environmentKey);
    } catch (_) {}
  }
}
