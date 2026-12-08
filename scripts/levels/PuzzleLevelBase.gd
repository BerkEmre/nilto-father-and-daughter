class_name PuzzleLevelBase
extends Node2D

const CHAPTER_INTRO_OUTRO_SCENE := preload("res://scenes/ui/ChapterIntroOutro.tscn")
const UNDO_COMFORT_CHANCE := 0.25
const UNDO_COMFORT_COOLDOWN_SEC := 18.0

@export var level_id: int = 1
@export var level_title: String = "Bölüm"
@export var camera_follow_speed: float = 6.0
@export var move_checkpoint_distance: float = 28.0

var _pending_theme_path: String = ""
var _last_state: Dictionary = {}
var _is_restoring: bool = false
var _was_moving: bool = false
var _idle_timer: float = 0.0
var _undo_comfort_cooldown: float = 0.0

var _blocks: Array[PushableBlock] = []
var _mechanisms: Array[Mechanism] = []
var _gaps: Array[NarrowGap] = []
var _gates: Array[Gate] = []
var _wedges: Array[StopperWedge] = []
var _fragile_floors: Array[FragileFloor] = []
var _platforms: Array[MovablePlatform] = []
var _crystals: Array[LightCrystal] = []
var _barriers: Array[ShadowBarrier] = []
var _shadow_bridges: Array[ShadowBridge] = []
var _chimes: Array[EchoChime] = []
var _hidden_platforms: Array[HiddenPlatform] = []
var _turbines: Array[WindTurbine] = []
var _tether_bridges: Array[TetherBridge] = []

@onready var party_controller: PartyController = get_node_or_null("PartyController")
@onready var undo_manager: UndoManager = get_node_or_null("UndoManager")
@onready var father: PlayerFather = get_node_or_null("PlayerFather")
@onready var daughter: PlayerDaughter = get_node_or_null("PlayerDaughter")
@onready var exit_zone: ExitZone = get_node_or_null("ExitZone")
@onready var camera: Camera2D = get_node_or_null("Camera2D")
@onready var atmosphere: AtmosphereController = get_node_or_null("AtmosphereController")
@onready var sound_controller: SoundController = get_node_or_null("SoundController")
@onready var hud: GameHUD = get_node_or_null("GameHUD")


func configure_level(p_level_id: int, p_title: String, p_theme_path: String) -> void:
	level_id = p_level_id
	level_title = p_title
	_pending_theme_path = p_theme_path


func _ready() -> void:
	_collect_puzzle_nodes(self)

	if _pending_theme_path != "" and atmosphere and ResourceLoader.exists(_pending_theme_path):
		var loaded_theme := load(_pending_theme_path) as LevelTheme
		if loaded_theme:
			atmosphere.apply_theme(loaded_theme)

	if atmosphere and get_node_or_null("MobileQualityManager") == null:
		var mqm := MobileQualityManager.new()
		mqm.name = "MobileQualityManager"
		mqm.atmosphere = atmosphere
		add_child(mqm)

	if hud:
		if level_id > 0:
			var lvl_info: Dictionary = LevelsData.get_level(level_id)
			var display_idx: int = int(lvl_info.get("pack_index", level_id))
			hud.set_level_title(L10n.pick("Bölüm %d: %s", "Level %d: %s") % [display_idx, level_title])
			var am := get_node_or_null("/root/AudioManager")
			if am:
				var pack: Dictionary = PackagesData.get_pack_for_level(level_id)
				am.play_music_for_pack(str(pack.get("id", "pack_01")))
		else:
			hud.set_level_title(level_title)
			var am := get_node_or_null("/root/AudioManager")
			if am:
				am.play_track("menu")
		hud.undo_requested.connect(_on_undo_requested)
		hud.restart_requested.connect(GameManager.restart_current)
		hud.dialogue_line_started.connect(_on_dialogue_line_started)
		if undo_manager:
			undo_manager.history_changed.connect(hud.set_undo_enabled)
			hud.set_undo_enabled(false, 0)

	if party_controller:
		party_controller.active_character_changed.connect(_on_active_character_changed)
	if father:
		father.grab_state_changed.connect(_on_grab_state_changed)
		father.carry_state_changed.connect(_on_carry_state_changed)
		father.stepped.connect(_on_character_stepped)
	if daughter:
		daughter.stepped.connect(_on_character_stepped)

	for mech in _mechanisms:
		mech.activation_started.connect(_on_mechanism_started)
		mech.activated.connect(_on_mechanism_activated)
	for chime in _chimes:
		chime.chime_started.connect(_on_mechanism_started)
	for turbine in _turbines:
		turbine.turbine_started.connect(_on_mechanism_started)
		turbine.turbine_activated.connect(_on_mechanism_activated)
	for crystal in _crystals:
		crystal.crystal_lit.connect(_on_crystal_lit)

	if exit_zone:
		exit_zone.both_arrived.connect(_on_both_arrived)

	if party_controller and party_controller.active_character and camera:
		camera.global_position = party_controller.active_character.global_position + Vector2(0, -60)

	_configure_camera_and_bounds()
	_last_state = _capture_state()
	call_deferred("_start_level_narrative")


func _configure_camera_and_bounds() -> void:
	var left_wall: Node2D = get_node_or_null("World/LeftWall")
	var right_wall: Node2D = get_node_or_null("World/RightWall")
	var min_x: float = left_wall.global_position.x + 20.0 if left_wall else 0.0
	var max_x: float = right_wall.global_position.x - 20.0 if right_wall else 1240.0

	if camera:
		camera.limit_left = int(min_x) - 60
		camera.limit_right = int(max_x) + 60
		camera.limit_top = -160
		camera.limit_bottom = 780
		camera.limit_smoothed = true

	var world_node: Node2D = get_node_or_null("World")
	if world_node and world_node.get_node_or_null("_EdgeFraming") == null:
		var framing := Node2D.new()
		framing.name = "_EdgeFraming"
		framing.z_index = -2
		var floor_col: Color = atmosphere.theme.floor_color if atmosphere and atmosphere.theme else Color(0.14, 0.16, 0.22, 1.0)
		var wall_col: Color = floor_col.darkened(0.25)

		var left_ground := ColorRect.new()
		left_ground.color = floor_col
		left_ground.offset_left = min_x - 1600.0
		left_ground.offset_top = 500.0
		left_ground.offset_right = min_x
		left_ground.offset_bottom = 1200.0
		framing.add_child(left_ground)

		var right_ground := ColorRect.new()
		right_ground.color = floor_col
		right_ground.offset_left = max_x
		right_ground.offset_top = 500.0
		right_ground.offset_right = max_x + 1600.0
		right_ground.offset_bottom = 1200.0
		framing.add_child(right_ground)

		var left_pillar := ColorRect.new()
		left_pillar.color = wall_col
		left_pillar.offset_left = min_x - 60.0
		left_pillar.offset_top = -300.0
		left_pillar.offset_right = min_x
		left_pillar.offset_bottom = 500.0
		framing.add_child(left_pillar)

		var right_pillar := ColorRect.new()
		right_pillar.color = wall_col
		right_pillar.offset_left = max_x
		right_pillar.offset_top = -300.0
		right_pillar.offset_right = max_x + 60.0
		right_pillar.offset_bottom = 500.0
		framing.add_child(right_pillar)

		world_node.add_child(framing)


func _process(delta: float) -> void:
	if _undo_comfort_cooldown > 0.0:
		_undo_comfort_cooldown = maxf(0.0, _undo_comfort_cooldown - delta)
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


func _collect_puzzle_nodes(node: Node) -> void:
	for child in node.get_children():
		if child is PushableBlock:
			_blocks.append(child)
		elif child is Mechanism:
			_mechanisms.append(child)
		elif child is NarrowGap:
			_gaps.append(child)
		elif child is Gate:
			_gates.append(child)
		elif child is StopperWedge:
			_wedges.append(child)
		elif child is FragileFloor:
			_fragile_floors.append(child)
		elif child is MovablePlatform:
			_platforms.append(child)
		elif child is LightCrystal:
			_crystals.append(child)
		elif child is ShadowBarrier:
			_barriers.append(child)
		elif child is ShadowBridge:
			_shadow_bridges.append(child)
		elif child is EchoChime:
			_chimes.append(child)
		elif child is HiddenPlatform:
			_hidden_platforms.append(child)
		elif child is WindTurbine:
			_turbines.append(child)
		elif child is TetherBridge:
			_tether_bridges.append(child)
		if child.get_child_count() > 0:
			_collect_puzzle_nodes(child)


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
	if father_moved >= move_checkpoint_distance or daughter_moved >= move_checkpoint_distance:
		_commit_checkpoint()


func _commit_checkpoint() -> void:
	if _is_restoring or not undo_manager:
		return
	var current: Dictionary = _capture_state()
	if current != _last_state:
		undo_manager.push_state(_last_state)
		_last_state = current


func _capture_state() -> Dictionary:
	var block_positions: Array[Vector2] = []
	for b in _blocks:
		block_positions.append(b.global_position)

	var mech_states: Array[bool] = []
	for m in _mechanisms:
		mech_states.append(m.is_activated)

	var gap_states: Array[bool] = []
	for g in _gaps:
		gap_states.append(g.is_opened)

	var gate_states: Array[bool] = []
	for gt in _gates:
		gate_states.append(gt.is_open)

	var fragile_states: Array[bool] = []
	for ff in _fragile_floors:
		fragile_states.append(ff.is_broken)

	var platform_states: Array[bool] = []
	for pl in _platforms:
		platform_states.append(pl.is_activated)

	var wedge_states: Array[bool] = []
	for w in _wedges:
		wedge_states.append(w.is_raised)

	var crystal_states: Array[bool] = []
	for c in _crystals:
		crystal_states.append(c.is_lit)

	var barrier_states: Array[bool] = []
	for br in _barriers:
		barrier_states.append(br.is_melted)

	var shadow_bridge_states: Array[bool] = []
	for sb in _shadow_bridges:
		shadow_bridge_states.append(sb.is_solid)

	var chime_states: Array[Dictionary] = []
	for ch in _chimes:
		chime_states.append({"active": ch.is_active, "time": ch.time_left})

	var hidden_plat_states: Array[Dictionary] = []
	for hp in _hidden_platforms:
		hidden_plat_states.append({"revealed": hp.is_revealed, "time": hp.time_left})

	var turbine_states: Array[bool] = []
	for tb in _turbines:
		turbine_states.append(tb.is_spinning)

	var tether_states: Array[bool] = []
	for br in _tether_bridges:
		tether_states.append(br.is_taut)

	return {
		"father_pos": father.global_position if father else Vector2.ZERO,
		"daughter_pos": daughter.global_position if daughter else Vector2.ZERO,
		"active_is_father": party_controller.active_character == father if party_controller else true,
		"block_positions": block_positions,
		"mech_states": mech_states,
		"gap_states": gap_states,
		"gate_states": gate_states,
		"fragile_states": fragile_states,
		"platform_states": platform_states,
		"wedge_states": wedge_states,
		"crystal_states": crystal_states,
		"barrier_states": barrier_states,
		"shadow_bridge_states": shadow_bridge_states,
		"chime_states": chime_states,
		"hidden_plat_states": hidden_plat_states,
		"turbine_states": turbine_states,
		"tether_states": tether_states,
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

	if father:
		father.force_release_all()

	if father:
		father.global_position = prev["father_pos"]
	if daughter:
		daughter.global_position = prev["daughter_pos"]

	var block_positions: Array = prev.get("block_positions", [])
	for i in mini(_blocks.size(), block_positions.size()):
		_blocks[i].stop_sliding()
		_blocks[i].global_position = block_positions[i]

	var mech_states: Array = prev.get("mech_states", [])
	for i in mini(_mechanisms.size(), mech_states.size()):
		_mechanisms[i].set_activated_state(bool(mech_states[i]))

	var gap_states: Array = prev.get("gap_states", [])
	for i in mini(_gaps.size(), gap_states.size()):
		_gaps[i].set_opened(bool(gap_states[i]))

	var gate_states: Array = prev.get("gate_states", [])
	for i in mini(_gates.size(), gate_states.size()):
		_gates[i].set_open(bool(gate_states[i]))

	var fragile_states: Array = prev.get("fragile_states", [])
	for i in mini(_fragile_floors.size(), fragile_states.size()):
		_fragile_floors[i].set_broken(bool(fragile_states[i]))

	var wedge_states: Array = prev.get("wedge_states", [])
	for i in mini(_wedges.size(), wedge_states.size()):
		_wedges[i].set_raised(bool(wedge_states[i]))

	var platform_states: Array = prev.get("platform_states", [])
	for i in mini(_platforms.size(), platform_states.size()):
		_platforms[i].set_activated(bool(platform_states[i]))

	var crystal_states: Array = prev.get("crystal_states", [])
	for i in mini(_crystals.size(), crystal_states.size()):
		_crystals[i].set_lit_state(bool(crystal_states[i]))

	var barrier_states: Array = prev.get("barrier_states", [])
	for i in mini(_barriers.size(), barrier_states.size()):
		_barriers[i].set_melted(bool(barrier_states[i]), true)

	var shadow_bridge_states: Array = prev.get("shadow_bridge_states", [])
	for i in mini(_shadow_bridges.size(), shadow_bridge_states.size()):
		_shadow_bridges[i].set_solid(bool(shadow_bridge_states[i]))

	var chime_states: Array = prev.get("chime_states", [])
	for i in mini(_chimes.size(), chime_states.size()):
		var cs: Dictionary = chime_states[i]
		_chimes[i].set_chime_state(bool(cs.get("active", false)), float(cs.get("time", 0.0)))

	var hidden_plat_states: Array = prev.get("hidden_plat_states", [])
	for i in mini(_hidden_platforms.size(), hidden_plat_states.size()):
		var hps: Dictionary = hidden_plat_states[i]
		_hidden_platforms[i].set_revealed(bool(hps.get("revealed", false)), float(hps.get("time", 0.0)))

	var turbine_states: Array = prev.get("turbine_states", [])
	for i in mini(_turbines.size(), turbine_states.size()):
		_turbines[i].set_spinning_state(bool(turbine_states[i]))

	var tether_states: Array = prev.get("tether_states", [])
	for i in mini(_tether_bridges.size(), tether_states.size()):
		_tether_bridges[i].set_taut_state(bool(tether_states[i]))

	if party_controller:
		party_controller.set_active_character(father if prev["active_is_father"] else daughter)

	if atmosphere:
		var any_mech: bool = mech_states.has(true)
		atmosphere.set_progress_stage(1 if any_mech else 0)

	if hud:
		hud.hide_completion()
		if _undo_comfort_cooldown <= 0.0 and randf() < UNDO_COMFORT_CHANCE:
			_undo_comfort_cooldown = UNDO_COMFORT_COOLDOWN_SEC
			hud.queue_dialogue(PackagesData.get_undo_comfort_dialogue())

	_last_state = prev
	_is_restoring = false


func _on_active_character_changed(_active_char: BaseCharacter, _inactive_char: BaseCharacter) -> void:
	if not _is_restoring:
		_commit_checkpoint()


func _on_grab_state_changed(_is_grabbing: bool, _grabbed_block: Node2D) -> void:
	if not _is_restoring:
		_commit_checkpoint()


func _on_carry_state_changed(_is_carrying: bool, _carried: Node2D) -> void:
	if not _is_restoring:
		_commit_checkpoint()


func _on_mechanism_started(_by_char: Node2D) -> void:
	if not _is_restoring:
		_commit_checkpoint()


func _on_mechanism_activated() -> void:
	if atmosphere:
		atmosphere.set_progress_stage(1)
	if sound_controller:
		var root_hz: float = atmosphere.theme.kalimba_root_hz if atmosphere and atmosphere.theme else 523.25
		sound_controller.play_mechanism_chime(root_hz)
	_last_state = _capture_state()


func _on_crystal_lit() -> void:
	if sound_controller:
		var root_hz: float = atmosphere.theme.kalimba_root_hz if atmosphere and atmosphere.theme else 440.0
		sound_controller.play_mechanism_chime(root_hz)


func _on_both_arrived() -> void:
	var pack: Dictionary = PackagesData.get_pack_for_level(level_id)
	var pack_id: String = str(pack.get("id", "pack_01"))
	var pack_levels: Array = pack.get("levels", [])
	var is_pack_final: bool = (not pack_levels.is_empty() and level_id == int(pack_levels.back()))
	var lvl_info: Dictionary = LevelsData.get_level(level_id)
	var display_idx: int = int(lvl_info.get("pack_index", level_id))

	if atmosphere:
		if is_pack_final:
			if pack_id == "pack_03":
				atmosphere.trigger_golden_dawn_finale()
			elif pack_id == "pack_02":
				atmosphere.trigger_sunrise_finale()
			else:
				atmosphere.trigger_spring_finale()
		else:
			atmosphere.set_progress_stage(2)
	if sound_controller:
		var root_hz: float = atmosphere.theme.kalimba_root_hz if atmosphere and atmosphere.theme else 523.25
		sound_controller.play_completion_note(root_hz)

	GameManager.complete_level(level_id)

	if hud:
		if GameManager.is_in_tutorial:
			hud.show_completion(L10n.pick("Eğitim Tamamlandı!\nArtık ilk bölüme hazırsınız.", "Tutorial Complete!\nYou are ready for the first level."), true)
		elif is_pack_final:
			_show_pack_outro_then_completion()
		else:
			hud.show_completion(L10n.pick("Bölüm %d Tamamlandı!\nBaba ve Kız birlikte çıkışa ulaştı.", "Level %d Complete!\nFather and Daughter reached the exit together.") % display_idx, true)


func _start_level_narrative() -> void:
	if GameManager.is_in_tutorial:
		return
	var pack: Dictionary = PackagesData.get_pack_for_level(level_id)
	var pid: String = str(pack.get("id", "pack_01"))
	var intro_quote: String = str(pack.get("intro_quote", ""))
	var lvl_info: Dictionary = LevelsData.get_level(level_id)
	var display_idx: int = int(lvl_info.get("pack_index", level_id))
	if display_idx == 1 and intro_quote != "" and not GameManager.has_pack_intro_shown(pid):
		var card := CHAPTER_INTRO_OUTRO_SCENE.instantiate() as ChapterIntroOutro
		add_child(card)
		get_tree().paused = true
		card.show_intro(str(pack.get("title", "")), str(pack.get("badge", "")), intro_quote)
		card.closed.connect(func():
			get_tree().paused = false
			GameManager.mark_pack_intro_shown(pid)
			card.queue_free()
			_play_level_opening_dialogue()
		)
		return
	_play_level_opening_dialogue()


func _play_level_opening_dialogue() -> void:
	if not hud:
		return
	var lines: Array[Dictionary] = PackagesData.get_level_dialogue(level_id)
	if not lines.is_empty():
		hud.queue_dialogue(lines)


func _show_pack_outro_then_completion() -> void:
	var pack: Dictionary = PackagesData.get_pack_for_level(level_id)
	var pid: String = str(pack.get("id", "pack_01"))
	var raw_outro: Array = pack.get("outro_dialogue", [])
	if raw_outro.is_empty() or GameManager.has_pack_outro_shown(pid):
		if hud:
			hud.show_completion(L10n.pick("Tebrikler! Tüm bölümleri tamamladınız.", "Congratulations! You completed all levels."), false)
		return

	var typed_outro: Array[Dictionary] = []
	for line in raw_outro:
		typed_outro.append(line)

	get_tree().create_timer(1.8).timeout.connect(func():
		if not is_instance_valid(self):
			return
		var card := CHAPTER_INTRO_OUTRO_SCENE.instantiate() as ChapterIntroOutro
		add_child(card)
		card.show_outro(str(pack.get("title", "")), typed_outro)
		card.closed.connect(func():
			GameManager.mark_pack_outro_shown(pid)
			card.queue_free()
			if hud:
				hud.show_completion(L10n.pick("Tebrikler! Tüm bölümleri tamamladınız.", "Congratulations! You completed all levels."), false)
		)
	)


func _on_dialogue_line_started(speaker: String, _text: String) -> void:
	if sound_controller:
		sound_controller.play_dialogue_whisper(speaker)


func _on_character_stepped(is_heavy: bool) -> void:
	if sound_controller:
		sound_controller.play_footstep(is_heavy)
