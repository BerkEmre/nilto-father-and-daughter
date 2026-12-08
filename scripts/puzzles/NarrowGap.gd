class_name NarrowGap
extends Node2D

signal character_entered(character: BaseCharacter)
signal character_exited(character: BaseCharacter)
signal character_blocked(character: BaseCharacter)
signal daughter_passed_through(character: BaseCharacter)
signal passage_opened_changed(is_opened: bool)

@export var lift_height: float = 72.0
@export var lift_speed: float = 180.0

var is_opened: bool = false
var _closed_arch_y: float = 0.0

@onready var detection_area: Area2D = $DetectionArea
@onready var father_barrier_shape: CollisionShape2D = $FatherBarrier/CollisionShape2D
@onready var arch_ceiling: Node2D = get_node_or_null("ArchCeiling")
@onready var status_label: Label = get_node_or_null("StatusLabel")


func _ready() -> void:
	if arch_ceiling:
		_closed_arch_y = arch_ceiling.position.y
	if detection_area:
		detection_area.body_entered.connect(_on_body_entered)
		detection_area.body_exited.connect(_on_body_exited)
	if status_label:
		status_label.text = L10n.pick("Dar Geçit", "Narrow Gap")


func _physics_process(delta: float) -> void:
	if not arch_ceiling:
		return
	var target_y: float = (_closed_arch_y - lift_height) if is_opened else _closed_arch_y
	if not is_equal_approx(arch_ceiling.position.y, target_y):
		arch_ceiling.position.y = move_toward(arch_ceiling.position.y, target_y, lift_speed * delta)


func open_for_all() -> void:
	set_opened(true)


func close_for_father() -> void:
	set_opened(false)


func set_opened(value: bool) -> void:
	if is_opened == value:
		return
	is_opened = value
	if father_barrier_shape:
		father_barrier_shape.set_deferred("disabled", is_opened)
	if status_label:
		status_label.text = L10n.pick("Geçit Açık", "Passage Open") if is_opened else L10n.pick("Dar Geçit", "Narrow Gap")
		status_label.modulate = Color(0.95, 0.82, 0.42) if is_opened else Color(0.85, 0.85, 0.85, 0.8)
	passage_opened_changed.emit(is_opened)


func _on_body_entered(body: Node2D) -> void:
	if not (body is BaseCharacter):
		return
	var character := body as BaseCharacter
	character_entered.emit(character)
	if is_opened:
		return
	if character.can_enter_narrow_gaps:
		daughter_passed_through.emit(character)
		_show_hint(L10n.pick("Dar Geçit: Geçebilir", "Narrow Gap: Can Pass"), Color(0.65, 0.92, 0.65))
	else:
		character_blocked.emit(character)
		_show_hint(L10n.pick("Dar Geçit: Baba Sığmaz!", "Narrow Gap: Father Can't Fit!"), Color(0.95, 0.55, 0.45))


func _on_body_exited(body: Node2D) -> void:
	if not (body is BaseCharacter):
		return
	character_exited.emit(body as BaseCharacter)
	if status_label and not is_opened:
		status_label.text = L10n.pick("Dar Geçit", "Narrow Gap")
		status_label.modulate = Color(0.85, 0.85, 0.85, 0.8)


func _show_hint(text: String, color: Color) -> void:
	if status_label:
		status_label.text = text
		status_label.modulate = color
