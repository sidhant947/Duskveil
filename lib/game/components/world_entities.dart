import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/painting.dart';
import '../duskveil_game.dart';
import '../level_data.dart';
import '../pixel_art.dart';
import '../sfx.dart';

class PixelParticle extends PositionComponent {
  Vector2 velocity;
  double life;
  final double maxLife;
  final Paint _paint;
  final bool hasGravity;

  PixelParticle({
    required Vector2 position,
    required this.velocity,
    required Color color,
    required double sizePx,
    this.maxLife = 0.35,
    this.hasGravity = true,
  })  : life = maxLife,
        _paint = Paint()
          ..color = color
          ..isAntiAlias = false,
        super(
          position: position,
          size: Vector2.all(sizePx),
          anchor: Anchor.center,
          priority: 20,
        );

  @override
  void update(double dt) {
    super.update(dt);
    life -= dt;
    if (life <= 0) {
      removeFromParent();
      return;
    }
    if (hasGravity) {
      velocity.y += 420 * dt;
    }
    position += velocity * dt;
  }

  @override
  void render(Canvas canvas) {
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), _paint);
  }
}

void spawnBurst(
  Component parent,
  Vector2 origin,
  Color color, {
  int count = 6,
  double speed = 70,
  double sizePx = 2,
  bool hasGravity = true,
}) {
  final rng = Random();
  for (var i = 0; i < count; i++) {
    final angle = -pi * rng.nextDouble();
    final mag = speed * (0.4 + rng.nextDouble() * 0.8);
    parent.add(
      PixelParticle(
        position: origin.clone(),
        velocity: Vector2(cos(angle) * mag, sin(angle) * mag - 20),
        color: color,
        sizePx: sizePx,
        maxLife: 0.22 + rng.nextDouble() * 0.22,
        hasGravity: hasGravity,
      ),
    );
  }
}

void spawnFloatingText(
  Component parent,
  Vector2 origin,
  String text,
  Color color,
) {
  parent.add(
    FloatingTextComponent(
      position: origin.clone(),
      text: text,
      color: color,
    ),
  );
}

class FloatingTextComponent extends PositionComponent {
  final String text;
  final Color color;
  double _life = 0.58;
  static const double _maxLife = 0.58;

  FloatingTextComponent({
    required Vector2 position,
    required this.text,
    required this.color,
  }) : super(position: position, anchor: Anchor.center, priority: 25);

  @override
  void update(double dt) {
    super.update(dt);
    _life -= dt;
    if (_life <= 0) {
      removeFromParent();
      return;
    }
    position.y -= 26 * dt;
  }

  @override
  void render(Canvas canvas) {
    final alpha = (_life / _maxLife).clamp(0.0, 1.0);
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'monospace',
          fontSize: 7,
          fontWeight: FontWeight.w900,
          color: color.withValues(alpha: alpha),
          shadows: [
            Shadow(
              color: CavePalette.black.withValues(alpha: alpha),
              offset: const Offset(1, 1),
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
  }
}

class SlashArcComponent extends PositionComponent {
  final bool facingRight;
  double _life = 0.13;
  static const double _maxLife = 0.13;
  final Paint _paint = Paint()..isAntiAlias = false;

  SlashArcComponent({
    required Vector2 position,
    required this.facingRight,
  }) : super(position: position, size: Vector2(18, 14), priority: 15);

  @override
  void update(double dt) {
    super.update(dt);
    _life -= dt;
    if (_life <= 0) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final t = (_life / _maxLife).clamp(0.0, 1.0);
    _paint.color = CavePalette.goldLight.withValues(alpha: t);
    if (facingRight) {
      canvas.drawRect(Rect.fromLTWH(2, 2, 14 * t + 2, 2), _paint);
      canvas.drawRect(Rect.fromLTWH(6, 5, 12 * t, 3), _paint);
      canvas.drawRect(Rect.fromLTWH(2, 9, 10 * t + 2, 2), _paint);
    } else {
      canvas.drawRect(Rect.fromLTWH(16 - (14 * t + 2), 2, 14 * t + 2, 2), _paint);
      canvas.drawRect(Rect.fromLTWH(16 - 12 * t, 5, 12 * t, 3), _paint);
      canvas.drawRect(Rect.fromLTWH(16 - (10 * t + 2), 9, 10 * t + 2, 2), _paint);
    }
  }
}

class TorchProp extends SpriteComponent with HasGameReference<DuskveilGame> {
  double _timer = 0;
  double _flicker = 0;
  int _frame = 0;

  TorchProp({required Vector2 position, required Sprite initialSprite})
      : super(
          position: position,
          size: Vector2(16, 12),
          sprite: initialSprite,
          priority: 1,
        );

  @override
  void update(double dt) {
    super.update(dt);
    _timer += dt;
    _flicker += dt;
    if (_timer >= 0.16) {
      _timer = 0;
      _frame = (_frame + 1) % game.art.torchFrames.length;
      sprite = game.art.torchFrames[_frame];
    }
  }

  @override
  void render(Canvas canvas) {
    final wave = sin(_flicker * 9.0) + sin(_flicker * 17.0) * 0.5;
    final alpha = (0x20 + (wave * 7).round()).clamp(0x14, 0x32);
    final pad = wave * 0.8;
    final glow = Paint()
      ..color = Color.fromARGB(alpha, 0xFF, 0xAE, 0x34)
      ..isAntiAlias = false;
    canvas.drawRect(
      Rect.fromLTWH(-4 - pad, -4 - pad, 24 + pad * 2, 20 + pad * 2),
      glow,
    );
    super.render(canvas);
  }
}

class CoinEntity extends SpriteComponent with HasGameReference<DuskveilGame> {
  double _timer = 0;
  int _frame = 0;
  final double _baseY;
  double _bob = 0;
  bool collected = false;

  CoinEntity({required Vector2 position, required Sprite initialSprite})
      : _baseY = position.y,
        super(
          position: position,
          size: Vector2.all(8),
          sprite: initialSprite,
          anchor: Anchor.center,
          priority: 5,
        );

  @override
  void update(double dt) {
    super.update(dt);
    _timer += dt;
    _bob += dt * 4.5;
    position.y = _baseY + sin(_bob) * 1.5;
    if (_timer >= 0.22) {
      _timer = 0;
      _frame = (_frame + 1) % game.art.coinFrames.length;
      sprite = game.art.coinFrames[_frame];
    }
  }

  void collect() {
    if (collected) return;
    collected = true;
    game.addScore(100);
    RetroSfx.play(SfxKind.coin);
    spawnBurst(parent!, position, CavePalette.goldMid, count: 7, speed: 65);
    spawnFloatingText(parent!, position - Vector2(0, 6), '+100', CavePalette.goldLight);
    removeFromParent();
  }
}

class GemEntity extends SpriteComponent with HasGameReference<DuskveilGame> {
  final double _baseY;
  double _bob = 0;
  bool collected = false;

  GemEntity({required Vector2 position, required Sprite sprite})
      : _baseY = position.y,
        super(
          position: position,
          size: Vector2(10, 9),
          sprite: sprite,
          anchor: Anchor.center,
          priority: 5,
        );

  @override
  void update(double dt) {
    super.update(dt);
    _bob += dt * 3.8;
    position.y = _baseY + sin(_bob) * 1.5;
  }

  void collect() {
    if (collected) return;
    collected = true;
    game.addScore(300);
    RetroSfx.play(SfxKind.coin);
    spawnBurst(parent!, position, CavePalette.gemMid, count: 10, speed: 80);
    spawnFloatingText(parent!, position - Vector2(0, 6), '+300', CavePalette.gemLight);
    removeFromParent();
  }
}

class CrateEntity extends SpriteComponent with HasGameReference<DuskveilGame> {
  bool broken = false;

  CrateEntity({required Vector2 position, required Sprite sprite})
      : super(
          position: position,
          size: Vector2.all(kTileSize),
          sprite: sprite,
          priority: 4,
        );

  void smash() {
    if (broken) return;
    broken = true;
    game.addTrauma(0.25);
    game.addHitStop(0.04);
    game.addScore(50);
    final center = position + size / 2;
    spawnBurst(parent!, center, CavePalette.woodLight, count: 10, speed: 90);
    spawnFloatingText(parent!, center - Vector2(0, 6), '+50', CavePalette.woodLight);
    parent!.add(
      CoinEntity(
        position: center - Vector2(0, 4),
        initialSprite: game.art.coinFrames[0],
      ),
    );
    removeFromParent();
  }
}

class ChestEntity extends SpriteComponent with HasGameReference<DuskveilGame> {
  bool opened = false;

  ChestEntity({required Vector2 position, required Sprite sprite})
      : super(
          position: position,
          size: Vector2.all(kTileSize),
          sprite: sprite,
          priority: 4,
        );

  void open() {
    if (opened) return;
    opened = true;
    sprite = game.art.chestOpen;
    game.addTrauma(0.2);
    game.addHitStop(0.045);
    game.addScore(250);
    final center = position + Vector2(8, 4);
    spawnBurst(parent!, center, CavePalette.goldLight, count: 12, speed: 95);
    spawnFloatingText(parent!, center - Vector2(0, 8), '+250', CavePalette.goldLight);
    parent!.add(
      GemEntity(
        position: center - Vector2(0, 8),
        sprite: game.art.gem,
      ),
    );
  }
}

class ExitDoorEntity extends SpriteComponent with HasGameReference<DuskveilGame> {
  bool unlocked = false;

  ExitDoorEntity({required Vector2 position, required Sprite sprite})
      : super(
          position: position,
          size: Vector2.all(kTileSize),
          sprite: sprite,
          priority: 2,
        );

  void unlock() {
    if (unlocked) return;
    unlocked = true;
    sprite = game.art.exitOpen;
  }
}

class ArrowProjectile extends SpriteComponent with HasGameReference<DuskveilGame> {
  final int direction;
  static const double speed = 155.0;

  ArrowProjectile({
    required Vector2 position,
    required this.direction,
    required Sprite sprite,
  }) : super(
          position: position,
          size: Vector2(16, 5),
          sprite: sprite,
          anchor: Anchor.center,
          priority: 8,
        );

  @override
  void update(double dt) {
    super.update(dt);
    position.x += direction * speed * dt;
    final col = (position.x / kTileSize).floor();
    final row = (position.y / kTileSize).floor();
    if (game.isSolidTile(col, row)) {
      spawnBurst(
        parent!,
        position,
        CavePalette.steelLight,
        count: 5,
        speed: 55,
      );
      removeFromParent();
    }
  }
}

class ArrowTrapEntity extends SpriteComponent with HasGameReference<DuskveilGame> {
  final int direction;
  late double _cooldown;

  ArrowTrapEntity({
    required Vector2 position,
    required this.direction,
    required Sprite sprite,
  }) : super(
          position: position,
          size: Vector2.all(kTileSize),
          sprite: sprite,
          priority: 3,
        );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _cooldown = game.currentDifficulty.arrowCooldown * 0.65;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (game.phase != GamePhase.playing) return;
    _cooldown -= dt;
    if (_cooldown <= 0) {
      _cooldown = game.currentDifficulty.arrowCooldown;
      final spawnPos = Vector2(
        position.x + (direction > 0 ? kTileSize + 4 : -4),
        position.y + 8,
      );
      parent!.add(
        ArrowProjectile(
          position: spawnPos,
          direction: direction,
          sprite: direction > 0 ? game.art.arrowRight : game.art.arrowLeft,
        ),
      );
    }
  }
}

class BouncePadEntity extends SpriteComponent
    with HasGameReference<DuskveilGame> {
  double _animTimer = 0;

  BouncePadEntity({required Vector2 position, required Sprite sprite})
      : super(
          position: position,
          size: Vector2.all(kTileSize),
          sprite: sprite,
          priority: 4,
        );

  void bounce() {
    _animTimer = 0.2;
    game.addTrauma(0.14);
    RetroSfx.play(SfxKind.bounce);
    spawnBurst(
      parent!,
      position + Vector2(8, 6),
      CavePalette.gemLight,
      count: 7,
      speed: 75,
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_animTimer > 0) {
      _animTimer = max(0.0, _animTimer - dt);
    }
  }

  @override
  void render(Canvas canvas) {
    if (_animTimer > 0) {
      canvas.save();
      canvas.translate(8, 16);
      canvas.scale(1.2, 0.72);
      canvas.translate(-8, -16);
      super.render(canvas);
      canvas.restore();
      return;
    }
    super.render(canvas);
  }
}

class KeyEntity extends SpriteComponent with HasGameReference<DuskveilGame> {
  final double _baseY;
  double _bob = 0;
  bool collected = false;

  KeyEntity({required Vector2 position, required Sprite sprite})
      : _baseY = position.y,
        super(
          position: position,
          size: Vector2(10, 8),
          sprite: sprite,
          anchor: Anchor.center,
          priority: 5,
        );

  @override
  void update(double dt) {
    super.update(dt);
    _bob += dt * 4.2;
    position.y = _baseY + sin(_bob) * 1.8;
  }

  void collect() {
    if (collected) return;
    collected = true;
    game.collectKey();
    game.addScore(200);
    game.addHitStop(0.045);
    RetroSfx.play(SfxKind.key);
    spawnBurst(parent!, position, CavePalette.goldLight, count: 12, speed: 90);
    spawnFloatingText(parent!, position - Vector2(0, 8), 'KEY!', CavePalette.goldLight);
    removeFromParent();
  }
}

class ShieldCharmEntity extends SpriteComponent
    with HasGameReference<DuskveilGame> {
  final double _baseY;
  double _bob = 0;
  bool collected = false;

  ShieldCharmEntity({required Vector2 position, required Sprite sprite})
      : _baseY = position.y,
        super(
          position: position,
          size: Vector2(10, 10),
          sprite: sprite,
          anchor: Anchor.center,
          priority: 5,
        );

  @override
  void update(double dt) {
    super.update(dt);
    _bob += dt * 3.8;
    position.y = _baseY + sin(_bob) * 1.6;
  }

  void collect() {
    if (collected) return;
    collected = true;
    game.grantShield();
    game.addScore(150);
    RetroSfx.play(SfxKind.shield);
    spawnBurst(parent!, position, CavePalette.gemLight, count: 10, speed: 80);
    spawnFloatingText(parent!, position - Vector2(0, 8), 'AEGIS!', CavePalette.gemLight);
    removeFromParent();
  }
}

class MovingPlatformEntity extends SpriteComponent
    with HasGameReference<DuskveilGame> {
  final double _originX;
  double _phase = 0;
  double deltaX = 0;

  MovingPlatformEntity({required Vector2 position, required Sprite sprite})
      : _originX = position.x,
        super(
          position: position,
          size: Vector2(24, 8),
          sprite: sprite,
          priority: 3,
        );

  @override
  void update(double dt) {
    super.update(dt);
    if (game.phase != GamePhase.playing) {
      deltaX = 0;
      return;
    }
    final prevX = position.x;
    _phase += dt * 1.7;
    position.x = _originX + sin(_phase) * 24.0;
    deltaX = position.x - prevX;
  }
}

class TimedSpikeEntity extends SpriteComponent
    with HasGameReference<DuskveilGame> {
  double _cycle = 0;
  bool isActive = false;
  bool _warn = false;

  TimedSpikeEntity({required Vector2 position, required Sprite sprite})
      : super(
          position: position,
          size: Vector2.all(kTileSize),
          sprite: sprite,
          priority: 3,
        );

  @override
  void update(double dt) {
    super.update(dt);
    if (game.phase != GamePhase.playing) return;
    _cycle = (_cycle + dt) % 3.0;
    if (_cycle < 1.35) {
      isActive = false;
      _warn = false;
    } else if (_cycle < 1.85) {
      isActive = false;
      _warn = true;
      sprite = game.art.timedSpikeWarn;
    } else {
      isActive = true;
      _warn = false;
      sprite = game.art.spikes;
    }
  }

  @override
  void render(Canvas canvas) {
    if (!isActive && !_warn) return;
    super.render(canvas);
  }
}

class BossOrbProjectile extends SpriteComponent
    with HasGameReference<DuskveilGame> {
  final Vector2 velocity;
  double _life = 4.5;

  BossOrbProjectile({
    required Vector2 position,
    required this.velocity,
    required Sprite sprite,
  }) : super(
          position: position,
          size: Vector2(8, 8),
          sprite: sprite,
          anchor: Anchor.center,
          priority: 8,
        );

  @override
  void update(double dt) {
    super.update(dt);
    if (game.phase != GamePhase.playing) return;
    _life -= dt;
    if (_life <= 0) {
      removeFromParent();
      return;
    }
    position += velocity * dt;
    final col = (position.x / kTileSize).floor();
    final row = (position.y / kTileSize).floor();
    if (game.isSolidTile(col, row)) {
      spawnBurst(parent!, position, CavePalette.rubyMid, count: 5, speed: 50);
      removeFromParent();
    }
  }
}

class SecretWallEntity extends SpriteComponent
    with HasGameReference<DuskveilGame> {
  final int col;
  final int row;
  bool broken = false;

  SecretWallEntity({
    required Vector2 position,
    required this.col,
    required this.row,
    required Sprite sprite,
  }) : super(
          position: position,
          size: Vector2.all(kTileSize),
          sprite: sprite,
          priority: 3,
        );

  void shatter() {
    if (broken) return;
    broken = true;
    game.breakSecret(col, row);
    game.addTrauma(0.28);
    game.addHitStop(0.045);
    game.addScore(100);
    final center = position + size / 2;
    spawnBurst(parent!, center, CavePalette.stoneLight, count: 12, speed: 95);
    spawnFloatingText(parent!, center - Vector2(0, 8), 'SECRET!', CavePalette.gemLight);
    removeFromParent();
  }
}

class CrumblePlatformEntity extends SpriteComponent
    with HasGameReference<DuskveilGame> {
  final int col;
  final int row;
  final double _baseX;
  int _state = 0;
  double _timer = 0;
  double _dustTimer = 0;

  CrumblePlatformEntity({
    required Vector2 position,
    required this.col,
    required this.row,
    required Sprite sprite,
  })  : _baseX = position.x,
        super(
          position: position,
          size: Vector2.all(kTileSize),
          sprite: sprite,
          priority: 3,
        );

  void trigger() {
    if (_state != 0) return;
    _state = 1;
    _timer = 0.45;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (game.phase != GamePhase.playing) return;
    if (_state == 1) {
      _timer -= dt;
      _dustTimer += dt;
      position.x = _baseX + sin(_timer * 60) * 1.2;
      if (_dustTimer >= 0.12) {
        _dustTimer = 0;
        spawnBurst(
          parent!,
          Vector2(_baseX + 8, position.y + 10),
          CavePalette.stoneMid,
          count: 2,
          speed: 25,
        );
      }
      if (_timer <= 0) {
        _state = 2;
        _timer = 2.8;
        position.x = _baseX;
        game.setCrumbleBroken(col, row, true);
        spawnBurst(
          parent!,
          position + size / 2,
          CavePalette.stoneLight,
          count: 8,
          speed: 65,
        );
      }
    } else if (_state == 2) {
      _timer -= dt;
      if (_timer <= 0) {
        _state = 0;
        game.setCrumbleBroken(col, row, false);
        spawnBurst(
          parent!,
          position + size / 2,
          CavePalette.mossLight,
          count: 5,
          speed: 40,
        );
      }
    }
  }

  @override
  void render(Canvas canvas) {
    if (_state == 2) return;
    super.render(canvas);
  }
}

class StalactiteEntity extends SpriteComponent
    with HasGameReference<DuskveilGame> {
  final double _baseX;
  int _state = 0;
  double _timer = 0;
  double _vy = 0;

  StalactiteEntity({required Vector2 position, required Sprite sprite})
      : _baseX = position.x,
        super(
          position: position,
          size: Vector2.all(kTileSize),
          sprite: sprite,
          priority: 4,
        );

  @override
  void update(double dt) {
    super.update(dt);
    if (game.phase != GamePhase.playing) return;
    final hero = game.hero;
    if (_state == 0 && hero != null) {
      final dx = (hero.position.x + hero.size.x / 2 - (_baseX + 8)).abs();
      if (dx <= 22 && hero.position.y > position.y) {
        _state = 1;
        _timer = 0.45;
        spawnBurst(
          parent!,
          Vector2(_baseX + 8, position.y + 12),
          CavePalette.stoneLight,
          count: 3,
          speed: 30,
        );
      }
    } else if (_state == 1) {
      _timer -= dt;
      position.x = _baseX + sin(_timer * 65) * 1.1;
      if (_timer <= 0) {
        _state = 2;
        position.x = _baseX;
      }
    } else if (_state == 2) {
      _vy = (_vy + 760 * dt).clamp(0.0, 320.0);
      position.y += _vy * dt;
      if (hero != null && toRect().deflate(3).overlaps(hero.toRect())) {
        hero.takeDamage(hero.facingRight ? -1 : 1);
        _shatter();
        return;
      }
      final col = ((position.x + 8) / kTileSize).floor();
      final row = ((position.y + 14) / kTileSize).floor();
      if (game.isSolidTile(col, row)) {
        _shatter();
      }
    }
  }

  void _shatter() {
    spawnBurst(
      parent!,
      position + size / 2,
      CavePalette.stoneLight,
      count: 8,
      speed: 75,
    );
    game.addTrauma(0.18);
    removeFromParent();
  }
}

enum EnemyKind { beetle, snake, bat, elite, warden, batQueen }

class EnemyEntity extends SpriteComponent with HasGameReference<DuskveilGame> {
  final EnemyKind kind;
  int direction = 1;
  int hp;
  double _animTimer = 0;
  int _frame = 0;
  double _batPhase = 0;
  double _hitFlash = 0;
  double _abilityTimer = 1.6;
  double _lungeTimer = 0;
  final double _baseY;
  bool defeated = false;

  EnemyEntity({
    required Vector2 position,
    required this.kind,
    required Sprite initialSprite,
  })  : _baseY = position.y,
        hp = (kind == EnemyKind.warden || kind == EnemyKind.batQueen)
            ? 4
            : (kind == EnemyKind.elite ? 2 : 1),
        super(
          position: position,
          size: kind == EnemyKind.beetle ||
                  kind == EnemyKind.elite ||
                  kind == EnemyKind.warden
              ? Vector2(16, 10)
              : kind == EnemyKind.snake
                  ? Vector2(16, 8)
                  : Vector2(16, 8),
          sprite: initialSprite,
          priority: 6,
        );

  double get _speed {
    final base = switch (kind) {
      EnemyKind.beetle => 30.0,
      EnemyKind.snake => 48.0,
      EnemyKind.bat => 42.0,
      EnemyKind.elite => hp == 1 ? 66.0 : 44.0,
      EnemyKind.warden => _lungeTimer > 0 ? 115.0 : (hp <= 2 ? 72.0 : 48.0),
      EnemyKind.batQueen => hp <= 2 ? 68.0 : 46.0,
    };
    final turboScale =
        game.currentDifficulty.mutator == FloorMutator.turbo ? 1.25 : 1.0;
    return base * game.currentDifficulty.enemySpeedScale * turboScale;
  }

  List<Sprite> get _frames => switch (kind) {
        EnemyKind.beetle => game.art.beetleFrames,
        EnemyKind.snake => game.art.snakeFrames,
        EnemyKind.bat => game.art.batFrames,
        EnemyKind.elite => game.art.beetleFrames,
        EnemyKind.warden => game.art.beetleFrames,
        EnemyKind.batQueen => game.art.batFrames,
      };

  @override
  void update(double dt) {
    super.update(dt);
    if (game.phase != GamePhase.playing || defeated) return;

    if (_hitFlash > 0) {
      _hitFlash = max(0.0, _hitFlash - dt);
    }
    if (_lungeTimer > 0) {
      _lungeTimer = max(0.0, _lungeTimer - dt);
    }

    if (kind == EnemyKind.warden) {
      _abilityTimer -= dt;
      if (_abilityTimer <= 0) {
        _abilityTimer = 2.4;
        final hero = game.hero;
        if (hero != null && (hero.position.y - position.y).abs() < 28) {
          direction = hero.position.x >= position.x ? 1 : -1;
          _lungeTimer = 0.55;
          spawnBurst(
            parent!,
            position + size / 2,
            CavePalette.flameOrange,
            count: 5,
            speed: 55,
          );
        }
      }
    } else if (kind == EnemyKind.batQueen) {
      _abilityTimer -= dt;
      if (_abilityTimer <= 0) {
        _abilityTimer = 2.1;
        final hero = game.hero;
        if (hero != null) {
          final dir = (hero.position + hero.size / 2) - (position + size / 2);
          if (dir.length2 > 1) {
            dir.normalize();
            parent!.add(
              BossOrbProjectile(
                position: position + size / 2,
                velocity: dir * 75.0,
                sprite: game.art.bossOrb,
              ),
            );
          }
        }
      }
    }

    _animTimer += dt;
    if (_animTimer >= 0.18) {
      _animTimer = 0;
      _frame = (_frame + 1) % _frames.length;
      sprite = _frames[_frame];
    }

    final nextX = position.x + direction * _speed * dt;
    if (kind == EnemyKind.bat || kind == EnemyKind.batQueen) {
      _batPhase += dt * 4.0;
      position.y = _baseY + sin(_batPhase) * 8.0;
      final probeCol =
          ((nextX + (direction > 0 ? size.x - 2 : 2)) / kTileSize).floor();
      final row = ((position.y + size.y / 2) / kTileSize).floor();
      if (game.isSolidTile(probeCol, row)) {
        direction = -direction;
      } else {
        position.x = nextX;
      }
    } else {
      final centerCol = ((position.x + size.x / 2) / kTileSize).floor();
      final floorRow = ((position.y + size.y + 2) / kTileSize).floor();
      final hasCenterFloor = game.isSolidTile(centerCol, floorRow);
      if (!hasCenterFloor) {
        position.y += 180.0 * dt;
        return;
      }
      final probeCol =
          ((nextX + (direction > 0 ? size.x - 2 : 2)) / kTileSize).floor();
      final bodyRow = ((position.y + size.y / 2) / kTileSize).floor();
      final hitWall = game.isSolidTile(probeCol, bodyRow);
      final hasEdgeFloor = game.isSolidTile(probeCol, floorRow);
      if (hitWall || !hasEdgeFloor) {
        direction = -direction;
      } else {
        position.x = nextX;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    if (kind == EnemyKind.elite ||
        kind == EnemyKind.warden ||
        kind == EnemyKind.batQueen) {
      final baseColor = (kind == EnemyKind.warden || kind == EnemyKind.batQueen)
          ? const Color(0x66FF7B29)
          : const Color(0x44E83B5C);
      final aura = Paint()
        ..color = _hitFlash > 0 ? const Color(0x88FFFFFF) : baseColor
        ..isAntiAlias = false;
      final pad =
          (kind == EnemyKind.warden || kind == EnemyKind.batQueen) ? 2.0 : 1.0;
      canvas.drawRect(
        Rect.fromLTWH(-pad, -pad, size.x + pad * 2, size.y + pad * 2),
        aura,
      );
    }
    super.render(canvas);
  }

  void stomp({int multiplier = 1}) {
    if (defeated) return;
    hp--;
    RetroSfx.play(SfxKind.stomp);
    if (hp > 0) {
      _hitFlash = 0.25;
      game.addTrauma(0.22);
      game.addHitStop(0.045);
      spawnBurst(
        parent!,
        position + size / 2,
        CavePalette.rubyMid,
        count: 6,
        speed: 70,
      );
      spawnFloatingText(
        parent!,
        position + Vector2(size.x / 2, -4),
        (kind == EnemyKind.warden || kind == EnemyKind.batQueen)
            ? 'HP $hp!'
            : 'CRACK!',
        CavePalette.rubyMid,
      );
      return;
    }
    defeated = true;
    final isBoss = kind == EnemyKind.warden || kind == EnemyKind.batQueen;
    final basePts = isBoss ? 500 : (kind == EnemyKind.elite ? 300 : 150);
    final pts = basePts * multiplier;
    game.addScore(pts);
    game.addTrauma(0.28 + (multiplier - 1) * 0.08);
    game.addHitStop(0.05);
    spawnBurst(
      parent!,
      position + size / 2,
      (kind == EnemyKind.elite || isBoss)
          ? CavePalette.rubyMid
          : CavePalette.goldLight,
      count: 10 + (multiplier - 1) * 3,
      speed: 85,
    );
    final label = multiplier > 1 ? '+$pts ${multiplier}x!' : '+$pts';
    spawnFloatingText(
      parent!,
      position + Vector2(size.x / 2, -4),
      label,
      multiplier > 1 ? CavePalette.gemLight : CavePalette.goldLight,
    );
    if (kind == EnemyKind.elite || isBoss) {
      parent!.add(
        GemEntity(
          position: position + Vector2(size.x / 2, 0),
          sprite: game.art.gem,
        ),
      );
    }
    removeFromParent();
  }
}
