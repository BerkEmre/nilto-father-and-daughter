class_name LevelTheme
extends Resource

@export var theme_name: String = "Tema"
@export_group("Colors")
@export var background_color: Color = Color(0.11, 0.13, 0.18, 1.0)
@export var floor_color: Color = Color(0.18, 0.19, 0.24, 1.0)
@export var canvas_modulate_initial: Color = Color(0.68, 0.72, 0.82, 1.0)
@export var canvas_modulate_progress: Color = Color(0.84, 0.85, 0.9, 1.0)
@export var canvas_modulate_solved: Color = Color(1.0, 0.96, 0.9, 1.0)

@export_group("Lighting")
@export var light_color: Color = Color(1.0, 0.86, 0.62, 1.0)
@export var light_energy: float = 1.15

@export_group("Particles")
@export var particle_color: Color = Color(0.95, 0.92, 0.84, 0.45)
@export var particle_gravity: Vector2 = Vector2(8.0, -6.0)
@export var particle_amount: int = 36

@export_group("Audio")
@export var kalimba_root_hz: float = 523.25
