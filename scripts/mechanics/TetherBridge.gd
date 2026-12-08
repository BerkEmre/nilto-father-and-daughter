class_name TetherBridge
extends StaticBody2D

signal state_changed(is_taut: bool)
signal launched_daughter()

@export var anchor_block: NodePath
@export var taut_distance: float = 160.0
@export var launch_velocity: Vector2 = Vector2(210.0, -490.0)

var is_taut: bool = false
var _daughter_on_bridge: PlayerDaughter = null
var _father_ref: PlayerFather = null
var _block_ref: PushableBlock = null
var _was_grabbing_anchor: bool = false

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var rope_line: Line2D = get_node_or_null("RopeLine")
@onready var top_detect: Area2D = get_node_or_null("TopDetect")
@onready var status_label: Label = get_node_or_null("StatusLabel")


func _ready() -> void:
	if anchor_block != NodePath():
		_block_ref = get_node_or_null(anchor_block) as PushableBlock
	if get_parent():
		_father_ref = get_parent().get_node_or_null("PlayerFather") as PlayerFather
	if top_detect:
		top_detect.body_entered.connect(_on_top_entered)
		top_detect.body_exited.connect(_on_top_exited)
	set_taut_state(false)
	if status_label:
		status_label.text = L10n.pick("Halat Gergin", "Rope Taut") if is_taut else L10n.pick("Halat Gevşek", "Rope Slack")


func _physics_process(_delta: float) -> void:
	if _block_ref and is_instance_valid(_block_ref):
		var dist: float = _block_ref.global_position.distance_to(global_position)
		set_taut_state(dist >= taut_distance)

	if _father_ref and is_instance_valid(_father_ref) and _block_ref:
		var grabbing_now: bool = (_father_ref.grabbed_block == _block_ref)
		if _was_grabbing_anchor and not grabbing_now and is_taut and _daughter_on_bridge and is_instance_valid(_daughter_on_bridge):
			if _daughter_on_bridge.has_method("apply_launch"):
				_daughter_on_bridge.apply_launch(launch_velocity)
			else:
				_daughter_on_bridge.velocity = launch_velocity
			launched_daughter.emit()
		_was_grabbing_anchor = grabbing_now


func set_taut_state(value: bool) -> void:
	if is_taut == value and collision_shape and collision_shape.disabled == (not value):
		return
	is_taut = value
	if collision_shape:
		collision_shape.set_deferred("disabled", not is_taut)
	if rope_line:
		rope_line.points = PackedVector2Array([Vector2(-95, 0), Vector2(0, 0 if is_taut else 26), Vector2(95, 0)])
		rope_line.default_color = Color(0.96, 0.82, 0.56, 1.0) if is_taut else Color(0.55, 0.52, 0.48, 0.45)
	if status_label:
		status_label.text = L10n.pick("Halat Gergin", "Rope Taut") if is_taut else L10n.pick("Halat Gevşek", "Rope Slack")
		status_label.modulate = Color(0.96, 0.82, 0.56, 0.95) if is_taut else Color(0.72, 0.72, 0.78, 0.65)
	state_changed.emit(is_taut)


func _on_top_entered(body: Node2D) -> void:
	if body is PlayerDaughter:
		_daughter_on_bridge = body


func _on_top_exited(body: Node2D) -> void:
	if body == _daughter_on_bridge:
		_daughter_on_bridge = null
