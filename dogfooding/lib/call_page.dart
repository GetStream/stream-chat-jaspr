import 'dart:async';

import 'package:jaspr/dom.dart' hide Filter;
import 'package:jaspr/jaspr.dart';
import 'package:stream_chat_jaspr/stream_chat_jaspr.dart' as chat;
import 'package:stream_video_jaspr/stream_video_jaspr.dart';
import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web;

import 'session.dart';

enum _Stage { lobby, joining, inCall, failed }

/// The lobby, then the call, with the call's chat in a side panel.
///
/// The chat is the `videocall` channel with the call's id, the same pairing
/// the Flutter dogfooding app uses, so Flutter, iOS, Android, React and this
/// app all see one conversation per call.
class CallPage extends StatefulComponent {
  /// Creates the page for the call [callId].
  const CallPage({
    required this.session,
    required this.callId,
    required this.onExit,
    super.key,
  });

  /// The signed in session.
  final Session session;

  /// The call to join.
  final String callId;

  /// Called when the user leaves or backs out.
  final void Function() onExit;

  @override
  State<CallPage> createState() => _CallPageState();
}

class _CallPageState extends State<CallPage> {
  late final Call _call = component.session.video.makeCall(
    callType: StreamCallType.defaultType(),
    id: component.callId,
  );
  late final chat.Channel _channel = component.session.chat.channel(
    component.session.environment.callChannelType,
    id: component.callId,
  );

  _Stage _stage = _Stage.lobby;
  Object? _error;
  bool _chatOpen = false;
  int _unread = 0;
  StreamSubscription<chat.Event>? _messages;
  StreamSubscription<CallState>? _callEnded;

  @override
  void initState() {
    super.initState();
    _setShareableUrl(component.callId);
  }

  Future<void> _join(CallConnectOptions options) async {
    setState(() => _stage = _Stage.joining);

    // The call must exist before it can be joined; getOrCreate makes the
    // creator the owner, as the Flutter app's home screen does.
    final created = await _call.getOrCreate();
    final joined = created.getErrorOrNull() == null
        ? await _call.join(connectOptions: options)
        : created;

    if (!mounted) return;
    if (joined.getErrorOrNull() case final error?) {
      setState(() {
        _stage = _Stage.failed;
        _error = error.message;
      });
      return;
    }

    setState(() => _stage = _Stage.inCall);
    unawaited(_watchChat());
    // Someone else ending the call for everyone takes us home too.
    _callEnded = _call.state.listen((state) {
      if (state.status.isDisconnected && mounted) _exit();
    });
  }

  Future<void> _watchChat() async {
    try {
      await _channel.watch();
    } catch (error) {
      web.console.warn('Could not open the call chat: $error'.toJS);
      return;
    }
    final me = component.session.user.id;
    _messages = _channel.on(chat.EventType.messageNew).listen((event) {
      if (_chatOpen || event.message?.user?.id == me || !mounted) return;
      setState(() => _unread++);
    });
  }

  void _exit() {
    _setShareableUrl(null);
    component.onExit();
  }

  @override
  void dispose() {
    unawaited(_messages?.cancel());
    unawaited(_callEnded?.cancel());
    // Leaving the page any other way, such as signing out, leaves the call.
    if (!_call.state.value.status.isDisconnected) {
      unawaited(_call.leave());
    }
    unawaited(_channel.stopWatching().then<void>((_) {}, onError: (_) {}));
    super.dispose();
  }

  @override
  Component build(BuildContext context) {
    return switch (_stage) {
      _Stage.lobby => StreamLobbyView(
          call: _call,
          user: component.session.user,
          onJoin: (options) => unawaited(_join(options)),
          onCancel: _exit,
        ),
      _Stage.joining => div(
          [div([Component.text('Joining ${component.callId}…')])],
          classes: 'df-page df-muted',
        ),
      _Stage.failed => div(
          [
            div(
              [
                p([Component.text('Could not join the call: $_error')],
                    classes: 'df-error'),
                button(
                  [Component.text('Back')],
                  type: ButtonType.button,
                  classes: 'sv-button',
                  onClick: _exit,
                ),
              ],
              classes: 'df-card',
            ),
          ],
          classes: 'df-page',
        ),
      _Stage.inCall => StreamCallContent(
          call: _call,
          onLeave: _exit,
          sidePanel: _chatOpen ? _chatPanel() : null,
          controlsTrailing: [
            StreamCallControlButton(
              icon: StreamVideoIcons.chat(),
              label: _chatOpen ? 'Close chat' : 'Open chat',
              isActive: _chatOpen,
              badge: _unread,
              onPressed: () => setState(() {
                _chatOpen = !_chatOpen;
                _unread = 0;
              }),
            ),
          ],
        ),
    };
  }

  Component _chatPanel() {
    return chat.StreamChat(
      client: component.session.chat,
      theme: chat.StreamChatTheme.dark(),
      child: chat.StreamChannel(
        channel: _channel,
        child: div(
          [
            chat.StreamChannelHeader(
              trailing: button(
                [Component.text('Close')],
                type: ButtonType.button,
                classes: 'df-link',
                onClick: () => setState(() => _chatOpen = false),
              ),
            ),
            chat.StreamMessageListView(),
            const chat.StreamTypingIndicator(),
            const chat.StreamMessageInput(enableAttachments: false),
          ],
          classes: 'sc-conversation',
        ),
      ),
    );
  }
}

/// Puts the call id in the address bar while in a call, so the URL can be
/// shared, and takes it out again afterwards.
void _setShareableUrl(String? callId) {
  final url = Uri.parse(web.window.location.href);
  final params = Map<String, String>.of(url.queryParameters);
  if (callId == null) {
    params.remove('call_id');
  } else {
    params['call_id'] = callId;
  }
  final next = url.replace(queryParameters: params.isEmpty ? null : params);
  web.window.history.replaceState(null, '', next.toString());
}
