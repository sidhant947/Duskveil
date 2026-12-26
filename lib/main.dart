import 'package:flame/game.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'game/duskveil_game.dart';
import 'game/pixel_art.dart';
import 'ui/home_screen.dart';
import 'ui/overlays.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const DuskveilApp());
}

class DuskveilApp extends StatelessWidget {
  const DuskveilApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Duskveil',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: CavePalette.bgDeep,
      ),
      home: const HomeScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  final int initialLevelIndex;

  const GameScreen({super.key, this.initialLevelIndex = 0});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final DuskveilGame _game;

  @override
  void initState() {
    super.initState();
    _game = DuskveilGame(initialLevelIndex: widget.initialLevelIndex);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameWidget<DuskveilGame>(
        game: _game,
        overlayBuilderMap: {
          'hud': (_, game) => HudOverlay(game: game),
          'controls': (_, game) => TouchControlsOverlay(game: game),
          'paused': (_, game) => PauseOverlay(game: game),
          'courseClear': (_, game) => CourseClearOverlay(game: game),
          'gameOver': (_, game) => GameOverOverlay(game: game),
        },
      ),
    );
  }
}
