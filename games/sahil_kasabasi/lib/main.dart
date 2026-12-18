import 'package:flutter/material.dart';

import 'config/texts.dart';
import 'state/game_state.dart';
import 'ui/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = GameState();
  await state.load();
  runApp(SahilKasabasiApp(state: state));
}

class SahilKasabasiApp extends StatelessWidget {
  const SahilKasabasiApp({super.key, required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: Texts.appTitle,
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(useMaterial3: true),
    home: HomeScreen(state: state),
  );
}
