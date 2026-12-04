# Dogfooding app (Jaspr)

Video calls with an in-call chat, built from `stream_video_jaspr` and
`stream_chat_jaspr`. Modelled on the dogfooding app in stream-video-flutter,
with a smaller scope.

- Sign in with any user id. The token comes from the Pronto token service, the
  same one the Flutter app uses, and works for both video and chat.
- Start a new call or join one by id. The URL gets a `?call_id=` while in a
  call, so the link can be shared, including with the Flutter, iOS, Android and
  React dogfooding apps on the same environment.
- The lobby previews the camera, then the call shows the participants, the
  controls and a chat panel on the `videocall` channel with the call's id.

```bash
dart pub get
dart run tool/dev.dart                # http://localhost:8080, rebuilds on change
dart run tool/dev.dart --release      # optimised build
```

Camera and microphone need a secure context: `localhost` works, another device
on the network needs HTTPS.
