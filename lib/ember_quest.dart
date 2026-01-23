import 'package:ember_quest_demo/actors/ember.dart';
import 'package:ember_quest_demo/actors/water_enemy.dart';
import 'package:ember_quest_demo/managers/segment_manager.dart';
import 'package:ember_quest_demo/objects/ground_block.dart';
import 'package:ember_quest_demo/objects/platform_block.dart';
import 'package:ember_quest_demo/objects/star.dart';
import 'package:ember_quest_demo/overlays/hud.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

class EmberQuestGame extends FlameGame with HasCollisionDetection, HasKeyboardHandlerComponents {
  late EmberPlayer _ember;
  late double lastBlockXPosition = 0.0;
  late UniqueKey lastBlockKey;

  double objectSpeed = 0.0;
  int starsCollected = 0;
  int health = 3;
  @override
  Future<void> onLoad() async {
    await images.loadAll([
      'block.png',
      'ember.png',
      'ground.png',
      'heart_half.png',
      'heart.png',
      'star.png',
      'water_enemy.png',
    ]);
    // Everything in this tutorial assumes that the position
    // of the `CameraComponent`s viewfinder (where the camera is looking)
    // is in the top left corner, that's why we set the anchor here.
    camera.viewfinder.anchor = Anchor.topLeft;
    _ember = EmberPlayer(position: Vector2(128, canvasSize.y - 128));
    initializeGame(true);
  }

  void loadGameSegments(int segmentIndex, double xPositionOffset) {
    for (final block in segments[segmentIndex]) {
      switch (block.blockType) {
        case const (GroundBlock):
          world.add(GroundBlock(gridPosition: block.gridPosition, xOffset: xPositionOffset));
        case const (Star):
          world.add(Star(gridPosition: block.gridPosition, xOffset: xPositionOffset));
        case const (WaterEnemy):
          world.add(WaterEnemy(gridPosition: block.gridPosition, xOffset: xPositionOffset));
        case const (PlatformBlock):
          add(PlatformBlock(gridPosition: block.gridPosition, xOffset: xPositionOffset));
      }
    }
  }

  void initializeGame(bool loadHud) {
    camera.viewport.add(Hud());
    // Assume that size.x < 3200
    final segmentsToLoad = (size.x / 640).ceil();
    segmentsToLoad.clamp(0, segments.length);

    for (var i = 0; i <= segmentsToLoad; i++) {
      loadGameSegments(i, (640 * i).toDouble());
    }

    _ember = EmberPlayer(position: Vector2(128, canvasSize.y - 170));
    world.add(_ember);
  }

  void reset() {
  starsCollected = 0;
  health = 3;
  initializeGame(false);
}

  @override
  Color backgroundColor() {
    return const Color.fromARGB(255, 173, 223, 247);
  }

  @override
void update(double dt) {
  if (health <= 0) {
    overlays.add('GameOver');
  }
  super.update(dt);
}
}
