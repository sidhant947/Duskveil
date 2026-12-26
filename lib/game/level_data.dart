import 'dart:collection';
import 'dart:math';

class LevelDefinition {
  final String code;
  final String name;
  final List<String> rows;

  const LevelDefinition({
    required this.code,
    required this.name,
    required this.rows,
  });

  int get widthTiles => rows[0].length;
  int get heightTiles => rows.length;
}

const double kTileSize = 16.0;

class StageMeta {
  final String code;
  final String name;
  final int seed;

  const StageMeta({
    required this.code,
    required this.name,
    required this.seed,
  });
}

const List<StageMeta> kStageMetas = [
  StageMeta(code: '1-1', name: 'MOSSY ENTRANCE', seed: 101),
  StageMeta(code: '1-2', name: 'ARROW CAVERNS', seed: 202),
  StageMeta(code: '1-3', name: 'DEEP RUINS', seed: 303),
];

enum FloorMutator {
  none,
  goldRush,
  lowGravity,
  turbo,
  deepDark;

  String get label => switch (this) {
        FloorMutator.none => '',
        FloorMutator.goldRush => 'GOLD RUSH',
        FloorMutator.lowGravity => 'LOW GRAV',
        FloorMutator.turbo => 'TURBO',
        FloorMutator.deepDark => 'DARKNESS',
      };

  String get shortTag => switch (this) {
        FloorMutator.none => '',
        FloorMutator.goldRush => '2X GOLD',
        FloorMutator.lowGravity => 'LOW GRAV',
        FloorMutator.turbo => 'TURBO',
        FloorMutator.deepDark => 'DARK',
      };

  static FloorMutator forFloor(int floor) {
    if (floor < 2 || floor % 2 != 0) return FloorMutator.none;
    final idx = 1 + (((floor ~/ 2) - 1) % 4);
    return FloorMutator.values[idx];
  }
}

class FloorDifficulty {
  final int floor;
  final int chunkCount;
  final double enemySpeedScale;
  final double arrowCooldown;
  final double eliteChance;
  final bool isGuardianFloor;
  final int zoneIndex;
  final String zoneName;
  final FloorMutator mutator;

  const FloorDifficulty({
    required this.floor,
    required this.chunkCount,
    required this.enemySpeedScale,
    required this.arrowCooldown,
    required this.eliteChance,
    required this.isGuardianFloor,
    required this.zoneIndex,
    required this.zoneName,
    required this.mutator,
  });

  static const List<String> _zoneNames = [
    'MOSSY DEPTHS',
    'ARROW CAVERNS',
    'DEEP RUINS',
    'OBSIDIAN SPIRE',
  ];

  factory FloorDifficulty.forFloor(int floor) {
    final f = floor < 1 ? 1 : floor;
    final zoneIdx = ((f - 1) ~/ 3) % _zoneNames.length;
    return FloorDifficulty(
      floor: f,
      chunkCount: min(10, 4 + (f - 1) ~/ 2),
      enemySpeedScale: 1.0 + min(0.65, (f - 1) * 0.06),
      arrowCooldown: max(1.25, 2.2 - (f - 1) * 0.08),
      eliteChance: f < 3 ? 0.0 : min(0.55, (f - 2) * 0.08),
      isGuardianFloor: f % 5 == 0,
      zoneIndex: zoneIdx,
      zoneName: _zoneNames[zoneIdx],
      mutator: FloorMutator.forFloor(f),
    );
  }
}

List<LevelDefinition> get kLevels => List<LevelDefinition>.generate(
      kStageMetas.length,
      (i) => LevelGenerator.forFloor(i + 1),
    );

class LevelSolver {
  static bool isSolvable(LevelDefinition level) {
    final w = level.widthTiles;
    final h = level.heightTiles;

    int? sx, sy, ex, ey, kx, ky;
    for (var r = 0; r < h; r++) {
      for (var c = 0; c < w; c++) {
        final ch = level.rows[r][c];
        if (ch == 'S') {
          sx = c;
          sy = r;
        } else if (ch == 'E') {
          ex = c;
          ey = r;
        } else if (ch == 'K') {
          kx = c;
          ky = r;
        }
      }
    }
    if (sx == null || sy == null || ex == null || ey == null) return false;

    String at(int c, int r) {
      if (c < 0 || c >= w || r < 0) return '#';
      if (r >= h) return '.';
      return level.rows[r][c];
    }

    bool isSolid(int c, int r) {
      final ch = at(c, r);
      return ch == '#' ||
          ch == '=' ||
          ch == '>' ||
          ch == '<' ||
          ch == '?' ||
          ch == '-' ||
          ch == 'M';
    }

    bool isLadder(int c, int r) => at(c, r) == 'H';
    bool isSpike(int c, int r) => at(c, r) == '^';

    bool isStandable(int c, int r) {
      if (c < 0 || c >= w || r < 0 || r >= h) return false;
      if (isSolid(c, r) || isSpike(c, r)) return false;
      return isLadder(c, r) || isSolid(c, r + 1) || isLadder(c, r + 1);
    }

    final visited = List.generate(h, (_) => List.filled(w, false));
    final queue = Queue<(int, int)>();

    void enqueue(int c, int r) {
      if (c < 0 || c >= w || r < 0 || r >= h) return;
      if (visited[r][c] || isSolid(c, r) || isSpike(c, r)) return;
      visited[r][c] = true;
      queue.add((c, r));
    }

    enqueue(sx, sy);

    var foundE = false;
    var foundK = kx == null || ky == null;

    while (queue.isNotEmpty) {
      final (c, r) = queue.removeFirst();
      if (c == ex && r == ey) foundE = true;
      if (kx != null && ky != null && c == kx && r == ky) foundK = true;
      if (foundE && foundK) return true;

      for (final dc in [-1, 1]) {
        final nc = c + dc;
        if (isStandable(nc, r)) {
          enqueue(nc, r);
        }
      }

      if (isLadder(c, r)) {
        if (!isSolid(c, r - 1) && !isSpike(c, r - 1)) {
          enqueue(c, r - 1);
        }
        if (!isSolid(c, r + 1) && !isSpike(c, r + 1)) {
          enqueue(c, r + 1);
        }
      } else if (isLadder(c, r + 1)) {
        enqueue(c, r + 1);
      }

      if (!isLadder(c, r) && !isSolid(c, r + 1)) {
        for (var nr = r + 1; nr < h; nr++) {
          if (isSpike(c, nr) || isSolid(c, nr)) break;
          if (isStandable(c, nr)) {
            enqueue(c, nr);
            break;
          }
        }
      }

      if (isStandable(c, r)) {
        final canJump1 = !isSolid(c, r - 1);
        final canJump2 = canJump1 && !isSolid(c, r - 2);

        for (var dx = -3; dx <= 3; dx++) {
          for (var dy = -2; dy <= 0; dy++) {
            if (dx == 0 && dy == 0) continue;
            if (dx.abs() == 3 && dy < -1) continue;
            if (dy == -1 && !canJump1) continue;
            if (dy == -2 && !canJump2) continue;

            final nc = c + dx;
            final nr = r + dy;
            if (nc < 0 || nc >= w || nr < 0 || nr >= h) continue;
            if (isSolid(nc, nr) || isSpike(nc, nr)) continue;

            var blocked = false;
            final stepX = dx.sign;
            if (stepX != 0) {
              for (var cx = c + stepX; cx != nc; cx += stepX) {
                if (isSolid(cx, nr)) {
                  blocked = true;
                  break;
                }
              }
            }
            if (blocked) continue;

            if (isStandable(nc, nr)) {
              enqueue(nc, nr);
            } else {
              for (var fr = nr + 1; fr < h; fr++) {
                if (isSpike(nc, fr) || isSolid(nc, fr)) break;
                if (isStandable(nc, fr)) {
                  enqueue(nc, fr);
                  break;
                }
              }
            }
          }
        }
      }
    }

    return false;
  }
}

class LevelGenerator {
  static const int _height = 12;

  static LevelDefinition generate(int stageIndex, {int? seed}) {
    final idx = stageIndex.clamp(0, kStageMetas.length - 1);
    return forFloor(idx + 1, seed: seed ?? kStageMetas[idx].seed);
  }

  static LevelDefinition forFloor(int floor, {int? seed}) {
    final diff = FloorDifficulty.forFloor(floor);
    final baseSeed = seed ?? (101 + diff.floor * 7919);

    for (var attempt = 0; attempt < 25; attempt++) {
      final level = _build(diff, baseSeed + attempt);
      if (LevelSolver.isSolvable(level)) {
        return level;
      }
    }
    return _build(diff, baseSeed);
  }

  static LevelDefinition _build(FloorDifficulty diff, int seed) {
    final rng = Random(seed);
    final chunks = <List<String>>[
      _entranceChunk(),
    ];

    final pool = diff.floor <= 2
        ? [0, 1, 2, 5, 0, 2]
        : diff.floor <= 5
            ? [0, 1, 2, 3, 4, 5, 3]
            : [2, 3, 4, 3, 4, 5, 1];

    final count = diff.chunkCount;
    final keySlot = count - 1;
    for (var i = 0; i < count; i++) {
      if (i == keySlot) {
        chunks.add(
          diff.isGuardianFloor
              ? _guardianArenaChunk(rng, diff)
              : _keyVaultChunk(rng, diff),
        );
        continue;
      }
      final pick = pool[(i + rng.nextInt(pool.length)) % pool.length];
      chunks.add(switch (pick) {
        0 => _spikeHopChunk(rng),
        1 => _ladderShaftChunk(rng, diff),
        2 => _enemyBridgeChunk(rng, diff),
        3 => _arrowCorridorChunk(rng, diff),
        5 => _secretAlcoveChunk(rng),
        _ => _batChasmChunk(rng),
      });
    }

    chunks.add(_exitChunk());

    final rows = List<String>.generate(_height, (r) {
      final buf = StringBuffer('#');
      for (final chunk in chunks) {
        buf.write(chunk[r]);
      }
      buf.write('#');
      return buf.toString();
    });

    final decorated = _addCeilingStalactites(rows, rng, diff.floor);
    final code = 'FL ${diff.floor.toString().padLeft(2, '0')}';
    final name = diff.isGuardianFloor
        ? '${diff.zoneName} - GUARDIAN'
        : diff.zoneName;
    return LevelDefinition(code: code, name: name, rows: decorated);
  }

  static List<String> _addCeilingStalactites(
    List<String> rows,
    Random rng,
    int floor,
  ) {
    final chars = rows.map((r) => r.split('')).toList();
    final w = chars[0].length;
    final mod = max(6, 14 - (floor - 1));
    for (var c = 5; c < w - 5; c++) {
      if (chars[1][c] == '.' &&
          chars[2][c] == '.' &&
          chars[3][c] == '.' &&
          chars[4][c] == '.') {
        final roll = rng.nextInt(mod);
        if (roll == 0) {
          chars[1][c] = 'V';
        } else if (roll == 1) {
          chars[1][c] = '#';
        }
      }
    }
    return chars.map((r) => r.join()).toList();
  }

  static List<String> _entranceChunk() {
    return [
      '#######',
      '.......',
      '..t....',
      '.......',
      '.......',
      '.......',
      '....c..',
      '.S..t..',
      '=======',
      '#######',
      '#######',
      '#######',
    ];
  }

  static List<String> _exitChunk() {
    return [
      '#######',
      '.......',
      '..t..t.',
      '.......',
      '.......',
      '.......',
      '.......',
      '..t.E..',
      '=======',
      '#######',
      '#######',
      '#######',
    ];
  }

  static List<String> _spikeHopChunk(Random rng) {
    final wide = rng.nextBool();
    final gem = rng.nextBool() ? 'g' : 'c';
    if (wide) {
      return [
        '#########',
        '.........',
        '....t....',
        '.........',
        '.........',
        '....$gem....',
        '.........',
        '.........',
        '===...===',
        '###^^^###',
        '#########',
        '#########',
      ];
    }
    return [
      '########',
      '........',
      '...t....',
      '........',
      '........',
      '...c.c..',
      '........',
      '........',
      '===..===',
      '###^^###',
      '########',
      '########',
    ];
  }

  static List<String> _ladderShaftChunk(Random rng, FloorDifficulty diff) {
    final enemy = rng.nextDouble() < diff.eliteChance
        ? '4'
        : (diff.floor == 1 ? '1' : '2');
    final reward = rng.nextBool() ? 'C' : 'B';
    return [
      '##########',
      '..........',
      '..t....t..',
      '..........',
      '.....c..$reward.',
      '..H.======',
      '..H.......',
      '..H..$enemy....',
      '==========',
      '##########',
      '##########',
      '##########',
    ];
  }

  static List<String> _enemyBridgeChunk(Random rng, FloorDifficulty diff) {
    final enemy = rng.nextDouble() < diff.eliteChance
        ? '4'
        : (diff.floor >= 2 && rng.nextBool() ? '2' : '1');
    final prop = rng.nextBool() ? 'B' : 'c';
    return [
      '##########',
      '..........',
      '....t.....',
      '..........',
      '...c.c....',
      '...====...',
      '..........',
      '..$prop....$enemy..',
      '====..====',
      '####^^####',
      '##########',
      '##########',
    ];
  }

  static List<String> _arrowCorridorChunk(Random rng, FloorDifficulty diff) {
    final dir = rng.nextBool() ? '<' : '>';
    final loot = diff.floor >= 2 ? 'g' : 'c';
    final hazard = diff.floor >= 2 ? 'T' : '.';
    return [
      '##########',
      '..........',
      '..t....t..',
      '..........',
      '....$loot.....',
      '...====...',
      '..........',
      '..$hazard..$dir....',
      '==========',
      '##########',
      '##########',
      '##########',
    ];
  }

  static List<String> _batChasmChunk(Random rng) {
    final loot = rng.nextBool() ? 'g' : 'c';
    return [
      '###########',
      '...........',
      '....3......',
      '...........',
      '.....$loot.....',
      '...........',
      '...........',
      '.Jt.....t..',
      '===..M..===',
      '##.......##',
      '##..^^^..##',
      '##..###..##',
    ];
  }

  static List<String> _secretAlcoveChunk(Random rng) {
    final loot = rng.nextBool() ? 'A' : 'C';
    return [
      '##########',
      '..........',
      '..t....t..',
      '..........',
      '..c.......',
      '..===.....',
      '.....###..',
      '.....?$loot#..',
      '==========',
      '##########',
      '##########',
      '##########',
    ];
  }

  static List<String> _keyVaultChunk(Random rng, FloorDifficulty diff) {
    final guard = rng.nextDouble() < diff.eliteChance || diff.floor >= 3
        ? '4'
        : (diff.floor >= 2 ? '2' : '1');
    return [
      '###########',
      '...........',
      '..t.....t..',
      '...........',
      '......K....',
      '..H..====..',
      '..H........',
      '..H.....$guard..',
      '====---====',
      '####...####',
      '####^^^####',
      '###########',
    ];
  }

  static List<String> _guardianArenaChunk(Random rng, FloorDifficulty diff) {
    final boss = diff.floor % 10 == 0 ? '6' : '5';
    return [
      '#############',
      '.............',
      '..t...t...t..',
      '.............',
      '......K......',
      '..H..====..H.',
      '..H........H.',
      '..H.4...$boss..H.',
      '=============',
      '#############',
      '#############',
      '#############',
    ];
  }
}
