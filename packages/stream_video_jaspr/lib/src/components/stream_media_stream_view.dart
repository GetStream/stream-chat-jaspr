import 'dart:async';

import 'package:jaspr/jaspr.dart';
import 'package:stream_dart_webrtc/stream_dart_webrtc.dart' show MediaStreamWeb;
import 'package:stream_video/stream_video.dart';
import 'package:universal_web/web.dart' as web;

/// How a video fills its box.
enum StreamVideoFit {
  /// Fill the box, cropping the video.
  cover,

  /// Show the whole video, letterboxed.
  contain,
}

/// A `<video>` element that plays [stream].
///
/// The DOM has no attribute for a `MediaStream`, so the element is rendered
/// empty and its `srcObject` is set once Jaspr has created it. The element is
/// always muted: remote audio is played by `stream_video` itself, through the
/// browser engine's audio renderer, and local audio must never be played back.
class StreamMediaStreamView extends StatefulComponent {
  /// Creates a view of [stream].
  const StreamMediaStreamView({
    required this.stream,
    this.mirror = false,
    this.fit = StreamVideoFit.cover,
    super.key,
  });

  /// The stream to show. Must come from the browser WebRTC engine.
  final MediaStream stream;

  /// Whether to flip the picture horizontally, as for a front camera.
  final bool mirror;

  /// How the video fills its box.
  final StreamVideoFit fit;

  @override
  State<StreamMediaStreamView> createState() => _StreamMediaStreamViewState();
}

class _StreamMediaStreamViewState extends State<StreamMediaStreamView> {
  final _videoKey = GlobalNodeKey<web.HTMLVideoElement>();
  Timer? _attach;

  void _scheduleAttach() {
    _attach?.cancel();
    _attach = Timer(Duration.zero, () {
      final element = _videoKey.currentNode;
      final stream = component.stream;
      if (element == null || stream is! MediaStreamWeb) return;
      if (element.srcObject != stream.jsStream) {
        element.srcObject = stream.jsStream;
      }
    });
  }

  @override
  void dispose() {
    _attach?.cancel();
    _videoKey.currentNode?.srcObject = null;
    super.dispose();
  }

  @override
  Component build(BuildContext context) {
    _scheduleAttach();
    return Component.element(
      tag: 'video',
      key: _videoKey,
      classes: [
        'sv-video',
        if (component.mirror) 'sv-video--mirror',
        if (component.fit == StreamVideoFit.contain) 'sv-video--contain',
      ].join(' '),
      attributes: const {
        'autoplay': '',
        'playsinline': '',
        'muted': '',
      },
    );
  }
}
