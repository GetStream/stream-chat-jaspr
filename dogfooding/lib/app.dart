import 'dart:async';

import 'package:jaspr/dom.dart' hide Filter;
import 'package:jaspr/jaspr.dart';
import 'package:stream_video_jaspr/stream_video_jaspr.dart';
import 'package:universal_web/web.dart' as web;

import 'app_styles.dart';
import 'call_page.dart';
import 'environment.dart';
import 'home_page.dart';
import 'login_page.dart';
import 'session.dart';

/// Root of the dogfooding app: sign in, then home, then a call.
///
/// A `?call_id=` in the URL opens that call's lobby straight after sign in,
/// so a call can be shared as a link.
class App extends StatefulComponent {
  /// Creates the app.
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  Session? _session;
  bool _isConnecting = false;
  Object? _error;
  String? _callId = _callIdFromUrl();

  @override
  void initState() {
    super.initState();
    if (Session.remembered case final remembered?) {
      unawaited(
        _signIn(remembered.userId, remembered.name, remembered.environment),
      );
    }
  }

  static String? _callIdFromUrl() {
    final id = Uri.parse(web.window.location.href).queryParameters['call_id'];
    return (id == null || id.isEmpty) ? null : id;
  }

  Future<void> _signIn(
    String userId,
    String? name,
    AppEnvironment environment,
  ) async {
    if (_isConnecting) return;
    setState(() {
      _isConnecting = true;
      _error = null;
    });
    try {
      final session = await Session.connect(
        userId: userId,
        name: name,
        environment: environment,
      );
      if (!mounted) return;
      setState(() {
        _session = session;
        _isConnecting = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _isConnecting = false;
      });
    }
  }

  Future<void> _signOut() async {
    final session = _session;
    setState(() {
      _session = null;
      _callId = null;
    });
    await session?.close();
  }

  @override
  Component build(BuildContext context) {
    final session = _session;
    final callId = _callId;

    final Component page;
    if (session == null) {
      page = LoginPage(
        isConnecting: _isConnecting,
        error: _error,
        onSignIn: (userId, name, environment) =>
            unawaited(_signIn(userId, name, environment)),
      );
    } else if (callId == null) {
      page = HomePage(
        session: session,
        onJoinCall: (id) => setState(() => _callId = id),
        onSignOut: () => unawaited(_signOut()),
      );
    } else {
      page = CallPage(
        key: ValueKey(callId),
        session: session,
        callId: callId,
        onExit: () => setState(() => _callId = null),
      );
    }

    // The video theme and stylesheet apply to every page, including the
    // sign-in page, which has no client yet.
    return div(
      [
        Style(styles: streamVideoStyles),
        Style(styles: appStyles),
        if (session != null)
          StreamVideoProvider(
            client: session.video,
            injectStyles: false,
            child: page,
          )
        else
          page,
      ],
      classes: 'sv-root',
      styles: Styles(raw: StreamVideoTheme.dark().cssVariables),
    );
  }
}
