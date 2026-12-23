@tool
extends Panel

@export var target : Control
@export var dist : int
var minimum : float
var mouse_down :bool
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	minimum = target.custom_minimum_size.y


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if mouse_down:
		target.custom_minimum_size.y = max(target.get_local_mouse_position().y-dist,minimum)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == 1:
			mouse_down = event.pressed
