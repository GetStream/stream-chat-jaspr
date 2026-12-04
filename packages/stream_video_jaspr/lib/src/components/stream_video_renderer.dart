import 'dart:async';
import 'package:universal_web/js_interop.dart';

import 'package:jaspr/jaspr.dart';
import 'package:stream_video/stream_video.dart';
import 'package:universal_web/web.dart' as web;

import 'stream_media_stream_view.dart';

/// Renders one video track of a [participant], or [placeholder] while there is
/// no picture to show.
///
/// The Jaspr counterpart of `StreamVideoRenderer` in `stream_video_flutter`.
/// Besides drawing, it tells the call whether the track is on screen and how
/// large, through [Call.viewportVisibility]: the call only subscribes to video
/// somebody can see, at the size it is shown. Flutter measures with a
/// `VisibilityDetector`; here an `IntersectionObserver` and a `ResizeObserver`
/// watch the tile's box.
class StreamVideoRenderer extends StatefulComponent {
  /// Creates a renderer for [participant]'s [trackType] track.
  const StreamVideoRenderer({
    required this.call,
    required this.participant,
    required this.trackType,
    required this.placeholder,
    this.fit = StreamVideoFit.cover,
    this.persistWhenHidden = false,
    super.key,
  });

  /// The call the participant is in.
  final Call call;

  /// Whose video to draw.
  final CallParticipantState participant;

  /// [SfuTrackType.video] or [SfuTrackType.screenShare].
  final SfuTrackTypeVideo trackType;

  /// Shown while there is no video.
  final Component placeholder;

  /// How the video fills the box.
  final StreamVideoFit fit;

  /// Whether to keep the subscription while the box is off screen, as for a
  /// screen share.
  final bool persistWhenHidden;

  @override
  State<StreamVideoRenderer> createState() => _StreamVideoRendererState();
}

class _StreamVideoRendererState extends State<StreamVideoRenderer> {
  final _boxKey = GlobalNodeKey<web.HTMLElement>();
  late ViewportHandle _handle = component.call.viewportVisibility.attach();

  web.IntersectionObserver? _intersection;
  web.ResizeObserver? _resize;
  Timer? _observe;

  bool _isIntersecting = false;
  double _width = 0;
  double _height = 0;

  ViewportTrack get _track => ViewportTrack(
        userId: component.participant.userId,
        sessionId: component.participant.sessionId,
        trackIdPrefix: component.participant.trackIdPrefix,
        trackType: component.trackType,
      );

  bool get _isPublished =>
      component.participant.publishedTracks[component.trackType] != null;

  @override
  void didUpdateComponent(StreamVideoRenderer oldComponent) {
    super.didUpdateComponent(oldComponent);
    if (oldComponent.call != component.call) {
      final previous = _handle;
      Timer.run(previous.dispose);
      _handle = component.call.viewportVisibility.attach();
    }
    final wasPublished =
        oldComponent.participant.publishedTracks[oldComponent.trackType] !=
            null;
    final publishedNow = !wasPublished && _isPublished;
    final track = _track;

    // Deferred out of the build: acting on a report writes call state, which
    // the SDK emits synchronously, and a StreamBuilder above this renderer
    // would be marked dirty while the tree is still building. The Flutter SDK
    // defers to a post-frame callback for the same reason.
    Timer.run(() {
      if (!mounted) return;
      _report();
      // A measurement identical to the last one is deduplicated, so a track
      // only now published has to be asked for again.
      if (publishedNow) component.call.viewportVisibility.reapply(track);
    });
  }

  /// Starts watching the box once Jaspr has created it.
  void _scheduleObserve() {
    if (_intersection != null) return;
    _observe?.cancel();
    _observe = Timer(Duration.zero, () {
      final box = _boxKey.currentNode;
      if (box == null || !mounted || _intersection != null) return;

      _intersection = web.IntersectionObserver(
        ((JSArray<web.IntersectionObserverEntry> entries, JSAny _) {
          for (final entry in entries.toDart) {
            _isIntersecting = entry.isIntersecting;
          }
          _report();
        }).toJS,
      )..observe(box);

      _resize = web.ResizeObserver(
        ((JSArray<web.ResizeObserverEntry> entries, JSAny _) {
          for (final entry in entries.toDart) {
            _width = entry.contentRect.width;
            _height = entry.contentRect.height;
          }
          _report();
        }).toJS,
      )..observe(box);
    });
  }

  void _report() {
    if (!mounted || _handle.isDisposed) return;
    final visible = _isIntersecting && _width > 0 && _height > 0;
    final ratio = web.window.devicePixelRatio;
    _handle.report(
      _track,
      ViewportMeasurement(
        visibility:
            visible ? ViewportVisibility.visible : ViewportVisibility.hidden,
        dimension: visible
            ? RtcVideoDimension(
                width: (_width * ratio).round(),
                height: (_height * ratio).round(),
              )
            : const RtcVideoDimension.zero(),
        persistWhenHidden: component.persistWhenHidden,
      ),
    );
  }

  @override
  void dispose() {
    _observe?.cancel();
    _intersection?.disconnect();
    _resize?.disconnect();
    // Deferred for the same reason as a report: releasing writes call state.
    final handle = _handle;
    Timer.run(handle.dispose);
    super.dispose();
  }

  @override
  Component build(BuildContext context) {
    _scheduleObserve();
    return Component.element(
      tag: 'div',
      key: _boxKey,
      classes: 'sv-renderer',
      children: [_buildContent()],
    );
  }

  /// The same decision as the Flutter renderer: draw the track only when it
  /// is published, not paused, unmuted and, for a remote one, received.
  Component _buildContent() {
    final participant = component.participant;
    final trackState = participant.publishedTracks[component.trackType];
    if (trackState == null ||
        trackState.muted ||
        participant.isTrackPaused(component.trackType)) {
      return component.placeholder;
    }
    if (trackState is RemoteTrackState &&
        !(trackState.subscribed && trackState.received)) {
      return component.placeholder;
    }

    final track = component.call.getTrack(
      participant.trackIdPrefix,
      component.trackType,
    );
    if (track == null) return component.placeholder;

    var mirror = participant.isLocal ||
        (trackState is RemoteTrackState && trackState.mirrorVideo);
    if (track is RtcLocalScreenShareTrack) {
      mirror = false;
    } else if (track is RtcLocalTrack<CameraConstraints>) {
      final isBackCamera =
          track.mediaConstraints.facingMode == FacingMode.environment;
      mirror = switch (track.mediaConstraints.mirrorMode) {
        MirrorMode.defaultMode => mirror && !isBackCamera,
        MirrorMode.on => true,
        MirrorMode.off => false,
      };
    }

    return StreamMediaStreamView(
      key: ValueKey(track.trackId),
      stream: track.mediaStream,
      mirror: mirror,
      fit: component.fit,
    );
  }
}

