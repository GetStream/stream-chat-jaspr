# Stream Video for Jaspr (proof of concept)

Video call components for [Jaspr](https://jaspr.site), built on the pure-Dart
`stream_video` client from
[stream-video-flutter](https://github.com/GetStream/stream-video-flutter).

> **Status: proof of concept.** Not published. It depends on
> [GetStream/stream-video-flutter#1782](https://github.com/GetStream/stream-video-flutter/pull/1782),
> which removes Flutter from `stream_video`, pinned to that pull request's head
> commit `0cfaee72c8d38257146ffd6964c3cb1e396a7702`.

## How it fits together

| Flutter SDK | Here |
| --- | --- |
| `stream_video` | Reused unmodified, from the pinned commit |
| `stream_video_flutter` platform services | `JasprVideoPlatform` (screen size, browser info, online/offline) |
| `StreamVideoRenderer` + `VisibilityDetector` | `StreamVideoRenderer` with `IntersectionObserver` and `ResizeObserver` |
| `StreamCallParticipant` | `StreamParticipantTile` |
| `StreamCallParticipants` | `StreamCallParticipants` (grid, or spotlight while presenting) |
| `StreamCallControls` | `StreamCallControls` |
| `StreamCallContent` | `StreamCallContent` |
| `StreamLobbyView` | `StreamLobbyView` (no device pickers) |

On web, `stream_video` already uses the browser WebRTC engine from
`stream_dart_webrtc` by default, and plays remote audio itself. The components
only attach a track's `MediaStream` to a `<video>` element and report what is
on screen, so the call subscribes to the right tracks at the right size.

`stream_dart_webrtc` and `stream_webrtc_interface` are not on pub.dev yet, so
they come from the same commit through `dependency_overrides`. An app that
depends on this package has to repeat those overrides; see
`dogfooding/pubspec.yaml`.

## Scope

In: join from a lobby with a camera preview, a participant grid with speaking
indicators and mute state, screen share with a spotlight layout, mic, camera
and screen share toggles, hang up, the reconnecting banner, and a prompt when
the browser blocks audio autoplay.

Not yet: device selection, ringing and incoming calls, livestream and audio
rooms, reactions, recording controls, call stats, pinning, theming beyond the
CSS tokens, tests.

## Usage

```dart
import 'package:stream_video_jaspr/stream_video_jaspr.dart';

JasprVideoPlatform.ensureRegistered();
final client = StreamVideo(apiKey, user: User(id: 'jane'), userToken: token);
await client.connect();

final call = client.makeCall(callType: StreamCallType.defaultType(), id: 'demo');
await call.getOrCreate();
await call.join();

// ...
StreamVideoProvider(
  client: client,
  child: StreamCallContent(call: call),
)
```
