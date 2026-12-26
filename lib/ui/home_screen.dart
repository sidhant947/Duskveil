import 'dart:math' as math;
import 'package:flame/components.dart' show Sprite;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../game/level_data.dart';
import '../game/pixel_art.dart';
import '../main.dart';
import 'floors_screen.dart';
import 'skins_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  PixelArtBank? _art;
  int _currentFloor = 1;
  int _coins = 0;
  String _skinId = 'explorer';

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
    _loadAll();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    await _loadStats();
    await _loadArt();
  }

  Future<void> _loadArt() async {
    final art = await PixelArtBank.load(skinId: _skinId);
    if (!mounted) return;
    setState(() => _art = art);
  }

  Future<void> _loadStats() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _currentFloor = prefs.getInt('duskveil_current_floor') ?? 1;
      _coins =
          prefs.getInt('duskveil_coins') ??
          (prefs.getInt('duskveil_best_score') ?? 0);
      _skinId = prefs.getString('duskveil_hero_skin') ?? 'explorer';
    });
  }

  Future<void> _launchGame() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(initialLevelIndex: _currentFloor - 1),
      ),
    );
    await _loadStats();
  }

  Future<void> _openSkins() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const SkinsScreen(),
      ),
    );
    await _loadAll();
  }

  Future<void> _openFloors() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const FloorsScreen(),
      ),
    );
    await _loadAll();
  }

  TextStyle _px(
    double size,
    Color color, {
    double spacing = 1.6,
    List<Shadow>? shadows,
  }) {
    return TextStyle(
      fontFamily: 'monospace',
      fontSize: size,
      fontWeight: FontWeight.w900,
      letterSpacing: spacing,
      color: color,
      height: 1.15,
      shadows: shadows,
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final h = size.height;
    final titleSize = (h * 0.145).clamp(26.0, 58.0);
    final labelSize = (h * 0.030).clamp(9.0, 12.0);
    final statSize = (h * 0.034).clamp(10.0, 14.0);
    final zone = FloorDifficulty.forFloor(_currentFloor).zoneName;

    return Scaffold(
      backgroundColor: CavePalette.bgDeep,
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _anim,
              builder: (_, _) => CustomPaint(
                painter: _CavernScenePainter(
                  art: _art,
                  t: _anim.value,
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(32, 12, 32, 36),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xCC211A24),
                                border: Border.all(
                                  color: CavePalette.mossMid,
                                  width: 1.5,
                                ),
                              ),
                              child: Text(
                                zone,
                                style: _px(
                                  labelSize,
                                  CavePalette.mossLight,
                                  spacing: 2.8,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'DUSKVEIL',
                              style: _px(
                                titleSize,
                                CavePalette.goldLight,
                                spacing: 5.0,
                                shadows: const [
                                  Shadow(
                                    color: CavePalette.goldDark,
                                    offset: Offset(0, 3),
                                  ),
                                  Shadow(
                                    color: CavePalette.black,
                                    offset: Offset(3, 6),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'INTO THE SUNKEN DEPTHS',
                              style: _px(
                                labelSize,
                                CavePalette.stoneLight,
                                spacing: 2.4,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xD9141013),
                                border: Border.all(
                                  color: CavePalette.stoneDark,
                                  width: 2,
                                ),
                              ),
                              child: Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 14,
                                runSpacing: 6,
                                children: [
                                  _StatChip(
                                    label: 'FLOOR',
                                    value: _currentFloor
                                        .toString()
                                        .padLeft(2, '0'),
                                    valueColor: CavePalette.white,
                                    fontSize: statSize,
                                  ),
                                  _StatChip(
                                    label: 'GOLD',
                                    value:
                                        '${_coins.toString().padLeft(5, '0')} G',
                                    valueColor: CavePalette.goldMid,
                                    fontSize: statSize,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 24),
                      IntrinsicWidth(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _PixelPlayButton(
                              onTap: _launchGame,
                              isContinue: _currentFloor > 1,
                              fontSize: (h * 0.052).clamp(15.0, 22.0),
                            ),
                            const SizedBox(height: 10),
                            _PixelMenuButton(
                              label: 'SKINS',
                              onTap: _openSkins,
                              fontSize: (h * 0.032).clamp(10.0, 13.0),
                            ),
                            const SizedBox(height: 8),
                            _PixelMenuButton(
                              label: 'FLOORS',
                              onTap: _openFloors,
                              fontSize: (h * 0.032).clamp(10.0, 13.0),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final double fontSize;

  const _StatChip({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label ',
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: (fontSize * 0.85).clamp(9.0, 12.0),
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: CavePalette.stoneLight,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.4,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

class _PixelPlayButton extends StatefulWidget {
  final VoidCallback onTap;
  final bool isContinue;
  final double fontSize;

  const _PixelPlayButton({
    required this.onTap,
    required this.isContinue,
    required this.fontSize,
  });

  @override
  State<_PixelPlayButton> createState() => _PixelPlayButtonState();
}

class _PixelPlayButtonState extends State<_PixelPlayButton> {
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
        offset: Offset(0, _pressed ? 3 : 0),
        child: Container(
          decoration: BoxDecoration(
            color: CavePalette.black,
            border: Border.all(
              color: _pressed ? CavePalette.goldLight : CavePalette.goldMid,
              width: 2.5,
            ),
            boxShadow: _pressed
                ? null
                : const [
                    BoxShadow(
                      color: CavePalette.black,
                      offset: Offset(0, 5),
                    ),
                  ],
          ),
          padding: const EdgeInsets.all(2),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 38, vertical: 14),
            decoration: BoxDecoration(
              color: _pressed ? CavePalette.mossDark : CavePalette.mossMid,
              border: Border(
                top: BorderSide(
                  color: _pressed ? CavePalette.mossMid : CavePalette.mossLight,
                  width: 2,
                ),
                bottom: BorderSide(
                  color: CavePalette.mossDark,
                  width: 3,
                ),
              ),
            ),
            child: Text(
              widget.isContinue ? 'CONTINUE' : 'ENTER CAVE',
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: widget.fontSize,
                fontWeight: FontWeight.w900,
                letterSpacing: 2.8,
                color: CavePalette.white,
                height: 1.1,
                shadows: const [
                  Shadow(
                    color: CavePalette.black,
                    offset: Offset(2, 2),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PixelMenuButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final double fontSize;

  const _PixelMenuButton({
    required this.label,
    required this.onTap,
    required this.fontSize,
  });

  @override
  State<_PixelMenuButton> createState() => _PixelMenuButtonState();
}

class _PixelMenuButtonState extends State<_PixelMenuButton> {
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
          decoration: BoxDecoration(
            color: CavePalette.black,
            border: Border.all(
              color: _pressed ? CavePalette.goldLight : CavePalette.stoneLight,
              width: 2,
            ),
            boxShadow: _pressed
                ? null
                : const [
                    BoxShadow(
                      color: CavePalette.black,
                      offset: Offset(0, 3),
                    ),
                  ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          alignment: Alignment.center,
          child: Text(
            widget.label,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: widget.fontSize,
              fontWeight: FontWeight.w900,
              letterSpacing: 2.0,
              color: CavePalette.goldLight,
            ),
          ),
        ),
      ),
    );
  }
}

class _CavernScenePainter extends CustomPainter {
  final PixelArtBank? art;
  final double t;

  _CavernScenePainter({required this.art, required this.t});

  void _drawSprite(Canvas canvas, Sprite s, Rect dst) {
    final p = Paint()
      ..filterQuality = FilterQuality.none
      ..isAntiAlias = false;
    canvas.drawImageRect(s.image, s.src, dst, p);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          CavePalette.black,
          CavePalette.bgDeep,
          CavePalette.bgMid,
        ],
        stops: [0.0, 0.45, 1.0],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bgPaint);

    final pillarPaint = Paint()
      ..color = const Color(0x552E2433)
      ..isAntiAlias = false;
    for (final rx in [0.12, 0.38, 0.68, 0.88]) {
      final pw = (w * 0.045).clamp(24.0, 48.0);
      canvas.drawRect(Rect.fromLTWH(w * rx - pw / 2, 0, pw, h), pillarPaint);
    }

    final tile = (h / 11).clamp(24.0, 40.0);
    final floorY = h - tile * 1.45;
    final torchPos = Offset(w * 0.78, floorY - tile * 1.05);
    final leftTorchPos = Offset(w * 0.09, floorY - tile * 1.05);
    final flicker = 0.92 + 0.08 * math.sin(t * math.pi * 12);

    for (final pos in [torchPos, leftTorchPos]) {
      final glowRadius = tile * 5.2 * flicker;
      final glow = Paint()
        ..shader = RadialGradient(
          colors: const [
            Color(0x44FF7B29),
            Color(0x18FFC825),
            Color(0x00141013),
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(Rect.fromCircle(center: pos, radius: glowRadius));
      canvas.drawCircle(pos, glowRadius, glow);
    }

    final spriteBank = art;
    if (spriteBank != null) {
      final cols = (w / tile).ceil() + 1;
      for (var c = 0; c < cols; c++) {
        final x = c * tile;
        _drawSprite(canvas, spriteBank.stoneTile, Rect.fromLTWH(x, 0, tile, tile * 0.6));
        _drawSprite(
          canvas,
          spriteBank.mossyTop,
          Rect.fromLTWH(x, floorY, tile, tile),
        );
        _drawSprite(
          canvas,
          spriteBank.stoneTile,
          Rect.fromLTWH(x, floorY + tile, tile, tile),
        );
      }

      for (final sx in [0.07, 0.24, 0.48, 0.71, 0.91]) {
        _drawSprite(
          canvas,
          spriteBank.stalactite,
          Rect.fromLTWH(w * sx, tile * 0.55, tile * 0.85, tile * 0.85),
        );
      }

      final torchFrame = (t * 18).floor() % spriteBank.torchFrames.length;
      final torchSprite = spriteBank.torchFrames[torchFrame];
      _drawSprite(
        canvas,
        torchSprite,
        Rect.fromLTWH(
          leftTorchPos.dx - tile * 0.4,
          floorY - tile * 1.15,
          tile * 0.8,
          tile * 1.15,
        ),
      );
      _drawSprite(
        canvas,
        torchSprite,
        Rect.fromLTWH(
          torchPos.dx - tile * 0.4,
          floorY - tile * 1.15,
          tile * 0.8,
          tile * 1.15,
        ),
      );

      _drawSprite(
        canvas,
        spriteBank.entranceDoor,
        Rect.fromLTWH(
          w * 0.84,
          floorY - tile * 1.6,
          tile * 1.5,
          tile * 1.6,
        ),
      );

      _drawSprite(
        canvas,
        spriteBank.heroIdle,
        Rect.fromLTWH(
          w * 0.70,
          floorY - tile * 1.15,
          tile * 1.15,
          tile * 1.15,
        ),
      );

      _drawSprite(
        canvas,
        spriteBank.chestClosed,
        Rect.fromLTWH(
          w * 0.62,
          floorY - tile * 0.9,
          tile * 0.9,
          tile * 0.9,
        ),
      );

      final gemBob = math.sin(t * math.pi * 4) * (tile * 0.08);
      _drawSprite(
        canvas,
        spriteBank.gem,
        Rect.fromLTWH(
          w * 0.56,
          floorY - tile * 0.8 + gemBob,
          tile * 0.65,
          tile * 0.65,
        ),
      );

      final batFrame = (t * 16).floor() % spriteBank.batFrames.length;
      final batX = w * (0.28 + 0.24 * math.sin(t * math.pi * 2));
      final batY = h * 0.19 + math.cos(t * math.pi * 4) * (tile * 0.25);
      _drawSprite(
        canvas,
        spriteBank.batFrames[batFrame],
        Rect.fromLTWH(batX, batY, tile * 0.9, tile * 0.9),
      );
    } else {
      final floorPaint = Paint()
        ..color = CavePalette.stoneDark
        ..isAntiAlias = false;
      canvas.drawRect(Rect.fromLTWH(0, floorY, w, h - floorY), floorPaint);
    }

    final emberPaint = Paint()..isAntiAlias = false;
    for (var i = 0; i < 10; i++) {
      final phase = (t + i * 0.1) % 1.0;
      final ex = (w * ((i * 0.17 + 0.08) % 1.0)) + math.sin(phase * math.pi * 2) * 8;
      final ey = floorY - phase * (h * 0.55);
      emberPaint.color = i.isEven
          ? CavePalette.flameYellow.withValues(alpha: (1 - phase) * 0.45)
          : CavePalette.mossLight.withValues(alpha: (1 - phase) * 0.35);
      canvas.drawRect(Rect.fromLTWH(ex, ey, 3, 3), emberPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CavernScenePainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.art != art;
}
