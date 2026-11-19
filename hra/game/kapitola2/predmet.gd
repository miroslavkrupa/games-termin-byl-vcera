@tool
extends PopochiuInventoryItem
# Společný skript nových předmětů kapitoly 2. Levé tlačítko předmět vezme do ruky (jako u
# ostatních předmětů), prohlédnutí a kombinace řeší K2.predmet.


func _on_click() -> void:
	if not await K2.predmet(self, "pouzit"):
		set_active()


func _on_right_click() -> void:
	if not await K2.predmet(self, "prohlednout"):
		PopochiuUtils.e.command_fallback()


func _on_middle_click() -> void:
	PopochiuUtils.e.command_fallback()


func _on_item_used(item: PopochiuInventoryItem) -> void:
	if not await K2.predmet(self, "predmet", item):
		PopochiuUtils.e.command_fallback()
