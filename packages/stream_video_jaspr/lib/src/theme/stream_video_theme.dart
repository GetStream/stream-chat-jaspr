/// Design tokens for the video components.
///
/// Like `StreamChatTheme` in `stream_chat_jaspr`, the tokens are emitted as CSS
/// custom properties on the provider's root element, and the stylesheet in
/// `stream_video_styles.dart` reads every colour through them. Switching theme
/// changes one `style` attribute rather than rebuilding the call.
///
/// A call is dark in both themes, as in the Flutter SDK: video reads best on a
/// dark surround. The light theme only changes the chrome around it.
class StreamVideoTheme {
  /// Creates a theme from explicit tokens.
  const StreamVideoTheme({
    required this.primary,
    required this.onPrimary,
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.speaking,
    required this.danger,
    required this.onDanger,
    this.fontFamily =
        "-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif",
    this.borderRadius = '12px',
  });

  /// The default dark call theme.
  factory StreamVideoTheme.dark() => const StreamVideoTheme(
        primary: '#005fff',
        onPrimary: '#ffffff',
        background: '#000000',
        surface: '#101213',
        surfaceRaised: '#1c1e22',
        border: '#272a30',
        textPrimary: '#ffffff',
        textSecondary: '#a3a8ad',
        speaking: '#20e070',
        danger: '#dc433b',
        onDanger: '#ffffff',
      );

  /// A lighter surround for apps with a light theme. Tiles stay dark.
  factory StreamVideoTheme.light() => const StreamVideoTheme(
        primary: '#005fff',
        onPrimary: '#ffffff',
        background: '#f5f6f7',
        surface: '#1c1e22',
        surfaceRaised: '#ffffff',
        border: '#dbdde1',
        textPrimary: '#000000',
        textSecondary: '#72767e',
        speaking: '#20e070',
        danger: '#dc433b',
        onDanger: '#ffffff',
      );

  /// Accent colour: active controls and links.
  final String primary;

  /// Text and icons on [primary].
  final String onPrimary;

  /// Behind the call.
  final String background;

  /// Participant tiles.
  final String surface;

  /// Control buttons and panels.
  final String surfaceRaised;

  /// Hairlines.
  final String border;

  /// Main text.
  final String textPrimary;

  /// Secondary text.
  final String textSecondary;

  /// The ring around whoever is speaking.
  final String speaking;

  /// Leaving the call, and muted indicators.
  final String danger;

  /// Text and icons on [danger].
  final String onDanger;

  /// The font stack.
  final String fontFamily;

  /// Corner radius of tiles and panels.
  final String borderRadius;

  /// The tokens as CSS custom properties.
  Map<String, String> get cssVariables => {
        '--sv-primary': primary,
        '--sv-on-primary': onPrimary,
        '--sv-background': background,
        '--sv-surface': surface,
        '--sv-surface-raised': surfaceRaised,
        '--sv-border': border,
        '--sv-text-primary': textPrimary,
        '--sv-text-secondary': textSecondary,
        '--sv-speaking': speaking,
        '--sv-danger': danger,
        '--sv-on-danger': onDanger,
        '--sv-font-family': fontFamily,
        '--sv-radius': borderRadius,
      };
}
