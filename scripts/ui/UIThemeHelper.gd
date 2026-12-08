class_name UIThemeHelper
extends RefCounted

const BG_NORMAL := Color(0.11, 0.14, 0.21, 0.88)
const BG_HOVER := Color(0.17, 0.21, 0.30, 0.95)
const BG_PRESSED := Color(0.08, 0.10, 0.16, 0.98)
const BG_DISABLED := Color(0.09, 0.11, 0.16, 0.45)

const PRIMARY_NORMAL := Color(0.76, 0.56, 0.26, 0.92)
const PRIMARY_HOVER := Color(0.88, 0.68, 0.34, 0.98)
const PRIMARY_PRESSED := Color(0.62, 0.44, 0.19, 1.0)

const BORDER_SUBTLE := Color(0.42, 0.48, 0.62, 0.55)
const BORDER_WARM := Color(0.95, 0.78, 0.42, 0.85)

static var _icon_cache: Dictionary = {}


static func style_symbol_button(btn: Button, icon_text: String, tooltip: String = "", font_size: int = 26, primary: bool = false, radius: int = 16, icon_name: String = "", icon_size: int = 28) -> void:
	if not btn:
		return
	btn.text = icon_text
	btn.tooltip_text = tooltip
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", font_size)

	if icon_name != "":
		btn.icon = get_icon(icon_name, icon_size)
		btn.expand_icon = false
		btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER if icon_text == "" else HORIZONTAL_ALIGNMENT_LEFT
		btn.add_theme_constant_override("h_separation", 10)
	else:
		btn.icon = null

	var bg_n: Color = PRIMARY_NORMAL if primary else BG_NORMAL
	var bg_h: Color = PRIMARY_HOVER if primary else BG_HOVER
	var bg_p: Color = PRIMARY_PRESSED if primary else BG_PRESSED
	var border_n: Color = BORDER_WARM if primary else BORDER_SUBTLE
	var border_h: Color = Color(1.0, 0.88, 0.58, 1.0) if primary else BORDER_WARM
	var is_touch: bool = DisplayServer.is_touchscreen_available()

	var normal_box := _make_box(bg_n, border_n, radius, 2)
	var hover_box := normal_box if is_touch else _make_box(bg_h, border_h, radius, 2)
	var pressed_box := _make_box(bg_p, border_h, radius, 2)

	btn.add_theme_stylebox_override("normal", normal_box)
	btn.add_theme_stylebox_override("hover", hover_box)
	btn.add_theme_stylebox_override("pressed", pressed_box)
	btn.add_theme_stylebox_override("hover_pressed", pressed_box)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.add_theme_stylebox_override("disabled", _make_box(BG_DISABLED, Color(0.3, 0.34, 0.42, 0.3), radius, 1))

	if primary:
		var col_n := Color(0.08, 0.08, 0.12, 1.0)
		var col_h := Color(0.05, 0.05, 0.08, 1.0)
		btn.add_theme_color_override("font_color", col_n)
		btn.add_theme_color_override("font_hover_color", col_h)
		btn.add_theme_color_override("font_pressed_color", col_h)
		btn.add_theme_color_override("icon_normal_color", col_n)
		btn.add_theme_color_override("icon_hover_color", col_h)
		btn.add_theme_color_override("icon_pressed_color", col_h)
	else:
		var col_n := Color(0.95, 0.92, 0.86, 1.0)
		var col_h := Color(1.0, 0.94, 0.78, 1.0)
		var col_d := Color(0.55, 0.58, 0.65, 0.5)
		btn.add_theme_color_override("font_color", col_n)
		btn.add_theme_color_override("font_hover_color", col_h)
		btn.add_theme_color_override("font_disabled_color", col_d)
		btn.add_theme_color_override("icon_normal_color", col_n)
		btn.add_theme_color_override("icon_hover_color", col_h)
		btn.add_theme_color_override("icon_pressed_color", col_h)
		btn.add_theme_color_override("icon_disabled_color", col_d)


static func set_button_icon(btn: Button, icon_name: String, icon_size: int = 28) -> void:
	if not btn:
		return
	btn.icon = get_icon(icon_name, icon_size)


static func get_icon(icon_name: String, size: int = 28) -> Texture2D:
	var key := "%s_%d" % [icon_name, size]
	if _icon_cache.has(key):
		return _icon_cache[key]

	var body := _get_svg_body(icon_name)
	if body == "":
		return null

	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none">%s</svg>' % body
	var img := Image.new()
	var err := img.load_svg_from_string(svg, float(size) / 24.0)
	if err != OK:
		return null

	var tex := ImageTexture.create_from_image(img)
	_icon_cache[key] = tex
	return tex


static func _get_svg_body(icon_name: String) -> String:
	match icon_name:
		"play":
			return '<path d="M7 5L19 12L7 19Z" fill="#ffffff"/>'
		"left":
			return '<path d="M16 5L6 12L16 19Z" fill="#ffffff"/>'
		"right":
			return '<path d="M8 5L18 12L8 19Z" fill="#ffffff"/>'
		"jump":
			return '<path d="M12 5L20 18H4Z" fill="#ffffff"/>'
		"pause":
			return '<rect x="6" y="5" width="4" height="14" rx="1" fill="#ffffff"/><rect x="14" y="5" width="4" height="14" rx="1" fill="#ffffff"/>'
		"levels":
			return '<rect x="4" y="4" width="7" height="7" rx="1.5" fill="#ffffff"/><rect x="13" y="4" width="7" height="7" rx="1.5" fill="#ffffff"/><rect x="4" y="13" width="7" height="7" rx="1.5" fill="#ffffff"/><rect x="13" y="13" width="7" height="7" rx="1.5" fill="#ffffff"/>'
		"home":
			return '<path d="M3 11L12 4L21 11V20H15V14H9V20H3Z" fill="#ffffff"/>'
		"next":
			return '<path d="M5 5L15 12L5 19Z" fill="#ffffff"/><rect x="16" y="5" width="3" height="14" rx="1" fill="#ffffff"/>'
		"undo":
			return '<path d="M9 7H4V2" stroke="#ffffff" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/><path d="M4.5 7A8 8 0 1 1 6.5 17.5" stroke="#ffffff" stroke-width="2.4" stroke-linecap="round"/>'
		"restart":
			return '<path d="M15 7H20V2" stroke="#ffffff" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/><path d="M19.5 7A8 8 0 1 0 17.5 17.5" stroke="#ffffff" stroke-width="2.4" stroke-linecap="round"/>'
		"switch":
			return '<path d="M4 8H19M15 4L19 8L15 12" stroke="#ffffff" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/><path d="M20 16H5M9 12L5 16L9 20" stroke="#ffffff" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>'
		"interact":
			return '<path d="M12 3V11M8.5 5V11M15.5 5.5V11M6 9.5V14.5C6 18 8.5 21 12 21C15.5 21 18 18 18 14.5V8" stroke="#ffffff" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/>'
		"drop":
			return '<path d="M6 6L18 18M18 6L6 18" stroke="#ffffff" stroke-width="2.6" stroke-linecap="round"/>'
		"lower":
			return '<path d="M12 4V18M6 12L12 18L18 12" stroke="#ffffff" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/>'
		"lift":
			return '<path d="M12 20V6M6 12L12 6L18 12" stroke="#ffffff" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/>'
		"gear":
			return '<circle cx="12" cy="12" r="3.5" stroke="#ffffff" stroke-width="2.4"/><path d="M12 2.5V5M12 19V21.5M2.5 12H5M19 12H21.5M5.3 5.3L7.1 7.1M16.9 16.9L18.7 18.7M18.7 5.3L16.9 7.1M7.1 16.9L5.3 18.7" stroke="#ffffff" stroke-width="2.4" stroke-linecap="round"/>'
		"lock":
			return '<rect x="5" y="11" width="14" height="9" rx="2" fill="#ffffff"/><path d="M8 11V8A4 4 0 0 1 16 8V11" stroke="#ffffff" stroke-width="2.4" stroke-linecap="round"/>'
		"check":
			return '<path d="M5 12.5L10 17.5L19 7" stroke="#ffffff" stroke-width="2.8" stroke-linecap="round" stroke-linejoin="round"/>'
		"music_on":
			return '<path d="M9 18V6L20 4V16" stroke="#ffffff" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/><circle cx="6.5" cy="18" r="2.5" fill="#ffffff"/><circle cx="17.5" cy="16" r="2.5" fill="#ffffff"/>'
		"music_off":
			return '<path d="M9 18V10M9 6L20 4V14" stroke="#ffffff" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/><circle cx="6.5" cy="18" r="2.5" fill="#ffffff"/><path d="M3 3L21 21" stroke="#ffffff" stroke-width="2.4" stroke-linecap="round"/>'
		"sfx_on":
			return '<path d="M4 9H8L13 5V19L8 15H4Z" fill="#ffffff"/><path d="M16.5 8.5A5 5 0 0 1 16.5 15.5M19 6A8.5 8.5 0 0 1 19 18" stroke="#ffffff" stroke-width="2.2" stroke-linecap="round"/>'
		"sfx_off":
			return '<path d="M4 9H8L13 5V19L8 15H4Z" fill="#ffffff"/><path d="M16.5 9.5L21 14.5M21 9.5L16.5 14.5" stroke="#ffffff" stroke-width="2.2" stroke-linecap="round"/>'
		_:
			return ""


static func style_audio_toggle_button(btn: Button, is_music: bool, enabled: bool, show_label: bool = false) -> void:
	if not btn:
		return
	var icon_name: String = ("music_on" if enabled else "music_off") if is_music else ("sfx_on" if enabled else "sfx_off")
	var label_text: String = ""
	if show_label:
		label_text = L10n.pick("Müzik", "Music") if is_music else L10n.pick("Sesler", "SFX")
	var tip: String = (L10n.pick("Müzik: Açık", "Music: On") if enabled else L10n.pick("Müzik: Kapalı", "Music: Off")) if is_music else (L10n.pick("Oyun Sesleri: Açık", "Sound Effects: On") if enabled else L10n.pick("Oyun Sesleri: Kapalı", "Sound Effects: Off"))
	var icon_sz: int = 22 if show_label else 26
	style_symbol_button(btn, label_text, tip, 16, false, 14, icon_name, icon_sz)
	btn.modulate = Color(1.0, 1.0, 1.0, 1.0) if enabled else Color(0.68, 0.70, 0.76, 0.72)


static func style_panel(panel: PanelContainer, radius: int = 20) -> void:
	if not panel:
		return
	var box := _make_box(Color(0.09, 0.11, 0.17, 0.94), BORDER_WARM, radius, 2)
	box.content_margin_left = 18
	box.content_margin_right = 18
	box.content_margin_top = 16
	box.content_margin_bottom = 16
	panel.add_theme_stylebox_override("panel", box)


static func _make_box(bg: Color, border: Color, radius: int, border_w: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	return sb
