import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:stream_video/stream_video.dart';

import '../util/stream_video_icons.dart';
import 'stream_media_stream_view.dart';
import 'stream_participant_avatar.dart';
import 'stream_video_renderer.dart';

/// One participant: their video, or their avatar, with their name and
/// microphone state, and a ring while they speak.
///
/// The Jaspr counterpart of `StreamCallParticipant` in `stream_video_flutter`.
class StreamParticipantTile extends StatelessComponent {
  /// Creates a tile for [participant].
  const StreamParticipantTile({
    required this.call,
    required this.participant,
    this.trackType,
    this.fit = StreamVideoFit.cover,
    super.key,
  });

  /// The call the participant is in.
  final Call call;

  /// Who to draw.
  final CallParticipantState participant;

  /// Which video track to draw. Defaults to the camera.
  final SfuTrackTypeVideo? trackType;

  /// How the video fills the tile.
  final StreamVideoFit fit;

  @override
  Component build(BuildContext context) {
    final trackType = this.trackType ?? SfuTrackType.video;
    final isScreenShare = trackType.isScreenShare;
    final name = participant.name.isNotEmpty
        ? participant.name
        : participant.userId;
    final label = participant.isLocal ? '$name (You)' : name;

    return div(
      [
        StreamVideoRenderer(
          // Keyed so moving between layouts keeps one renderer per track.
          key: ValueKey('${participant.uniqueParticipantKey}-$trackType'),
          call: call,
          participant: participant,
          trackType: trackType,
          fit: isScreenShare ? StreamVideoFit.contain : fit,
          persistWhenHidden: isScreenShare,
          placeholder: div(
            [
              StreamParticipantAvatar(
                name: name,
                seed: participant.userId,
                imageUrl: participant.image,
              ),
            ],
            classes: 'sv-tile__placeholder',
          ),
        ),
        div(
          [
            if (isScreenShare)
              StreamVideoIcons.screenShare()
            else if (!participant.isAudioEnabled)
              span([StreamVideoIcons.micOff()], classes: 'sv-tile__muted'),
            span(
              [Component.text(isScreenShare ? '$label is presenting' : label)],
              classes: 'sv-tile__name',
            ),
          ],
          classes: 'sv-tile__label',
        ),
      ],
      classes: [
        'sv-tile',
        if (participant.isSpeaking && !isScreenShare) 'sv-tile--speaking',
      ].join(' '),
    );
  }
}
