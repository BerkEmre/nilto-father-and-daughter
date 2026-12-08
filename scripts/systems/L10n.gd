class_name L10n
extends RefCounted

static var _lang_override: String = ""


static func get_lang() -> String:
	if _lang_override != "":
		return _lang_override
	var locale_lang: String = OS.get_locale_language().to_lower()
	var full_locale: String = OS.get_locale().to_lower()
	if locale_lang == "tr" or full_locale == "tr" or full_locale.begins_with("tr_") or full_locale.begins_with("tr-"):
		return "tr"
	return "en"


static func is_tr() -> bool:
	return get_lang() == "tr"


static func pick(tr_text: String, en_text: String) -> String:
	return tr_text if is_tr() else en_text


static func speaker_name(speaker: String) -> String:
	if speaker == "father":
		return pick("Baba", "Father")
	return pick("Kız", "Daughter")


static func set_lang_override(lang: String) -> void:
	_lang_override = lang
