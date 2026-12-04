import 'package:collection/collection.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:stream_video/stream_video.dart';

import 'stream_participant_tile.dart';

/// Lays out everyone in [call].
///
/// A grid that grows with the number of participants. While somebody shares
/// their screen, the share takes the stage and the cameras move to a strip
/// beside it, the Flutter SDK's spotlight layout.
///
/// Listens to [Call.participantsStream], which is throttled for large calls,
/// as the Flutter SDK recommends for anything that renders the list.
class StreamCallParticipants extends StatelessComponent {
  /// Creates the participant layout for [call].
  const StreamCallParticipants({required this.call, super.key});

  /// The call to show.
  final Call call;

  @override
  Component build(BuildContext context) {
    return StreamBuilder<List<CallParticipantState>>(
      stream: call.participantsStream,
      initialData: call.state.value.callParticipants,
      builder: (context, snapshot) {
        final participants = (snapshot.data ?? const [])
            .sorted(CallParticipantSortingPresets.regular);
        final presenter =
            participants.firstWhereOrNull((it) => it.isScreenShareEnabled);

        if (presenter != null) {
          return div(
            [
              div(
                [
                  StreamParticipantTile(
                    key: ValueKey('${presenter.uniqueParticipantKey}-share'),
                    call: call,
                    participant: presenter,
                    trackType: SfuTrackType.screenShare,
                  ),
                ],
                classes: 'sv-spotlight__stage',
              ),
              div(
                [for (final it in participants) _tile(it)],
                classes: 'sv-spotlight__strip',
              ),
            ],
            classes: 'sv-spotlight',
          );
        }

        return div(
          [for (final it in participants) _tile(it)],
          classes: 'sv-grid',
          styles: Styles(raw: _gridTemplate(participants.length)),
        );
      },
    );
  }

  Component _tile(CallParticipantState participant) {
    return StreamParticipantTile(
      key: ValueKey(participant.uniqueParticipantKey),
      call: call,
      participant: participant,
    );
  }

  /// Columns and rows for [count] tiles: the smallest near-square grid.
  static Map<String, String> _gridTemplate(int count) {
    var columns = 1;
    while (columns * columns < count) {
      columns++;
    }
    final rows = count == 0 ? 1 : (count / columns).ceil();
    return {
      '--sv-grid-columns': '$columns',
      '--sv-grid-rows': '$rows',
    };
  }
}
