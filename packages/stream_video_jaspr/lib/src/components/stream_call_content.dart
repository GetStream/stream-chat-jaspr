import 'dart:async';

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:stream_video/stream_video.dart';

import '../util/stream_video_icons.dart';
import 'stream_call_controls.dart';
import 'stream_call_participants.dart';

/// A whole call screen: a header, the participants, the controls, and an
/// optional [sidePanel] such as a chat.
///
/// The Jaspr counterpart of `StreamCallContent` in `stream_video_flutter`. It
/// also shows the two prompts a browser needs: reconnecting, and a click to
/// start audio when the browser blocked autoplay.
class StreamCallContent extends StatelessComponent {
  /// Creates the call screen for [call].
  const StreamCallContent({
    required this.call,
    this.onLeave,
    this.title,
    this.sidePanel,
    this.controlsTrailing = const [],
    super.key,
  });

  /// The joined call.
  final Call call;

  /// Called after the user hung up.
  final void Function()? onLeave;

  /// The header title. Defaults to the call id.
  final String? title;

  /// Shown beside the participants, such as a chat or a participant list.
  final Component? sidePanel;

  /// Extra buttons in the controls bar.
  final List<Component> controlsTrailing;

  @override
  Component build(BuildContext context) {
    return StreamBuilder<CallState>(
      stream: call.state,
      initialData: call.state.value,
      builder: (context, snapshot) {
        final state = snapshot.data ?? call.state.value;
        return div(
          [
            _header(state),
            if (state.status.isReconnecting || state.status.isMigrating)
              div(
                [Component.text('Reconnecting…')],
                classes: 'sv-banner',
              ),
            if (state.isWebAudioPlaybackBlocked)
              button(
                [
                  StreamVideoIcons.speaker(),
                  Component.text(
                    'Your browser paused the call audio. Click to hear it.',
                  ),
                ],
                type: ButtonType.button,
                classes: 'sv-banner sv-banner--action',
                onClick: () => unawaited(
                  PlatformAudioController.instance.resumeWebAudioPlayback(),
                ),
              ),
            div(
              [
                div(
                  [StreamCallParticipants(call: call)],
                  classes: 'sv-call__stage',
                ),
                if (sidePanel case final panel?)
                  div([panel], classes: 'sv-call__side'),
              ],
              classes: 'sv-call__body',
            ),
            StreamCallControls(
              call: call,
              onLeave: onLeave,
              trailing: controlsTrailing,
            ),
          ],
          classes: 'sv-call',
        );
      },
    );
  }

  Component _header(CallState state) {
    return div(
      [
        div(
          [
            span([Component.text(title ?? state.callId)],
                classes: 'sv-call__title'),
            StreamBuilder<Duration>(
              stream: call.callDurationStream,
              builder: (context, snapshot) => span(
                [Component.text(_formatDuration(snapshot.data))],
                classes: 'sv-call__duration',
              ),
            ),
          ],
          classes: 'sv-call__heading',
        ),
        div(
          [
            if (state.isRecording)
              span([Component.text('Recording')], classes: 'sv-pill sv-pill--rec'),
            span(
              [
                StreamVideoIcons.people(),
                Component.text('${state.callParticipants.length}'),
              ],
              classes: 'sv-pill',
            ),
          ],
          classes: 'sv-call__meta',
        ),
      ],
      classes: 'sv-call__header',
    );
  }

  static String _formatDuration(Duration? duration) {
    if (duration == null) return '';
    String two(int n) => n.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final minutes = two(duration.inMinutes.remainder(60));
    final seconds = two(duration.inSeconds.remainder(60));
    return hours > 0 ? '$hours:$minutes:$seconds' : '$minutes:$seconds';
  }
}
