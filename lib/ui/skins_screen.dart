import 'package:flame/components.dart' show Sprite;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../game/pixel_art.dart';
import '../game/sfx.dart';

class SkinsScreen extends StatefulWidget {
  const SkinsScreen({super.key});

  @override
  State<SkinsScreen> createState() => _SkinsScreenState();
}

class _SkinsScreenState extends State<SkinsScreen> {
  String _selectedId = 'explorer';
  Set<String> _unlocked = {'explorer'};
  int _coins = 0;
  Map<String, Sprite> _previews = const {};

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('duskveil_hero_skin') ?? 'explorer';
    final unlockedList = prefs.getStringList('duskveil_unlocked_skins') ?? const [];
    final coins =
        prefs.getInt('duskveil_coins') ??
        (prefs.getInt('duskveil_best_score') ?? 0);
    final unlocked = <String>{'explorer', ...unlockedList};
    final activeId = unlocked.contains(saved) ? heroSkinById(saved).id : 'explorer';
    final entries = await Future.wait(
      kHeroSkins.map((s) async => MapEntry(s.id, await PixelArtBank.bakeHeroPreview(s))),
    );
    if (!mounted) return;
    setState(() {
      _selectedId = activeId;
      _unlocked = unlocked;
      _coins = coins;
      _previews = Map<String, Sprite>.fromEntries(entries);
    });
  }

  Future<void> _onTapSkin(HeroSkin skin) async {
    final isUnlocked = _unlocked.contains(skin.id) || skin.price == 0;
    if (isUnlocked) {
      setState(() => _selectedId = skin.id);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('duskveil_hero_skin', skin.id);
      return;
    }
    if (_coins < skin.price) return;
    final nextCoins = _coins - skin.price;
    final nextUnlocked = {..._unlocked, skin.id};
    setState(() {
      _coins = nextCoins;
      _unlocked = nextUnlocked;
      _selectedId = skin.id;
    });
    RetroSfx.play(SfxKind.coin);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('duskveil_coins', nextCoins);
    await prefs.setStringList('duskveil_unlocked_skins', nextUnlocked.toList());
    await prefs.setString('duskveil_hero_skin', skin.id);
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.sizeOf(context).height;
    final titleSize = (h * 0.068).clamp(16.0, 26.0);
    final cardWidth = (h * 0.46).clamp(146.0, 200.0);
    final spriteSize = (h * 0.22).clamp(64.0, 96.0);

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
                    'HERO SKINS',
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
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xD9141013),
                      border: Border.all(
                        color: CavePalette.goldDark,
                        width: 2,
                      ),
                    ),
                    child: Text(
                      '${_formatGold(_coins)} G',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: (h * 0.036).clamp(11.0, 15.0),
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                        color: CavePalette.goldMid,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                itemCount: kHeroSkins.length,
                separatorBuilder: (_, _) => const SizedBox(width: 16),
                itemBuilder: (_, index) {
                  final skin = kHeroSkins[index];
                  final unlocked = _unlocked.contains(skin.id) || skin.price == 0;
                  final selected = skin.id == _selectedId;
                  return _SkinCard(
                    skin: skin,
                    sprite: _previews[skin.id],
                    unlocked: unlocked,
                    canAfford: _coins >= skin.price,
                    selected: selected,
                    width: cardWidth,
                    spriteSize: spriteSize,
                    onTap: () => _onTapSkin(skin),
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

String _formatGold(int amount) {
  final s = amount.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return buf.toString();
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

class _SkinCard extends StatelessWidget {
  final HeroSkin skin;
  final Sprite? sprite;
  final bool unlocked;
  final bool canAfford;
  final bool selected;
  final double width;
  final double spriteSize;
  final VoidCallback onTap;

  const _SkinCard({
    required this.skin,
    required this.sprite,
    required this.unlocked,
    required this.canAfford,
    required this.selected,
    required this.width,
    required this.spriteSize,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final String actionLabel;
    final Color actionBg;
    final Color actionBorder;
    final Color actionText;

    if (selected) {
      actionLabel = 'EQUIPPED';
      actionBg = CavePalette.mossMid;
      actionBorder = CavePalette.goldMid;
      actionText = CavePalette.white;
    } else if (unlocked) {
      actionLabel = 'SELECT';
      actionBg = CavePalette.bgDeep;
      actionBorder = CavePalette.stoneMid;
      actionText = CavePalette.stoneLight;
    } else if (canAfford) {
      actionLabel = 'BUY ${_formatGold(skin.price)} G';
      actionBg = CavePalette.goldDark;
      actionBorder = CavePalette.goldLight;
      actionText = CavePalette.white;
    } else {
      actionLabel = '${_formatGold(skin.price)} G';
      actionBg = CavePalette.bgDeep;
      actionBorder = CavePalette.stoneDark;
      actionText = CavePalette.rubyMid;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: CavePalette.black,
          border: Border.all(
            color: selected ? CavePalette.goldMid : CavePalette.stoneDark,
            width: selected ? 3 : 2,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: skin.accent.withValues(alpha: 0.25),
                    blurRadius: 14,
                  ),
                ]
              : null,
        ),
        padding: const EdgeInsets.all(2),
        child: Container(
          color: selected ? const Color(0xFF1F1822) : CavePalette.bgMid,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                height: 4,
                color: skin.accent,
              ),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (sprite != null)
                        Opacity(
                          opacity: unlocked || canAfford ? 1.0 : 0.65,
                          child: SizedBox(
                            width: spriteSize,
                            height: spriteSize,
                            child: CustomPaint(
                              painter: _SpritePreviewPainter(sprite!),
                            ),
                          ),
                        )
                      else
                        SizedBox(width: spriteSize, height: spriteSize),
                      const SizedBox(height: 6),
                      Container(
                        width: spriteSize * 0.9,
                        height: 6,
                        color: CavePalette.mossDark,
                        alignment: Alignment.topCenter,
                        child: Container(
                          height: 2,
                          color: CavePalette.mossMid,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    skin.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.4,
                      color: selected ? CavePalette.goldLight : CavePalette.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    skin.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: CavePalette.stoneLight,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: actionBg,
                      border: Border.all(
                        color: actionBorder,
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      actionLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.4,
                        color: actionText,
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

class _SpritePreviewPainter extends CustomPainter {
  final Sprite sprite;

  _SpritePreviewPainter(this.sprite);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..filterQuality = FilterQuality.none
      ..isAntiAlias = false;
    canvas.drawImageRect(sprite.image, sprite.src, Offset.zero & size, p);
  }

  @override
  bool shouldRepaint(covariant _SpritePreviewPainter oldDelegate) =>
      oldDelegate.sprite != sprite;
}
