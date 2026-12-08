extends Control

const THEME_ORDER := ["morning_mist", "afternoon_gold", "twilight", "winter_wave"]

@onready var margin_container: MarginContainer = $Margin
@onready var back_button: Button = $Margin/VBox/TopBar/BackButton
@onready var title_label: Label = get_node_or_null("Margin/VBox/TopBar/TitleLabel")
@onready var summary_label: Label = $Margin/VBox/TopBar/SummaryLabel
@onready var pack_scroll_container: ScrollContainer = $Margin/VBox/PackScrollContainer
@onready var packs_hbox: HBoxContainer = $Margin/VBox/PackScrollContainer/PacksHBox
@onready var scroll_container: ScrollContainer = $Margin/VBox/ScrollContainer
@onready var chapters_hbox: HBoxContainer = $Margin/VBox/ScrollContainer/ChaptersHBox

var _selected_pack_id: String = "pack_01"

var _touch_active: bool = false
var _touch_index: int = -1
var _touch_start_pos: Vector2 = Vector2.ZERO
var _last_drag_pos: Vector2 = Vector2.ZERO
var _drag_moved: bool = false
var _active_scroll: ScrollContainer = null
var _active_hbox: HBoxContainer = null


func _ready() -> void:
	get_viewport().size_changed.connect(_apply_safe_area)
	_apply_safe_area()
	back_button.pressed.connect(GameManager.go_to_main_menu)
	UIThemeHelper.style_symbol_button(back_button, "", L10n.pick("Ana Menü", "Main Menu"), 28, false, 16, "home", 26)
	if title_label:
		title_label.text = L10n.pick("Hikâye Paketleri & Bölümler", "Story Packs & Levels")
	packs_hbox.mouse_filter = Control.MOUSE_FILTER_PASS
	chapters_hbox.mouse_filter = Control.MOUSE_FILTER_PASS

	_selected_pack_id = GameManager.current_pack_id
	if _selected_pack_id == "":
		_selected_pack_id = "pack_01"

	_build_pack_cards()
	_build_level_cards()
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_music_for_pack(_selected_pack_id)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and not _touch_active:
			if pack_scroll_container and pack_scroll_container.get_global_rect().has_point(event.position):
				_begin_touch_drag(event, pack_scroll_container, packs_hbox)
			elif scroll_container and scroll_container.get_global_rect().has_point(event.position):
				_begin_touch_drag(event, scroll_container, chapters_hbox)
		elif not event.pressed and _touch_active and event.index == _touch_index:
			_touch_active = false
			_touch_index = -1
			_active_scroll = null
			_active_hbox = null
	elif event is InputEventScreenDrag and _touch_active and event.index == _touch_index:
		if not _active_scroll or not _active_hbox:
			return
		var delta_x: float = event.position.x - _last_drag_pos.x
		_last_drag_pos = event.position
		if event.position.distance_to(_touch_start_pos) > 10.0:
			_drag_moved = true
		if _drag_moved:
			var max_scroll: float = maxf(0.0, _active_hbox.size.x - _active_scroll.size.x)
			_active_scroll.scroll_horizontal = int(clampf(float(_active_scroll.scroll_horizontal) - delta_x, 0.0, max_scroll))
			get_viewport().set_input_as_handled()


func _begin_touch_drag(event: InputEventScreenTouch, scroller: ScrollContainer, hbox: HBoxContainer) -> void:
	_touch_active = true
	_touch_index = event.index
	_touch_start_pos = event.position
	_last_drag_pos = event.position
	_drag_moved = false
	_active_scroll = scroller
	_active_hbox = hbox


func _apply_safe_area() -> void:
	if not margin_container:
		return
	var window_size: Vector2 = Vector2(DisplayServer.window_get_size())
	if window_size.x <= 0.0 or window_size.y <= 0.0:
		return
	var safe_rect: Rect2i = DisplayServer.get_display_safe_area()
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	var scale_x: float = viewport_size.x / window_size.x
	var scale_y: float = viewport_size.y / window_size.y
	margin_container.add_theme_constant_override("margin_left", int(28.0 + float(safe_rect.position.x) * scale_x))
	margin_container.add_theme_constant_override("margin_top", int(14.0 + float(safe_rect.position.y) * scale_y))
	margin_container.add_theme_constant_override("margin_right", int(28.0 + maxf(0.0, (window_size.x - float(safe_rect.end.x)) * scale_x)))
	margin_container.add_theme_constant_override("margin_bottom", int(14.0 + maxf(0.0, (window_size.y - float(safe_rect.end.y)) * scale_y)))


func _build_pack_cards() -> void:
	for child in packs_hbox.get_children():
		child.queue_free()

	for pack in PackagesData.get_all_packs():
		var pid: String = str(pack["id"])
		var is_unlocked: bool = GameManager.is_pack_unlocked(pid)
		var is_selected: bool = (pid == _selected_pack_id)
		var accent: Color = pack.get("accent", Color(0.95, 0.78, 0.42, 1.0))

		var card_panel := PanelContainer.new()
		card_panel.custom_minimum_size = Vector2(340, 106)
		card_panel.mouse_filter = Control.MOUSE_FILTER_PASS
		card_panel.add_theme_stylebox_override("panel", _make_pack_card_style(is_selected, is_unlocked, accent))
		packs_hbox.add_child(card_panel)

		var btn := Button.new()
		btn.flat = true
		btn.focus_mode = Control.FOCUS_NONE
		btn.mouse_filter = Control.MOUSE_FILTER_PASS
		btn.set_anchors_preset(Control.PRESET_FULL_RECT)
		btn.pressed.connect(_on_pack_selected.bind(pid))
		card_panel.add_child(btn)

		var vbox := VBoxContainer.new()
		vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_theme_constant_override("separation", 3)
		card_panel.add_child(vbox)

		var top_row := HBoxContainer.new()
		top_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_child(top_row)

		var badge_lbl := Label.new()
		badge_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		badge_lbl.add_theme_font_size_override("font_size", 12)
		if is_unlocked:
			var done_count: int = GameManager.get_pack_completed_levels(pid).size()
			var total_count: int = PackagesData.get_pack_levels(pid).size()
			var pct: int = int(round(GameManager.get_pack_completion_percent(pid)))
			badge_lbl.text = L10n.pick("%s  •  %%%d (%d/%d)", "%s  •  %d%% (%d/%d)") % [str(pack.get("badge", L10n.pick("Paket", "Pack"))), pct, done_count, total_count]
			badge_lbl.modulate = accent
		else:
			badge_lbl.text = L10n.pick("Kilitli  •  %d Bölüm", "Locked  •  %d Levels") % int(pack.get("capacity", 0))
			badge_lbl.modulate = Color(0.72, 0.76, 0.86, 0.75)
		top_row.add_child(badge_lbl)

		if not is_unlocked:
			var lock_icon := TextureRect.new()
			lock_icon.texture = UIThemeHelper.get_icon("lock", 16)
			lock_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			lock_icon.modulate = Color(0.75, 0.78, 0.88, 0.65)
			lock_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			top_row.add_child(lock_icon)

		var title_lbl := Label.new()
		title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		title_lbl.text = str(pack["title"])
		title_lbl.add_theme_font_size_override("font_size", 18)
		title_lbl.modulate = Color(0.98, 0.96, 0.90, 1.0) if is_unlocked else Color(0.68, 0.72, 0.82, 0.72)
		vbox.add_child(title_lbl)

		var sub_lbl := Label.new()
		sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sub_lbl.text = str(pack["subtitle"])
		sub_lbl.add_theme_font_size_override("font_size", 12)
		sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sub_lbl.modulate = Color(0.82, 0.84, 0.90, 0.85) if is_unlocked else Color(0.58, 0.62, 0.72, 0.65)
		vbox.add_child(sub_lbl)


func _make_pack_card_style(selected: bool, unlocked: bool, accent: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	if not unlocked:
		sb.bg_color = Color(0.08, 0.09, 0.14, 0.72)
		sb.border_color = accent.darkened(0.35) if selected else Color(0.32, 0.36, 0.46, 0.38)
	elif selected:
		sb.bg_color = Color(0.14, 0.17, 0.25, 0.96)
		sb.border_color = accent
	else:
		sb.bg_color = Color(0.10, 0.12, 0.19, 0.86)
		sb.border_color = Color(0.42, 0.48, 0.62, 0.50)
	sb.set_border_width_all(3 if selected else 2)
	sb.set_corner_radius_all(16)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb


func _build_level_cards() -> void:
	for child in chapters_hbox.get_children():
		child.queue_free()

	var pack: Dictionary = PackagesData.get_pack(_selected_pack_id)
	var is_pack_open: bool = GameManager.is_pack_unlocked(_selected_pack_id)
	var pack_levels: Array[int] = PackagesData.get_pack_levels(_selected_pack_id)

	if is_pack_open and not pack_levels.is_empty():
		var completed_count: int = GameManager.get_pack_completed_levels(_selected_pack_id).size()
		summary_label.text = L10n.pick("Tamamlanan: %d / %d", "Completed: %d / %d") % [completed_count, pack_levels.size()]
	else:
		summary_label.text = L10n.pick("Kilitli (%d Bölüm)", "Locked (%d Levels)") % int(pack.get("capacity", 0))

	if not is_pack_open or pack_levels.is_empty():
		_build_locked_pack_showcase(pack)
		return

	var pack_themes: Array = pack.get("themes", THEME_ORDER)
	for theme_key in pack_themes:
		var theme_levels: Array[Dictionary] = []
		for lvl_id in pack_levels:
			var lvl: Dictionary = LevelsData.get_level(lvl_id)
			if not lvl.is_empty() and str(lvl["theme"]) == str(theme_key):
				theme_levels.append(lvl)
		if theme_levels.is_empty():
			continue

		var use_two_cols: bool = theme_levels.size() > 5
		var theme_info: Dictionary = LevelsData.get_theme_info(str(theme_key))
		var chapter_panel := PanelContainer.new()
		chapter_panel.custom_minimum_size = Vector2(560 if use_two_cols else 350, 0)
		chapter_panel.mouse_filter = Control.MOUSE_FILTER_PASS
		UIThemeHelper.style_panel(chapter_panel, 18)
		chapters_hbox.add_child(chapter_panel)

		var chapter_vbox := VBoxContainer.new()
		chapter_vbox.mouse_filter = Control.MOUSE_FILTER_PASS
		chapter_vbox.add_theme_constant_override("separation", 8)
		chapter_panel.add_child(chapter_vbox)

		var header := Label.new()
		header.text = "%s (%s)" % [theme_info["name"], theme_info["range_label"]]
		header.modulate = theme_info["accent"]
		header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		header.mouse_filter = Control.MOUSE_FILTER_IGNORE
		chapter_vbox.add_child(header)

		var items_container: Container
		if use_two_cols:
			var grid := GridContainer.new()
			grid.columns = 2
			grid.mouse_filter = Control.MOUSE_FILTER_PASS
			grid.add_theme_constant_override("h_separation", 10)
			grid.add_theme_constant_override("v_separation", 8)
			chapter_vbox.add_child(grid)
			items_container = grid
		else:
			var list_vbox := VBoxContainer.new()
			list_vbox.mouse_filter = Control.MOUSE_FILTER_PASS
			list_vbox.add_theme_constant_override("separation", 8)
			chapter_vbox.add_child(list_vbox)
			items_container = list_vbox

		for lvl in theme_levels:
			var lvl_id: int = int(lvl["id"])
			var unlocked: bool = GameManager.is_level_unlocked(lvl_id)
			var completed: bool = GameManager.is_level_completed(lvl_id)
			var display_num: int = int(lvl.get("pack_index", lvl_id))

			var btn := Button.new()
			btn.custom_minimum_size = Vector2(0, 54)
			btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			btn.disabled = not unlocked
			btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			btn.clip_text = true
			btn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			btn.mouse_filter = Control.MOUSE_FILTER_PASS

			if not unlocked:
				UIThemeHelper.style_symbol_button(btn, "%d" % display_num, str(lvl["title"]), 20, false, 14, "lock", 20)
				btn.modulate = Color(0.65, 0.68, 0.75, 0.75)
			elif completed:
				UIThemeHelper.style_symbol_button(btn, "%d  —  %s" % [display_num, lvl["title"]], str(lvl["mechanic"]), 16, false, 14, "check", 18)
				btn.modulate = theme_info["accent"]
			else:
				UIThemeHelper.style_symbol_button(btn, "%d  —  %s" % [display_num, lvl["title"]], str(lvl["mechanic"]), 16, true, 14, "play", 18)

			btn.pressed.connect(_on_level_selected.bind(lvl_id))
			items_container.add_child(btn)


func _build_locked_pack_showcase(pack: Dictionary) -> void:
	var showcase := PanelContainer.new()
	showcase.custom_minimum_size = Vector2(680, 340)
	showcase.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UIThemeHelper.style_panel(showcase, 22)
	chapters_hbox.add_child(showcase)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 14)
	showcase.add_child(vbox)

	var icon_rect := TextureRect.new()
	icon_rect.texture = UIThemeHelper.get_icon("lock", 40)
	icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_rect.modulate = pack.get("accent", Color(0.75, 0.8, 0.9, 0.8))
	vbox.add_child(icon_rect)

	var title_lbl := Label.new()
	title_lbl.text = str(pack.get("title", L10n.pick("Yeni Hikâye Paketi", "New Story Pack")))
	title_lbl.add_theme_font_size_override("font_size", 28)
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.modulate = pack.get("accent", Color(0.95, 0.92, 0.85, 1.0))
	vbox.add_child(title_lbl)

	var sub_lbl := Label.new()
	sub_lbl.text = str(pack.get("subtitle", ""))
	sub_lbl.add_theme_font_size_override("font_size", 18)
	sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_lbl.modulate = Color(0.84, 0.86, 0.92, 0.85)
	vbox.add_child(sub_lbl)

	var status_lbl := Label.new()
	status_lbl.text = L10n.pick("Bu kitabı açmak için önceki kitabı tamamlayın  •  %d Bölüm", "Complete the previous book to unlock this one  •  %d Levels") % int(pack.get("capacity", 0))
	status_lbl.add_theme_font_size_override("font_size", 15)
	status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_lbl.modulate = Color(0.68, 0.72, 0.82, 0.75)
	vbox.add_child(status_lbl)


func _on_pack_selected(pack_id: String) -> void:
	if _drag_moved:
		_drag_moved = false
		return
	_selected_pack_id = pack_id
	if GameManager.is_pack_unlocked(pack_id):
		GameManager.set_current_pack(pack_id)
	_build_pack_cards()
	_build_level_cards()
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_music_for_pack(_selected_pack_id)
	scroll_container.scroll_horizontal = 0


func _on_level_selected(level_id: int) -> void:
	if _drag_moved:
		_drag_moved = false
		return
	GameManager.start_level(level_id)
