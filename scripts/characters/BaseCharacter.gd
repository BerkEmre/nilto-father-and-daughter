class_name BaseCharacter
extends CharacterBody2D

signal active_state_changed(is_active: bool)
signal facing_changed(direction: int)
signal grab_state_changed(is_grabbing: bool, block: Node2D)
signal interaction_availability_changed(available: bool, context_label: String)
signal stepped(is_heavy: bool)
signal jumped()
signal carry_state_changed(is_carrying: bool, carried: Node2D)

@export var character_id: StringName = &"character"
@export var display_name: String = "Karakter"
@export var move_speed: float = 180.0
@export var push_speed: float = 100.0
@export var jump_velocity: float = -340.0
@export var can_jump: bool = true
@export var gravity_scale: float = 1.0
@export var weight: float = 1.0
@export var can_push_heavy: bool = false
@export var can_enter_narrow_gaps: bool = false
@export var step_distance: float = 48.0

@export_group("Visual Feedback")
@export var active_modulate: Color = Color(1.0, 1.0, 1.0, 1.0)
@export var inactive_modulate: Color = Color(0.5, 0.54, 0.65, 0.72)

var is_active: bool = false
var facing_direction: int = 1
var grabbed_block: PushableBlock = null
var carried_character: BaseCharacter = null
var carrier_character: BaseCharacter = null
var is_being_carried: bool = false
var _catch_cooldown: float = 0.0
var _external_move_input: float = 0.0
var _speed_multiplier: float = 1.0
var _wind_push_x: float = 0.0
var _nearby_block: PushableBlock = null
var _nearby_mechanism: Mechanism = null
var _nearby_chime: EchoChime = null
var _nearby_turbine: WindTurbine = null
var _nearby_carry_target: BaseCharacter = null
var _visual_tween: Tween = null
var _step_accum: float = 0.0
var _prev_x: float = 0.0
var _anim_time: float = 0.0
var _jump_requested: bool = false
var _is_launched: bool = false

@onready var visuals: Node2D = $Visuals
@onready var active_indicator: CanvasItem = get_node_or_null("Visuals/ActiveIndicator")
@onready var interaction_detector: Area2D = $InteractionDetector


func _ready() -> void:
	if interaction_detector:
		interaction_detector.body_entered.connect(_on_detector_body_entered)
		interaction_detector.body_exited.connect(_on_detector_body_exited)
		interaction_detector.area_entered.connect(_on_detector_area_entered)
		interaction_detector.area_exited.connect(_on_detector_area_exited)
	_prev_x = global_position.x
	_apply_visual_state(true)


func _physics_process(delta: float) -> void:
	if _catch_cooldown > 0.0:
		_catch_cooldown = maxf(0.0, _catch_cooldown - delta)

	if is_being_carried:
		velocity = Vector2.ZERO
		if is_active and Input.is_action_just_pressed("interact"):
			toggle_interact()
		if is_active and can_jump and (Input.is_action_just_pressed("jump") or _jump_requested):
			_jump_requested = false
			if carrier_character != null and is_instance_valid(carrier_character):
				carrier_character.release_carried_for_jump(jump_velocity)
				return
		_jump_requested = false
		_refresh_nearby_mechanism()
		_update_procedural_pose(0.0, delta)
		return

	var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity", 980.0)
	if not is_on_floor():
		velocity.y += gravity * gravity_scale * delta
	else:
		velocity.y = 0.0

	var move_input: float = _get_horizontal_input() if is_active else 0.0

	if is_active and Input.is_action_just_pressed("interact"):
		toggle_interact()

	if is_active and can_jump and grabbed_block == null and is_on_floor():
		if Input.is_action_just_pressed("jump") or _jump_requested:
			velocity.y = jump_velocity
			jumped.emit()
	_jump_requested = false

	if grabbed_block != null and is_instance_valid(grabbed_block):
		_process_grabbed_movement(move_input, delta)
	else:
		if grabbed_block != null:
			_release_block()
		_process_normal_movement(move_input)

	_refresh_nearby_block()
	_check_shoulder_catch()
	_update_footstep_rhythm()
	_update_procedural_pose(move_input, delta)
	if carried_character != null and is_instance_valid(carried_character):
		carried_character.global_position = global_position + Vector2(0.0, -88.0)


func _update_procedural_pose(move_input: float, delta: float) -> void:
	if not visuals:
		return
	_anim_time += delta
	visuals.scale.x = float(facing_direction)

	var moving: bool = not is_zero_approx(move_input) and is_on_floor()
	if moving:
		var bob_freq: float = 6.5 if can_push_heavy else 9.0
		var bob_amp: float = 1.6 if can_push_heavy else 1.3
		visuals.position.y = -absf(sin(_anim_time * bob_freq)) * bob_amp
		visuals.rotation = lerpf(visuals.rotation, move_input * 0.04, clampf(delta * 10.0, 0.0, 1.0))
	else:
		# Subtle idle breathing
		var breath: float = sin(_anim_time * 2.1) * 0.012
		visuals.position.y = lerpf(visuals.position.y, 0.0, clampf(delta * 8.0, 0.0, 1.0))
		visuals.rotation = lerpf(visuals.rotation, 0.0, clampf(delta * 8.0, 0.0, 1.0))
		visuals.scale.y = 1.0 + breath


func _update_footstep_rhythm() -> void:
	var dx: float = absf(global_position.x - _prev_x)
	_prev_x = global_position.x
	if not is_on_floor() or dx < 0.2:
		return
	_step_accum += dx
	if _step_accum >= maxf(step_distance, 8.0):
		_step_accum = 0.0
		stepped.emit(can_push_heavy)


func set_active(active: bool) -> void:
	if is_active == active:
		return
	is_active = active
	if not is_active:
		_external_move_input = 0.0
		_release_block()
	_apply_visual_state(false)
	active_state_changed.emit(is_active)
	_emit_interaction_status()


func set_external_move_input(value: float) -> void:
	_external_move_input = clampf(value, -1.0, 1.0)


func set_speed_multiplier(mult: float) -> void:
	_speed_multiplier = clampf(mult, 0.1, 2.0)


func set_wind_push(push_x: float) -> void:
	_wind_push_x = push_x


func apply_launch(launch_vel: Vector2) -> void:
	velocity = launch_vel
	_is_launched = true


func request_jump() -> void:
	if is_being_carried and is_active and can_jump:
		_jump_requested = true
	elif is_active and can_jump and grabbed_block == null and is_on_floor():
		_jump_requested = true


func toggle_interact() -> void:
	if not is_active:
		return
	if grabbed_block != null:
		_release_block()
		return
	if carried_character != null:
		_put_down_character()
		return
	if _nearby_mechanism != null and _nearby_mechanism.can_activate():
		_nearby_mechanism.trigger_activate(self)
		_emit_interaction_status()
		return
	if _nearby_chime != null and _nearby_chime.can_activate(self):
		_nearby_chime.trigger_activate(self)
		_emit_interaction_status()
		return
	if _nearby_turbine != null and _nearby_turbine.can_activate(self):
		_nearby_turbine.trigger_activate(self)
		_emit_interaction_status()
		return
	if can_push_heavy and _nearby_block != null:
		_grab_block(_nearby_block)
		return
	if can_push_heavy and _nearby_carry_target != null:
		_pick_up_character(_nearby_carry_target)


func get_weight() -> float:
	return weight


func get_interaction_context() -> String:
	if not is_active:
		return ""
	if grabbed_block != null:
		return L10n.pick("Bırak", "Drop")
	if carried_character != null:
		return L10n.pick("İndir", "Put Down")
	if _nearby_mechanism != null and _nearby_mechanism.can_activate():
		return L10n.pick("Çalıştır", "Activate")
	if _nearby_chime != null and _nearby_chime.can_activate(self):
		return L10n.pick("Çalıştır", "Activate")
	if _nearby_turbine != null and _nearby_turbine.can_activate(self):
		return L10n.pick("Çalıştır", "Activate")
	if can_push_heavy and _nearby_block != null:
		return L10n.pick("Tut / İt", "Grab / Push")
	if can_push_heavy and _nearby_carry_target != null:
		return L10n.pick("Omuzla", "Carry")
	return ""


func _get_horizontal_input() -> float:
	var keyboard_input: float = Input.get_axis("move_left", "move_right")
	if not is_zero_approx(keyboard_input):
		return keyboard_input
	return _external_move_input


func _process_normal_movement(move_input: float) -> void:
	if is_on_floor() or not is_zero_approx(move_input):
		_is_launched = false
	if not _is_launched:
		velocity.x = move_input * move_speed * _speed_multiplier + _wind_push_x
	if not is_zero_approx(move_input):
		var new_dir: int = 1 if move_input > 0.0 else -1
		if new_dir != facing_direction:
			facing_direction = new_dir
			facing_changed.emit(facing_direction)
	move_and_slide()


func _process_grabbed_movement(move_input: float, delta: float) -> void:
	# Keep vertical gravity active while grabbing
	velocity.x = 0.0
	if not is_on_floor():
		move_and_slide()

	if is_zero_approx(move_input):
		return

	var desired_dx: float = move_input * push_speed * delta
	var block_side: float = signf(grabbed_block.global_position.x - global_position.x)
	var move_dir: float = signf(desired_dx)

	if move_dir == block_side:
		# Pushing: move block first so it stops at walls, then follow with exact displacement.
		var actual_dx: float = grabbed_block.move_horizontal(desired_dx)
		if not is_zero_approx(actual_dx):
			move_and_collide(Vector2(actual_dx, 0.0))
	else:
		# Pulling: move character first, then pull block along by the same distance.
		var before_x: float = global_position.x
		move_and_collide(Vector2(desired_dx, 0.0))
		var actual_dx: float = global_position.x - before_x
		if not is_zero_approx(actual_dx):
			grabbed_block.move_horizontal(actual_dx)


func _grab_block(block: PushableBlock) -> void:
	grabbed_block = block
	grabbed_block.set_grabbed(true, self)
	grab_state_changed.emit(true, grabbed_block)
	_emit_interaction_status()


func _release_block() -> void:
	if grabbed_block == null:
		return
	var released: PushableBlock = grabbed_block
	grabbed_block = null
	if is_instance_valid(released):
		released.set_grabbed(false, null)
	grab_state_changed.emit(false, null)
	_emit_interaction_status()


func _refresh_nearby_block() -> void:
	if not interaction_detector or not can_push_heavy:
		if _nearby_block != null:
			_nearby_block = null
			_emit_interaction_status()
		return

	var closest: PushableBlock = null
	var closest_dist: float = INF
	var carry_candidate: BaseCharacter = null
	for body in interaction_detector.get_overlapping_bodies():
		if body is PushableBlock:
			var dist: float = absf(body.global_position.x - global_position.x)
			if dist < closest_dist:
				closest_dist = dist
				closest = body
		elif body is BaseCharacter and body != self and not body.can_push_heavy:
			carry_candidate = body

	if closest != _nearby_block or carry_candidate != _nearby_carry_target:
		_nearby_block = closest
		_nearby_carry_target = carry_candidate
		_emit_interaction_status()


func _pick_up_character(target: BaseCharacter) -> void:
	if target == null or target == self:
		return
	carried_character = target
	carried_character.is_being_carried = true
	carried_character.carrier_character = self
	carried_character.velocity = Vector2.ZERO
	var col: CollisionShape2D = carried_character.get_node_or_null("CollisionShape2D")
	if col:
		col.set_deferred("disabled", true)
	carried_character.global_position = global_position + Vector2(0.0, -88.0)
	carry_state_changed.emit(true, carried_character)
	_emit_interaction_status()


func _put_down_character() -> void:
	if carried_character == null:
		return
	var target: BaseCharacter = carried_character
	carried_character = null
	_catch_cooldown = 0.35
	if is_instance_valid(target):
		target.is_being_carried = false
		target.carrier_character = null
		target.global_position = global_position + Vector2(float(facing_direction) * 34.0, 0.0)
		var col: CollisionShape2D = target.get_node_or_null("CollisionShape2D")
		if col:
			col.set_deferred("disabled", false)
	carry_state_changed.emit(false, null)
	_emit_interaction_status()


func release_carried_for_jump(p_jump_velocity: float) -> void:
	if carried_character == null:
		return
	var target: BaseCharacter = carried_character
	carried_character = null
	_catch_cooldown = 0.45
	if is_instance_valid(target):
		target.is_being_carried = false
		target.carrier_character = null
		target.global_position = global_position + Vector2(0.0, -90.0)
		target.velocity.y = p_jump_velocity
		var col: CollisionShape2D = target.get_node_or_null("CollisionShape2D")
		if col:
			col.set_deferred("disabled", false)
		target.jumped.emit()
	carry_state_changed.emit(false, null)
	_emit_interaction_status()


func force_release_all() -> void:
	_release_block()
	if carried_character != null:
		_put_down_character()


func _check_shoulder_catch() -> void:
	if not can_push_heavy or _catch_cooldown > 0.0 or carried_character != null or grabbed_block != null or is_being_carried:
		return
	var parent_node: Node = get_parent()
	if parent_node == null:
		return
	for sibling in parent_node.get_children():
		if sibling is BaseCharacter and sibling != self and not sibling.can_push_heavy and not sibling.is_being_carried:
			if sibling.velocity.y > 60.0:
				var dx: float = absf(sibling.global_position.x - global_position.x)
				var dy: float = sibling.global_position.y - global_position.y
				if dx <= 40.0 and dy >= -110.0 and dy <= -44.0:
					_pick_up_character(sibling)
					return


func _on_detector_body_entered(_body: Node2D) -> void:
	_refresh_nearby_block()


func _on_detector_body_exited(body: Node2D) -> void:
	if body == grabbed_block:
		_release_block()
	_refresh_nearby_block()


func _refresh_nearby_mechanism() -> void:
	if not interaction_detector:
		return
	var found: Mechanism = null
	var found_chime: EchoChime = null
	var found_turbine: WindTurbine = null
	for area in interaction_detector.get_overlapping_areas():
		if area is Mechanism and area.can_activate():
			found = area
		elif area is EchoChime and area.can_activate(self):
			found_chime = area
		elif area is WindTurbine and area.can_activate(self):
			found_turbine = area
	if found != _nearby_mechanism or found_chime != _nearby_chime or found_turbine != _nearby_turbine:
		_nearby_mechanism = found
		_nearby_chime = found_chime
		_nearby_turbine = found_turbine
		_emit_interaction_status()


func _on_detector_area_entered(_area: Area2D) -> void:
	_refresh_nearby_mechanism()


func _on_detector_area_exited(_area: Area2D) -> void:
	_refresh_nearby_mechanism()


func _emit_interaction_status() -> void:
	var label: String = get_interaction_context()
	interaction_availability_changed.emit(label != "", label)


func _apply_visual_state(immediate: bool) -> void:
	var target_color: Color = active_modulate if is_active else inactive_modulate
	if active_indicator:
		active_indicator.visible = is_active
	if not visuals:
		return
	if immediate:
		visuals.modulate = target_color
		return
	if _visual_tween and _visual_tween.is_valid():
		_visual_tween.kill()
	_visual_tween = create_tween()
	_visual_tween.tween_property(visuals, "modulate", target_color, 0.2).set_trans(Tween.TRANS_SINE)
