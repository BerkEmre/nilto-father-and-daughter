extends Node2D

@export var camera_follow_speed: float = 6.0
@export var move_checkpoint_distance: float = 28.0

var _last_state: Dictionary = {}
var _is_restoring: bool = false
var _was_moving: bool = false
var _idle_timer: float = 0.0

@onready var party_controller: PartyController = $PartyController
@onready var undo_manager: UndoManager = $UndoManager
@onready var father: PlayerFather = $PlayerFather
@onready var daughter: PlayerDaughter = $PlayerDaughter
@onready var block: PushableBlock = $PushableBlock
@onready var narrow_gap: NarrowGap = $NarrowGap
@onready var mechanism: Mechanism = $Mechanism
@onready var exit_zone: ExitZone = $ExitZone
@onready var camera: Camera2D = $Camera2D
@onready var atmosphere: AtmosphereController = get_node_or_null("AtmosphereController")
@onready var sound_controller: SoundController = get_node_or_null("SoundController")
@onready var hud: MobileHUD = $MobileHUD
@onready var completion_panel: Control = $MobileHUD/Root/CompletionPanel
@onready var restart_button: Button = $MobileHUD/Root/CompletionPanel/VBox/RestartButton


func _ready() -> void:
	if completion_panel:
		completion_panel.visible = false
	if restart_button:
		restart_button.pressed.connect(_on_restart_pressed)

	if hud:
		hud.undo_requested.connect(_on_undo_requested)
		if undo_manager:
			undo_manager.history_changed.connect(hud.set_undo_enabled)
			hud.set_undo_enabled(false, 0)

	if party_controller:
		party_controller.active_character_changed.connect(_on_active_character_changed)
	if father:
		father.grab_state_changed.connect(_on_grab_state_changed)
		father.stepped.connect(_on_character_stepped)
	if daughter:
		daughter.stepped.connect(_on_character_stepped)
	if mechanism:
		mechanism.activation_started.connect(_on_mechanism_started)
		mechanism.activated.connect(_on_mechanism_activated)
	if exit_zone:
		exit_zone.both_arrived.connect(_on_both_arrived)

	if party_controller and party_controller.active_character and camera:
		camera.global_position = party_controller.active_character.global_position + Vector2(0, -60)

	_last_state = _capture_state()


func _process(delta: float) -> void:
	if party_controller and party_controller.active_character:
		var active: BaseCharacter = party_controller.active_character
		if camera:
			var target_pos: Vector2 = active.global_position + Vector2(0, -60)
			camera.global_position = camera.global_position.lerp(target_pos, clampf(camera_follow_speed * delta, 0.0, 1.0))
		if atmosphere:
			atmosphere.update_character_light(active.global_position, active == father, delta)

	_track_movement_checkpoint(delta)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("undo"):
		_on_undo_requested()


func _track_movement_checkpoint(delta: float) -> void:
	if _is_restoring or not party_controller or not party_controller.active_character:
		return
	var active: BaseCharacter = party_controller.active_character
	var is_moving_now: bool = absf(active.velocity.x) > 5.0 or (active.grabbed_block != null and not is_zero_approx(Input.get_axis("move_left", "move_right")))
	if is_moving_now:
		_was_moving = true
		_idle_timer = 0.0
	elif _was_moving:
		_idle_timer += delta
		if _idle_timer >= 0.3:
			_was_moving = false
			_idle_timer = 0.0
			_commit_checkpoint_if_moved()


func _commit_checkpoint_if_moved() -> void:
	if _last_state.is_empty():
		return
	var current: Dictionary = _capture_state()
	var father_moved: float = current["father_pos"].distance_to(_last_state["father_pos"])
	var daughter_moved: float = current["daughter_pos"].distance_to(_last_state["daughter_pos"])
	var block_moved: float = current["block_pos"].distance_to(_last_state["block_pos"])
	if father_moved >= move_checkpoint_distance or daughter_moved >= move_checkpoint_distance or block_moved >= 4.0:
		_commit_checkpoint()


func _commit_checkpoint() -> void:
	if _is_restoring or not undo_manager:
		return
	var current: Dictionary = _capture_state()
	if current != _last_state:
		undo_manager.push_state(_last_state)
		_last_state = current


func _capture_state() -> Dictionary:
	return {
		"father_pos": father.global_position,
		"daughter_pos": daughter.global_position,
		"block_pos": block.global_position,
		"active_is_father": party_controller.active_character == father,
		"mechanism_activated": mechanism.is_activated,
		"gap_opened": narrow_gap.is_opened,
	}


func _on_undo_requested() -> void:
	if not undo_manager or not undo_manager.can_undo():
		return
	var prev: Dictionary = undo_manager.pop_state()
	if prev.is_empty():
		return

	_is_restoring = true
	_was_moving = false
	_idle_timer = 0.0

	if father.grabbed_block != null:
		father.toggle_interact()

	father.global_position = prev["father_pos"]
	daughter.global_position = prev["daughter_pos"]
	block.global_position = prev["block_pos"]
	mechanism.set_activated_state(prev["mechanism_activated"])
	narrow_gap.set_opened(prev["gap_opened"])
	party_controller.set_active_character(father if prev["active_is_father"] else daughter)
	if atmosphere:
		atmosphere.set_progress_stage(1 if prev["mechanism_activated"] else 0)

	if completion_panel:
		completion_panel.visible = false

	_last_state = prev
	_is_restoring = false


func _on_active_character_changed(_active_char: BaseCharacter, _inactive_char: BaseCharacter) -> void:
	if not _is_restoring:
		_commit_checkpoint()


func _on_grab_state_changed(_is_grabbing: bool, _grabbed_block: Node2D) -> void:
	if not _is_restoring:
		_commit_checkpoint()


func _on_mechanism_started(_by_char: Node2D) -> void:
	if not _is_restoring:
		_commit_checkpoint()


func _on_mechanism_activated() -> void:
	if narrow_gap:
		narrow_gap.open_for_all()
	if atmosphere:
		atmosphere.set_progress_stage(1)
	if sound_controller:
		var root_hz: float = atmosphere.theme.kalimba_root_hz if atmosphere and atmosphere.theme else 523.25
		sound_controller.play_mechanism_chime(root_hz)
	_last_state = _capture_state()


func _on_both_arrived() -> void:
	if atmosphere:
		atmosphere.set_progress_stage(2)
	if sound_controller:
		var root_hz: float = atmosphere.theme.kalimba_root_hz if atmosphere and atmosphere.theme else 523.25
		sound_controller.play_completion_note(root_hz)
	if completion_panel:
		completion_panel.visible = true


func _on_character_stepped(is_heavy: bool) -> void:
	if sound_controller:
		sound_controller.play_footstep(is_heavy)


func _on_restart_pressed() -> void:
	get_tree().reload_current_scene()
