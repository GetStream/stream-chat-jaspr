/// Experimental Jaspr components for Stream Video.
///
/// Layered like the Flutter SDK: the pure-Dart `stream_video` client does the
/// signalling, WebRTC and state, and this package renders it as DOM. The whole
/// `stream_video` surface is re-exported, so one import is enough.
///
/// ```dart
/// import 'package:stream_video_jaspr/stream_video_jaspr.dart';
///
/// final client = StreamVideo(apiKey, user: User(id: 'jane'), userToken: token);
/// final call = client.makeCall(callType: StreamCallType.defaultType(), id: 'demo');
/// await call.getOrCreate();
/// await call.join();
///
/// // ...
/// StreamVideoProvider(
///   client: client,
///   child: StreamCallContent(call: call),
/// )
/// ```
library;

export 'package:stream_video/stream_video.dart';

export 'src/components/stream_call_content.dart';
export 'src/components/stream_call_controls.dart';
export 'src/components/stream_call_participants.dart';
export 'src/components/stream_lobby_view.dart';
export 'src/components/stream_media_stream_view.dart';
export 'src/components/stream_participant_avatar.dart';
export 'src/components/stream_participant_tile.dart';
export 'src/components/stream_video_renderer.dart';
export 'src/core/jaspr_video_platform.dart';
export 'src/core/stream_video_provider.dart';
export 'src/theme/stream_video_styles.dart';
export 'src/theme/stream_video_theme.dart';
export 'src/util/stream_video_icons.dart';
