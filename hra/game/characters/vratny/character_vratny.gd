# @popochiu-docs-ignore-class
@tool
extends PopochiuCharacter
# Vrátný (S2 vestibul, od I3; v I1 stál dočasně na náměstí). Hlídá dveře, termosku a křížovku (P1.1).

const Data := preload('character_vratny_state.gd')
## Mluvení fázemi úst
const Usta := preload("res://game/spolecne/usta.gd")

var state: Data = load("res://game/characters/vratny/character_vratny.tres")
var _usta = null


#region Virtual ####################################################################################
# Called when the room where this character is located has finished being added to the scene tree.
func _on_room_set() -> void:
	_usta = Usta.pripoj(self, _usta, "vratny")


# Called when the character is clicked
func _on_click() -> void:
	if await K2.postava(self, "pouzit"):
		return
	await C.player.walk_to_clicked()
	await C.player.face_clicked()
	D.Vratny.start()


# Called when the character is double-clicked
func _on_double_click() -> void:
	# Replace the call to E.command_fallback() with your code.
	E.command_fallback()
	# Example: teleport the player to the character.
#	C.player.teleport_to_character(self)


# Called when the character is right-clicked
func _on_right_click() -> void:
	if await K2.postava(self, "prohlednout"):
		return
	await C.player.face_clicked()
	await C.player.say("ch1_vratny_prohlednout")


# Called when the character is middle clicked
func _on_middle_click() -> void:
	# Replace the call to E.command_fallback() to implement your code.
	E.command_fallback()
	# Example: make the player say something without facing the character.
#	await C.player.say("I don't want to talk to this guy")


# Called when the character is clicked while an inventory item is selected
func _on_item_used(_item: PopochiuInventoryItem) -> void:
	if await K2.postava(self, "predmet", _item):
		return
	# Reakce podle matice předmětů (01-mistnosti.md), všechno ★
	match _item:
		I.Kava:
			await C.player.say("ch1_vratny_kava")
		I.Dekret:
			await _dojit()
			await say("ch1_vratny_dekret")
		I.KavovePero:
			await _dojit()
			await say("ch1_vratny_kavove_pero")
		I.Plakat:
			await _dojit()
			await say("ch1_vratny_plakat")
		I.Tlacitko:
			await _dojit()
			await say("ch1_vratny_tlacitko")
		_:
			E.command_fallback()


# Override this to alter the idle animation or hook custom logic to it. 
# By default, it plays the "idle" animation from the character's Sprite.
func _play_idle() -> void:
	Usta.mlc(_usta)
	super()


# Override this to alter the walk animation or hook custom logic to it. 
# `target_pos` can be used to determine the movement direction.
# By default, it plays the "walk" animation from the character's Sprite.
func _play_walk(target_pos: Vector2) -> void:
	# If you want to preserve the default walking behavior, make sure to keep
	# the call to `super(target_pos)` in your override.
	super(target_pos)


# Override this to alter the talk animation or hook custom logic to it.
# By default, it plays the "talk" animation from the character's Sprite.
func _play_talk() -> void:
	Usta.mluv(_usta)
	super()


# Override this to alter the grab animation or hook custom logic to it.
# By default, it plays the "grab" animation from the character's Sprite.
func _play_grab() -> void:
	# If you want to preserve the default grab behavior, make sure to keep
	# the call to `super()` in your override.
	super()


# Called when the character starts moving.
# Implement any logic you want to trigger at the start of movement here.
# For example, you could play a sound effect or make something happen in the room.
func _on_movement_started() -> void:
	pass


# Called when the character stops moving
# Implement any logic you want to trigger at the start of movement here.
# For example, you could play a sound effect or make something happen in the room.
func _on_movement_ended() -> void:
	pass


# Called when this character's movement is blocked by a region with walkable = false.
# Override to react to the event: play a sound, show a hint, trigger dialogue, etc.
# `_region` is the PopochiuRegion that stopped the character.
func _on_blocked_by_region(_region: PopochiuRegion) -> void:
	pass


#endregion

#region Private ####################################################################################
## Ruda dojde k vrátnému a otočí se k němu
func _dojit() -> void:
	await C.player.walk_to_clicked()
	await C.player.face_clicked()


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
# character is the target.
# This keeps the code way more tidy and organized with GUIs with many different commands,
# as opposed to having a single `match` statement in the general-use methods.


#endregion
