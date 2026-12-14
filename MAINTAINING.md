# Maintaining Haunted

The project declares Godot 4.7 and uses Nathan Hoad's Dialogue Manager 3.9.0.

## Where to edit

| Change | File |
| --- | --- |
| Dialogue and choices | Object's .dialogue resource |
| Interaction counters and object visibility | Scripts/Items.gd |
| Inventory, story flags and chase state | Scripts/GameState.gd |
| Movement and pause controls | Scripts/Character.gd |
| Cutscenes and room positions | Cutscene.gd |
| Conditional exits | Leaving area.gd |
| Saving and loading | Scripts/SaveManager.gd |
| Save interface | Scripts/SaveMenu.gd |
| Portraits, dialogue tags and screen effects | Scripts/balloon.gd |
| Room flashlight settings | Scripts/RoomFlashlight.gd |

## Adding an item

Duplicate an existing interactable using Items.gd, assign a DialogueResource in the Inspector, and set its start_node to the title in the resource (normally start). The item is passed to Dialogue Manager as extra game state, so interaction_count and the item's choice helpers are accessible. Global flags are in GameState.

## Dialogue Manager

The installed example is addons/dialogue_manager/example_balloon/example_balloon.gd. Keep the addon and its MIT license intact. CUSTOM comments in Scripts/balloon.gd mark functions or sections that differ from that example. They are not statements about authorship. The custom balloon supports features the example doesn't, so do not simply replace it.

Documentation and source: https://github.com/nathanhoad/godot_dialogue_manager

## Flashlights

The apartment, bathroom and outside scripts inherit RoomFlashlight.gd. Edit timing and mode there, or change the exported settings in each scene's Inspector. Each room still sets whether Vincent is present in its own _ready function.

## Test before merging

Back up existing saves and open this branch in a separate local project copy using the original Godot version. Check for script errors before playing.

- New game, walking, running, interacting, Vincent and pause menu.
- Dialogue, choices, repeat interactions, portraits, screen effects and fast-forward.
- All three flashlight rooms, including during dialogue.
- Room transitions, cutscenes, item changes and chase success/failure.
- Save, load and delete a disposable save slot; check restored positions and story flags.

This is a maintenance pass, not a feature update. Existing function names, exported settings, dialogue resources and scene references were retained. The item script shares its visibility and collision helpers; GameState shares room-root lookup; the dialogue balloon shares hide-mode logic and scene-path lookup. Formatting-only changes were compared against the original code. Logic changes were reviewed against the old implementations but have not been tested in Godot. No runtime playtest was performed.
