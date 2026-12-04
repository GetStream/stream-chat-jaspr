import 'package:jaspr/dom.dart' hide Filter;
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import 'random_ids.dart';
import 'session.dart';

/// Start a new call or join one by id.
class HomePage extends StatefulComponent {
  /// Creates the home page.
  const HomePage({
    required this.session,
    required this.onJoinCall,
    required this.onSignOut,
    super.key,
  });

  /// The signed in session.
  final Session session;

  /// Called with the call id to open the lobby for.
  final void Function(String callId) onJoinCall;

  /// Called to sign out.
  final void Function() onSignOut;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _callId = '';

  void _join() {
    final id = _callId.trim();
    if (id.isEmpty) return;
    component.onJoinCall(id);
  }

  @override
  Component build(BuildContext context) {
    final user = component.session.user;
    return div(
      [
        div(
          [
            div(
              [
                span(
                  [Component.text('Signed in as ${user.name}')],
                  classes: 'df-muted',
                ),
                span(
                  [Component.text(component.session.environment.displayName)],
                  classes: 'sv-pill',
                ),
                button(
                  [Component.text('Sign out')],
                  type: ButtonType.button,
                  classes: 'df-link',
                  onClick: component.onSignOut,
                ),
              ],
              classes: 'df-userbar',
            ),
            h1([Component.text('Start or join a call')], classes: 'df-title'),
            button(
              [Component.text('Start a new call')],
              type: ButtonType.button,
              classes: 'sv-button df-wide',
              onClick: () => component.onJoinCall(randomCallId()),
            ),
            div([Component.text('or')], classes: 'df-divider'),
            form(
              [
                input(
                  type: InputType.text,
                  value: _callId,
                  classes: 'df-input',
                  attributes: const {
                    'placeholder': 'Call id',
                    'autocomplete': 'off',
                  },
                  onInput: (value) => _callId = value as String,
                ),
                button(
                  [Component.text('Join')],
                  type: ButtonType.submit,
                  classes: 'sv-button sv-button--secondary',
                ),
              ],
              classes: 'df-join',
              events: {
                'submit': (web.Event event) {
                  event.preventDefault();
                  _join();
                },
              },
            ),
          ],
          classes: 'df-card',
        ),
      ],
      classes: 'df-page',
    );
  }
}
