import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

/// The line icons used by the call components.
///
/// Inline SVG on a 24 unit grid that strokes in `currentColor`, the same
/// approach as `StreamIcons` in `stream_chat_jaspr`, so both packages size and
/// colour icons through `font-size` and `color`. Kept separate so it can move
/// to a shared package later without touching the components.
abstract final class StreamVideoIcons {
  static Component _icon(List<String> paths) {
    return svg(
      [
        for (final d in paths)
          path(
            [],
            d: d,
            fill: const Color('none'),
            stroke: Color.currentColor,
            strokeWidth: '2',
            attributes: const {
              'stroke-linecap': 'round',
              'stroke-linejoin': 'round',
            },
          ),
      ],
      viewBox: '0 0 24 24',
      classes: 'sv-icon',
      attributes: const {'aria-hidden': 'true', 'focusable': 'false'},
    );
  }

  /// Microphone on.
  static Component mic() => _icon([
        'M12 2a3 3 0 0 0-3 3v7a3 3 0 0 0 6 0V5a3 3 0 0 0-3-3z',
        'M19 10v2a7 7 0 0 1-14 0v-2M12 19v3',
      ]);

  /// Microphone off.
  static Component micOff() => _icon([
        'M2 2l20 20',
        'M15 9.34V5a3 3 0 0 0-5.68-1.33M9 9v3a3 3 0 0 0 5.12 2.12',
        'M17 16.95A7 7 0 0 1 5 12v-2m14 0v2a7 7 0 0 1-.11 1.23M12 19v3',
      ]);

  /// Camera on.
  static Component camera() => _icon([
        'M23 7l-7 5 7 5V7z',
        'M14 5H3a2 2 0 0 0-2 2v10a2 2 0 0 0 2 2h11a2 2 0 0 0 2-2V7a2 2 0 0 0-2-2z',
      ]);

  /// Camera off.
  static Component cameraOff() => _icon([
        'M2 2l20 20',
        'M16 16v1a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2V7a2 2 0 0 1 2-2h2',
        'M9.66 5H14a2 2 0 0 1 2 2v3.34l1 1L23 7v10',
      ]);

  /// Screen share.
  static Component screenShare() => _icon([
        'M3 4h18a1 1 0 0 1 1 1v11a1 1 0 0 1-1 1H3a1 1 0 0 1-1-1V5a1 1 0 0 1 1-1z',
        'M8 21h8M12 17v4M9 10l3-3 3 3M12 7v6',
      ]);

  /// Hang up.
  static Component phoneOff() => _icon([
        'M10.68 13.31a16 16 0 0 0 3.41 2.6l1.27-1.27a2 2 0 0 1 2.11-.45 '
            '12.84 12.84 0 0 0 2.81.7 2 2 0 0 1 1.72 2v3a2 2 0 0 1-2.18 2 '
            '19.79 19.79 0 0 1-8.63-3.07 19.42 19.42 0 0 1-3.33-2.67m-2.67-3.34'
            'a19.79 19.79 0 0 1-3.07-8.63A2 2 0 0 1 4.11 2h3a2 2 0 0 1 2 1.72 '
            '12.84 12.84 0 0 0 .7 2.81 2 2 0 0 1-.45 2.11L8.09 9.91',
        'M23 1L1 23',
      ]);

  /// Chat bubble.
  static Component chat() => _icon([
        'M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z',
      ]);

  /// People.
  static Component people() => _icon([
        'M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2',
        'M9 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8z',
        'M23 21v-2a4 4 0 0 0-3-3.87M16 3.13a4 4 0 0 1 0 7.75',
      ]);

  /// Speaker, used for the blocked audio prompt.
  static Component speaker() => _icon([
        'M11 5L6 9H2v6h4l5 4V5z',
        'M19.07 4.93a10 10 0 0 1 0 14.14M15.54 8.46a5 5 0 0 1 0 7.07',
      ]);
}
