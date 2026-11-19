@tool
extends PopochiuCharacter
# Společný skript nových postav kapitoly 2 (kandidáti, štamgasti, obyvatelé s kufry). Klepnutí
# předá obsluze kapitoly (K2.postava); bez obsluhy zazní výchozí reakce hry.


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
