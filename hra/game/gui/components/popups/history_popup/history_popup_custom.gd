@tool
extends "history_popup.gd"
# Historie replik a akcí. Šablona psala jména barvou textu postavy a akce žlutě a zeleně, což
# je na tmavém pozadí; okno je ale malovaný papír (D89) a světlé barvy na něm nebyly vidět.
# Tady se barvy ztmaví tak, aby byly čitelné, a písmo je menší, ať se vejde víc řádků.

const Styl := preload("res://game/obrazovky/styl.gd")
const PISMO := 26


func _open() -> void:
	empty.visible = PopochiuUtils.e.history.is_empty()
	lines_scroll.visible = not empty.visible
	for data in PopochiuUtils.e.history:
		var lbl: RichTextLabel
		if data.has("character"):
			var postava := data.character as PopochiuCharacter
			lbl = dialog_line.instantiate()
			lbl.text = "[color=#%s]%s:[/color] %s" % [_citelna(postava.text_color).to_html(false),
				tr(postava.description), data.text]
		else:
			lbl = interaction_line.instantiate()
			lbl.text = "[color=#%s]%s[/color] [color=#%s]%s[/color]" % [
				Styl.REZ.darkened(0.3).to_html(false), data.action,
				Styl.PETROLEJ.darkened(0.3).to_html(false), data.target]
		lbl.add_theme_font_size_override("normal_font_size", PISMO)
		lbl.add_theme_color_override("default_color", Styl.TEXT)
		lines_list.add_child(lbl)


# Barva jména čitelná na světlém papíře: světlé barvy textu postav se ztmaví
static func _citelna(barva: Color) -> Color:
	var jas := barva.get_luminance()
	if jas <= 0.3:
		return barva
	return barva.darkened(clampf((jas - 0.3) / jas + 0.15, 0.0, 0.85))
