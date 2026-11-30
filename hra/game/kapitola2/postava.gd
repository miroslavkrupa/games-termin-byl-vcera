@tool
extends PopochiuCharacter
# Společný skript nových postav kapitoly 2 (kandidáti, štamgasti, obyvatelé s kufry). Klepnutí
# předá obsluze kapitoly (K2.postava); bez obsluhy zazní výchozí reakce hry.
# Obrázky jsou v grafika/postavy/<jméno>_<póza>/ (póza stoji, u Pepy a Norberta i sedi), fáze úst
# v grafika/postavy/<jméno>_<póza>_mluveni/ (tools/grafika/postavy_kap2.py).

const Usta := preload("res://game/spolecne/usta.gd")
const OBRAZEK := "res://grafika/postavy/%s_%s/%s_%s.png"

var _usta = null
var _poza := ""


func _on_room_set() -> void:
	if not Engine.is_editor_hint() and _poza == "":
		nastav_pozu("stoji")


func _play_idle() -> void:
	Usta.mlc(_usta)
	super()


func _play_talk() -> void:
	Usta.mluv(_usta)
	super()


## Póza postavy: "stoji", nebo "sedi" (v hospodě; jen když má postava sedící obrázek). Vymění
## obrázek, obrys pro klepnutí, místo textu nad hlavou a fáze úst. Volá K2.obsad.
func nastav_pozu(poza: String) -> void:
	var jmeno := script_name.to_lower()
	if not ResourceLoader.exists(OBRAZEK % [jmeno, poza, jmeno, poza]):
		poza = "stoji"
	var cesta := OBRAZEK % [jmeno, poza, jmeno, poza]
	if not ResourceLoader.exists(cesta) or (poza == _poza and is_instance_valid(_usta)):
		return
	var obrazek := get_node("Sprite2D") as Sprite2D
	var textura: Texture2D = load(cesta)
	if is_instance_valid(_usta):
		_usta.free()
	_usta = null
	obrazek.texture = textura
	obrazek.offset = Vector2(0, -textura.get_height() / 2.0)
	var pul := textura.get_width() * obrazek.scale.x / 2.0
	var vyska := textura.get_height() * obrazek.scale.y
	var obrys := PackedVector2Array([Vector2(-pul, -vyska), Vector2(pul, -vyska), Vector2(pul, 0), Vector2(-pul, 0)])
	interaction_polygon = obrys
	(get_node("InteractionPolygon") as CollisionPolygon2D).polygon = obrys
	dialog_pos = Vector2(0, -vyska - 22)
	walk_to_point = Vector2(-pul - 70, 40)
	set_meta("usta_stoji", textura)
	_poza = poza
	_usta = Usta.pripoj(self, null, "%s_%s" % [jmeno, poza])


func _on_click() -> void:
	if not await K2.postava(self, "pouzit"):
		PopochiuUtils.e.command_fallback()


func _on_double_click() -> void:
	PopochiuUtils.e.command_fallback()


func _on_right_click() -> void:
	if not await K2.postava(self, "prohlednout"):
		PopochiuUtils.e.command_fallback()


func _on_middle_click() -> void:
	PopochiuUtils.e.command_fallback()


func _on_item_used(item: PopochiuInventoryItem) -> void:
	if not await K2.postava(self, "predmet", item):
		PopochiuUtils.e.command_fallback()
