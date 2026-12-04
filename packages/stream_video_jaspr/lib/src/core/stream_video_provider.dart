import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:stream_video/stream_video.dart';

import '../theme/stream_video_styles.dart';
import '../theme/stream_video_theme.dart';
import 'jaspr_video_platform.dart';

/// Provides a [StreamVideo] client and a [StreamVideoTheme] to the tree.
///
/// The Jaspr counterpart of `StreamVideoProvider`/`StreamVideoTheme` in
/// `stream_video_flutter`. It also registers [JasprVideoPlatform], which a
/// Flutter app gets from its plugin registrant.
///
/// ```dart
/// StreamVideoProvider(
///   client: StreamVideo(apiKey, user: user, userToken: token),
///   child: StreamCallContent(call: call),
/// )
/// ```
class StreamVideoProvider extends StatelessComponent {
  /// Creates a Stream Video scope around [child].
  StreamVideoProvider({
    required this.client,
    required this.child,
    this.theme,
    this.injectStyles = true,
    super.key,
  }) {
    JasprVideoPlatform.ensureRegistered();
  }

  /// The client every descendant reads from.
  final StreamVideo client;

  /// The subtree.
  final Component child;

  /// Design tokens. Defaults to [StreamVideoTheme.dark].
  final StreamVideoTheme? theme;

  /// Whether to render [streamVideoStyles] into a `<style>` element.
  final bool injectStyles;

  /// The closest provider's client. Throws if there is none.
  static StreamVideo of(BuildContext context) {
    final scope =
        context.dependOnInheritedComponentOfExactType<StreamVideoScope>();
    if (scope == null) {
      throw StateError(
        'No StreamVideoProvider ancestor found. Wrap the call components in '
        'a StreamVideoProvider.',
      );
    }
    return scope.client;
  }

  @override
  Component build(BuildContext context) {
    final theme = this.theme ?? StreamVideoTheme.dark();
    return StreamVideoScope(
      client: client,
      child: div(
        [
          if (injectStyles) Style(styles: streamVideoStyles),
          child,
        ],
        classes: 'sv-root',
        styles: Styles(raw: theme.cssVariables),
      ),
    );
  }
}

/// Carries the [StreamVideo] client down the tree.
class StreamVideoScope extends InheritedComponent {
  /// Creates the scope.
  const StreamVideoScope({
    required this.client,
    required super.child,
    super.key,
  });

  /// The client being provided.
  final StreamVideo client;

  @override
  bool updateShouldNotify(StreamVideoScope oldComponent) =>
      client != oldComponent.client;
}
