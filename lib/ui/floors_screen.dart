import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../game/level_data.dart';
import '../game/pixel_art.dart';
import '../main.dart';

class FloorsScreen extends StatefulWidget {
  const FloorsScreen({super.key});

  @override
  State<FloorsScreen> createState() => _FloorsScreenState();
}

class _FloorsScreenState extends State<FloorsScreen> {
  int _highestUnlocked = 1;
  int _currentFloor = 1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final current = prefs.getInt('duskveil_current_floor') ?? 1;
    final best = prefs.getInt('duskveil_best_floor') ?? 1;
    setState(() {
      _currentFloor = math.max(1, current);
      _highestUnlocked = math.max(1, math.max(current, best));
    });
  }

  void _startFloor(int floor) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(initialLevelIndex: floor - 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.sizeOf(context).height;
    final titleSize = (h * 0.068).clamp(16.0, 26.0);
    final totalCount = _highestUnlocked + 4;

    return Scaffold(
      backgroundColor: CavePalette.bgDeep,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Row(
                children: [
                  _PixelBackButton(onTap: () => Navigator.of(context).pop()),
                  const SizedBox(width: 16),
                  Text(
                    'FLOORS',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: titleSize,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3.0,
                      color: CavePalette.goldLight,
                      shadows: const [
                        Shadow(
                          color: CavePalette.black,
                          offset: Offset(2, 3),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(24, 10, 24, 20),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 126,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.25,
                ),
                itemCount: totalCount,
                itemBuilder: (_, index) {
                  final floor = index + 1;
                  final unlocked = floor <= _highestUnlocked;
                  final isCurrent = floor == _currentFloor;
                  return _FloorTile(
                    floor: floor,
                    unlocked: unlocked,
                    isCurrent: isCurrent,
                    onTap: unlocked ? () => _startFloor(floor) : null,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PixelBackButton extends StatefulWidget {
  final VoidCallback onTap;

  const _PixelBackButton({required this.onTap});

  @override
  State<_PixelBackButton> createState() => _PixelBackButtonState();
}

class _PixelBackButtonState extends State<_PixelBackButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: Transform.translate(
        offset: Offset(0, _pressed ? 2 : 0),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: _pressed ? CavePalette.stoneDark : CavePalette.bgMid,
            border: Border.all(
              color: _pressed ? CavePalette.goldLight : CavePalette.stoneLight,
              width: 2,
            ),
          ),
          child: const Text(
            '< BACK',
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 12,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.8,
              color: CavePalette.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _FloorTile extends StatelessWidget {
  final int floor;
  final bool unlocked;
  final bool isCurrent;
  final VoidCallback? onTap;

  const _FloorTile({
    required this.floor,
    required this.unlocked,
    required this.isCurrent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final diff = FloorDifficulty.forFloor(floor);
    final borderColor = !unlocked
        ? CavePalette.stoneDark
        : isCurrent
            ? CavePalette.goldMid
            : CavePalette.mossMid;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: CavePalette.black,
          border: Border.all(
            color: borderColor,
            width: isCurrent ? 2.5 : 2,
          ),
        ),
        padding: const EdgeInsets.all(2),
        child: Container(
          color: unlocked ? CavePalette.bgMid : CavePalette.bgDeep,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                floor.toString().padLeft(2, '0'),
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2.0,
                  color: !unlocked
                      ? CavePalette.stoneMid
                      : isCurrent
                          ? CavePalette.goldLight
                          : CavePalette.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                !unlocked
                    ? 'LOCKED'
                    : diff.isGuardianFloor
                        ? 'BOSS'
                        : diff.zoneName.split(' ').first,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.3,
                  color: !unlocked
                      ? CavePalette.stoneDark
                      : diff.isGuardianFloor
                          ? CavePalette.flameOrange
                          : CavePalette.mossLight,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
