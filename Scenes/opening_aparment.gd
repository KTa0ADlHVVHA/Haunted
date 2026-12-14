extends "res://Scripts/RoomFlashlight.gd"


func _ready() -> void:
	# Set whether Vincent is with Plum in this room.
	GameState.has_vincent = false
	super._ready()
