class_name PushableBlock
extends CharacterBody2D

signal grabbed_changed(is_grabbed: bool, by_character: Node2D)
signal moved(new_position: Vector2)

@export var weight: float = 2.0
@export var gravity_scale: float = 1.0
@export var slide_on_ice: bool = false
@export var ice_slide_speed: float = 210.0
@export var idle_color: Color = Color(0.28, 0.27, 0.31, 1.0)
@export var grabbed_color: Color = Color(0.42, 0.39, 0.4, 1.0)

var is_grabbed: bool = false
var grabbed_by: Node2D = null
var _ice_slide_dir: float = 0.0

@onready var block_body: Polygon2D = get_node_or_null("Visuals/BaseStone")
@onready var grab_glow: CanvasItem = get_node_or_null("Visuals/GrabGlow")


func _ready() -> void:
	_update_visual()


func _physics_process(delta: float) -> void:
	var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity", 980.0)
	if not is_on_floor():
		velocity.y += gravity * gravity_scale * delta
		velocity.x = 0.0
		move_and_slide()
	else:
		velocity.y = 0.0

	if slide_on_ice and not is_grabbed and not is_zero_approx(_ice_slide_dir):
		var step_dx: float = _ice_slide_dir * ice_slide_speed * delta
		var moved_dx: float = move_horizontal(step_dx)
		if absf(moved_dx) < 0.05:
			_ice_slide_dir = 0.0


func get_weight() -> float:
	return weight


func set_grabbed(grabbed: bool, by_character: Node2D) -> void:
	if is_grabbed == grabbed and grabbed_by == by_character:
		return
	is_grabbed = grabbed
	grabbed_by = by_character
	_update_visual()
	grabbed_changed.emit(is_grabbed, grabbed_by)


func move_horizontal(dx: float) -> float:
	if is_zero_approx(dx):
		return 0.0
	if slide_on_ice and is_grabbed:
		_ice_slide_dir = signf(dx)
	var before_x: float = global_position.x
	move_and_collide(Vector2(dx, 0.0))
	var actual_dx: float = global_position.x - before_x
	if not is_zero_approx(actual_dx):
		moved.emit(global_position)
	return actual_dx


func stop_sliding() -> void:
	_ice_slide_dir = 0.0


func _update_visual() -> void:
	if block_body:
		block_body.color = grabbed_color if is_grabbed else idle_color
	if grab_glow:
		grab_glow.visible = is_grabbed
