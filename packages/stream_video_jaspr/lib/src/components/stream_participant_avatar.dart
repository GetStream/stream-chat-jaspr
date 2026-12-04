import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

/// A round avatar with initials, and the user's photo over them when there is
/// one. Shown in a tile while there is no video.
class StreamParticipantAvatar extends StatelessComponent {
  /// Creates an avatar.
  const StreamParticipantAvatar({
    required this.name,
    required this.seed,
    this.imageUrl,
    super.key,
  });

  /// The name to take initials from.
  final String name;

  /// Picks the background colour, so a user keeps theirs across sessions.
  final String seed;

  /// The user's photo.
  final String? imageUrl;

  static const _palette = [
    '#005fff', '#7a5af8', '#e04f9a', '#f97316', //
    '#0e9f6e', '#0891b2', '#ca8a04', '#64748b',
  ];

  /// Up to two initials from [name].
  static String initialsOf(String name) {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final letters = words.take(2).map((w) => w.characters.first.toUpperCase());
    final initials = letters.join();
    return initials.isEmpty ? '?' : initials;
  }

  @override
  Component build(BuildContext context) {
    final color = _palette[seed.hashCode.abs() % _palette.length];
    return div(
      [
        span([Component.text(initialsOf(name))]),
        if (imageUrl case final url? when url.isNotEmpty)
          img(src: url, alt: '', classes: 'sv-avatar__image'),
      ],
      classes: 'sv-avatar',
      styles: Styles(raw: {'background': color}),
    );
  }
}

extension on String {
  _Characters get characters => _Characters(this);
}

/// The first user-perceived character, close enough for initials without
/// pulling in `package:characters`.
extension type _Characters(String value) {
  String get first => String.fromCharCode(value.runes.first);
}
