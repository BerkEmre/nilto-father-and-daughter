class_name ExitZone
extends Area2D

signal occupancy_changed(father_present: bool, daughter_present: bool)
signal both_arrived()

var father_present: bool = false
var daughter_present: bool = false
var _father_in_area: bool = false
var _daughter_in_area: bool = false
var _father_ref: PlayerFather = null
var _completed: bool = false

@onready var status_label: Label = get_node_or_null("StatusLabel")
@onready var glow_rect: Polygon2D = get_node_or_null("InnerGlow")


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_update_visuals()


func _on_body_entered(body: Node2D) -> void:
	if body is PlayerFather:
		_father_in_area = true
		_father_ref = body
		if not body.carry_state_changed.is_connected(_on_father_carry_state_changed):
			body.carry_state_changed.connect(_on_father_carry_state_changed)
	elif body is PlayerDaughter:
		_daughter_in_area = true
	else:
		return
	_refresh_state()


func _on_body_exited(body: Node2D) -> void:
	if body is PlayerFather:
		_father_in_area = false
		if body.carry_state_changed.is_connected(_on_father_carry_state_changed):
			body.carry_state_changed.disconnect(_on_father_carry_state_changed)
		if _father_ref == body:
			_father_ref = null
	elif body is PlayerDaughter:
		_daughter_in_area = false
	else:
		return
	_completed = false
	_refresh_state()


func _on_father_carry_state_changed(_is_carrying: bool, _carried: Node2D) -> void:
	_refresh_state()


func _refresh_state() -> void:
	var carrying_daughter: bool = (
		_father_in_area
		and _father_ref != null
		and is_instance_valid(_father_ref)
		and _father_ref.carried_character is PlayerDaughter
	)
	father_present = _father_in_area
	daughter_present = _daughter_in_area or carrying_daughter
	if not (father_present and daughter_present):
		_completed = false
	occupancy_changed.emit(father_present, daughter_present)
	_update_visuals()
	if father_present and daughter_present and not _completed:
		_completed = true
		both_arrived.emit()


func _update_visuals() -> void:
	var count: int = int(father_present) + int(daughter_present)
	if status_label:
		status_label.text = L10n.pick("Çıkış (%d/2)", "Exit (%d/2)") % count
	if glow_rect:
		if count == 2:
			glow_rect.color = Color(0.95, 0.85, 0.45, 0.45)
		elif count == 1:
			glow_rect.color = Color(0.95, 0.85, 0.45, 0.25)
		else:
			glow_rect.color = Color(0.95, 0.85, 0.45, 0.12)
