extends StaticBody2D

@export var dialogue_resource: DialogueResource
@export var start_node: String = "start"

var interaction_count: int = 0
var choice_counts: Dictionary = {}
var node_visibility: Dictionary = {}
var _state_id: String = ""
var interacting_player: CharacterBody2D = null


func _ready() -> void:
	_state_id = GameState.get_event_id(self)
	_restore_interaction_state()


# Restore the item's state when returning to a room.
func _restore_interaction_state() -> void:
	if _state_id.is_empty():
		return

	var saved: Dictionary = GameState.get_interaction_state(_state_id)
	if saved.is_empty():
		return

	interaction_count = int(saved.get("interaction_count", 0))
	var saved_choices = saved.get("choice_counts", {})
	var saved_visibility = saved.get("node_visibility", {})

	if saved_choices is Dictionary:
		choice_counts = saved_choices.duplicate(true)

	if saved_visibility is Dictionary:
		node_visibility = saved_visibility.duplicate(true)
		for node_path in node_visibility:
			var target = get_node_or_null(NodePath(str(node_path)))
			if target is CanvasItem:
				target.visible = bool(node_visibility[node_path])


func _save_interaction_state() -> void:
	if _state_id.is_empty():
		_state_id = GameState.get_event_id(self)

	if not _state_id.is_empty():
		GameState.save_interaction_state(_state_id, interaction_count, choice_counts, node_visibility)


# Called when Plum interacts with an object.
func interact(_player = null) -> void:
	if GameState.room_transition_active or get_tree().paused or GameState.in_dialogue:
		return

	if dialogue_resource == null:
		push_warning("Interactable has no DialogueResource assigned.")
		return

	if _player is CharacterBody2D:
		interacting_player = _player

	interaction_count += 1
	_save_interaction_state()

	var title = start_node.strip_edges()
	if title.is_empty():
		title = "start"

	# Lock input before the balloon appears so X cannot open the pause menu.
	GameState.in_dialogue = true

	# Dialogue Manager call with this item as extra game state.
	DialogueManager.show_dialogue_balloon(dialogue_resource, title, [self])


func get_interaction_count() -> int:
	return interaction_count


func reset_interaction_count() -> void:
	set_interaction_count(0)


func set_interaction_count(value: int) -> void:
	interaction_count = maxi(value, 0)
	_save_interaction_state()


# Counters for individual dialogue choices.
func get_choice_count(choice_name: String) -> int:
	return int(choice_counts.get(choice_name, 0))


func increment_choice(choice_name: String) -> void:
	choice_counts[choice_name] = get_choice_count(choice_name) + 1
	_save_interaction_state()


func set_choice_count(choice_name: String, value: int) -> void:
	choice_counts[choice_name] = maxi(value, 0)
	_save_interaction_state()


func reset_choice(choice_name: String) -> void:
	choice_counts.erase(choice_name)
	_save_interaction_state()


func reset_all_choices() -> void:
	choice_counts.clear()
	_save_interaction_state()


# Show or hide a child node and remember its visibility.
func show_node(node_path: String) -> void:
	_set_node_visibility(node_path, true)


func hide_node(node_path: String) -> void:
	_set_node_visibility(node_path, false)


func _set_node_visibility(node_path: String, shown: bool) -> void:
	var target = get_node_or_null(NodePath(node_path))
	if target == null:
		push_warning("Could not find node: " + node_path)
		return

	if target is CanvasItem:
		target.visible = shown
		node_visibility[node_path] = shown
		_save_interaction_state()


func reset_node_visibility(node_path: String) -> void:
	node_visibility.erase(node_path)
	_save_interaction_state()


func reset_all_node_visibility() -> void:
	node_visibility.clear()
	_save_interaction_state()


# Collision exceptions affect Plum, not the other bodies in the room.
func make_walkable() -> void:
	if interacting_player == null:
		push_warning("make_walkable() could not find the interacting player.")
		return

	add_collision_exception_with(interacting_player)
	interacting_player.add_collision_exception_with(self)


func make_solid() -> void:
	if interacting_player == null:
		push_warning("make_solid() could not find the interacting player.")
		return

	remove_collision_exception_with(interacting_player)
	interacting_player.remove_collision_exception_with(self)


func disable_collision(node_path: String) -> void:
	_set_collision_disabled(node_path, true)


func enable_collision(node_path: String) -> void:
	_set_collision_disabled(node_path, false)


func _set_collision_disabled(node_path: String, disabled: bool) -> void:
	var target = get_node_or_null(NodePath(node_path))
	if target == null:
		push_warning("Could not find collision node: " + node_path)
		return

	if target is CollisionShape2D or target is CollisionPolygon2D:
		target.set_deferred("disabled", disabled)
	else:
		push_warning("Node is not a CollisionShape2D or CollisionPolygon2D: " + node_path)


func set_node_skew(node_path: String, degrees: float) -> void:
	var sprite := get_node_or_null(node_path) as Node2D
	if sprite != null:
		sprite.skew = deg_to_rad(degrees)
