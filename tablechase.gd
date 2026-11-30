extends Sprite2D

@onready var cup_collision: CollisionShape2D = $"../Cup/CollisionShape2D2"

var chase_survived: bool = false


func _ready() -> void:
	update_table()


func _process(_delta: float) -> void:
	if chase_survived != GameState.was_event_seen("workroom_chase_survived"):
		update_table()


func update_table() -> void:
	chase_survived = GameState.was_event_seen(
		"workroom_chase_survived"
	)

	# Hide the normal table after surviving the chase.
	visible = not chase_survived

	# Only allow cup interactions after the chase.
	cup_collision.set_deferred(
		"disabled",
		not chase_survived
	)
