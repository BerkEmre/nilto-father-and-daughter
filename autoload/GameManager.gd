extends Node

signal level_completed(level_id: int)
signal progress_updated()
signal pack_changed(pack_id: String)

const SAVE_PATH := "user://save_data.cfg"
const MAIN_MENU_SCENE := "res://scenes/ui/MainMenu.tscn"
const LEVEL_SELECT_SCENE := "res://scenes/ui/LevelSelect.tscn"
const TUTORIAL_SCENE := "res://scenes/levels/TutorialLevel.tscn"
const LEVEL_LOADER_SCENE := "res://scenes/levels/LevelLoader.tscn"

var unlocked_level: int = 1
var completed_levels: Array[int] = []
var tutorial_completed: bool = false
var current_level_id: int = 1
var is_in_tutorial: bool = false
var current_pack_id: String = "pack_01"
var pack_progress: Dictionary = {}


func _ready() -> void:
	load_progress()


func _init_default_pack_progress() -> void:
	pack_progress.clear()
	for pack in PackagesData.get_all_packs():
		var pid: String = str(pack["id"])
		var is_open: bool = bool(pack.get("unlocked", false))
		var lvls: Array = pack.get("levels", [])
		var first_lvl: int = int(lvls[0]) if (is_open and not lvls.is_empty()) else 0
		pack_progress[pid] = {
			"unlocked": is_open,
			"unlocked_level": first_lvl,
			"completed_levels": [] as Array[int],
			"completion_percent": 0.0,
			"intro_shown": false,
			"outro_shown": false,
		}


func _recalc_pack_percent(pack_id: String) -> void:
	if not pack_progress.has(pack_id):
		return
	var pack: Dictionary = PackagesData.get_pack(pack_id)
	var levels: Array = pack.get("levels", [])
	var total: int = maxi(levels.size(), int(pack.get("capacity", 0)))
	if levels.size() > 0:
		total = levels.size()
	var completed: Array = pack_progress[pack_id].get("completed_levels", [])
	var pct: float = (float(completed.size()) / float(maxi(total, 1))) * 100.0 if total > 0 else 0.0
	pack_progress[pack_id]["completion_percent"] = clampf(pct, 0.0, 100.0)


func save_progress() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "unlocked_level", unlocked_level)
	cfg.set_value("progress", "completed_levels", completed_levels)
	cfg.set_value("progress", "tutorial_completed", tutorial_completed)
	cfg.set_value("progress", "current_pack_id", current_pack_id)

	for pid in pack_progress.keys():
		_recalc_pack_percent(pid)
		var pdata: Dictionary = pack_progress[pid]
		var sec := "pack_%s" % pid
		cfg.set_value(sec, "unlocked", bool(pdata.get("unlocked", false)))
		cfg.set_value(sec, "unlocked_level", int(pdata.get("unlocked_level", 0)))
		cfg.set_value(sec, "completed_levels", pdata.get("completed_levels", []))
		cfg.set_value(sec, "completion_percent", float(pdata.get("completion_percent", 0.0)))
		cfg.set_value(sec, "intro_shown", bool(pdata.get("intro_shown", false)))
		cfg.set_value(sec, "outro_shown", bool(pdata.get("outro_shown", false)))

	var err: Error = cfg.save(SAVE_PATH)
	if err != OK:
		push_warning("GameManager: İlerleme kaydedilemedi (%s)" % error_string(err))
	progress_updated.emit()


func load_progress() -> void:
	_init_default_pack_progress()
	var cfg := ConfigFile.new()
	var err: Error = cfg.load(SAVE_PATH)
	if err != OK:
		unlocked_level = 1
		completed_levels = []
		tutorial_completed = false
		current_pack_id = "pack_01"
		return

	unlocked_level = clampi(int(cfg.get_value("progress", "unlocked_level", 1)), 1, LevelsData.get_total_levels())
	tutorial_completed = bool(cfg.get_value("progress", "tutorial_completed", false))
	current_pack_id = str(cfg.get_value("progress", "current_pack_id", "pack_01"))
	if not pack_progress.has(current_pack_id):
		current_pack_id = "pack_01"

	completed_levels.clear()
	var raw_completed: Variant = cfg.get_value("progress", "completed_levels", [])
	if raw_completed is Array:
		for item in raw_completed:
			var lvl: int = int(item)
			if lvl >= 1 and not completed_levels.has(lvl):
				completed_levels.append(lvl)

	var migrated := false
	for pack in PackagesData.get_all_packs():
		var pid: String = str(pack["id"])
		var pack_levels: Array = pack.get("levels", [])
		var sec := "pack_%s" % pid
		if cfg.has_section(sec):
			var p_completed: Array[int] = []
			var raw_pc: Variant = cfg.get_value(sec, "completed_levels", [])
			if raw_pc is Array:
				for item in raw_pc:
					var lvl_id: int = int(item)
					if lvl_id >= 1 and pack_levels.has(lvl_id) and not p_completed.has(lvl_id):
						p_completed.append(lvl_id)
				if raw_pc.size() != p_completed.size():
					migrated = true
			var default_unlocked: bool = bool(pack.get("unlocked", false))
			var saved_unlocked_lvl: int = int(cfg.get_value(sec, "unlocked_level", 1 if default_unlocked else 0))
			if not pack_levels.is_empty() and saved_unlocked_lvl > int(pack_levels.back()):
				saved_unlocked_lvl = int(pack_levels.back())
				migrated = true
			pack_progress[pid] = {
				"unlocked": bool(cfg.get_value(sec, "unlocked", default_unlocked)),
				"unlocked_level": saved_unlocked_lvl,
				"completed_levels": p_completed,
				"completion_percent": float(cfg.get_value(sec, "completion_percent", 0.0)),
				"intro_shown": bool(cfg.get_value(sec, "intro_shown", false)),
				"outro_shown": bool(cfg.get_value(sec, "outro_shown", false)),
			}
			_recalc_pack_percent(pid)
		elif pid == "pack_01":
			migrated = true

	# Mevcut kayıtlı oyuncunun legacy unlocked_level / completed_levels verisini yalnızca pack_01 bölümleri için migrate et
	var p1: Dictionary = pack_progress["pack_01"]
	var p1_levels: Array[int] = PackagesData.get_pack_levels("pack_01")
	var p1_max_lvl: int = int(p1_levels.back()) if not p1_levels.is_empty() else 20
	var p1_completed: Array[int] = p1["completed_levels"]
	for lvl in completed_levels:
		if p1_levels.has(lvl) and not p1_completed.has(lvl):
			p1_completed.append(lvl)
			migrated = true
	var p1_target_unlocked: int = mini(unlocked_level, p1_max_lvl)
	if p1_target_unlocked > int(p1.get("unlocked_level", 1)):
		p1["unlocked_level"] = p1_target_unlocked
		migrated = true
	p1["unlocked"] = true
	_recalc_pack_percent("pack_01")

	# pack_01 ile global progress alanlarını senkron tut
	unlocked_level = clampi(maxi(unlocked_level, int(p1["unlocked_level"])), 1, LevelsData.get_total_levels())
	for lvl in p1_completed:
		if not completed_levels.has(lvl):
			completed_levels.append(lvl)

	if _sync_sequential_pack_unlocks():
		migrated = true

	if not is_pack_unlocked(current_pack_id):
		current_pack_id = "pack_01"
		migrated = true

	if migrated:
		save_progress()


func _sync_sequential_pack_unlocks() -> bool:
	var changed: bool = false
	var packs: Array[Dictionary] = PackagesData.get_all_packs()
	for i in packs.size():
		var pack: Dictionary = packs[i]
		var pid: String = str(pack["id"])
		if not pack_progress.has(pid):
			continue
		var should_unlock: bool = (i == 0)
		if i > 0:
			var prev_pid: String = str(packs[i - 1]["id"])
			should_unlock = is_pack_completed(prev_pid)
		var was_unlocked: bool = bool(pack_progress[pid].get("unlocked", false))
		if was_unlocked != should_unlock:
			pack_progress[pid]["unlocked"] = should_unlock
			changed = true
		if should_unlock:
			var lvls: Array = pack.get("levels", [])
			if not lvls.is_empty() and int(pack_progress[pid].get("unlocked_level", 0)) <= 0:
				pack_progress[pid]["unlocked_level"] = int(lvls[0])
				changed = true
	return changed


func is_pack_completed(pack_id: String) -> bool:
	var levels: Array[int] = PackagesData.get_pack_levels(pack_id)
	if levels.is_empty():
		return false
	var p_completed: Array[int] = get_pack_completed_levels(pack_id)
	for lvl_id in levels:
		if not p_completed.has(lvl_id) and not completed_levels.has(lvl_id):
			return false
	return true


func set_current_pack(pack_id: String) -> void:
	if not pack_progress.has(pack_id) or not is_pack_unlocked(pack_id):
		return
	current_pack_id = pack_id
	pack_changed.emit(pack_id)


func is_pack_unlocked(pack_id: String) -> bool:
	if not pack_progress.has(pack_id):
		return false
	return bool(pack_progress[pack_id].get("unlocked", false))


func get_pack_unlocked_level(pack_id: String) -> int:
	if not pack_progress.has(pack_id):
		return 0
	return int(pack_progress[pack_id].get("unlocked_level", 0))


func get_pack_completed_levels(pack_id: String) -> Array[int]:
	if not pack_progress.has(pack_id):
		return []
	var valid_levels: Array[int] = PackagesData.get_pack_levels(pack_id)
	var arr: Array[int] = []
	for item in pack_progress[pack_id].get("completed_levels", []):
		var lvl_id: int = int(item)
		if valid_levels.has(lvl_id) and not arr.has(lvl_id):
			arr.append(lvl_id)
	return arr


func get_pack_completion_percent(pack_id: String) -> float:
	if not pack_progress.has(pack_id):
		return 0.0
	_recalc_pack_percent(pack_id)
	return float(pack_progress[pack_id].get("completion_percent", 0.0))


func has_pack_intro_shown(pack_id: String) -> bool:
	if not pack_progress.has(pack_id):
		return false
	return bool(pack_progress[pack_id].get("intro_shown", false))


func mark_pack_intro_shown(pack_id: String) -> void:
	if not pack_progress.has(pack_id):
		return
	if bool(pack_progress[pack_id].get("intro_shown", false)):
		return
	pack_progress[pack_id]["intro_shown"] = true
	save_progress()


func has_pack_outro_shown(pack_id: String) -> bool:
	if not pack_progress.has(pack_id):
		return false
	return bool(pack_progress[pack_id].get("outro_shown", false))


func mark_pack_outro_shown(pack_id: String) -> void:
	if not pack_progress.has(pack_id):
		return
	if bool(pack_progress[pack_id].get("outro_shown", false)):
		return
	pack_progress[pack_id]["outro_shown"] = true
	save_progress()


func is_level_unlocked(level_id: int) -> bool:
	var pack: Dictionary = PackagesData.get_pack_for_level(level_id)
	var pid: String = str(pack["id"])
	if not is_pack_unlocked(pid):
		return false
	if pid == "pack_01":
		return level_id <= maxi(unlocked_level, get_pack_unlocked_level(pid))
	return level_id <= get_pack_unlocked_level(pid)


func is_level_completed(level_id: int) -> bool:
	return completed_levels.has(level_id)


func complete_level(level_id: int) -> void:
	if is_in_tutorial:
		tutorial_completed = true
		save_progress()
		level_completed.emit(0)
		return

	if level_id >= 1 and not completed_levels.has(level_id):
		completed_levels.append(level_id)

	var next_id: int = mini(level_id + 1, LevelsData.get_total_levels())
	if next_id > unlocked_level:
		unlocked_level = next_id

	var pack: Dictionary = PackagesData.get_pack_for_level(level_id)
	var pid: String = str(pack["id"])
	if pack_progress.has(pid):
		var p_completed: Array = pack_progress[pid]["completed_levels"]
		if level_id >= 1 and not p_completed.has(level_id):
			p_completed.append(level_id)
		var pack_levels: Array = pack.get("levels", [])
		var max_pack_lvl: int = int(pack_levels.back()) if not pack_levels.is_empty() else LevelsData.get_total_levels()
		var p_next: int = mini(level_id + 1, max_pack_lvl)
		if p_next > int(pack_progress[pid].get("unlocked_level", 1)):
			pack_progress[pid]["unlocked_level"] = p_next
		_recalc_pack_percent(pid)

	_sync_sequential_pack_unlocks()
	save_progress()
	level_completed.emit(level_id)


func start_continue() -> void:
	var target_lvl: int = get_pack_unlocked_level(current_pack_id)
	if target_lvl <= 0:
		target_lvl = unlocked_level
	start_level(target_lvl)


func start_tutorial() -> void:
	is_in_tutorial = true
	current_level_id = 0
	get_tree().change_scene_to_file(TUTORIAL_SCENE)


func start_level(level_id: int) -> void:
	var clamped_id: int = clampi(level_id, 1, LevelsData.get_total_levels())
	if not is_level_unlocked(clamped_id):
		return
	var pack: Dictionary = PackagesData.get_pack_for_level(clamped_id)
	current_pack_id = str(pack["id"])
	get_tree().paused = false
	is_in_tutorial = false
	current_level_id = clamped_id
	get_tree().change_scene_to_file(LEVEL_LOADER_SCENE)


func start_next_level() -> void:
	if is_in_tutorial:
		start_level(1)
		return
	var pack: Dictionary = PackagesData.get_pack_for_level(current_level_id)
	var pack_levels: Array = pack.get("levels", [])
	var max_pack_lvl: int = int(pack_levels.back()) if not pack_levels.is_empty() else LevelsData.get_total_levels()
	var next_id: int = current_level_id + 1
	if next_id <= max_pack_lvl and is_level_unlocked(next_id):
		start_level(next_id)
	else:
		go_to_level_select()


func restart_current() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func go_to_main_menu() -> void:
	get_tree().paused = false
	is_in_tutorial = false
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)


func go_to_level_select() -> void:
	get_tree().paused = false
	is_in_tutorial = false
	get_tree().change_scene_to_file(LEVEL_SELECT_SCENE)
