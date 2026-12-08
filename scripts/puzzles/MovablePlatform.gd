class_name MovablePlatform
extends AnimatableBody2D

signal state_changed(is_activated: bool)

@export var activated_offset: Vector2 = Vector2(0.0, 140.0)
@export var move_speed: float = 160.0
@export var starts_activated: bool = false
@export var platform_size: Vector2 = Vector2(180.0, 24.0)
@export var idle_color: Color = Color(0.28, 0.34, 0.44, 1.0)
@export var active_color: Color = Color(0.42, 0.56, 0.62, 1.0)

var is_activated: bool = false
var _origin_position: Vector2 = Vector2.ZERO

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var platform_rect: ColorRect = get_node_or_null("PlatformRect")


func _ready() -> void:
	_origin_position = position
	is_activated = starts_activated
	if is_activated:
		position = _origin_position + activated_offset
	_apply_size()
	_update_visual()


func _physics_process(delta: float) -> void:
	var target: Vector2 = _origin_position + activated_offset if is_activated else _origin_position
	if position.distance_to(target) > 0.5:
		position = position.move_toward(target, move_speed * delta)


func activate() -> void:
	set_activated(true)


func deactivate() -> void:
	set_activated(false)


func set_activated(value: bool) -> void:
	if is_activated == value:
		return
	is_activated = value
	_update_visual()
	state_changed.emit(is_activated)


func _apply_size() -> void:
	if collision_shape and collision_shape.shape is RectangleShape2D:
		(collision_shape.shape as RectangleShape2D).size = platform_size
	if platform_rect:
		platform_rect.offset_left = -platform_size.x * 0.5
		platform_rect.offset_top = -platform_size.y * 0.5
		platform_rect.offset_right = platform_size.x * 0.5
		platform_rect.offset_bottom = platform_size.y * 0.5


func _update_visual() -> void:
	if platform_rect:
		platform_rect.color = active_color if is_activated else idle_color
