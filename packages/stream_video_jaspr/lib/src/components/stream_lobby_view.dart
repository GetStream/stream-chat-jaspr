import 'dart:async';

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:stream_video/stream_video.dart';

import '../util/stream_video_icons.dart';
import 'stream_call_controls.dart';
import 'stream_media_stream_view.dart';
import 'stream_participant_avatar.dart';

/// The screen before a call: a camera preview, microphone and camera toggles,
/// and a join button.
///
/// The Jaspr counterpart of `StreamLobbyView` in `stream_video_flutter`, with
/// a smaller scope: no device pickers yet. The preview camera track is handed
/// to the call when joining, as `TrackOption.provided`, so the camera does not
/// close and reopen. The browser asks for camera permission here rather than
/// mid-call.
class StreamLobbyView extends StatefulComponent {
  /// Creates the lobby for [call].
  const StreamLobbyView({
    required this.call,
    required this.user,
    required this.onJoin,
    this.onCancel,
    this.initialCameraEnabled = true,
    this.initialMicrophoneEnabled = true,
    super.key,
  });

  /// The call about to be joined.
  final Call call;

  /// The local user, for the placeholder while the camera is off.
  final User user;

  /// Called with how to join: the preview track, and the microphone choice.
  /// The receiver owns the tracks from then on and passes them to
  /// [Call.join].
  final void Function(CallConnectOptions options) onJoin;

  /// Called when the user backs out.
  final void Function()? onCancel;

  /// Whether the camera starts on.
  final bool initialCameraEnabled;

  /// Whether the microphone starts on.
  final bool initialMicrophoneEnabled;

  @override
  State<StreamLobbyView> createState() => _StreamLobbyViewState();
}

class _StreamLobbyViewState extends State<StreamLobbyView> {
  late bool _cameraEnabled = component.initialCameraEnabled;
  late bool _microphoneEnabled = component.initialMicrophoneEnabled;
  RtcLocalCameraTrack? _cameraTrack;
  Object? _cameraError;
  bool _handedOver = false;

  /// Increments on every camera change, so a slow open that finishes after
  /// the camera was turned off again is discarded.
  int _cameraGeneration = 0;

  @override
  void initState() {
    super.initState();
    if (_cameraEnabled) unawaited(_openCamera());
  }

  Future<void> _openCamera() async {
    final generation = ++_cameraGeneration;
    try {
      final track = await RtcLocalTrack.camera();
      if (!mounted || generation != _cameraGeneration || !_cameraEnabled) {
        await track.stop();
        return;
      }
      setState(() {
        _cameraTrack = track;
        _cameraError = null;
      });
    } catch (error) {
      if (!mounted || generation != _cameraGeneration) return;
      setState(() {
        _cameraError = error;
        _cameraEnabled = false;
      });
    }
  }

  Future<void> _closeCamera() async {
    _cameraGeneration++;
    final track = _cameraTrack;
    setState(() => _cameraTrack = null);
    await track?.stop();
  }

  void _toggleCamera() {
    setState(() => _cameraEnabled = !_cameraEnabled);
    unawaited(_cameraEnabled ? _openCamera() : _closeCamera());
  }

  void _join() {
    _handedOver = true;
    final track = _cameraTrack;
    component.onJoin(
      CallConnectOptions(
        camera: track != null
            ? TrackOption.provided(track)
            : TrackOption.disabled(),
        microphone: _microphoneEnabled
            ? TrackOption.enabled()
            : TrackOption.disabled(),
      ),
    );
  }

  @override
  void dispose() {
    _cameraGeneration++;
    if (!_handedOver) unawaited(_cameraTrack?.stop());
    super.dispose();
  }

  @override
  Component build(BuildContext context) {
    final user = component.user;
    final name = user.name.isNotEmpty ? user.name : user.id;
    final track = _cameraTrack;

    return div(
      [
        div(
          [
            h1([Component.text('Ready to join?')], classes: 'sv-lobby__title'),
            p(
              [Component.text(component.call.id)],
              classes: 'sv-lobby__subtitle',
            ),
            div(
              [
                if (track != null)
                  StreamMediaStreamView(
                    key: ValueKey(track.trackId),
                    stream: track.mediaStream,
                    mirror: true,
                  )
                else
                  div(
                    [
                      StreamParticipantAvatar(
                        name: name,
                        seed: user.id,
                        imageUrl: user.image,
                      ),
                    ],
                    classes: 'sv-tile__placeholder',
                  ),
              ],
              classes: 'sv-tile sv-lobby__preview',
            ),
            if (_cameraError case final error?)
              p(
                [Component.text('Could not open the camera: $error')],
                classes: 'sv-lobby__error',
              ),
            div(
              [
                StreamCallControlButton(
                  icon: _microphoneEnabled
                      ? StreamVideoIcons.mic()
                      : StreamVideoIcons.micOff(),
                  label: _microphoneEnabled
                      ? 'Join with microphone muted'
                      : 'Join with microphone on',
                  isDanger: !_microphoneEnabled,
                  onPressed: () =>
                      setState(() => _microphoneEnabled = !_microphoneEnabled),
                ),
                StreamCallControlButton(
                  icon: _cameraEnabled
                      ? StreamVideoIcons.camera()
                      : StreamVideoIcons.cameraOff(),
                  label: _cameraEnabled ? 'Turn camera off' : 'Turn camera on',
                  isDanger: !_cameraEnabled,
                  onPressed: _toggleCamera,
                ),
              ],
              classes: 'sv-controls sv-controls--inline',
            ),
            div(
              [
                if (component.onCancel case final onCancel?)
                  button(
                    [Component.text('Back')],
                    type: ButtonType.button,
                    classes: 'sv-button sv-button--secondary',
                    onClick: onCancel,
                  ),
                button(
                  [Component.text('Join call')],
                  type: ButtonType.button,
                  classes: 'sv-button',
                  onClick: _join,
                ),
              ],
              classes: 'sv-lobby__actions',
            ),
          ],
          classes: 'sv-lobby__card',
        ),
      ],
      classes: 'sv-lobby',
    );
  }
}
