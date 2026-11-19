@tool
extends PopochiuHotspot
# Společný skript aktivních míst kapitoly 2. Místo samo nic neumí: klepnutí předá obsluze
# místnosti (K2.misto → funkce misto ve skriptu místnosti nebo v game/kapitola2/<místnost>2.gd).
# Když obsluha akci nezná, zazní výchozí reakce hry. Dvojité klepnutí na východ odejde hned.


func _on_click() -> void:
	if not await K2.misto(self, "pouzit"):
		PopochiuUtils.e.command_fallback()


func _on_double_click() -> void:
	if not await K2.misto(self, "hned"):
		PopochiuUtils.e.command_fallback()


func _on_right_click() -> void:
	if not await K2.misto(self, "prohlednout"):
		PopochiuUtils.e.command_fallback()


func _on_middle_click() -> void:
	PopochiuUtils.e.command_fallback()


func _on_item_used(item: PopochiuInventoryItem) -> void:
	if not await K2.misto(self, "predmet", item):
		PopochiuUtils.e.command_fallback()
