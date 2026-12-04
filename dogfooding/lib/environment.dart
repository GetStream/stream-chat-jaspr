import 'dart:convert';

import 'package:http/http.dart' as http;

/// The Stream apps the dogfooding app can sign in to.
///
/// The same environments and token endpoint the Flutter dogfooding app uses:
/// Pronto mints a development token for any user id, for an app whose video
/// and chat share one API key, which is what puts the chat in the call.
enum AppEnvironment {
  /// Stream's internal dogfooding app.
  pronto('Pronto', 'pronto'),

  /// The public demo app.
  demo('Demo', 'demo');

  const AppEnvironment(this.displayName, this.envName);

  /// Shown in the sign-in form.
  final String displayName;

  /// The `environment` the token endpoint expects.
  final String envName;

  /// The chat channel type that carries a call's chat.
  String get callChannelType => 'videocall';

  /// Asks the Pronto token endpoint for a token for [userId].
  Future<TokenResponse> loadToken(String userId) async {
    final uri = Uri.https('pronto.getstream.io', '/api/auth/create-token', {
      'environment': envName,
      'user_id': userId,
    });
    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw StateError(
        'The token endpoint answered ${response.statusCode}: ${response.body}',
      );
    }
    final body = json.decode(response.body) as Map<String, dynamic>;
    return TokenResponse(
      apiKey: body['apiKey'] as String,
      token: body['token'] as String,
    );
  }
}

/// What the token endpoint answers.
class TokenResponse {
  /// Creates a token response.
  const TokenResponse({required this.apiKey, required this.token});

  /// The app's API key, for both video and chat.
  final String apiKey;

  /// A user token for both video and chat.
  final String token;
}
