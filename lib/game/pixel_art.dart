import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

class CavePalette {
  static const Color bgDeep = Color(0xFF141013);
  static const Color bgMid = Color(0xFF211A24);
  static const Color bgFar = Color(0xFF2E2433);
  static const Color stoneDark = Color(0xFF3A323D);
  static const Color stoneMid = Color(0xFF564B59);
  static const Color stoneLight = Color(0xFF786B7A);
  static const Color mossDark = Color(0xFF355432);
  static const Color mossMid = Color(0xFF527D44);
  static const Color mossLight = Color(0xFF7EAD58);
  static const Color woodDark = Color(0xFF4D2E1B);
  static const Color woodMid = Color(0xFF7A4B2A);
  static const Color woodLight = Color(0xFFA86D3E);
  static const Color goldDark = Color(0xFFC47A1C);
  static const Color goldMid = Color(0xFFFFC825);
  static const Color goldLight = Color(0xFFFFF28C);
  static const Color gemDark = Color(0xFF1B8A8F);
  static const Color gemMid = Color(0xFF3CE6D6);
  static const Color gemLight = Color(0xFFB8FFF6);
  static const Color rubyDark = Color(0xFF991B3A);
  static const Color rubyMid = Color(0xFFE83B5C);
  static const Color heroSkin = Color(0xFFF2BA8C);
  static const Color heroHat = Color(0xFFB84435);
  static const Color heroHatDark = Color(0xFF7D2721);
  static const Color heroTunic = Color(0xFF45785C);
  static const Color heroPants = Color(0xFF3A2D34);
  static const Color flameOrange = Color(0xFFFF7B29);
  static const Color flameYellow = Color(0xFFFFE159);
  static const Color steelDark = Color(0xFF474E5C);
  static const Color steelLight = Color(0xFFABB7C7);
  static const Color beetleShell = Color(0xFF4769A6);
  static const Color beetleHighlight = Color(0xFF76A4E8);
  static const Color snakeGreen = Color(0xFF59A845);
  static const Color snakeDark = Color(0xFF32632C);
  static const Color batPurple = Color(0xFF6B4178);
  static const Color batDark = Color(0xFF41264A);
  static const Color eyeRed = Color(0xFFFF384F);
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF0E0B0D);

  static const Map<String, Color> chars = {
    '.': Color(0x00000000),
    'k': black,
    'w': white,
    'd': stoneDark,
    's': stoneMid,
    'l': stoneLight,
    'M': mossDark,
    'm': mossMid,
    'g': mossLight,
    'B': woodDark,
    'b': woodMid,
    'o': woodLight,
    'G': goldDark,
    'y': goldMid,
    'Y': goldLight,
    'c': gemDark,
    'C': gemMid,
    'I': gemLight,
    'R': rubyDark,
    'r': rubyMid,
    'p': heroSkin,
    'H': heroHatDark,
    'h': heroHat,
    't': heroTunic,
    'n': heroPants,
    'F': flameOrange,
    'f': flameYellow,
    'S': steelDark,
    'L': steelLight,
    'e': beetleShell,
    'E': beetleHighlight,
    'v': snakeGreen,
    'V': snakeDark,
    'u': batPurple,
    'U': batDark,
    'x': eyeRed,
  };
}

class HeroSkin {
  final String id;
  final String name;
  final String subtitle;
  final int price;
  final Color accent;
  final Map<String, Color> overrides;

  const HeroSkin({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.price,
    required this.accent,
    required this.overrides,
  });
}

const List<HeroSkin> kHeroSkins = [
  HeroSkin(
    id: 'explorer',
    name: 'EXPLORER',
    subtitle: 'CAVERN CLASSIC',
    price: 0,
    accent: CavePalette.heroHat,
    overrides: {},
  ),
  HeroSkin(
    id: 'moss',
    name: 'MOSS RANGER',
    subtitle: 'DEEPWOODS SCOUT',
    price: 1000,
    accent: CavePalette.mossLight,
    overrides: {
      'h': CavePalette.mossMid,
      'H': CavePalette.mossDark,
      't': CavePalette.woodMid,
      'n': CavePalette.woodDark,
      'B': CavePalette.stoneDark,
    },
  ),
  HeroSkin(
    id: 'slate',
    name: 'STONE WARDEN',
    subtitle: 'CRYPT SENTINEL',
    price: 2500,
    accent: CavePalette.stoneLight,
    overrides: {
      'h': CavePalette.stoneMid,
      'H': CavePalette.stoneDark,
      't': CavePalette.steelDark,
      'n': CavePalette.bgMid,
      'B': CavePalette.stoneDark,
    },
  ),
  HeroSkin(
    id: 'ember',
    name: 'PYROMANCER',
    subtitle: 'ASH & FLAME',
    price: 5000,
    accent: CavePalette.flameOrange,
    overrides: {
      'h': CavePalette.flameOrange,
      'H': CavePalette.rubyDark,
      't': CavePalette.stoneDark,
      'n': CavePalette.bgMid,
      'B': CavePalette.goldDark,
    },
  ),
  HeroSkin(
    id: 'crimson',
    name: 'BLOOD KNIGHT',
    subtitle: 'RUBY VANGUARD',
    price: 10000,
    accent: CavePalette.rubyMid,
    overrides: {
      'h': CavePalette.rubyMid,
      'H': CavePalette.rubyDark,
      't': CavePalette.steelDark,
      'n': CavePalette.rubyDark,
      'B': CavePalette.black,
    },
  ),
  HeroSkin(
    id: 'aegis',
    name: 'GEM KNIGHT',
    subtitle: 'CRYSTAL GUARD',
    price: 18000,
    accent: CavePalette.gemMid,
    overrides: {
      'h': CavePalette.steelLight,
      'H': CavePalette.steelDark,
      't': CavePalette.gemDark,
      'n': CavePalette.steelDark,
      'B': CavePalette.beetleShell,
    },
  ),
  HeroSkin(
    id: 'cobalt',
    name: 'BEETLE GUARD',
    subtitle: 'CARAPACE ARMOR',
    price: 30000,
    accent: CavePalette.beetleHighlight,
    overrides: {
      'h': CavePalette.beetleHighlight,
      'H': CavePalette.beetleShell,
      't': CavePalette.beetleShell,
      'n': CavePalette.steelDark,
      'B': CavePalette.stoneDark,
    },
  ),
  HeroSkin(
    id: 'shadow',
    name: 'NIGHTSTALKER',
    subtitle: 'VEIL SHADOW',
    price: 50000,
    accent: CavePalette.batPurple,
    overrides: {
      'h': CavePalette.batPurple,
      'H': CavePalette.batDark,
      't': CavePalette.bgMid,
      'n': CavePalette.black,
      'B': CavePalette.rubyDark,
    },
  ),
  HeroSkin(
    id: 'frost',
    name: 'GLACIER SAGE',
    subtitle: 'FROSTBORN',
    price: 75000,
    accent: CavePalette.gemLight,
    overrides: {
      'h': CavePalette.gemLight,
      'H': CavePalette.gemMid,
      't': CavePalette.beetleHighlight,
      'n': CavePalette.beetleShell,
      'B': CavePalette.steelLight,
    },
  ),
  HeroSkin(
    id: 'gilded',
    name: 'GOLD BARON',
    subtitle: 'SUNKEN ROYALTY',
    price: 100000,
    accent: CavePalette.goldMid,
    overrides: {
      'h': CavePalette.goldMid,
      'H': CavePalette.goldDark,
      't': CavePalette.rubyMid,
      'n': CavePalette.rubyDark,
      'B': CavePalette.goldDark,
    },
  ),
];

HeroSkin heroSkinById(String id) {
  for (final s in kHeroSkins) {
    if (s.id == id) return s;
  }
  return kHeroSkins.first;
}

class PixelArtBank {
  late final Sprite mossyTop;
  late final Sprite stoneTile;
  late final Sprite ladder;
  late final Sprite spikes;
  late final Sprite arrowTrapRight;
  late final Sprite arrowTrapLeft;
  late final Sprite arrowRight;
  late final Sprite arrowLeft;
  late final Sprite entranceDoor;
  late final Sprite exitLocked;
  late final Sprite exitOpen;
  late final Sprite crate;
  late final Sprite chestClosed;
  late final Sprite chestOpen;
  late final Sprite keySprite;
  late final Sprite secretWall;
  late final Sprite crumbleTile;
  late final Sprite stalactite;
  late final Sprite bouncePad;
  late final Sprite shieldCharm;
  late final Sprite movingPlatform;
  late final Sprite timedSpikeWarn;
  late final Sprite bossOrb;
  late final List<Sprite> torchFrames;
  late final List<Sprite> coinFrames;
  late final Sprite gem;
  late final Sprite heroIdle;
  late final List<Sprite> heroRun;
  late final Sprite heroJump;
  late final List<Sprite> heroClimb;
  late final List<Sprite> beetleFrames;
  late final List<Sprite> snakeFrames;
  late final List<Sprite> batFrames;

  static Future<PixelArtBank> load({String skinId = 'explorer'}) async {
    final bank = PixelArtBank();
    await bank._bakeAll(heroSkinById(skinId));
    return bank;
  }

  static Future<Sprite> bakeHeroPreview(HeroSkin skin) {
    return _bake(_heroIdleRows, overrides: skin.overrides);
  }

  static Future<Sprite> _bake(
    List<String> rows, {
    Map<String, Color>? overrides,
  }) async {
    final h = rows.length;
    final w = rows[0].length;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final paint = Paint()..isAntiAlias = false;

    for (var y = 0; y < h; y++) {
      final row = rows[y];
      for (var x = 0; x < w; x++) {
        final ch = row[x];
        if (ch == '.') continue;
        final color = overrides?[ch] ?? CavePalette.chars[ch];
        if (color == null || color.a == 0) continue;
        paint.color = color;
        canvas.drawRect(
          Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1),
          paint,
        );
      }
    }

    final picture = recorder.endRecording();
    final image = await picture.toImage(w, h);
    return Sprite(image);
  }

  static const List<String> _heroIdleRows = [
    '....kkkkkk......',
    '...khhhhhhk.....',
    '..kHHHHHHHHk....',
    '..kppppppppk....',
    '..kppkppkppk....',
    '..kppppppppk....',
    '...kttttttk.....',
    '..kttttttttk....',
    '..kpttttttpk....',
    '...kttttttk.....',
    '...knnnnnnk.....',
    '...knk..knk.....',
    '...knk..knk.....',
    '..kBBk..kBBk....',
  ];

  Future<void> _bakeAll(HeroSkin skin) async {
    mossyTop = await _bake([
      'ggggmggmggggmggg',
      'gmmgmmmmgmmgmmgm',
      'MMmMMMMmMMMmMMmM',
      'dMddddddddMdMddd',
      'ssssssssssssssss',
      'sllssddssllssdds',
      'sssssddssssssdds',
      'dddddddddddddddd',
      'dssllssddssllssd',
      'dssssssddssssssd',
      'dddddddsdddddddd',
      'ssllssddssllsssd',
      'ssssssddsssssssd',
      'dddddddddddddddd',
      'ddssllssddssllss',
      'ddssssssddssssss',
    ]);

    stoneTile = await _bake([
      'dddddddddddddddd',
      'sllssddssllssdds',
      'sssssddssssssdds',
      'dddddddddddddddd',
      'dssllssddssllssd',
      'dssssssddssssssd',
      'dddddddddddddddd',
      'ssllssddssllsssd',
      'ssssssddsssssssd',
      'dddddddddddddddd',
      'dssllssddssllssd',
      'dssssssddssssssd',
      'dddddddddddddddd',
      'ssllssddssllssdd',
      'ssssssddssssssdd',
      'dddddddddddddddd',
    ]);

    ladder = await _bake([
      '..Bo........Bo..',
      '..Bb........Bb..',
      '..BooooooooooB..',
      '..BbbbbbbbbbbB..',
      '..Bo........Bo..',
      '..Bb........Bb..',
      '..BooooooooooB..',
      '..BbbbbbbbbbbB..',
      '..Bo........Bo..',
      '..Bb........Bb..',
      '..BooooooooooB..',
      '..BbbbbbbbbbbB..',
      '..Bo........Bo..',
      '..Bb........Bb..',
      '..BooooooooooB..',
      '..BbbbbbbbbbbB..',
    ]);

    spikes = await _bake([
      '................',
      '................',
      '................',
      '................',
      '................',
      '................',
      '................',
      '..L.....L.....L.',
      '.LSL...LSL...LSL',
      '.LSL...LSL...LSL',
      'LSSSL.LSSSL.LSSS',
      'kSSSk.kSSSk.kSSS',
      'kSSSkkSSSkkkSSSk',
      'kSSSkkSSSkkkSSSk',
      'dddddddddddddddd',
      'kkkkkkkkkkkkkkkk',
    ]);

    arrowTrapRight = await _bake([
      'dddddddddddddddd',
      'sllllllllllllssd',
      'slsssssssssssssd',
      'slssddddddddsssd',
      'slssdkkkkkkdsssd',
      'slssdkkkkkkdsssd',
      'slssdkkLLkkdsssd',
      'slssdkkSSkkdsssd',
      'slssdkkSSkkdsssd',
      'slssdkkkkkkdsssd',
      'slssdkkkkkkdsssd',
      'slssddddddddsssd',
      'slsssssssssssssd',
      'sllllllllllllssd',
      'sddddddddddddddd',
      'kkkkkkkkkkkkkkkk',
    ]);

    arrowTrapLeft = arrowTrapRight;

    arrowRight = await _bake([
      '............L...',
      '..oo.......LLw..',
      'kbbbbbbbbbbLLLL.',
      '..oo.......LLw..',
      '............L...',
    ]);

    arrowLeft = await _bake([
      '...L............',
      '..wLL.......oo..',
      '.LLLLbbbbbbbbbbk',
      '..wLL.......oo..',
      '...L............',
    ]);

    entranceDoor = await _bake([
      '....dddddddd....',
      '..ddllllllllld..',
      '.dllddddddddlld.',
      '.dldkkkkkkkkdld.',
      'dldkkkkkkkkkkdld',
      'dldkkkkkkkkkkdld',
      'dldkkkkkkkkkkdld',
      'dldkkkkkkkkkkdld',
      'dldkkkkkkkkkkdld',
      'dldkkkkkkkkkkdld',
      'dldkkkkkkkkkkdld',
      'dldkkkkkkkkkkdld',
      'dldkkkkkkkkkkdld',
      'dldkkkkkkkkkkdld',
      'dldkkkkkkkkkkdld',
      'dddddddddddddddd',
    ]);

    exitLocked = await _bake([
      '....dddddddd....',
      '..ddllllllllld..',
      '.dllBBBBBBBBll..',
      '.dlBooooooooBld.',
      'dlBobbBbbBbbBod.',
      'dlBobbBbbBbbBod.',
      'dlBobbByyBbbBod.',
      'dlBobbByyBbbBod.',
      'dlBobbBGGBbbBod.',
      'dlBobbBbbBbbBod.',
      'dlBooooooooooBd.',
      'dlBobbBbbBbbBod.',
      'dlBobbBbbBbbBod.',
      'dlBobbBbbBbbBod.',
      'dlBBBBBBBBBBBBd.',
      'dddddddddddddddd',
    ]);

    exitOpen = await _bake([
      '....dddddddd....',
      '..ddllllllllld..',
      '.dllkkkkkkkkll..',
      '.dlkkkkkkkkkkld.',
      'dlkkkkkkkkkkkkd.',
      'dlkkkkkkkkkkkkd.',
      'dlkkkkkkkkkkkkd.',
      'dlkkkkkkkkkkkkd.',
      'dlkkkkkkkkkkkkd.',
      'dlkkkkkkkkkkkkd.',
      'dlkkkkkkkkkkkkd.',
      'dlkkkkkkkkkkkkd.',
      'dlkkkkkkkkkkkkd.',
      'dlkkkkkkkkkkkkd.',
      'dlkkkkkkkkkkkkd.',
      'dddddddddddddddd',
    ]);

    crate = await _bake([
      'kBBBBBBBBBBBBBBk',
      'BooooooooooooooB',
      'BoBBBBBBBBBBBBoB',
      'BobboooooobbbboB',
      'BobbbobbbbobBboB',
      'BobbbboobbboBboB',
      'BobbobboobbobboB',
      'BobbobbbbbbobboB',
      'BobbobboobbobboB',
      'BobbbboobbboBboB',
      'BobbbobbbbobBboB',
      'BobboooooobbbboB',
      'BoBBBBBBBBBBBBoB',
      'BooooooooooooooB',
      'BBBBBBBBBBBBBBBB',
      'kkkkkkkkkkkkkkkk',
    ]);

    chestClosed = await _bake([
      '................',
      '................',
      '................',
      '..kkkkkkkkkkkk..',
      '.kBBBBBBBBBBBBk.',
      '.BooooooooooooB.',
      '.BbbbbGGGGbbbbB.',
      '.BbbbbGyyGbbbbB.',
      '.kkkkkkkkkkkkkk.',
      '.BbbbbGGGGbbbbB.',
      '.BbbbbbbbbbbbbB.',
      '.BooooooooooooB.',
      '.BbbbbbbbbbbbbB.',
      '.BBBBBBBBBBBBBB.',
      '.kkkkkkkkkkkkkk.',
      '................',
    ]);

    chestOpen = await _bake([
      '..kkkkkkkkkkkk..',
      '.kBBBBBBBBBBBBk.',
      '.BooooooooooooB.',
      '.BbbbbbbbbbbbbB.',
      '.kkkkkkkkkkkkkk.',
      '.ByyyyCCCCyyyyB.',
      '.ByyYYCIIYYyyyB.',
      '.kkkkkkkkkkkkkk.',
      '.BbbbbGGGGbbbbB.',
      '.BbbbbbbbbbbbbB.',
      '.BooooooooooooB.',
      '.BbbbbbbbbbbbbB.',
      '.BBBBBBBBBBBBBB.',
      '.kkkkkkkkkkkkkk.',
      '................',
      '................',
    ]);

    torchFrames = [
      await _bake([
        '.......f........',
        '......fFf.......',
        '.....fFFFf......',
        '.....FFfFF......',
        '......FFF.......',
        '......kBk.......',
        '......BoB.......',
        '......BbB.......',
        '......BbB.......',
        '......BbB.......',
        '......kBk.......',
        '................',
      ]),
      await _bake([
        '......f.........',
        '.....fFf........',
        '......fFFf......',
        '.....fFFfF......',
        '......FFF.......',
        '......kBk.......',
        '......BoB.......',
        '......BbB.......',
        '......BbB.......',
        '......BbB.......',
        '......kBk.......',
        '................',
      ]),
    ];

    coinFrames = [
      await _bake([
        '..kkkk..',
        '.kYYYYk.',
        'kYYyyYYk',
        'kYyGGyYk',
        'kYyGGyYk',
        'kYYyyYYk',
        '.kGGGGk.',
        '..kkkk..',
      ]),
      await _bake([
        '...kk...',
        '..kYYk..',
        '..kYyk..',
        '..kGyk..',
        '..kGyk..',
        '..kYyk..',
        '..kGGk..',
        '...kk...',
      ]),
    ];

    gem = await _bake([
      '...kkkk...',
      '..kCIIICk.',
      '.kCIICCCCk',
      'kCCCCCCCCk',
      'kCcCCCCcCk',
      '.kCcCCcCk.',
      '..kcCCck..',
      '...kcck...',
      '....kk....',
    ]);

    heroIdle = await _bake(_heroIdleRows, overrides: skin.overrides);

    heroRun = [
      await _bake([
        '....kkkkkk......',
        '...khhhhhhk.....',
        '..kHHHHHHHHk....',
        '..kppppppppk....',
        '..kppkppkppk....',
        '..kppppppppk....',
        '...kttttttk.....',
        '..kpttttttpk....',
        '...kttttttk.....',
        '...knnnnnnk.....',
        '..knk....knk....',
        '.kBBk.....kBBk..',
        '................',
        '................',
      ], overrides: skin.overrides),
      await _bake([
        '....kkkkkk......',
        '...khhhhhhk.....',
        '..kHHHHHHHHk....',
        '..kppppppppk....',
        '..kppkppkppk....',
        '..kppppppppk....',
        '...kttttttk.....',
        '..kttttttttk....',
        '...kttttttk.....',
        '...knnnnnnk.....',
        '....knkknk......',
        '....kBBkBBk.....',
        '................',
        '................',
      ], overrides: skin.overrides),
    ];

    heroJump = await _bake([
      '....kkkkkk......',
      '...khhhhhhk.....',
      '..kHHHHHHHHk....',
      '..kppppppppk....',
      '..kppkppkppk....',
      '..kppppppppk....',
      '..kpttttttpk....',
      '..kttttttttk....',
      '...kttttttk.....',
      '...knnnnnnk.....',
      '..knk....knk....',
      '..kBBk..kBBk....',
      '................',
      '................',
    ], overrides: skin.overrides);

    heroClimb = [
      await _bake([
        '....kkkkkk......',
        '...khhhhhhk.....',
        '..kHHHHHHHHk....',
        '..khhhhhhhhk....',
        '..kttttttttk....',
        '.kpttttttttk....',
        '...ktttttttpk...',
        '...knnnnnnk.....',
        '...knk..knk.....',
        '..kBBk..knk.....',
        '........kBBk....',
        '................',
        '................',
        '................',
      ], overrides: skin.overrides),
      await _bake([
        '....kkkkkk......',
        '...khhhhhhk.....',
        '..kHHHHHHHHk....',
        '..khhhhhhhhk....',
        '..kttttttttk....',
        '...ktttttttpk...',
        '.kpttttttttk....',
        '...knnnnnnk.....',
        '...knk..knk.....',
        '...knk..kBBk....',
        '..kBBk..........',
        '................',
        '................',
        '................',
      ], overrides: skin.overrides),
    ];

    beetleFrames = [
      await _bake([
        '................',
        '....kkkkkk......',
        '..kkEEEEEEkk....',
        '.kEEeeeeeeEEk...',
        'kEeeeeeeeeeeEk..',
        'keeeekeeekeeek..',
        'keeeeeeeeeeeek..',
        'kddddddddddddk..',
        '.kBk.kBk.kBk....',
        '.kkk.kkk.kkk....',
      ]),
      await _bake([
        '................',
        '....kkkkkk......',
        '..kkEEEEEEkk....',
        '.kEEeeeeeeEEk...',
        'kEeeeeeeeeeeEk..',
        'keeeekeeekeeek..',
        'keeeeeeeeeeeek..',
        'kddddddddddddk..',
        '..kBk.kBk.kBk...',
        '..kkk.kkk.kkk...',
      ]),
    ];

    snakeFrames = [
      await _bake([
        '................',
        '.........kkkk...',
        '........kvvvvk..',
        '........kvxvvvk.',
        '..kkkk..kvvvvk..',
        '.kvvvvkkvvvvk...',
        'kvVVvvvvVVvk....',
        'kkkkkkkkkkkk....',
      ]),
      await _bake([
        '................',
        '........kkkk....',
        '.......kvvvvk...',
        '.......kvxvvvk..',
        '...kkkkkvvvvk...',
        '..kvvvvvvvvk....',
        '.kvVVvvvvVVvk...',
        '.kkkkkkkkkkkk...',
      ]),
    ];

    batFrames = [
      await _bake([
        'kk..........kk..',
        'kUkk......kkUk..',
        'kUUUkk..kkUUUk..',
        '.kUUUuuuuUUUk...',
        '..kUuxuuxuUk....',
        '...kuuuuuuk.....',
        '....kwwwwk......',
        '.....kkkk.......',
      ]),
      await _bake([
        '................',
        '....kkkkkk......',
        '...kUUUUUUk.....',
        '..kUuxuuxuUk....',
        '.kUUuuuuuuUUk...',
        '.kUk.kwwk.kUk...',
        '......kk........',
        '................',
      ]),
    ];

    keySprite = await _bake([
      '..kkkk....',
      '.kyYYyk...',
      'kyk..kyk..',
      'kyk..kykkk',
      '.kyYYyyyyk',
      '..kkkkkyyk',
      '......kyk.',
      '......kkk.',
    ]);

    secretWall = await _bake([
      'dddddddddddddddd',
      'dssssskssslssssd',
      'dsssllkssssllssd',
      'dssssskksssssssd',
      'kkkkkkkdkkkkkkkk',
      'dsssddkkssddsssd',
      'dssllsskssllsssd',
      'dssssssksssssssd',
      'dddddddddddddddd',
      'dssskssssskssssd',
      'dllskssssskllssd',
      'dssskkssskkssssd',
      'kkkkkkkkkkkkkkkk',
      'dsssssskdssssssd',
      'dssllsskssllsssd',
      'dddddddddddddddd',
    ]);

    crumbleTile = await _bake([
      'gggggggggggggggg',
      'mmmmkmmmmmkmmmmm',
      'MMMMkMMMMMkMMMMM',
      'ddddkkdddkkddddd',
      'dssssksssksssssd',
      'dssddkssskddsssd',
      'dddddkdddkdddddd',
      'kkkkkkkkkkkkkkkk',
      '.dddd.dddd.dddd.',
      '..dd...dd...dd..',
      '................',
      '................',
      '................',
      '................',
      '................',
      '................',
    ]);

    stalactite = await _bake([
      'kkkkkkkkkkkkkkkk',
      'kllllllllllllllk',
      '.kssssssssssssk.',
      '.kssddssssddssk.',
      '..kssddssddssk..',
      '..kssddddsssk...',
      '...kssddsssk....',
      '...kssddsssk....',
      '....ksssssk.....',
      '....ksddssk.....',
      '.....ksdsk......',
      '.....kssk.......',
      '......ksk.......',
      '......ksk.......',
      '.......k........',
      '.......k........',
    ]);

    bouncePad = await _bake([
      '................',
      '................',
      '................',
      '................',
      '....kkkkkkkk....',
      '..kkIIIIIIIIkk..',
      '.kICCCCCCCCCCIk.',
      'kCCwwwwCCwwwwCCk',
      'kCCCCCCCCCCCCCCk',
      '.kkkkkkkkkkkkkk.',
      '.....kLLLLk.....',
      '.....kSSSSk.....',
      '....kLLLLLLk....',
      '....kkkkkkkk....',
      '................',
      '................',
    ]);

    shieldCharm = await _bake([
      '.kkkkkkkk.',
      'kCCCCCCCCk',
      'kCIIwwIICk',
      'kCIyyyyICk',
      'kCIyYYyICk',
      'kCIyyyyICk',
      '.kCCCCCCk.',
      '.kCccccCk.',
      '..kCCCCk..',
      '...kkkk...',
    ]);

    movingPlatform = await _bake([
      'kkkkkkkkkkkkkkkk',
      'kllllllllllllllk',
      'kssCCssssssCCssk',
      'kddddddddddddddk',
      'kkkkkkkkkkkkkkkk',
      '.kddddddddddddk.',
      '..kkkkkkkkkkkk..',
      '................',
    ]);

    timedSpikeWarn = await _bake([
      '................',
      '................',
      '................',
      '................',
      '................',
      '................',
      '................',
      '................',
      '................',
      '................',
      '................',
      '................',
      '..k....k....k...',
      '.kFk..kFk..kFk..',
      'kdddkkdddkkdddk.',
      'kkkkkkkkkkkkkkkk',
    ]);

    bossOrb = await _bake([
      '..kkkk..',
      '.krrrrk.',
      'krwYYwrk',
      'krYYYYrk',
      'krwYYwrk',
      '.krrrrk.',
      '..kkkk..',
      '........',
    ]);
  }
}
