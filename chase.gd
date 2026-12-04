extends CanvasModulate

@export var chase_darkness: Color = Color("#151515")
@export var transition_speed: float = 5.0

var normal_colour: Color
var normal_visibility: bool
var was_chasing: bool = false
var light_states: Dictionary = {}


func _ready() -> void:
	normal_colour = color
	normal_visibility = visible

	if GameState.hide_chase_active:
		blackout()


func _process(delta: float) -> void:
	var chasing = GameState.hide_chase_active

	if chasing and not was_chasing:
		blackout()

	elif not chasing and was_chasing:
		restore_lights()

	if chasing:
		color = chase_darkness
	else:
		color = color.lerp(
			normal_colour,
			clampf(delta * transition_speed, 0.0, 1.0)
		)


func blackout() -> void:
	was_chasing = true
	visible = true
	color = chase_darkness

	light_states.clear()

	var lights = get_parent().find_children(
		"*", "Light2D", true, false
	)

	for light in lights:
		light_states[light] = light.enabled
		light.enabled = false


func restore_lights() -> void:
	was_chasing = false
	visible = normal_visibility

	for light in light_states:
		if is_instance_valid(light):
			light.enabled = light_states[light]

	light_states.clear()
