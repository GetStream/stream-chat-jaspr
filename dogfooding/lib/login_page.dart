import 'package:jaspr/dom.dart' hide Filter;
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import 'environment.dart';
import 'random_ids.dart';

/// Picks the user and environment to sign in with.
///
/// Any user id works: the environment's token endpoint mints a development
/// token for it, as in the Flutter dogfooding app.
class LoginPage extends StatefulComponent {
  /// Creates the sign-in page.
  const LoginPage({
    required this.onSignIn,
    this.isConnecting = false,
    this.error,
    super.key,
  });

  /// Called with the user id, an optional name and the environment.
  final void Function(String userId, String? name, AppEnvironment environment)
      onSignIn;

  /// Whether a sign in is in flight.
  final bool isConnecting;

  /// The last sign in error.
  final Object? error;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  String _userId = randomUserId();
  String _name = '';
  AppEnvironment _environment = AppEnvironment.pronto;

  void _submit() {
    final userId = _userId.trim();
    if (userId.isEmpty || component.isConnecting) return;
    final name = _name.trim();
    component.onSignIn(userId, name.isEmpty ? null : name, _environment);
  }

  @override
  Component build(BuildContext context) {
    return div(
      [
        form(
          [
            h1([Component.text('Stream Dogfooding')], classes: 'df-title'),
            p(
              [
                Component.text(
                  'Video and chat on Jaspr. Sign in with any user id; '
                  'the token comes from the environment\'s token service.',
                ),
              ],
              classes: 'df-subtitle',
            ),
            label([
              span([Component.text('User id')]),
              input(
                type: InputType.text,
                value: _userId,
                classes: 'df-input',
                attributes: const {'autocomplete': 'off', 'required': ''},
                onInput: (value) => _userId = value as String,
              ),
            ], classes: 'df-field'),
            label([
              span([Component.text('Display name (optional)')]),
              input(
                type: InputType.text,
                value: _name,
                classes: 'df-input',
                onInput: (value) => _name = value as String,
              ),
            ], classes: 'df-field'),
            label([
              span([Component.text('Environment')]),
              select(
                [
                  for (final env in AppEnvironment.values)
                    option(
                      [Component.text(env.displayName)],
                      value: env.name,
                      selected: env == _environment,
                    ),
                ],
                classes: 'df-input',
                onChange: (values) => _environment = AppEnvironment.values
                    .firstWhere((it) => it.name == values.first),
              ),
            ], classes: 'df-field'),
            button(
              [
                Component.text(
                  component.isConnecting ? 'Signing in…' : 'Sign in',
                ),
              ],
              type: ButtonType.submit,
              disabled: component.isConnecting,
              classes: 'sv-button df-wide',
            ),
            if (component.error case final error?)
              p([Component.text('Could not sign in: $error')],
                  classes: 'df-error'),
          ],
          classes: 'df-card',
          events: {
            'submit': (web.Event event) {
              event.preventDefault();
              _submit();
            },
          },
        ),
      ],
      classes: 'df-page',
    );
  }
}
