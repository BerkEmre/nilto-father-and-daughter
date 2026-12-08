extends Node2D

@export var camera_follow_speed: float = 6.0

var _snapshots: Array[Dictionary] = []

@onready var party_controller: PartyController = $PartyController
@onready var father: PlayerFather = $PlayerFather
@onready var daughter: PlayerDaughter = $PlayerDaughter
@onready var block: PushableBlock = $PushableBlock
@onready var camera: Camera2D = $Camera2D
@onready var hud: MobileHUD = $MobileHUD


func _ready() -> void:
	if hud:
		hud.undo_requested.connect(_restore_snapshot)
	if party_controller and party_controller.active_character:
		camera.global_position = party_controller.active_character.global_position + Vector2(0, -60)
	_save_snapshot()


func _process(delta: float) -> void:
	if party_controller and party_controller.active_character and camera:
		var target_pos: Vector2 = party_controller.active_character.global_position + Vector2(0, -60)
		camera.global_position = camera.global_position.lerp(target_pos, clampf(camera_follow_speed * delta, 0.0, 1.0))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("undo"):
		_restore_snapshot()


func _save_snapshot() -> void:
	_snapshots.push_back({
		"father_pos": father.global_position,
		"daughter_pos": daughter.global_position,
		"block_pos": block.global_position,
		"active_is_father": party_controller.active_character == father,
	})


func _restore_snapshot() -> void:
	if _snapshots.is_empty():
		return
	var snap: Dictionary = _snapshots[0]
	father.global_position = snap["father_pos"]
	daughter.global_position = snap["daughter_pos"]
	block.global_position = snap["block_pos"]
	party_controller.set_active_character(father if snap["active_is_father"] else daughter)
