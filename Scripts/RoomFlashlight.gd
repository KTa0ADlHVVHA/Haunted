extends Node2D

enum FlashlightMode { ALWAYS_ON, ALWAYS_OFF, UNRELIABLE }

@export var flashlight_mode: FlashlightMode = FlashlightMode.ALWAYS_ON

# Time ranges in seconds.
@export var min_working_time: float = 8.0
@export var max_working_time: float = 18.0
@export var min_failure_time: float = 1.0
@export var max_failure_time: float = 3.0

@onready var flashlight: PointLight2D = get_node_or_null("Plum/Flashlight") as PointLight2D
var time_remaining: float = 0.0


func _ready() -> void:
	if flashlight == null:
		push_warning("Could not find Plum/Flashlight.")
		return

	flashlight.enabled = flashlight_mode != FlashlightMode.ALWAYS_OFF
	if flashlight_mode == FlashlightMode.UNRELIABLE:
		time_remaining = randf_range(min_working_time, max_working_time)


func _process(delta: float) -> void:
	if flashlight == null or flashlight_mode != FlashlightMode.UNRELIABLE or GameState.in_dialogue:
		return

	time_remaining -= delta
	if time_remaining > 0.0:
		return

	flashlight.enabled = not flashlight.enabled
	if flashlight.enabled:
		time_remaining = randf_range(min_working_time, max_working_time)
	else:
		time_remaining = randf_range(min_failure_time, max_failure_time)
