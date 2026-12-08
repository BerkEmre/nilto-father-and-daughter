extends Node

@onready var level_container: Node = $LevelContainer


func _ready() -> void:
	var level_id: int = GameManager.current_level_id
	var info: Dictionary = LevelsData.get_level(level_id)
	var scene_path: String = _resolve_level_scene(level_id, info)

	var packed: PackedScene = load(scene_path) as PackedScene
	if packed == null and scene_path != "res://scenes/levels/VerticalSlice.tscn":
		if ResourceLoader.exists("res://scenes/levels/VerticalSlice.tscn"):
			packed = load("res://scenes/levels/VerticalSlice.tscn") as PackedScene
	if packed == null:
		push_warning("LevelLoader: Sahne yüklenemedi -> %s, bölüm seçimine dönülüyor." % scene_path)
		GameManager.go_to_level_select()
		return

	var instance: Node = packed.instantiate()
	if instance.has_method("configure_level"):
		var theme_info: Dictionary = LevelsData.get_theme_info(str(info.get("theme", "morning_mist")))
		instance.configure_level(level_id, str(info.get("title", L10n.pick("Bölüm %d", "Level %d") % level_id)), str(theme_info.get("theme_path", "")))
	level_container.add_child(instance)


func _resolve_level_scene(level_id: int, info: Dictionary) -> String:
	var configured_path: String = str(info.get("scene", ""))
	if configured_path != "" and ResourceLoader.exists(configured_path):
		return configured_path

	var dynamic_path: String = "res://scenes/levels/Level_%02d.tscn" % level_id
	if ResourceLoader.exists(dynamic_path):
		return dynamic_path

	if ResourceLoader.exists("res://scenes/levels/VerticalSlice.tscn"):
		return "res://scenes/levels/VerticalSlice.tscn"

	return "res://scenes/levels/Level_01.tscn"
