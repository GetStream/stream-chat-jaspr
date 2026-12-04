import 'package:jaspr/client.dart';
import 'package:stream_jaspr_dogfooding/app.dart';

void main() {
  // No generated options: like the chat example, this app uses no
  // jaspr_builder codegen, so there is nothing to register.
  Jaspr.initializeApp();
  runApp(const App());
}
