# @popochiu-docs-ignore-class
@tool
extends PopochiuHotspot
# Krabička Poučení s jedinou kartou: Lumír ji půjčí jen na podepsanou výpůjčku (P1.7).


#region Virtual ####################################################################################
# When the hotspot is clicked
func _on_click() -> void:
	await C.player.walk_to_clicked()
	await C.player.face_clicked()
	if R.Archiv.hraje_bara():
		# Bára: výchozí reakce (prototyp nemá bara_pouzit)
		E.command_fallback()
		return
	if await R.Archiv.lumir_zastavi():
		return
	if R.Archiv.state.karta_pujcena:
		# kartu už má Ruda u sebe: krabička je prázdná
		await C.player.say("ch1_pouceni_prazdna")
		return
	await C.player.say("ch1_pouceni_pouzit")


# When the hotspot is right clicked
func _on_right_click() -> void:
	await C.player.face_clicked()
	await C.player.say("ch1_pouceni_prohlednout_prazdna" if R.Archiv.state.karta_pujcena
		else "ch1_pouceni_prohlednout")
	R.Archiv.state.pouceni_videl = true


# Called when the hotspot is double-clicked
func _on_double_click() -> void:
	# Replace the call to E.command_fallback() with your own logic.
	PopochiuUtils.e.command_fallback()
	# Example: on an exit hotspot you could instantly change rooms instead of waiting for the player
	# to walk there.
#	await R.current = R.NewRoom


# Called when the hotspot is middle clicked
func _on_middle_click() -> void:
	# Replace the call to E.command_fallback() with your own logic.
	PopochiuUtils.e.command_fallback()


# Called when the hotspot is clicked and there is an inventory item selected
func _on_item_used(_item: PopochiuInventoryItem) -> void:
	# Replace the call to E.command_fallback() with your own logic.
	PopochiuUtils.e.command_fallback()
	# Example: if a Key is used here, make the player say something.
#	if _item == I.Key:
#		await C.player.say("No can do")


# Called when the hotspot starts moving
func _on_movement_started() -> void:
	pass


# Called when the hotspot stops moving
func _on_movement_ended() -> void:
	pass


#endregion

#region Public #####################################################################################
# Add functions here that are triggered by GUI commands.
#
# If you name the functions following the `on_<command_id>` pattern, they will be automatically
# called when the corresponding command is triggered in the GUI.
#
# For example, if your GUI provides a `look_at` command you could add:
#
#func on_look_at() -> void:
#	pass
#
# This function will be called whenever the `look_at` command is triggered in the GUI while this
# hotspot is the target.
# This keeps the code way more tidy and organized with GUIs with many different commands,
# as opposed to having a single `match` statement in the general-use methods.


#endregion
