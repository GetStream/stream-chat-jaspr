import 'dart:async';

import 'package:stream_video/stream_video.dart';
import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

/// The browser's implementation of the platform services `stream_video` asks
/// for: the screen size, the browser it runs in, and connectivity changes.
///
/// `stream_video_flutter` registers its own Flutter implementation from a
/// plugin registrant. Jaspr has no such hook, so [StreamVideoProvider] calls
/// [ensureRegistered] before a client is used. Apps that build a client before
/// mounting the provider call it themselves.
///
/// The app lifecycle is left at its default, which reports nothing, the same
/// choice the Flutter SDK makes on web: a call keeps running in a background
/// tab.
final class JasprVideoPlatform extends StreamVideoPlatform {
  /// Creates the browser platform services.
  const JasprVideoPlatform();

  /// Registers a [JasprVideoPlatform] unless services are registered already.
  static void ensureRegistered() {
    if (StreamVideoPlatform.isRegistered) return;
    StreamVideoPlatform.instance = const JasprVideoPlatform();
  }

  @override
  RtcVideoDimension? screenDimension() {
    final ratio = web.window.devicePixelRatio;
    final screen = web.window.screen;
    return RtcVideoDimension(
      width: (screen.width * ratio).round(),
      height: (screen.height * ratio).round(),
    );
  }

  @override
  Future<PlatformEnvironment> environment() async {
    final userAgent = web.window.navigator.userAgent;
    final (name, version) = _browserFrom(userAgent);
    return PlatformEnvironment(
      appName: 'stream_video_jaspr',
      browserName: name,
      browserVersion: version,
      osVersion: web.window.navigator.platform,
    );
  }

  @override
  Stream<Object?>? connectivityChanges() {
    late StreamController<Object?> controller;
    final listener = ((web.Event event) => controller.add(event.type)).toJS;
    controller = StreamController<Object?>.broadcast(
      onListen: () {
        web.window.addEventListener('online', listener);
        web.window.addEventListener('offline', listener);
      },
      onCancel: () {
        web.window.removeEventListener('online', listener);
        web.window.removeEventListener('offline', listener);
      },
    );
    return controller.stream;
  }

  @override
  void printLine(String line) => web.console.log(line.toJS);

  /// A best effort browser name and major version from [userAgent]. The order
  /// matters: Edge and Opera also claim to be Chrome, and Chrome claims to be
  /// Safari.
  static (String?, String?) _browserFrom(String userAgent) {
    const candidates = [
      ('Edge', 'Edg/'),
      ('Opera', 'OPR/'),
      ('Firefox', 'Firefox/'),
      ('Chrome', 'Chrome/'),
      ('Safari', 'Version/'),
    ];
    for (final (name, token) in candidates) {
      final index = userAgent.indexOf(token);
      if (index == -1) continue;
      final rest = userAgent.substring(index + token.length);
      final version = RegExp(r'^[\d.]+').stringMatch(rest);
      return (name, version);
    }
    return (null, null);
  }
}
