class_name UpdraftCurrent
extends Area2D

@export var lift_velocity: float = -245.0
@export var max_weight_affected: float = 1.0
@export var is_periodic: bool = false
@export var active_duration: float = 3.5
@export var pause_duration: float = 2.0

var is_active: bool = true
var _timer: float = 0.0
var _bodies_inside: Array[BaseCharacter] = []

@onready var particles: CPUParticles2D = get_node_or_null("WindParticles")
@onready var column_rect: ColorRect = get_node_or_null("ColumnRect")


func _ready() -> void:
	collision_layer = 0
	collision_mask = 6
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_update_visuals()


func _physics_process(delta: float) -> void:
	if is_periodic:
		_timer += delta
		var limit: float = active_duration if is_active else pause_duration
		if _timer >= limit:
			_timer = 0.0
			is_active = not is_active
			_update_visuals()

	if not is_active:
		return

	for ch in _bodies_inside:
		if is_instance_valid(ch) and ch.weight <= max_weight_affected and not ch.is_being_carried:
			ch.velocity.y = lerpf(ch.velocity.y, lift_velocity, clampf(delta * 9.0, 0.0, 1.0))


func _on_body_entered(body: Node2D) -> void:
	if body is BaseCharacter and not _bodies_inside.has(body):
		_bodies_inside.append(body)


func _on_body_exited(body: Node2D) -> void:
	if body is BaseCharacter:
		_bodies_inside.erase(body)


func _update_visuals() -> void:
	if particles:
		particles.emitting = is_active
	if column_rect:
		column_rect.modulate.a = 0.24 if is_active else 0.05
