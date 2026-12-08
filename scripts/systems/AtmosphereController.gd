class_name AtmosphereController
extends Node

@export var theme: LevelTheme
@export var canvas_modulate: CanvasModulate
@export var background_rect: ColorRect
@export var floor_rect: ColorRect
@export var ambient_particles: CPUParticles2D
@export var exit_light: PointLight2D
@export var character_light: PointLight2D

var _stage_tween: Tween = null


func _ready() -> void:
	if theme:
		apply_theme(theme)


func apply_theme(new_theme: LevelTheme) -> void:
	theme = new_theme
	if not theme:
		return

	RenderingServer.set_default_clear_color(theme.background_color)
	if background_rect:
		background_rect.color = theme.background_color
		background_rect.offset_left = -2000.0
		background_rect.offset_top = -1200.0
		background_rect.offset_right = 4000.0
		background_rect.offset_bottom = 1600.0
	if floor_rect:
		floor_rect.color = theme.floor_color
	if canvas_modulate:
		canvas_modulate.color = theme.canvas_modulate_initial

	if ambient_particles:
		ambient_particles.color = theme.particle_color
		ambient_particles.gravity = theme.particle_gravity
		ambient_particles.amount = theme.particle_amount
		ambient_particles.emitting = true

	if exit_light:
		exit_light.color = theme.light_color
		exit_light.energy = theme.light_energy * 0.75

	if character_light:
		character_light.color = theme.light_color
		character_light.energy = theme.light_energy * 0.85


func set_progress_stage(stage: int) -> void:
	if not theme:
		return

	var target_modulate: Color = theme.canvas_modulate_initial
	var target_exit_energy: float = theme.light_energy * 0.75
	if stage == 1:
		target_modulate = theme.canvas_modulate_progress
		target_exit_energy = theme.light_energy * 1.15
	elif stage >= 2:
		target_modulate = theme.canvas_modulate_solved
		target_exit_energy = theme.light_energy * 1.65

	if _stage_tween and _stage_tween.is_valid():
		_stage_tween.kill()
	_stage_tween = create_tween().set_parallel(true)

	if canvas_modulate:
		_stage_tween.tween_property(canvas_modulate, "color", target_modulate, 1.1).set_trans(Tween.TRANS_SINE)
	if exit_light:
		_stage_tween.tween_property(exit_light, "energy", target_exit_energy, 1.0).set_trans(Tween.TRANS_SINE)


func trigger_spring_finale() -> void:
	if _stage_tween and _stage_tween.is_valid():
		_stage_tween.kill()
	_stage_tween = create_tween().set_parallel(true)
	if canvas_modulate:
		_stage_tween.tween_property(canvas_modulate, "color", Color(1.0, 0.97, 0.92, 1.0), 2.0).set_trans(Tween.TRANS_SINE)
	if background_rect:
		_stage_tween.tween_property(background_rect, "color", Color(0.24, 0.34, 0.32, 1.0), 2.2).set_trans(Tween.TRANS_SINE)
	if floor_rect:
		_stage_tween.tween_property(floor_rect, "color", Color(0.25, 0.32, 0.24, 1.0), 2.2).set_trans(Tween.TRANS_SINE)
	if exit_light:
		_stage_tween.tween_property(exit_light, "color", Color(1.0, 0.88, 0.56, 1.0), 2.0)
		_stage_tween.tween_property(exit_light, "energy", 1.85, 2.0)
	if ambient_particles:
		ambient_particles.color = Color(0.98, 0.78, 0.82, 0.75)
		ambient_particles.gravity = Vector2(14.0, -12.0)


func trigger_sunrise_finale() -> void:
	if _stage_tween and _stage_tween.is_valid():
		_stage_tween.kill()
	_stage_tween = create_tween().set_parallel(true)
	if canvas_modulate:
		_stage_tween.tween_property(canvas_modulate, "color", Color(1.0, 0.94, 0.84, 1.0), 2.2).set_trans(Tween.TRANS_SINE)
	if background_rect:
		_stage_tween.tween_property(background_rect, "color", Color(0.86, 0.54, 0.28, 1.0), 2.4).set_trans(Tween.TRANS_SINE)
	if floor_rect:
		_stage_tween.tween_property(floor_rect, "color", Color(0.28, 0.24, 0.22, 1.0), 2.4).set_trans(Tween.TRANS_SINE)
	if exit_light:
		_stage_tween.tween_property(exit_light, "color", Color(1.0, 0.84, 0.44, 1.0), 2.0)
		_stage_tween.tween_property(exit_light, "energy", 2.1, 2.0)
	if ambient_particles:
		ambient_particles.color = Color(1.0, 0.88, 0.52, 0.82)
		ambient_particles.gravity = Vector2(10.0, -16.0)


func trigger_golden_dawn_finale() -> void:
	if _stage_tween and _stage_tween.is_valid():
		_stage_tween.kill()
	_stage_tween = create_tween().set_parallel(true)
	if canvas_modulate:
		_stage_tween.tween_property(canvas_modulate, "color", Color(1.0, 0.96, 0.88, 1.0), 2.2).set_trans(Tween.TRANS_SINE)
	if background_rect:
		_stage_tween.tween_property(background_rect, "color", Color(0.95, 0.68, 0.34, 1.0), 2.4).set_trans(Tween.TRANS_SINE)
	if floor_rect:
		_stage_tween.tween_property(floor_rect, "color", Color(0.32, 0.28, 0.24, 1.0), 2.4).set_trans(Tween.TRANS_SINE)
	if exit_light:
		_stage_tween.tween_property(exit_light, "color", Color(1.0, 0.92, 0.56, 1.0), 2.0)
		_stage_tween.tween_property(exit_light, "energy", 2.3, 2.0)
	if ambient_particles:
		ambient_particles.color = Color(1.0, 0.92, 0.60, 0.88)
		ambient_particles.gravity = Vector2(18.0, -22.0)


func update_character_light(world_pos: Vector2, is_father: bool, delta: float) -> void:
	if not character_light:
		return
	var target_pos: Vector2 = world_pos + Vector2(0, -52.0 if is_father else -30.0)
	character_light.global_position = character_light.global_position.lerp(target_pos, clampf(delta * 8.0, 0.0, 1.0))
	var target_scale: float = 1.25 if is_father else 0.9
	character_light.texture_scale = lerpf(character_light.texture_scale, target_scale, clampf(delta * 5.0, 0.0, 1.0))
