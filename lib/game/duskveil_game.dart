import 'dart:math';
import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'level_data.dart';
import 'pixel_art.dart';
import 'sfx.dart';
import 'components/hero.dart';
import 'components/world_entities.dart';

enum GamePhase { playing, paused, courseClear, gameOver }

class ParallaxCavernBackground extends Component
    with HasGameReference<DuskveilGame> {
  ParallaxCavernBackground() : super(priority: -10);

  final Paint _farPaint = Paint()
    ..color = CavePalette.bgMid
    ..isAntiAlias = false;
  final Paint _midPaint = Paint()
    ..color = CavePalette.bgFar
    ..isAntiAlias = false;

  @override
  void render(Canvas canvas) {
    final camX = game.camera.viewfinder.position.x;
    final levelW = game.currentLevel.widthTiles * kTileSize;
    final levelH = game.currentLevel.heightTiles * kTileSize;

    switch (game.currentDifficulty.zoneIndex) {
      case 1:
        _farPaint.color = const Color(0xFF2B1D19);
        _midPaint.color = const Color(0xFF3A2721);
      case 2:
        _farPaint.color = const Color(0xFF181C30);
        _midPaint.color = const Color(0xFF242942);
      case 3:
        _farPaint.color = const Color(0xFF2C131C);
        _midPaint.color = const Color(0xFF3D1A26);
      default:
        _farPaint.color = CavePalette.bgMid;
        _midPaint.color = CavePalette.bgFar;
    }

    final farOffset = -(camX * 0.15) % 64;
    for (var x = farOffset - 64; x < levelW + 64; x += 64) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 22, levelH), _farPaint);
      canvas.drawRect(Rect.fromLTWH(x + 28, 0, 12, 42), _farPaint);
      canvas.drawRect(Rect.fromLTWH(x + 48, 20, 10, levelH), _farPaint);
    }

    final midOffset = -(camX * 0.35) % 96;
    for (var x = midOffset - 96; x < levelW + 96; x += 96) {
      canvas.drawRect(Rect.fromLTWH(x + 10, 0, 16, 56), _midPaint);
      canvas.drawRect(Rect.fromLTWH(x + 56, 0, 18, 36), _midPaint);
    }
  }
}

class DuskveilGame extends FlameGame with HasKeyboardHandlerComponents {
  final int initialLevelIndex;
  late PixelArtBank art;
  late LevelDefinition _currentLevel;
  FloorDifficulty currentDifficulty = FloorDifficulty.forFloor(1);
  HeroComponent? hero;

  DuskveilGame({this.initialLevelIndex = 0});

  final ValueNotifier<GamePhase> phaseNotifier =
      ValueNotifier<GamePhase>(GamePhase.playing);
  final ValueNotifier<int> scoreNotifier = ValueNotifier<int>(0);
  final ValueNotifier<int> timeNotifier = ValueNotifier<int>(0);
  final ValueNotifier<int> floorNotifier = ValueNotifier<int>(1);
  final ValueNotifier<bool> keyNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<bool> shieldNotifier = ValueNotifier<bool>(false);

  GamePhase get phase => phaseNotifier.value;
  int get score => scoreNotifier.value;
  int get floor => floorNotifier.value;
  int get levelIndex => floorNotifier.value - 1;
  bool get hasKey => keyNotifier.value;
  bool get hasShield => shieldNotifier.value;
  LevelDefinition get currentLevel => _currentLevel;

  int bestFloor = 1;
  int bestScore = 0;
  int clearStreak = 0;
  String lastRank = 'A';
  int _floorEntryScore = 0;
  int lastTimeBonus = 0;
  double _elapsed = 0.0;
  double _trauma = 0.0;
  double _hitStopTimer = 0.0;
  double _deathFlashTimer = 0.0;
  double _bannerTimer = 0.0;
  double _shakeClock = 0.0;
  Vector2 _baseCamPos = Vector2.zero();
  Vector2 _viewportSize = Vector2(320, 180);
  final Set<(int, int)> _brokenSecrets = <(int, int)>{};
  final Set<(int, int)> _brokenCrumbles = <(int, int)>{};

  @override
  Color backgroundColor() => switch (currentDifficulty.zoneIndex) {
        1 => const Color(0xFF1A1210),
        2 => const Color(0xFF0E101D),
        3 => const Color(0xFF1A0D12),
        _ => CavePalette.bgDeep,
      };

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    final prefs = await SharedPreferences.getInstance();
    final skinId = prefs.getString('duskveil_hero_skin') ?? 'explorer';
    art = await PixelArtBank.load(skinId: skinId);
    bestFloor = prefs.getInt('duskveil_best_floor') ?? 1;
    bestScore = prefs.getInt('duskveil_best_score') ?? 0;
    camera.viewfinder.anchor = Anchor.center;
    _updateResponsiveZoom(_viewportSize);
    final startFloor = max(1, initialLevelIndex + 1);
    floorNotifier.value = startFloor;
    _floorEntryScore = 0;
    await _loadLevel(startFloor, resetScore: true);
    phaseNotifier.value = GamePhase.playing;
    _syncOverlays();
  }

  Future<void> _saveProgress({
    required int savedFloor,
    int bankedDelta = 0,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (savedFloor > bestFloor) bestFloor = savedFloor;
    if (scoreNotifier.value > bestScore) bestScore = scoreNotifier.value;
    if (bankedDelta > 0) {
      final currentCoins =
          prefs.getInt('duskveil_coins') ??
          (prefs.getInt('duskveil_best_score') ?? 0);
      await prefs.setInt('duskveil_coins', currentCoins + bankedDelta);
    }
    await prefs.setInt('duskveil_current_floor', savedFloor);
    await prefs.setInt('duskveil_best_floor', bestFloor);
    await prefs.setInt('duskveil_best_score', bestScore);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _viewportSize = size;
    _updateResponsiveZoom(size);
  }

  void _updateResponsiveZoom(Vector2 size) {
    if (size.y <= 0) return;
    camera.viewfinder.zoom = size.y / 180.0;
  }

  void startGame() {
    floorNotifier.value = 1;
    _floorEntryScore = 0;
    _loadLevel(1, resetScore: true);
    _saveProgress(savedFloor: 1);
    phaseNotifier.value = GamePhase.playing;
    _syncOverlays();
  }

  void retryStage() {
    scoreNotifier.value = _floorEntryScore;
    _loadLevel(floor, resetScore: false);
    phaseNotifier.value = GamePhase.playing;
    _syncOverlays();
  }

  void nextStage() => nextFloor();

  void nextFloor() {
    final next = floor + 1;
    floorNotifier.value = next;
    _floorEntryScore = scoreNotifier.value;
    _loadLevel(next, resetScore: false);
    phaseNotifier.value = GamePhase.playing;
    _syncOverlays();
  }

  Future<void> _loadLevel(
    int targetFloor, {
    required bool resetScore,
  }) async {
    world.removeAll(world.children.toList());
    if (resetScore) {
      scoreNotifier.value = 0;
    }
    _elapsed = 0.0;
    timeNotifier.value = 0;
    keyNotifier.value = false;
    shieldNotifier.value = false;
    _trauma = 0.0;
    _hitStopTimer = 0.0;
    _deathFlashTimer = 0.0;
    _brokenSecrets.clear();
    _brokenCrumbles.clear();

    currentDifficulty = FloorDifficulty.forFloor(targetFloor);
    _currentLevel = LevelGenerator.forFloor(targetFloor);
    _bannerTimer =
        currentDifficulty.mutator != FloorMutator.none ? 1.9 : 0.0;

    world.add(ParallaxCavernBackground());

    final def = _currentLevel;
    Vector2 spawnPos = Vector2(32, 80);

    for (var r = 0; r < def.heightTiles; r++) {
      final row = def.rows[r];
      for (var c = 0; c < def.widthTiles; c++) {
        final ch = row[c];
        final pos = Vector2(c * kTileSize, r * kTileSize);
        switch (ch) {
          case '=':
            world.add(
              SpriteComponent(
                position: pos,
                size: Vector2.all(kTileSize),
                sprite: art.mossyTop,
                priority: 2,
              ),
            );
          case '#':
            world.add(
              SpriteComponent(
                position: pos,
                size: Vector2.all(kTileSize),
                sprite: art.stoneTile,
                priority: 2,
              ),
            );
          case 'H':
            world.add(
              SpriteComponent(
                position: pos,
                size: Vector2.all(kTileSize),
                sprite: art.ladder,
                priority: 1,
              ),
            );
          case '^':
            world.add(
              SpriteComponent(
                position: pos,
                size: Vector2.all(kTileSize),
                sprite: art.spikes,
                priority: 3,
              ),
            );
          case '>':
            world.add(
              ArrowTrapEntity(
                position: pos,
                direction: 1,
                sprite: art.arrowTrapRight,
              ),
            );
          case '<':
            world.add(
              ArrowTrapEntity(
                position: pos,
                direction: -1,
                sprite: art.arrowTrapLeft,
              ),
            );
          case 'S':
            world.add(
              SpriteComponent(
                position: pos,
                size: Vector2.all(kTileSize),
                sprite: art.entranceDoor,
                priority: 1,
              ),
            );
            spawnPos = Vector2(pos.x + 3, pos.y + 3);
          case 'E':
            world.add(
              ExitDoorEntity(position: pos, sprite: art.exitLocked),
            );
          case 't':
            world.add(
              TorchProp(
                position: pos + Vector2(0, 2),
                initialSprite: art.torchFrames[0],
              ),
            );
          case 'c':
            world.add(
              CoinEntity(
                position: pos + Vector2(8, 8),
                initialSprite: art.coinFrames[0],
              ),
            );
          case 'g':
            world.add(
              GemEntity(position: pos + Vector2(8, 8), sprite: art.gem),
            );
          case 'B':
            world.add(
              CrateEntity(position: pos, sprite: art.crate),
            );
          case 'C':
            world.add(
              ChestEntity(position: pos, sprite: art.chestClosed),
            );
          case '1':
            world.add(
              EnemyEntity(
                position: pos + Vector2(0, 6),
                kind: EnemyKind.beetle,
                initialSprite: art.beetleFrames[0],
              ),
            );
          case '2':
            world.add(
              EnemyEntity(
                position: pos + Vector2(0, 8),
                kind: EnemyKind.snake,
                initialSprite: art.snakeFrames[0],
              ),
            );
          case '3':
            world.add(
              EnemyEntity(
                position: pos + Vector2(0, 4),
                kind: EnemyKind.bat,
                initialSprite: art.batFrames[0],
              ),
            );
          case '4':
            world.add(
              EnemyEntity(
                position: pos + Vector2(0, 6),
                kind: EnemyKind.elite,
                initialSprite: art.beetleFrames[0],
              ),
            );
          case '5':
            world.add(
              EnemyEntity(
                position: pos + Vector2(0, 6),
                kind: EnemyKind.warden,
                initialSprite: art.beetleFrames[0],
              ),
            );
          case '6':
            world.add(
              EnemyEntity(
                position: pos + Vector2(0, 4),
                kind: EnemyKind.batQueen,
                initialSprite: art.batFrames[0],
              ),
            );
          case 'K':
            world.add(
              KeyEntity(
                position: pos + Vector2(8, 8),
                sprite: art.keySprite,
              ),
            );
          case 'A':
            world.add(
              ShieldCharmEntity(
                position: pos + Vector2(8, 8),
                sprite: art.shieldCharm,
              ),
            );
          case 'M':
            world.add(
              MovingPlatformEntity(
                position: pos,
                sprite: art.movingPlatform,
              ),
            );
          case 'T':
            world.add(
              TimedSpikeEntity(
                position: pos,
                sprite: art.timedSpikeWarn,
              ),
            );
          case '?':
            world.add(
              SecretWallEntity(
                position: pos,
                col: c,
                row: r,
                sprite: art.secretWall,
              ),
            );
          case '-':
            world.add(
              CrumblePlatformEntity(
                position: pos,
                col: c,
                row: r,
                sprite: art.crumbleTile,
              ),
            );
          case 'V':
            world.add(
              StalactiteEntity(
                position: pos,
                sprite: art.stalactite,
              ),
            );
          case 'J':
            world.add(
              BouncePadEntity(
                position: pos,
                sprite: art.bouncePad,
              ),
            );
        }
      }
    }

    final newHero = HeroComponent(position: spawnPos);
    hero = newHero;
    world.add(newHero);
    _baseCamPos = spawnPos.clone();
    _updateCamera(1.0);
  }

  String _tileAt(int col, int row) {
    final def = currentLevel;
    if (col < 0 || col >= def.widthTiles) return '#';
    if (row < 0) return '#';
    if (row >= def.heightTiles) return '.';
    return def.rows[row][col];
  }

  bool isSolidTile(int col, int row) {
    final ch = _tileAt(col, row);
    if (ch == '?') return !_brokenSecrets.contains((col, row));
    if (ch == '-') return !_brokenCrumbles.contains((col, row));
    return ch == '#' || ch == '=' || ch == '>' || ch == '<';
  }

  void breakSecret(int col, int row) {
    _brokenSecrets.add((col, row));
  }

  void setCrumbleBroken(int col, int row, bool broken) {
    if (broken) {
      _brokenCrumbles.add((col, row));
    } else {
      _brokenCrumbles.remove((col, row));
    }
  }

  void collectKey() {
    if (keyNotifier.value) return;
    keyNotifier.value = true;
    for (final door in world.children.whereType<ExitDoorEntity>()) {
      door.unlock();
    }
  }

  bool isLadderTile(int col, int row) => _tileAt(col, row) == 'H';

  bool isSpikeTile(int col, int row) => _tileAt(col, row) == '^';

  void grantShield() {
    shieldNotifier.value = true;
  }

  bool consumeShield() {
    if (!shieldNotifier.value) return false;
    shieldNotifier.value = false;
    return true;
  }

  void togglePause() {
    if (phase == GamePhase.playing) {
      phaseNotifier.value = GamePhase.paused;
      _syncOverlays();
    } else if (phase == GamePhase.paused) {
      phaseNotifier.value = GamePhase.playing;
      _syncOverlays();
    }
  }

  void addScore(int delta) {
    final mult =
        currentDifficulty.mutator == FloorMutator.goldRush ? 2 : 1;
    scoreNotifier.value += delta * mult;
  }

  void addTrauma(double amount) {
    _trauma = (_trauma + amount).clamp(0.0, 1.0);
  }

  void addHitStop(double seconds) {
    if (seconds > _hitStopTimer) {
      _hitStopTimer = seconds;
    }
  }

  void damageHero() {
    if (phase != GamePhase.playing) return;
    clearStreak = 0;
    _deathFlashTimer = 0.16;
    addTrauma(0.65);
    RetroSfx.play(SfxKind.hurt);
    phaseNotifier.value = GamePhase.gameOver;
    _syncOverlays();
  }

  static String computeRank({
    required int elapsedSeconds,
    required int parSeconds,
    required int remainingTreasures,
  }) {
    if (elapsedSeconds <= (parSeconds * 0.6).round() &&
        remainingTreasures <= 1) {
      return 'S';
    }
    if (elapsedSeconds <= parSeconds) {
      return 'A';
    }
    return 'B';
  }

  void clearCourse() {
    if (phase != GamePhase.playing) return;
    final par = 45 + currentDifficulty.chunkCount * 10;
    lastTimeBonus = max(0, (par - timeNotifier.value) * 10);
    scoreNotifier.value += lastTimeBonus;
    clearStreak++;
    final remaining =
        world.children.whereType<CoinEntity>().where((c) => !c.collected).length +
            world.children.whereType<GemEntity>().where((g) => !g.collected).length;
    lastRank = computeRank(
      elapsedSeconds: timeNotifier.value,
      parSeconds: par,
      remainingTreasures: remaining,
    );
    RetroSfx.play(SfxKind.clear);
    _saveProgress(
      savedFloor: floor + 1,
      bankedDelta: max(0, scoreNotifier.value - _floorEntryScore),
    );
    phaseNotifier.value = GamePhase.courseClear;
    _syncOverlays();
  }

  void _syncOverlays() {
    overlays.clear();
    switch (phase) {
      case GamePhase.playing:
        overlays.add('controls');
        overlays.add('hud');
      case GamePhase.paused:
        overlays.add('hud');
        overlays.add('paused');
      case GamePhase.courseClear:
        overlays.add('hud');
        overlays.add('courseClear');
      case GamePhase.gameOver:
        overlays.add('hud');
        overlays.add('gameOver');
    }
  }

  @override
  void update(double dt) {
    if (_deathFlashTimer > 0) {
      _deathFlashTimer = max(0.0, _deathFlashTimer - dt);
    }
    if (_bannerTimer > 0) {
      _bannerTimer = max(0.0, _bannerTimer - dt);
    }
    if (phase == GamePhase.paused) {
      return;
    }
    if (_hitStopTimer > 0) {
      _hitStopTimer = max(0.0, _hitStopTimer - dt);
      _updateCamera(dt);
      return;
    }
    super.update(dt);
    if (phase == GamePhase.playing) {
      _elapsed += dt;
      final sec = _elapsed.floor();
      if (sec != timeNotifier.value) {
        timeNotifier.value = sec;
      }
    }
    _updateCamera(dt);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final w = _viewportSize.x;
    final h = _viewportSize.y;
    if (w <= 0 || h <= 0) return;
    final isDark = currentDifficulty.mutator == FloorMutator.deepDark;
    final center = Offset(w / 2, h / 2);
    final radius = max(w, h) * (isDark ? 0.42 : 0.65);
    final paint = Paint()
      ..shader = ui.Gradient.radial(
        center,
        radius,
        isDark
            ? const [Color(0x00000000), Color(0xDD060408)]
            : const [Color(0x00000000), Color(0x660A080C)],
        isDark ? const [0.32, 1.0] : const [0.55, 1.0],
      );
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), paint);

    if (_deathFlashTimer > 0) {
      final alpha = ((_deathFlashTimer / 0.16) * 0.45).clamp(0.0, 0.45);
      canvas.drawRect(
        Rect.fromLTWH(0, 0, w, h),
        Paint()..color = CavePalette.rubyMid.withValues(alpha: alpha),
      );
    }

    if (_bannerTimer > 0 && currentDifficulty.mutator != FloorMutator.none) {
      final alpha = (_bannerTimer.clamp(0.0, 0.5) / 0.5).clamp(0.0, 1.0);
      final tp = TextPainter(
        text: TextSpan(
          text: currentDifficulty.mutator.label,
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: (h * 0.065).clamp(14.0, 26.0),
            fontWeight: FontWeight.w900,
            letterSpacing: 3.0,
            color: CavePalette.goldLight.withValues(alpha: alpha),
            shadows: [
              Shadow(
                color: CavePalette.black.withValues(alpha: alpha),
                offset: const Offset(2, 2),
              ),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset((w - tp.width) / 2, h * 0.22));
    }
  }

  void _updateCamera(double dt) {
    final targetHero = hero;
    if (targetHero == null) return;

    final zoom = camera.viewfinder.zoom > 0 ? camera.viewfinder.zoom : 1.0;
    final halfW = (_viewportSize.x / zoom) / 2;
    final halfH = (_viewportSize.y / zoom) / 2;
    final levelW = currentLevel.widthTiles * kTileSize;
    final levelH = currentLevel.heightTiles * kTileSize;

    final desiredX = levelW <= halfW * 2
        ? levelW / 2
        : (targetHero.position.x + targetHero.size.x / 2)
            .clamp(halfW, levelW - halfW);
    final desiredY = levelH <= halfH * 2
        ? levelH / 2
        : (targetHero.position.y + targetHero.size.y / 2)
            .clamp(halfH, levelH - halfH);

    final alpha = (dt * 10).clamp(0.0, 1.0);
    _baseCamPos.x += (desiredX - _baseCamPos.x) * alpha;
    _baseCamPos.y += (desiredY - _baseCamPos.y) * alpha;

    var shakeX = 0.0;
    var shakeY = 0.0;
    if (_trauma > 0) {
      _trauma = max(0.0, _trauma - 1.6 * dt);
      _shakeClock += dt * 35.0;
      final mag = _trauma * _trauma * 6.0;
      shakeX = sin(_shakeClock * 1.7) * mag;
      shakeY = sin(_shakeClock * 2.3) * mag;
    }

    camera.viewfinder.position = Vector2(
      (_baseCamPos.x + shakeX).roundToDouble(),
      (_baseCamPos.y + shakeY).roundToDouble(),
    );
  }
}
