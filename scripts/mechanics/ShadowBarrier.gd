class_name ShadowBarrier
extends StaticBody2D

signal state_changed(is_melted: bool)

@export var starts_melted: bool = false

var is_melted: bool = false

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var barrier_rect: ColorRect = get_node_or_null("BarrierRect")
@onready var status_label: Label = get_node_or_null("StatusLabel")

var _tween: Tween = null


func _ready() -> void:
	set_melted(starts_melted, true)


func melt() -> void:
	set_melted(true)


func restore() -> void:
	set_melted(false)


func set_melted(value: bool, instant: bool = false) -> void:
	if is_melted == value and not instant:
		return
	is_melted = value
	if collision_shape:
		collision_shape.set_deferred("disabled", is_melted)
	if barrier_rect:
		var target_alpha: float = 0.12 if is_melted else 0.92
		if instant:
			barrier_rect.modulate.a = target_alpha
		else:
			if _tween and _tween.is_valid():
				_tween.kill()
			_tween = create_tween()
			_tween.tween_property(barrier_rect, "modulate:a", target_alpha, 0.35).set_trans(Tween.TRANS_SINE)
	if status_label:
		status_label.text = L10n.pick("Erindi", "Melted") if is_melted else L10n.pick("Gölge Duvarı", "Shadow Barrier")
		status_label.modulate = Color(0.55, 0.92, 0.72, 0.7) if is_melted else Color(0.68, 0.56, 0.88, 0.85)
	state_changed.emit(is_melted)
