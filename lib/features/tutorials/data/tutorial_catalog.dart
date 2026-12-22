import 'package:material_ui/material_ui.dart';

import '../domain/tutorial_models.dart';

abstract final class TutorialCatalog {
  static const List<DrawingTutorial> all = [
    DrawingTutorial(
      id: 'tut_cat',
      title: 'How to Draw a Cat',
      emoji: '🐱',
      color: Color(0xFFFF8A65),
      difficulty: 'Easy',
      steps: [
        TutorialStep(
          title: 'Step 1: Draw a Circle',
          instruction: 'Trace the big round circle for your cat\'s head!',
        ),
        TutorialStep(
          title: 'Step 2: Add Two Ears',
          instruction: 'Draw two pointy triangles on top of the head.',
        ),
        TutorialStep(
          title: 'Step 3: Draw the Eyes',
          instruction: 'Add two cute round eyes inside the face.',
        ),
        TutorialStep(
          title: 'Step 4: Nose & Smile',
          instruction: 'Draw a tiny nose and a happy curving mouth.',
        ),
        TutorialStep(
          title: 'Step 5: Draw the Body',
          instruction: 'Add a cozy oval body underneath the head.',
        ),
        TutorialStep(
          title: 'Step 6: Color Your Cat!',
          instruction: 'Pick your favorite colors and bring your kitty to life!',
        ),
      ],
    ),
    DrawingTutorial(
      id: 'tut_flower',
      title: 'How to Draw a Flower',
      emoji: '🌸',
      color: Color(0xFFF06292),
      difficulty: 'Easy',
      steps: [
        TutorialStep(
          title: 'Step 1: Flower Center',
          instruction: 'Draw a sunny circle right in the middle.',
        ),
        TutorialStep(
          title: 'Step 2: Add Petals',
          instruction: 'Trace six fluffy petals around the circle.',
        ),
        TutorialStep(
          title: 'Step 3: Draw the Stem',
          instruction: 'Pull a straight line down for the stem.',
        ),
        TutorialStep(
          title: 'Step 4: Add Leaves',
          instruction: 'Draw two oval leaves on the sides.',
        ),
        TutorialStep(
          title: 'Step 5: Color Your Flower!',
          instruction: 'Make your petals bright and cheerful!',
        ),
      ],
    ),
    DrawingTutorial(
      id: 'tut_house',
      title: 'How to Draw a House',
      emoji: '🏡',
      color: Color(0xFF42A5F5),
      difficulty: 'Easy',
      steps: [
        TutorialStep(
          title: 'Step 1: Draw the Walls',
          instruction: 'Trace the big square box for your house.',
        ),
        TutorialStep(
          title: 'Step 2: Add the Roof',
          instruction: 'Draw a tall triangle roof right on top.',
        ),
        TutorialStep(
          title: 'Step 3: Draw the Door',
          instruction: 'Add a cozy doorway in the center.',
        ),
        TutorialStep(
          title: 'Step 4: Add Windows',
          instruction: 'Draw two square windows so sunshine can enter.',
        ),
        TutorialStep(
          title: 'Step 5: Color Your House!',
          instruction: 'Paint the roof, walls, and maybe add a sun!',
        ),
      ],
    ),
  ];

  static DrawingTutorial? findById(String id) {
    for (final t in all) {
      if (t.id == id) return t;
    }
    return null;
  }
}
