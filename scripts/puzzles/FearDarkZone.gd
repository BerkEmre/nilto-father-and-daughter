class_name FearDarkZone
extends Area2D

@export var lantern_radius: float = 210.0
@export var fear_speed_multiplier: float = 0.25

var _daughter_inside: BaseCharacter = null
var _father_ref: Node2D = null

@onready var status_label: Label = get_node_or_null("StatusLabel")


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	if get_parent():
		_father_ref = get_parent().get_node_or_null("PlayerFather")
	_set_status(L10n.pick("Karanlık Bölge", "Dark Zone"), Color(0.68, 0.66, 0.82, 0.8))


func _physics_process(_delta: float) -> void:
	if _daughter_inside == null or not is_instance_valid(_daughter_inside):
		return

	var has_light: bool = false
	if _father_ref and is_instance_valid(_father_ref):
		has_light = _father_ref.global_position.distance_to(_daughter_inside.global_position) <= lantern_radius

	if has_light:
		_daughter_inside.set_speed_multiplier(1.0)
		_set_status(L10n.pick("Fener Işığı Güvenli", "Lantern Light Safe"), Color(0.98, 0.84, 0.48))
	else:
		_daughter_inside.set_speed_multiplier(fear_speed_multiplier)
		_set_status(L10n.pick("Karanlıkta Korkuyor!", "Afraid in the Dark!"), Color(0.75, 0.65, 0.92))


func _on_body_entered(body: Node2D) -> void:
	if body is PlayerDaughter:
		_daughter_inside = body


func _on_body_exited(body: Node2D) -> void:
	if body == _daughter_inside:
		_daughter_inside.set_speed_multiplier(1.0)
		_daughter_inside = null
		_set_status(L10n.pick("Karanlık Bölge", "Dark Zone"), Color(0.68, 0.66, 0.82, 0.8))


func _set_status(text: String, color: Color) -> void:
	if status_label:
		status_label.text = text
		status_label.modulate = color
