class_name WindZone
extends Area2D

@export var wind_direction_x: float = -1.0
@export var wind_push_speed: float = 155.0

var _daughter_inside: BaseCharacter = null

@onready var status_label: Label = get_node_or_null("StatusLabel")
@onready var particles: CPUParticles2D = get_node_or_null("WindParticles")


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	if particles:
		particles.gravity = Vector2(wind_direction_x * 260.0, 0.0)
	_set_status(L10n.pick("Rüzgar Alanı", "Wind Zone"), Color(0.75, 0.82, 0.92, 0.8))


func _physics_process(_delta: float) -> void:
	if _daughter_inside == null or not is_instance_valid(_daughter_inside):
		return

	var shielded: bool = false
	for body in get_overlapping_bodies():
		if body is PlayerFather or body is PushableBlock:
			if wind_direction_x < 0.0 and body.global_position.x >= _daughter_inside.global_position.x - 14.0:
				shielded = true
				break
			elif wind_direction_x > 0.0 and body.global_position.x <= _daughter_inside.global_position.x + 14.0:
				shielded = true
				break

	if shielded:
		_daughter_inside.set_wind_push(0.0)
		_set_status(L10n.pick("Siper Koruyor", "Shielded"), Color(0.68, 0.92, 0.72))
	else:
		_daughter_inside.set_wind_push(wind_direction_x * wind_push_speed)
		_set_status(L10n.pick("Şiddetli Rüzgar!", "Strong Wind!"), Color(0.95, 0.62, 0.48))


func _on_body_entered(body: Node2D) -> void:
	if body is PlayerDaughter:
		_daughter_inside = body


func _on_body_exited(body: Node2D) -> void:
	if body == _daughter_inside:
		_daughter_inside.set_wind_push(0.0)
		_daughter_inside = null
		_set_status(L10n.pick("Rüzgar Alanı", "Wind Zone"), Color(0.75, 0.82, 0.92, 0.8))


func _set_status(text: String, color: Color) -> void:
	if status_label:
		status_label.text = text
		status_label.modulate = color
