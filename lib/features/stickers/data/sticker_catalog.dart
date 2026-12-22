import 'package:material_ui/material_ui.dart';

import '../domain/sticker_models.dart';

/// All 10 locally bundled sticker categories.
abstract final class StickerCatalog {
  static const List<StickerCategory> categories = [
    StickerCategory(
      id: 'animals',
      title: 'Animals',
      icon: Icons.pets_rounded,
      color: Color(0xFFFF8A65),
      items: [
        StickerDef(id: 'st_cat', label: 'Cat', glyph: '🐱', bgColor: Color(0xFFFFF3E0)),
        StickerDef(id: 'st_dog', label: 'Dog', glyph: '🐶', bgColor: Color(0xFFFFF8E1)),
        StickerDef(id: 'st_panda', label: 'Panda', glyph: '🐼', bgColor: Color(0xFFF3F4F6)),
        StickerDef(id: 'st_lion', label: 'Lion', glyph: '🦁', bgColor: Color(0xFFFFECB3)),
        StickerDef(id: 'st_frog', label: 'Frog', glyph: '🐸', bgColor: Color(0xFFE8F5E9)),
        StickerDef(id: 'st_bunny', label: 'Bunny', glyph: '🐰', bgColor: Color(0xFFFCE4EC)),
        StickerDef(id: 'st_fox', label: 'Fox', glyph: '🦊', bgColor: Color(0xFFFFE0B2)),
        StickerDef(id: 'st_bear', label: 'Bear', glyph: '🐻', bgColor: Color(0xFFEFEBE9)),
      ],
    ),
    StickerCategory(
      id: 'emoji',
      title: 'Emoji',
      icon: Icons.sentiment_very_satisfied_rounded,
      color: Color(0xFFFFCA28),
      items: [
        StickerDef(id: 'em_smile', label: 'Smile', glyph: '😄', bgColor: Color(0xFFFFF9C4)),
        StickerDef(id: 'em_heart_eyes', label: 'Love', glyph: '😍', bgColor: Color(0xFFFCE4EC)),
        StickerDef(id: 'em_cool', label: 'Cool', glyph: '😎', bgColor: Color(0xFFE3F2FD)),
        StickerDef(id: 'em_party', label: 'Party', glyph: '🥳', bgColor: Color(0xFFF3E5F5)),
        StickerDef(id: 'em_star_eyes', label: 'Wow', glyph: '🤩', bgColor: Color(0xFFFFF8E1)),
        StickerDef(id: 'em_hug', label: 'Hug', glyph: '🤗', bgColor: Color(0xFFFFE0B2)),
      ],
    ),
    StickerCategory(
      id: 'food',
      title: 'Food',
      icon: Icons.icecream_rounded,
      color: Color(0xFFEC407A),
      items: [
        StickerDef(id: 'fd_ice', label: 'Ice Cream', glyph: '🍦', bgColor: Color(0xFFFCE4EC)),
        StickerDef(id: 'fd_cup', label: 'Cupcake', glyph: '🧁', bgColor: Color(0xFFF3E5F5)),
        StickerDef(id: 'fd_pizza', label: 'Pizza', glyph: '🍕', bgColor: Color(0xFFFFF3E0)),
        StickerDef(id: 'fd_apple', label: 'Apple', glyph: '🍎', bgColor: Color(0xFFFFEBEE)),
        StickerDef(id: 'fd_donut', label: 'Donut', glyph: '🍩', bgColor: Color(0xFFFCE4EC)),
        StickerDef(id: 'fd_berry', label: 'Strawberry', glyph: '🍓', bgColor: Color(0xFFFFEBEE)),
      ],
    ),
    StickerCategory(
      id: 'flowers',
      title: 'Flowers',
      icon: Icons.local_florist_rounded,
      color: Color(0xFFF06292),
      items: [
        StickerDef(id: 'fl_sun', label: 'Sunflower', glyph: '🌻', bgColor: Color(0xFFFFFDE7)),
        StickerDef(id: 'fl_tulip', label: 'Tulip', glyph: '🌷', bgColor: Color(0xFFFCE4EC)),
        StickerDef(id: 'fl_cherry', label: 'Blossom', glyph: '🌸', bgColor: Color(0xFFFCE4EC)),
        StickerDef(id: 'fl_hibiscus', label: 'Hibiscus', glyph: '🌺', bgColor: Color(0xFFFFEBEE)),
        StickerDef(id: 'fl_rose', label: 'Rose', glyph: '🌹', bgColor: Color(0xFFFFEBEE)),
        StickerDef(id: 'fl_daisy', label: 'Daisy', glyph: '🌼', bgColor: Color(0xFFFFFDE7)),
      ],
    ),
    StickerCategory(
      id: 'stars',
      title: 'Stars',
      icon: Icons.star_rounded,
      color: Color(0xFFFFB300),
      items: [
        StickerDef(id: 'sr_gold', label: 'Star', glyph: '⭐', bgColor: Color(0xFFFFF8E1)),
        StickerDef(id: 'sr_glow', label: 'Glow Star', glyph: '🌟', bgColor: Color(0xFFFFFDE7)),
        StickerDef(id: 'sr_sparkle', label: 'Sparkle', glyph: '✨', bgColor: Color(0xFFF3E5F5)),
        StickerDef(id: 'sr_shoot', label: 'Shooting', glyph: '🌠', bgColor: Color(0xFFE8EAF6)),
        StickerDef(id: 'sr_dizzy', label: 'Twirl', glyph: '💫', bgColor: Color(0xFFFFF8E1)),
        StickerDef(id: 'sr_heart', label: 'Heart', glyph: '💖', bgColor: Color(0xFFFCE4EC)),
      ],
    ),
    StickerCategory(
      id: 'vehicles',
      title: 'Vehicles',
      icon: Icons.directions_car_rounded,
      color: Color(0xFF42A5F5),
      items: [
        StickerDef(id: 'vh_car', label: 'Car', glyph: '🚗', bgColor: Color(0xFFFFEBEE)),
        StickerDef(id: 'vh_bus', label: 'Bus', glyph: '🚌', bgColor: Color(0xFFFFF8E1)),
        StickerDef(id: 'vh_plane', label: 'Plane', glyph: '✈️', bgColor: Color(0xFFE3F2FD)),
        StickerDef(id: 'vh_train', label: 'Train', glyph: '🚂', bgColor: Color(0xFFEFEBE9)),
        StickerDef(id: 'vh_boat', label: 'Boat', glyph: '⛵', bgColor: Color(0xFFE0F7FA)),
        StickerDef(id: 'vh_bike', label: 'Bike', glyph: '🚲', bgColor: Color(0xFFE8F5E9)),
      ],
    ),
    StickerCategory(
      id: 'space',
      title: 'Space',
      icon: Icons.rocket_launch_rounded,
      color: Color(0xFF7E57C2),
      items: [
        StickerDef(id: 'sp_rocket', label: 'Rocket', glyph: '🚀', bgColor: Color(0xFFE8EAF6)),
        StickerDef(id: 'sp_saturn', label: 'Planet', glyph: '🪐', bgColor: Color(0xFFF3E5F5)),
        StickerDef(id: 'sp_moon', label: 'Moon', glyph: '🌙', bgColor: Color(0xFFFFF8E1)),
        StickerDef(id: 'sp_earth', label: 'Earth', glyph: '🌍', bgColor: Color(0xFFE3F2FD)),
        StickerDef(id: 'sp_comet', label: 'Comet', glyph: '☄️', bgColor: Color(0xFFFFF3E0)),
        StickerDef(id: 'sp_ufo', label: 'UFO', glyph: '🛸', bgColor: Color(0xFFE0F7FA)),
      ],
    ),
    StickerCategory(
      id: 'fantasy',
      title: 'Fantasy',
      icon: Icons.auto_awesome_rounded,
      color: Color(0xFFAB47BC),
      items: [
        StickerDef(id: 'fn_unicorn', label: 'Unicorn', glyph: '🦄', bgColor: Color(0xFFFCE4EC)),
        StickerDef(id: 'fn_crown', label: 'Crown', glyph: '👑', bgColor: Color(0xFFFFF8E1)),
        StickerDef(id: 'fn_dragon', label: 'Dragon', glyph: '🐲', bgColor: Color(0xFFE8F5E9)),
        StickerDef(id: 'fn_castle', label: 'Castle', glyph: '🏰', bgColor: Color(0xFFF3E5F5)),
        StickerDef(id: 'fn_fairy', label: 'Magic', glyph: '🪄', bgColor: Color(0xFFE8EAF6)),
        StickerDef(id: 'fn_gem', label: 'Gem', glyph: '💎', bgColor: Color(0xFFE0F7FA)),
      ],
    ),
    StickerCategory(
      id: 'birthday',
      title: 'Birthday',
      icon: Icons.cake_rounded,
      color: Color(0xFFFF7043),
      items: [
        StickerDef(id: 'bd_cake', label: 'Cake', glyph: '🎂', bgColor: Color(0xFFFCE4EC)),
        StickerDef(id: 'bd_balloon', label: 'Balloon', glyph: '🎈', bgColor: Color(0xFFFFEBEE)),
        StickerDef(id: 'bd_gift', label: 'Gift', glyph: '🎁', bgColor: Color(0xFFE3F2FD)),
        StickerDef(id: 'bd_confetti', label: 'Confetti', glyph: '🎉', bgColor: Color(0xFFFFF8E1)),
        StickerDef(id: 'bd_ribbon', label: 'Ribbon', glyph: '🎀', bgColor: Color(0xFFFCE4EC)),
        StickerDef(id: 'bd_trophy', label: 'Trophy', glyph: '🏆', bgColor: Color(0xFFFFF8E1)),
      ],
    ),
    StickerCategory(
      id: 'nature',
      title: 'Nature',
      icon: Icons.park_rounded,
      color: Color(0xFF66BB6A),
      items: [
        StickerDef(id: 'nt_rainbow', label: 'Rainbow', glyph: '🌈', bgColor: Color(0xFFE3F2FD)),
        StickerDef(id: 'nt_sun', label: 'Sun', glyph: '☀️', bgColor: Color(0xFFFFFDE7)),
        StickerDef(id: 'nt_cloud', label: 'Cloud', glyph: '☁️', bgColor: Color(0xFFE0F7FA)),
        StickerDef(id: 'nt_tree', label: 'Tree', glyph: '🌳', bgColor: Color(0xFFE8F5E9)),
        StickerDef(id: 'nt_butterfly', label: 'Butterfly', glyph: '🦋', bgColor: Color(0xFFE3F2FD)),
        StickerDef(id: 'nt_ladybug', label: 'Ladybug', glyph: '🐞', bgColor: Color(0xFFFFEBEE)),
      ],
    ),
  ];

  static StickerDef? findById(String id) {
    for (final cat in categories) {
      for (final item in cat.items) {
        if (item.id == id) return item;
      }
    }
    return null;
  }
}
