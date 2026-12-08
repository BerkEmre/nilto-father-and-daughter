class_name MobileQualityManager
extends Node

enum QualityTier { LOW, MEDIUM, HIGH }

@export var initial_tier: QualityTier = QualityTier.HIGH
@export var target_fps: int = 60
@export var atmosphere: AtmosphereController
@export var auto_downgrade_on_low_fps: bool = true

var current_tier: QualityTier = QualityTier.HIGH
var _low_fps_timer: float = 0.0


func _ready() -> void:
	Engine.max_fps = target_fps
	apply_tier(initial_tier)


func _process(delta: float) -> void:
	if not auto_downgrade_on_low_fps or current_tier == QualityTier.LOW:
		return
	if Engine.get_frames_per_second() < 42.0:
		_low_fps_timer += delta
		if _low_fps_timer >= 3.0:
			_low_fps_timer = 0.0
			apply_tier(QualityTier.MEDIUM if current_tier == QualityTier.HIGH else QualityTier.LOW)
	else:
		_low_fps_timer = 0.0


func apply_tier(tier: QualityTier) -> void:
	current_tier = tier
	if not atmosphere:
		return

	var particles: CPUParticles2D = atmosphere.ambient_particles
	var base_amount: int = atmosphere.theme.particle_amount if atmosphere.theme else 36

	match current_tier:
		QualityTier.HIGH:
			if particles:
				particles.emitting = true
				particles.amount = base_amount
			_set_lights_enabled(true)
		QualityTier.MEDIUM:
			if particles:
				particles.emitting = true
				particles.amount = maxi(int(base_amount * 0.5), 10)
			_set_lights_enabled(true)
		QualityTier.LOW:
			if particles:
				particles.amount = maxi(int(base_amount * 0.25), 6)
			# Keep exit light, disable dynamic character light to save fill-rate
			if atmosphere.character_light:
				atmosphere.character_light.enabled = false


func _set_lights_enabled(enabled: bool) -> void:
	if atmosphere.character_light:
		atmosphere.character_light.enabled = enabled
	if atmosphere.exit_light:
		atmosphere.exit_light.enabled = true
