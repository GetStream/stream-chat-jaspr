import 'dart:async';

import 'package:collection/collection.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:stream_video/stream_video.dart';

import '../util/stream_video_icons.dart';

/// A round control button, the building block of [StreamCallControls].
class StreamCallControlButton extends StatelessComponent {
  /// Creates a control button.
  const StreamCallControlButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.isActive = false,
    this.isDanger = false,
    this.badge,
    super.key,
  });

  /// The glyph.
  final Component icon;

  /// The accessible name and tooltip.
  final String label;

  /// Called on click.
  final void Function() onPressed;

  /// Drawn in the accent colour, as for an open side panel or a share.
  final bool isActive;

  /// Drawn in the danger colour, as for hanging up or a muted device.
  final bool isDanger;

  /// A small count over the button, such as unread messages.
  final int? badge;

  @override
  Component build(BuildContext context) {
    return button(
      [
        icon,
        if (badge case final badge? when badge > 0)
          span([Component.text(badge > 99 ? '99+' : '$badge')],
              classes: 'sv-control__badge'),
      ],
      type: ButtonType.button,
      classes: [
        'sv-control',
        if (isActive) 'sv-control--active',
        if (isDanger) 'sv-control--danger',
      ].join(' '),
      attributes: {'aria-label': label, 'title': label},
      onClick: onPressed,
    );
  }
}

/// Microphone, camera, screen share and hang up, for the local participant.
///
/// The Jaspr counterpart of `StreamCallControls` in `stream_video_flutter`.
/// Buttons the app adds, such as opening a chat, go in [trailing].
class StreamCallControls extends StatelessComponent {
  /// Creates the controls for [call].
  const StreamCallControls({
    required this.call,
    this.onLeave,
    this.trailing = const [],
    super.key,
  });

  /// The call to control.
  final Call call;

  /// Called after the call was left. Without it the controls only leave.
  final void Function()? onLeave;

  /// Extra buttons after the built-in ones, before hang up.
  final List<Component> trailing;

  @override
  Component build(BuildContext context) {
    return StreamBuilder<CallParticipantState?>(
      stream: call.partialState(
        (state) => state.callParticipants.firstWhereOrNull((it) => it.isLocal),
      ),
      initialData: call.state.value.callParticipants
          .firstWhereOrNull((it) => it.isLocal),
      builder: (context, snapshot) {
        final local = snapshot.data;
        final micOn = local?.isAudioEnabled ?? false;
        final cameraOn = local?.isVideoEnabled ?? false;
        final sharing = local?.isScreenShareEnabled ?? false;

        return div(
          [
            StreamCallControlButton(
              icon: micOn ? StreamVideoIcons.mic() : StreamVideoIcons.micOff(),
              label: micOn ? 'Mute microphone' : 'Unmute microphone',
              isDanger: !micOn,
              onPressed: () =>
                  unawaited(call.setMicrophoneEnabled(enabled: !micOn)),
            ),
            StreamCallControlButton(
              icon: cameraOn
                  ? StreamVideoIcons.camera()
                  : StreamVideoIcons.cameraOff(),
              label: cameraOn ? 'Turn camera off' : 'Turn camera on',
              isDanger: !cameraOn,
              onPressed: () =>
                  unawaited(call.setCameraEnabled(enabled: !cameraOn)),
            ),
            StreamCallControlButton(
              icon: StreamVideoIcons.screenShare(),
              label: sharing ? 'Stop presenting' : 'Present your screen',
              isActive: sharing,
              onPressed: () =>
                  unawaited(call.setScreenShareEnabled(enabled: !sharing)),
            ),
            ...trailing,
            StreamCallControlButton(
              icon: StreamVideoIcons.phoneOff(),
              label: 'Leave call',
              isDanger: true,
              onPressed: () => unawaited(_leave()),
            ),
          ],
          classes: 'sv-controls',
        );
      },
    );
  }

  Future<void> _leave() async {
    await call.leave(
      reason: const DisconnectReason.left(initiator: LeaveInitiator.user),
    );
    onLeave?.call();
  }
}
