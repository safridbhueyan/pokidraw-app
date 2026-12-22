import 'package:material_ui/material_ui.dart';

import '../domain/coloring_models.dart';

abstract final class ColoringCatalog {
  static const List<ColoringCategory> categories = [
    ColoringCategory(
      id: 'animals',
      title: 'Animals',
      icon: Icons.pets_rounded,
      color: Color(0xFFFF8A65),
      pages: [
        ColoringPageItem(id: 'ani_cat', categoryId: 'animals', title: 'Happy Cat', motif: 'cat'),
        ColoringPageItem(id: 'ani_dog', categoryId: 'animals', title: 'Playful Puppy', motif: 'dog'),
        ColoringPageItem(id: 'ani_bear', categoryId: 'animals', title: 'Teddy Bear', motif: 'bear'),
        ColoringPageItem(id: 'ani_bunny', categoryId: 'animals', title: 'Fluffy Bunny', motif: 'bunny'),
      ],
    ),
    ColoringCategory(
      id: 'dinosaurs',
      title: 'Dinosaurs',
      icon: Icons.cruelty_free_rounded,
      color: Color(0xFF66BB6A),
      pages: [
        ColoringPageItem(id: 'dino_trex', categoryId: 'dinosaurs', title: 'Baby T-Rex', motif: 'dino'),
        ColoringPageItem(id: 'dino_long', categoryId: 'dinosaurs', title: 'Gentle Brachio', motif: 'dino_egg'),
        ColoringPageItem(id: 'dino_stego', categoryId: 'dinosaurs', title: 'Stego Friend', motif: 'dino'),
      ],
    ),
    ColoringCategory(
      id: 'vehicles',
      title: 'Cars & Vehicles',
      icon: Icons.directions_car_rounded,
      color: Color(0xFF42A5F5),
      pages: [
        ColoringPageItem(id: 'veh_car', categoryId: 'vehicles', title: 'Sunny Car', motif: 'car'),
        ColoringPageItem(id: 'veh_rocket', categoryId: 'vehicles', title: 'Zoom Rocket', motif: 'rocket'),
        ColoringPageItem(id: 'veh_boat', categoryId: 'vehicles', title: 'Sailboat', motif: 'boat'),
        ColoringPageItem(id: 'veh_train', categoryId: 'vehicles', title: 'Choo-Choo Train', motif: 'car'),
      ],
    ),
    ColoringCategory(
      id: 'princesses',
      title: 'Princesses & Fairies',
      icon: Icons.auto_awesome_rounded,
      color: Color(0xFFF06292),
      pages: [
        ColoringPageItem(id: 'pri_crown', categoryId: 'princesses', title: 'Royal Crown', motif: 'crown'),
        ColoringPageItem(id: 'pri_castle', categoryId: 'princesses', title: 'Fairy Castle', motif: 'castle'),
        ColoringPageItem(id: 'pri_wand', categoryId: 'princesses', title: 'Magic Wand', motif: 'star_burst'),
      ],
    ),
    ColoringCategory(
      id: 'superheroes',
      title: 'Superheroes',
      icon: Icons.bolt_rounded,
      color: Color(0xFFEF5350),
      pages: [
        ColoringPageItem(id: 'sup_shield', categoryId: 'superheroes', title: 'Hero Shield', motif: 'shield'),
        ColoringPageItem(id: 'sup_mask', categoryId: 'superheroes', title: 'Super Star Badge', motif: 'star_burst'),
        ColoringPageItem(id: 'sup_cape', categoryId: 'superheroes', title: 'Lightning Hero', motif: 'shield'),
      ],
    ),
    ColoringCategory(
      id: 'space',
      title: 'Space & Planets',
      icon: Icons.rocket_launch_rounded,
      color: Color(0xFF7E57C2),
      pages: [
        ColoringPageItem(id: 'spc_rocket', categoryId: 'space', title: 'Moon Rocket', motif: 'rocket'),
        ColoringPageItem(id: 'spc_planet', categoryId: 'space', title: 'Ringed Planet', motif: 'planet'),
        ColoringPageItem(id: 'spc_stars', categoryId: 'space', title: 'Starry Sky', motif: 'star_burst'),
      ],
    ),
    ColoringCategory(
      id: 'underwater',
      title: 'Underwater World',
      icon: Icons.water_rounded,
      color: Color(0xFF26C6DA),
      pages: [
        ColoringPageItem(id: 'und_fish', categoryId: 'underwater', title: 'Happy Fish', motif: 'fish'),
        ColoringPageItem(id: 'und_boat', categoryId: 'underwater', title: 'Ocean Boat', motif: 'boat'),
        ColoringPageItem(id: 'und_turtle', categoryId: 'underwater', title: 'Sea Shell', motif: 'fish'),
      ],
    ),
    ColoringCategory(
      id: 'flowers',
      title: 'Flowers & Gardens',
      icon: Icons.local_florist_rounded,
      color: Color(0xFFEC407A),
      pages: [
        ColoringPageItem(id: 'flw_daisy', categoryId: 'flowers', title: 'Big Daisy', motif: 'flower'),
        ColoringPageItem(id: 'flw_sun', categoryId: 'flowers', title: 'Sunflower', motif: 'flower'),
        ColoringPageItem(id: 'flw_garden', categoryId: 'flowers', title: 'Garden Pot', motif: 'flower'),
      ],
    ),
    ColoringCategory(
      id: 'fruits',
      title: 'Fruits & Veggies',
      icon: Icons.eco_rounded,
      color: Color(0xFFFFCA28),
      pages: [
        ColoringPageItem(id: 'fru_apple', categoryId: 'fruits', title: 'Crisp Apple', motif: 'apple'),
        ColoringPageItem(id: 'fru_orange', categoryId: 'fruits', title: 'Sweet Cupcake', motif: 'cupcake'),
        ColoringPageItem(id: 'fru_berry', categoryId: 'fruits', title: 'Ice Cream Cone', motif: 'ice_cream'),
      ],
    ),
    ColoringCategory(
      id: 'cartoons',
      title: 'Cartoon Friends',
      icon: Icons.sentiment_very_satisfied_rounded,
      color: Color(0xFFAB47BC),
      pages: [
        ColoringPageItem(id: 'car_robot', categoryId: 'cartoons', title: 'Friendly Robot', motif: 'robot'),
        ColoringPageItem(id: 'car_cat', categoryId: 'cartoons', title: 'Funny Kitty', motif: 'cat'),
        ColoringPageItem(id: 'car_bear', categoryId: 'cartoons', title: 'Happy Bear', motif: 'bear'),
      ],
    ),
    ColoringCategory(
      id: 'birds',
      title: 'Birds',
      icon: Icons.flutter_dash_rounded,
      color: Color(0xFF29B6F6),
      pages: [
        ColoringPageItem(id: 'brd_bird', categoryId: 'birds', title: 'Singing Bird', motif: 'bird'),
        ColoringPageItem(id: 'brd_owl', categoryId: 'birds', title: 'Wise Owl', motif: 'bird'),
        ColoringPageItem(id: 'brd_egg', categoryId: 'birds', title: 'Nest & Eggs', motif: 'dino_egg'),
      ],
    ),
    ColoringCategory(
      id: 'insects',
      title: 'Insects',
      icon: Icons.bug_report_rounded,
      color: Color(0xFF9CCC65),
      pages: [
        ColoringPageItem(id: 'ins_butterfly', categoryId: 'insects', title: 'Butterfly', motif: 'butterfly'),
        ColoringPageItem(id: 'ins_ladybug', categoryId: 'insects', title: 'Ladybug', motif: 'butterfly'),
        ColoringPageItem(id: 'ins_bee', categoryId: 'insects', title: 'Flower & Bee', motif: 'flower'),
      ],
    ),
    ColoringCategory(
      id: 'houses',
      title: 'Houses & Buildings',
      icon: Icons.home_rounded,
      color: Color(0xFFFF7043),
      pages: [
        ColoringPageItem(id: 'hou_home', categoryId: 'houses', title: 'Cozy House', motif: 'house'),
        ColoringPageItem(id: 'hou_castle', categoryId: 'houses', title: 'Tall Castle', motif: 'castle'),
        ColoringPageItem(id: 'hou_cottage', categoryId: 'houses', title: 'Garden Home', motif: 'house'),
      ],
    ),
    ColoringCategory(
      id: 'nature',
      title: 'Nature',
      icon: Icons.park_rounded,
      color: Color(0xFF26A69A),
      pages: [
        ColoringPageItem(id: 'nat_rainbow', categoryId: 'nature', title: 'Happy Rainbow', motif: 'rainbow'),
        ColoringPageItem(id: 'nat_tree', categoryId: 'nature', title: 'Magic Tree', motif: 'tree'),
        ColoringPageItem(id: 'nat_sun', categoryId: 'nature', title: 'Sunny Day', motif: 'sun'),
      ],
    ),
    ColoringCategory(
      id: 'festivals',
      title: 'Festivals & Parties',
      icon: Icons.celebration_rounded,
      color: Color(0xFFFFA726),
      pages: [
        ColoringPageItem(id: 'fes_cake', categoryId: 'festivals', title: 'Party Cupcake', motif: 'cupcake'),
        ColoringPageItem(id: 'fes_balloon', categoryId: 'festivals', title: 'Balloons', motif: 'balloons'),
        ColoringPageItem(id: 'fes_star', categoryId: 'festivals', title: 'Sparkle Star', motif: 'star_burst'),
      ],
    ),
    ColoringCategory(
      id: 'fantasy',
      title: 'Fantasy Creatures',
      icon: Icons.fort_rounded,
      color: Color(0xFF8D6E63),
      pages: [
        ColoringPageItem(id: 'fan_castle', categoryId: 'fantasy', title: 'Magic Kingdom', motif: 'castle'),
        ColoringPageItem(id: 'fan_dragon', categoryId: 'fantasy', title: 'Dragon Egg', motif: 'dino_egg'),
        ColoringPageItem(id: 'fan_crown', categoryId: 'fantasy', title: 'Golden Crown', motif: 'crown'),
      ],
    ),
  ];

  static ColoringPageItem? findPageById(String? id) {
    if (id == null) return null;
    for (final cat in categories) {
      for (final p in cat.pages) {
        if (p.id == id) return p;
      }
    }
    return null;
  }

  static ColoringCategory? findCategoryById(String id) {
    for (final cat in categories) {
      if (cat.id == id) return cat;
    }
    return null;
  }
}
