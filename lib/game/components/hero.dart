import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flutter/services.dart';
import '../duskveil_game.dart';
import '../level_data.dart';
import '../pixel_art.dart';
import '../sfx.dart';
import 'world_entities.dart';

class PlatformerFeel {
  static const double tickRate = 60.0;
  static const double fixedDt = 1.0 / tickRate;
  static const double riseGravity = 914.29;
  static const double fallGravity = 1645.71;
  static const double jumpVelocity = -320.0;
  static const double doubleJumpVelocity = -295.0;
  static const double wallJumpVx = 150.0;
  static const double wallJumpVy = -305.0;
  static const double maxWallSlideSpeed = 55.0;
  static const double bouncePadVelocity = -410.0;
  static const double stompBounceVelocity = -230.0;
  static const double maxFallSpeed = 360.0;
  static const double runSpeed = 128.0;
  static const double climbSpeed = 76.0;
  static const double groundAccel = 1400.0;
  static const double airAccel = 910.0;
  static const double jumpCut = 0.5;
  static const double apexThreshold = 128.0;
  static const double apexHang = 0.5;
  static const int coyoteTicks = 6;
  static const int bufferTicks = 7;
  static const int cornerCorrectionPx = 4;
}

class HeroComponent extends PositionComponent
    with HasGameReference<DuskveilGame>, KeyboardHandler {
  Vector2 velocity = Vector2.zero();
  bool onGround = false;
  bool onLadder = false;
  bool facingRight = true;

  bool inputLeft = false;
  bool inputRight = false;
  bool inputUp = false;
  bool inputDown = false;
  bool _jumpHeld = false;
  bool _jumpPressedLatch = false;
  bool _jumpReleasedLatch = false;
  bool _actionPressedLatch = false;
  bool _hasDoubleJump = true;

  int _tick = 0;
  int _lastGroundTick = -1000000;
  int _lastPressTick = -1000000;
  double _accumulator = 0.0;

  double _invulnTimer = 0.0;
  double _animTimer = 0.0;
  double _actionCooldown = 0.0;
  double _needKeyCooldown = 0.0;
  double _wallDustTimer = 0.0;
  int _animFrame = 0;
  int _stompCombo = 0;
  int _wallDir = 0;
  Vector2 _visualScale = Vector2.all(1.0);

  late Sprite _currentSprite;
  final Paint _spritePaint = Paint()..isAntiAlias = false;

  static const double hitboxW = 10.0;
  static const double hitboxH = 13.0;

  HeroComponent({required Vector2 position})
      : super(
          position: position,
          size: Vector2(hitboxW, hitboxH),
          priority: 10,
        );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _currentSprite = game.art.heroIdle;
  }

  void setTouchMove(int dir) {
    inputLeft = dir < 0;
    inputRight = dir > 0;
  }

  void setTouchClimb(int dir) {
    inputUp = dir < 0;
    inputDown = dir > 0;
  }

  void pressJump() {
    if (!_jumpHeld) {
      _jumpPressedLatch = true;
    }
    _jumpHeld = true;
  }

  void releaseJump() {
    if (_jumpHeld) {
      _jumpReleasedLatch = true;
    }
    _jumpHeld = false;
  }

  void pressAction() {
    _actionPressedLatch = true;
  }

  @override
  bool onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    inputLeft = keysPressed.contains(LogicalKeyboardKey.arrowLeft) ||
        keysPressed.contains(LogicalKeyboardKey.keyA);
    inputRight = keysPressed.contains(LogicalKeyboardKey.arrowRight) ||
        keysPressed.contains(LogicalKeyboardKey.keyD);
    inputUp = keysPressed.contains(LogicalKeyboardKey.arrowUp) ||
        keysPressed.contains(LogicalKeyboardKey.keyW);
    inputDown = keysPressed.contains(LogicalKeyboardKey.arrowDown) ||
        keysPressed.contains(LogicalKeyboardKey.keyS);

    final jumpKeys = {
      LogicalKeyboardKey.space,
      LogicalKeyboardKey.keyZ,
      LogicalKeyboardKey.keyK,
    };
    if (event is KeyDownEvent && jumpKeys.contains(event.logicalKey)) {
      pressJump();
    } else if (event is KeyUpEvent && jumpKeys.contains(event.logicalKey)) {
      releaseJump();
    }

    if (event is KeyDownEvent &&
        (event.logicalKey == LogicalKeyboardKey.keyX ||
            event.logicalKey == LogicalKeyboardKey.keyJ ||
            event.logicalKey == LogicalKeyboardKey.keyE)) {
      pressAction();
    }

    if (event is KeyDownEvent &&
        (event.logicalKey == LogicalKeyboardKey.escape ||
            event.logicalKey == LogicalKeyboardKey.keyP)) {
      game.togglePause();
      return false;
    }

    if (event is KeyDownEvent && game.phase == GamePhase.gameOver) {
      if (event.logicalKey == LogicalKeyboardKey.keyR ||
          event.logicalKey == LogicalKeyboardKey.space ||
          event.logicalKey == LogicalKeyboardKey.enter) {
        game.retryStage();
      }
    } else if (event is KeyDownEvent && game.phase == GamePhase.courseClear) {
      if (event.logicalKey == LogicalKeyboardKey.space ||
          event.logicalKey == LogicalKeyboardKey.enter) {
        game.nextFloor();
      }
    }
    return false;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (game.phase != GamePhase.playing) return;

    if (_invulnTimer > 0) {
      _invulnTimer = (_invulnTimer - dt).clamp(0.0, 2.0);
    }
    if (_actionCooldown > 0) {
      _actionCooldown = (_actionCooldown - dt).clamp(0.0, 1.0);
    }
    if (_needKeyCooldown > 0) {
      _needKeyCooldown = (_needKeyCooldown - dt).clamp(0.0, 2.0);
    }
    final scaleAlpha = (dt * 14).clamp(0.0, 1.0);
    _visualScale.x += (1.0 - _visualScale.x) * scaleAlpha;
    _visualScale.y += (1.0 - _visualScale.y) * scaleAlpha;

    _accumulator += dt.clamp(0.0, 0.05);
    while (_accumulator >= PlatformerFeel.fixedDt) {
      _accumulator -= PlatformerFeel.fixedDt;
      _fixedStep(PlatformerFeel.fixedDt);
    }

    _updateAnimation(dt);
    _checkInteractions();
  }

  void _fixedStep(double dt) {
    _tick++;
    final wasOnGround = onGround;

    final jumpPressed = _jumpPressedLatch;
    final jumpReleased = _jumpReleasedLatch;
    final actionPressed = _actionPressedLatch;
    _jumpPressedLatch = false;
    _jumpReleasedLatch = false;
    _actionPressedLatch = false;

    if (actionPressed) {
      _performAction();
    }

    final centerCol = ((position.x + size.x / 2) / kTileSize).floor();
    final centerRow = ((position.y + size.y / 2) / kTileSize).floor();
    final feetRow = ((position.y + size.y - 1) / kTileSize).floor();
    final touchingLadder = game.isLadderTile(centerCol, centerRow) ||
        game.isLadderTile(centerCol, feetRow);

    if (!onLadder && touchingLadder && (inputUp || inputDown)) {
      onLadder = true;
      _hasDoubleJump = true;
      _stompCombo = 0;
      velocity.y = 0;
      position.x = centerCol * kTileSize + (kTileSize - size.x) / 2;
    }
    if (onLadder && !touchingLadder) {
      onLadder = false;
    }

    if (onGround && velocity.y >= 0) {
      _lastGroundTick = _tick;
      _hasDoubleJump = true;
    }
    if (jumpPressed) {
      _lastPressTick = _tick;
    }

    final moveDir = (inputRight ? 1 : 0) - (inputLeft ? 1 : 0);
    if (moveDir != 0) {
      facingRight = moveDir > 0;
    }

    if (onLadder) {
      velocity.x = moveDir * PlatformerFeel.runSpeed * 0.65;
      final climbDir = (inputDown ? 1 : 0) - (inputUp ? 1 : 0);
      velocity.y = climbDir * PlatformerFeel.climbSpeed;
      if (jumpPressed) {
        onLadder = false;
        velocity.y = PlatformerFeel.jumpVelocity;
        _lastPressTick = -1000000;
        _lastGroundTick = -1000000;
      }
    } else {
      final mutator = game.currentDifficulty.mutator;
      final speedScale = mutator == FloorMutator.turbo ? 1.3 : 1.0;
      final targetVx = moveDir * PlatformerFeel.runSpeed * speedScale;
      final accel =
          (onGround ? PlatformerFeel.groundAccel : PlatformerFeel.airAccel) *
              speedScale;
      if (onGround &&
          moveDir != 0 &&
          velocity.x.abs() > 40 &&
          velocity.x.sign != moveDir) {
        spawnBurst(
          parent!,
          Vector2(position.x + size.x / 2, position.y + size.y),
          CavePalette.stoneLight,
          count: 2,
          speed: 30,
        );
      }
      if (velocity.x < targetVx) {
        velocity.x = (velocity.x + accel * dt).clamp(-1000.0, targetVx);
      } else if (velocity.x > targetVx) {
        velocity.x = (velocity.x - accel * dt).clamp(targetVx, 1000.0);
      }

      _wallDir = 0;
      if (!onGround && velocity.y > 0) {
        if (inputLeft && _overlapsSolid(position.x - 1.0, position.y)) {
          _wallDir = -1;
        } else if (inputRight && _overlapsSolid(position.x + 1.0, position.y)) {
          _wallDir = 1;
        }
      }

      if (_tick - _lastPressTick <= PlatformerFeel.bufferTicks &&
          _tick - _lastGroundTick <= PlatformerFeel.coyoteTicks) {
        velocity.y = PlatformerFeel.jumpVelocity;
        onGround = false;
        _visualScale = Vector2(0.78, 1.25);
        HapticFeedback.lightImpact();
        RetroSfx.play(SfxKind.jump);
        _lastPressTick = -1000000;
        _lastGroundTick = -1000000;
        if (!_jumpHeld) {
          velocity.y *= PlatformerFeel.jumpCut;
        }
        spawnBurst(
          parent!,
          Vector2(position.x + size.x / 2, position.y + size.y),
          CavePalette.stoneLight,
          count: 4,
          speed: 45,
        );
      } else if (jumpPressed && _wallDir != 0) {
        velocity.x = -_wallDir * PlatformerFeel.wallJumpVx;
        velocity.y = PlatformerFeel.wallJumpVy;
        facingRight = _wallDir < 0;
        _hasDoubleJump = true;
        _visualScale = Vector2(0.76, 1.24);
        HapticFeedback.lightImpact();
        RetroSfx.play(SfxKind.jump);
        _lastPressTick = -1000000;
        if (!_jumpHeld) {
          velocity.y *= PlatformerFeel.jumpCut;
        }
        spawnBurst(
          parent!,
          Vector2(
            _wallDir > 0 ? position.x + size.x : position.x,
            position.y + size.y / 2,
          ),
          CavePalette.stoneLight,
          count: 5,
          speed: 55,
        );
      } else if (jumpPressed && _hasDoubleJump) {
        velocity.y = PlatformerFeel.doubleJumpVelocity;
        onGround = false;
        _hasDoubleJump = false;
        _visualScale = Vector2(0.76, 1.24);
        HapticFeedback.lightImpact();
        RetroSfx.play(SfxKind.doubleJump);
        _lastPressTick = -1000000;
        if (!_jumpHeld) {
          velocity.y *= PlatformerFeel.jumpCut;
        }
        spawnBurst(
          parent!,
          Vector2(position.x + size.x / 2, position.y + size.y),
          CavePalette.gemLight,
          count: 6,
          speed: 55,
          hasGravity: false,
        );
      }

      if (jumpReleased && velocity.y < 0) {
        velocity.y *= PlatformerFeel.jumpCut;
      }

      var g = velocity.y > 0
          ? PlatformerFeel.fallGravity
          : PlatformerFeel.riseGravity;
      if (_jumpHeld && velocity.y.abs() < PlatformerFeel.apexThreshold) {
        g *= PlatformerFeel.apexHang;
      }
      if (mutator == FloorMutator.lowGravity) {
        g *= 0.68;
      }
      final maxFall = _wallDir != 0
          ? PlatformerFeel.maxWallSlideSpeed
          : PlatformerFeel.maxFallSpeed;
      velocity.y = (velocity.y + g * dt).clamp(-1000.0, maxFall);
      if (_wallDir != 0) {
        _wallDustTimer += dt;
        if (_wallDustTimer >= 0.1) {
          _wallDustTimer = 0;
          spawnBurst(
            parent!,
            Vector2(
              _wallDir > 0 ? position.x + size.x : position.x,
              position.y + size.y / 2,
            ),
            CavePalette.stoneLight,
            count: 2,
            speed: 22,
          );
        }
      }
    }

    _moveAndCollide(dt);

    if (!wasOnGround && onGround && velocity.y >= 0) {
      _stompCombo = 0;
      _visualScale = Vector2(1.26, 0.74);
      spawnBurst(
        parent!,
        Vector2(position.x + size.x / 2, position.y + size.y),
        CavePalette.stoneLight,
        count: 5,
        speed: 40,
      );
    }

    if (onGround) {
      final feetRect = Rect.fromLTWH(position.x + 1, position.y + size.y, size.x - 2, 3);
      for (final crumble in game.world.children.whereType<CrumblePlatformEntity>()) {
        if (feetRect.overlaps(crumble.toRect())) {
          crumble.trigger();
        }
      }
      for (final plat in game.world.children.whereType<MovingPlatformEntity>()) {
        if (feetRect.overlaps(plat.toRect())) {
          position.x += plat.deltaX;
          break;
        }
      }
    }
  }

  void _moveAndCollide(double dt) {
    position.x += velocity.x * dt;
    if (_overlapsSolid(position.x, position.y)) {
      if (velocity.x > 0) {
        final col = ((position.x + size.x) / kTileSize).floor();
        position.x = col * kTileSize - size.x - 0.01;
      } else if (velocity.x < 0) {
        final col = (position.x / kTileSize).floor();
        position.x = (col + 1) * kTileSize + 0.01;
      }
      velocity.x = 0;
    }

    position.y += velocity.y * dt;
    onGround = false;
    if (_overlapsSolid(position.x, position.y)) {
      if (velocity.y > 0) {
        final row = ((position.y + size.y) / kTileSize).floor();
        position.y = row * kTileSize - size.y - 0.01;
        velocity.y = 0;
        onGround = true;
      } else if (velocity.y < 0) {
        if (!_tryCornerCorrect()) {
          final row = (position.y / kTileSize).floor();
          position.y = (row + 1) * kTileSize + 0.01;
          velocity.y = 0;
        }
      }
    }
  }

  bool _tryCornerCorrect() {
    for (var offset = 1; offset <= PlatformerFeel.cornerCorrectionPx; offset++) {
      if (!_overlapsSolid(position.x - offset, position.y)) {
        position.x -= offset;
        return true;
      }
      if (!_overlapsSolid(position.x + offset, position.y)) {
        position.x += offset;
        return true;
      }
    }
    return false;
  }

  bool _overlapsSolid(double x, double y) {
    final left = (x / kTileSize).floor();
    final right = ((x + size.x - 0.01) / kTileSize).floor();
    final top = (y / kTileSize).floor();
    final bottom = ((y + size.y - 0.01) / kTileSize).floor();

    for (var r = top; r <= bottom; r++) {
      for (var c = left; c <= right; c++) {
        if (game.isSolidTile(c, r)) return true;
      }
    }

    final heroRect = Rect.fromLTWH(x, y, size.x, size.y);
    for (final crate in game.world.children.whereType<CrateEntity>()) {
      if (!crate.broken && heroRect.overlaps(crate.toRect())) {
        return true;
      }
    }
    for (final plat in game.world.children.whereType<MovingPlatformEntity>()) {
      if (heroRect.overlaps(plat.toRect())) {
        return true;
      }
    }
    return false;
  }

  void _performAction() {
    if (_actionCooldown > 0) return;
    _actionCooldown = 0.28;
    HapticFeedback.lightImpact();
    RetroSfx.play(SfxKind.slash);
    game.addTrauma(0.1);

    final slashX = facingRight ? position.x + size.x - 2 : position.x - 16;
    parent!.add(
      SlashArcComponent(
        position: Vector2(slashX, position.y - 1),
        facingRight: facingRight,
      ),
    );

    final reachRect = Rect.fromLTWH(slashX, position.y - 2, 18, size.y + 4);

    for (final crate in game.world.children.whereType<CrateEntity>().toList()) {
      if (!crate.broken && reachRect.overlaps(crate.toRect())) {
        crate.smash();
      }
    }
    for (final chest in game.world.children.whereType<ChestEntity>().toList()) {
      if (!chest.opened && reachRect.overlaps(chest.toRect())) {
        chest.open();
      }
    }
    for (final wall in game.world.children.whereType<SecretWallEntity>().toList()) {
      if (!wall.broken && reachRect.overlaps(wall.toRect())) {
        wall.shatter();
      }
    }
    for (final arrow in game.world.children.whereType<ArrowProjectile>().toList()) {
      if (reachRect.overlaps(arrow.toRect())) {
        game.addScore(25);
        spawnBurst(parent!, arrow.position, CavePalette.steelLight, count: 6, speed: 75);
        spawnFloatingText(parent!, arrow.position - Vector2(0, 6), '+25', CavePalette.steelLight);
        arrow.removeFromParent();
      }
    }
    for (final orb in game.world.children.whereType<BossOrbProjectile>().toList()) {
      if (reachRect.overlaps(orb.toRect())) {
        game.addScore(50);
        spawnBurst(parent!, orb.position, CavePalette.goldLight, count: 6, speed: 75);
        spawnFloatingText(parent!, orb.position - Vector2(0, 6), '+50', CavePalette.goldLight);
        orb.removeFromParent();
      }
    }
    for (final enemy in game.world.children.whereType<EnemyEntity>().toList()) {
      if (!enemy.defeated && reachRect.overlaps(enemy.toRect())) {
        enemy.stomp();
      }
    }
  }

  void _checkInteractions() {
    if (position.y > game.currentLevel.heightTiles * kTileSize + 16) {
      game.damageHero();
      return;
    }

    final heroRect = toRect();

    for (final coin in game.world.children.whereType<CoinEntity>().toList()) {
      if (!coin.collected && heroRect.overlaps(coin.toRect())) {
        coin.collect();
      }
    }

    for (final gem in game.world.children.whereType<GemEntity>().toList()) {
      if (!gem.collected && heroRect.overlaps(gem.toRect())) {
        gem.collect();
      }
    }

    for (final chest in game.world.children.whereType<ChestEntity>().toList()) {
      if (!chest.opened && heroRect.overlaps(chest.toRect())) {
        chest.open();
      }
    }

    for (final pad in game.world.children.whereType<BouncePadEntity>()) {
      if (velocity.y >= 0 && heroRect.overlaps(pad.toRect())) {
        pad.bounce();
        velocity.y = PlatformerFeel.bouncePadVelocity;
        onGround = false;
        _hasDoubleJump = true;
        _visualScale = Vector2(0.72, 1.3);
        HapticFeedback.lightImpact();
        break;
      }
    }

    for (final shield in game.world.children.whereType<ShieldCharmEntity>().toList()) {
      if (!shield.collected && heroRect.overlaps(shield.toRect())) {
        shield.collect();
      }
    }

    for (final key in game.world.children.whereType<KeyEntity>().toList()) {
      if (!key.collected && heroRect.overlaps(key.toRect())) {
        key.collect();
      }
    }

    for (final door in game.world.children.whereType<ExitDoorEntity>()) {
      if (heroRect.overlaps(door.toRect().deflate(2))) {
        if (game.hasKey) {
          door.unlock();
          game.clearCourse();
        } else if (_needKeyCooldown <= 0) {
          _needKeyCooldown = 1.2;
          spawnFloatingText(
            parent!,
            position - Vector2(0, 8),
            'NEED KEY!',
            CavePalette.rubyMid,
          );
        }
        return;
      }
    }

    for (final enemy in game.world.children.whereType<EnemyEntity>().toList()) {
      if (enemy.defeated) continue;
      final enemyRect = enemy.toRect();
      if (!heroRect.overlaps(enemyRect)) continue;
      final isStomp = velocity.y > 0 &&
          (position.y + size.y) - enemyRect.top <= 7.0;
      if (isStomp) {
        _stompCombo++;
        enemy.stomp(multiplier: _stompCombo.clamp(1, 4));
        velocity.y = PlatformerFeel.stompBounceVelocity;
        onGround = false;
        _visualScale = Vector2(0.8, 1.22);
        HapticFeedback.lightImpact();
      } else {
        takeDamage(enemyRect.center.dx < heroRect.center.dx ? 1 : -1);
      }
    }

    for (final arrow
        in game.world.children.whereType<ArrowProjectile>().toList()) {
      if (heroRect.overlaps(arrow.toRect().deflate(1))) {
        arrow.removeFromParent();
        takeDamage(arrow.direction);
      }
    }

    for (final orb
        in game.world.children.whereType<BossOrbProjectile>().toList()) {
      if (heroRect.overlaps(orb.toRect().deflate(1))) {
        orb.removeFromParent();
        takeDamage(orb.velocity.x >= 0 ? 1 : -1);
      }
    }

    for (final spike in game.world.children.whereType<TimedSpikeEntity>()) {
      if (spike.isActive && heroRect.overlaps(spike.toRect().deflate(2))) {
        takeDamage(facingRight ? -1 : 1);
        break;
      }
    }

    final left = ((position.x + 2) / kTileSize).floor();
    final right = ((position.x + size.x - 2) / kTileSize).floor();
    final bottom = ((position.y + size.y - 1) / kTileSize).floor();
    for (var c = left; c <= right; c++) {
      if (game.isSpikeTile(c, bottom)) {
        takeDamage(facingRight ? -1 : 1);
        break;
      }
    }
  }

  void takeDamage(int knockDir) {
    if (_invulnTimer > 0 || game.phase != GamePhase.playing) return;
    if (game.consumeShield()) {
      _invulnTimer = 1.0;
      onLadder = false;
      velocity.y = -180;
      velocity.x = knockDir * 110.0;
      game.addHitStop(0.06);
      game.addTrauma(0.35);
      HapticFeedback.mediumImpact();
      RetroSfx.play(SfxKind.shield);
      spawnBurst(
        parent!,
        position + size / 2,
        CavePalette.gemLight,
        count: 12,
        speed: 90,
      );
      spawnFloatingText(
        parent!,
        position - Vector2(0, 8),
        'SHIELDED!',
        CavePalette.gemLight,
      );
      return;
    }
    onLadder = false;
    velocity.y = -180;
    velocity.x = knockDir * 110.0;
    game.addHitStop(0.07);
    HapticFeedback.mediumImpact();
    spawnBurst(
      parent!,
      position + size / 2,
      CavePalette.rubyMid,
      count: 10,
      speed: 80,
    );
    game.damageHero();
  }

  void _updateAnimation(double dt) {
    if (onLadder) {
      if (velocity.y.abs() > 5) {
        _animTimer += dt;
        if (_animTimer >= 0.16) {
          _animTimer = 0;
          _animFrame = (_animFrame + 1) % game.art.heroClimb.length;
        }
      }
      _currentSprite = game.art.heroClimb[_animFrame % game.art.heroClimb.length];
    } else if (!onGround) {
      _currentSprite = game.art.heroJump;
    } else if (velocity.x.abs() > 12) {
      _animTimer += dt;
      if (_animTimer >= 0.12) {
        _animTimer = 0;
        _animFrame = (_animFrame + 1) % game.art.heroRun.length;
      }
      _currentSprite = game.art.heroRun[_animFrame % game.art.heroRun.length];
    } else {
      _currentSprite = game.art.heroIdle;
    }
  }

  @override
  void render(Canvas canvas) {
    if (_invulnTimer > 0 && (_invulnTimer * 14).floor().isEven) {
      return;
    }
    canvas.save();
    canvas.translate(size.x / 2, size.y);
    canvas.scale(_visualScale.x, _visualScale.y);
    canvas.translate(-size.x / 2, -size.y);
    if (!facingRight) {
      canvas.translate(size.x, 0);
      canvas.scale(-1, 1);
    }
    _currentSprite.render(
      canvas,
      position: Vector2(-3, -1),
      size: Vector2(16, 14),
      overridePaint: _spritePaint,
    );
    canvas.restore();
  }
}
