import 'package:material_ui/material_ui.dart';
import '../game/duskveil_game.dart';
import '../game/level_data.dart';
import '../game/pixel_art.dart';
import '../game/sfx.dart';

TextStyle _pixelStyle({
  double size = 14,
  Color color = CavePalette.white,
  List<Shadow>? shadows,
}) {
  return TextStyle(
    fontFamily: 'monospace',
    fontSize: size,
    fontWeight: FontWeight.w900,
    letterSpacing: 1.5,
    color: color,
    height: 1.1,
    shadows: shadows ??
        const [
          Shadow(color: CavePalette.black, offset: Offset(2, 2)),
        ],
  );
}

class _PixelFrame extends StatelessWidget {
  final Widget child;
  final Color borderColor;

  const _PixelFrame({
    required this.child,
    this.borderColor = CavePalette.goldMid,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: CavePalette.black,
        border: Border.all(color: borderColor, width: 3),
      ),
      padding: const EdgeInsets.all(2),
      child: Container(
        color: const Color(0xE6141013),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: child,
      ),
    );
  }
}

class HudOverlay extends StatelessWidget {
  final DuskveilGame game;

  const HudOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.sizeOf(context).height;
    final fontSize = (h * 0.045).clamp(11.0, 18.0);

    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ValueListenableBuilder<int>(
                    valueListenable: game.scoreNotifier,
                    builder: (_, score, _) {
                      return Text(
                        '${score.toString().padLeft(5, '0')} G',
                        style: _pixelStyle(
                          size: fontSize,
                          color: CavePalette.goldMid,
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 14),
                  ValueListenableBuilder<int>(
                    valueListenable: game.timeNotifier,
                    builder: (_, sec, _) {
                      final mm = (sec ~/ 60).toString().padLeft(2, '0');
                      final ss = (sec % 60).toString().padLeft(2, '0');
                      return Text(
                        '$mm:$ss',
                        style: _pixelStyle(
                          size: fontSize,
                          color: CavePalette.stoneLight,
                        ),
                      );
                    },
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ValueListenableBuilder<bool>(
                    valueListenable: game.shieldNotifier,
                    builder: (_, hasShield, _) {
                      if (!hasShield) return const SizedBox.shrink();
                      return Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0x443CE6D6),
                          border: Border.all(
                            color: CavePalette.gemMid,
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          'AEGIS',
                          style: _pixelStyle(
                            size: (fontSize * 0.78).clamp(9.0, 13.0),
                            color: CavePalette.gemLight,
                          ),
                        ),
                      );
                    },
                  ),
                  ValueListenableBuilder<bool>(
                    valueListenable: game.keyNotifier,
                    builder: (_, hasKey, _) {
                      return Container(
                        margin: const EdgeInsets.only(right: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: hasKey
                              ? const Color(0x44FFC825)
                              : const Color(0x66141013),
                          border: Border.all(
                            color: hasKey
                                ? CavePalette.goldMid
                                : CavePalette.stoneDark,
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          'KEY',
                          style: _pixelStyle(
                            size: (fontSize * 0.78).clamp(9.0, 13.0),
                            color: hasKey
                                ? CavePalette.goldLight
                                : CavePalette.stoneMid,
                          ),
                        ),
                      );
                    },
                  ),
                  ValueListenableBuilder<int>(
                    valueListenable: game.floorNotifier,
                    builder: (_, floor, _) {
                      final isBoss = floor % 5 == 0;
                      final mutator = game.currentDifficulty.mutator;
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (game.clearStreak >= 2)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: Text(
                                '${game.clearStreak}x',
                                style: _pixelStyle(
                                  size: fontSize,
                                  color: CavePalette.gemLight,
                                ),
                              ),
                            ),
                          if (mutator != FloorMutator.none)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: Text(
                                mutator.shortTag,
                                style: _pixelStyle(
                                  size: (fontSize * 0.8).clamp(9.0, 14.0),
                                  color: CavePalette.goldLight,
                                ),
                              ),
                            ),
                          Text(
                            isBoss
                                ? 'FL ${floor.toString().padLeft(2, '0')} BOSS'
                                : 'FL ${floor.toString().padLeft(2, '0')}',
                            style: _pixelStyle(
                              size: fontSize,
                              color: isBoss
                                  ? CavePalette.flameOrange
                                  : CavePalette.mossLight,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: game.togglePause,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0x88141013),
                        border: Border.all(
                          color: CavePalette.stoneMid,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        '||',
                        style: _pixelStyle(
                          size: (fontSize * 0.8).clamp(9.0, 14.0),
                          color: CavePalette.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TouchControlsOverlay extends StatelessWidget {
  final DuskveilGame game;

  const TouchControlsOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.sizeOf(context).height;
    final moveSize = (h * 0.21).clamp(60.0, 82.0);
    final actSize = (h * 0.18).clamp(54.0, 74.0);

    return SafeArea(
      child: Stack(
        children: [
          Positioned.fill(
            child: Row(
              children: [
                const Expanded(child: SizedBox.expand()),
                Expanded(
                  child: Listener(
                    behavior: HitTestBehavior.translucent,
                    onPointerDown: (_) => game.hero?.pressJump(),
                    onPointerUp: (_) => game.hero?.releaseJump(),
                    onPointerCancel: (_) => game.hero?.releaseJump(),
                    child: const SizedBox.expand(),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 16,
            bottom: 14,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _TouchPadButton(
                  label: '<',
                  width: moveSize,
                  height: moveSize,
                  onDown: () => game.hero?.setTouchMove(-1),
                  onUp: () => game.hero?.setTouchMove(0),
                ),
                const SizedBox(width: 10),
                _TouchPadButton(
                  label: '>',
                  width: moveSize,
                  height: moveSize,
                  onDown: () => game.hero?.setTouchMove(1),
                  onUp: () => game.hero?.setTouchMove(0),
                ),
              ],
            ),
          ),
          Positioned(
            right: 16,
            bottom: 14,
            child: _TouchPadButton(
              label: 'ACT',
              width: actSize,
              height: actSize,
              accent: CavePalette.goldDark,
              onDown: () => game.hero?.pressAction(),
              onUp: () {},
            ),
          ),
        ],
      ),
    );
  }
}

class _TouchPadButton extends StatefulWidget {
  final String label;
  final double width;
  final double height;
  final Color accent;
  final VoidCallback onDown;
  final VoidCallback onUp;

  const _TouchPadButton({
    required this.label,
    required this.width,
    required this.height,
    required this.onDown,
    required this.onUp,
    this.accent = CavePalette.stoneMid,
  });

  @override
  State<_TouchPadButton> createState() => _TouchPadButtonState();
}

class _TouchPadButtonState extends State<_TouchPadButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
    if (value) {
      widget.onDown();
    } else {
      widget.onUp();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: Container(
        width: widget.width,
        height: widget.height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _pressed
              ? widget.accent.withValues(alpha: 0.85)
              : const Color(0xAA211A24),
          border: Border.all(
            color: _pressed ? CavePalette.white : CavePalette.stoneLight,
            width: 2,
          ),
        ),
        child: Text(
          widget.label,
          style: _pixelStyle(
            size: (widget.height * 0.28).clamp(11.0, 16.0),
            color: CavePalette.white,
          ),
        ),
      ),
    );
  }
}

class PauseOverlay extends StatefulWidget {
  final DuskveilGame game;

  const PauseOverlay({super.key, required this.game});

  @override
  State<PauseOverlay> createState() => _PauseOverlayState();
}

class _PauseOverlayState extends State<PauseOverlay> {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xBB141013),
      alignment: Alignment.center,
      child: _PixelFrame(
        borderColor: CavePalette.stoneLight,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'PAUSED',
              style: _pixelStyle(size: 24, color: CavePalette.white),
            ),
            const SizedBox(height: 8),
            Text(
              '${widget.game.currentLevel.code} - ${widget.game.currentLevel.name}',
              style: _pixelStyle(size: 12, color: CavePalette.mossLight),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _RetroButton(
                  label: 'RESUME',
                  color: CavePalette.mossMid,
                  onTap: widget.game.togglePause,
                ),
                const SizedBox(width: 10),
                _RetroButton(
                  label: RetroSfx.muted ? 'SFX: OFF' : 'SFX: ON',
                  color: CavePalette.stoneMid,
                  onTap: () => setState(() => RetroSfx.muted = !RetroSfx.muted),
                ),
                const SizedBox(width: 10),
                _RetroButton(
                  label: 'HOME',
                  color: CavePalette.stoneDark,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class CourseClearOverlay extends StatelessWidget {
  final DuskveilGame game;

  const CourseClearOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    final treasureScore = game.score - game.lastTimeBonus;

    return Container(
      color: const Color(0xAA141013),
      alignment: Alignment.center,
      child: _PixelFrame(
        borderColor: CavePalette.mossLight,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'FLOOR CLEAR!',
              style: _pixelStyle(size: 24, color: CavePalette.goldMid),
            ),
            const SizedBox(height: 6),
            Text(
              '${game.currentLevel.code} - ${game.currentLevel.name}',
              style: _pixelStyle(size: 12, color: CavePalette.mossLight),
            ),
            const SizedBox(height: 10),
            Text(
              'RANK ${game.lastRank}   STREAK ${game.clearStreak}',
              style: _pixelStyle(
                size: 16,
                color: game.lastRank == 'S'
                    ? CavePalette.gemLight
                    : CavePalette.goldLight,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'TREASURE  $treasureScore',
              style: _pixelStyle(size: 14, color: CavePalette.white),
            ),
            const SizedBox(height: 6),
            Text(
              'TIME BONUS  +${game.lastTimeBonus}',
              style: _pixelStyle(size: 14, color: CavePalette.gemMid),
            ),
            const SizedBox(height: 6),
            Text(
              'TOTAL GOLD  ${game.score}',
              style: _pixelStyle(size: 16, color: CavePalette.goldLight),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _RetroButton(
                  label: 'NEXT FLOOR',
                  color: CavePalette.mossMid,
                  onTap: game.nextFloor,
                ),
                const SizedBox(width: 10),
                _RetroButton(
                  label: 'HOME',
                  color: CavePalette.stoneDark,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class GameOverOverlay extends StatelessWidget {
  final DuskveilGame game;

  const GameOverOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xBB141013),
      alignment: Alignment.center,
      child: _PixelFrame(
        borderColor: CavePalette.rubyMid,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'GAME OVER',
              style: _pixelStyle(size: 26, color: CavePalette.rubyMid),
            ),
            const SizedBox(height: 10),
            Text(
              '${game.currentLevel.code}   GOLD ${game.score}',
              style: _pixelStyle(size: 13, color: CavePalette.white),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _RetroButton(
                  label: 'RETRY FLOOR',
                  color: CavePalette.rubyDark,
                  onTap: game.retryStage,
                ),
                const SizedBox(width: 10),
                _RetroButton(
                  label: 'HOME',
                  color: CavePalette.stoneDark,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RetroButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _RetroButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: color,
          border: Border.all(color: CavePalette.white, width: 2),
        ),
        child: Text(
          label,
          style: _pixelStyle(size: 14, color: CavePalette.white),
        ),
      ),
    );
  }
}
