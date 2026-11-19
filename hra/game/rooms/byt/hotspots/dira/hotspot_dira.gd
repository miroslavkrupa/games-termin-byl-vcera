# @popochiu-docs-ignore-class
@tool
extends PopochiuHotspot

const SkokRudy := preload("res://game/spolecne/skok_rudy.gd")
# Díra ve zdi (prototyp byt.dira, P1.0): východ skluzem na suť na náměstí, jen jednou a jen
# s kávou, knihou a dekretem. Přistání a další úvod jsou v místnosti Namesti.


func _on_click() -> void:
	await C.player.walk_to_clicked()
	await C.player.face_clicked()
	if not I.is_item_in_inventory("Kava"):
		await C.player.say("ch1_byt_dira_bez_kavy")
		return
	if not I.is_item_in_inventory("Pembok"):
		await C.player.say("ch1_byt_dira_bez_knihy")
		return
	if not I.is_item_in_inventory("Dekret"):
		await C.player.say("ch1_byt_dira_bez_dekretu")
		return
	G.block()
	await C.player.say("ch1_byt_dira_pouzit")
	await _skok_dirou()
	R.goto_room("Namesti")


# Skok dírou: nápřah jako plavec na bloku, pak let šipkou obloukem do díry, kde Ruda zmizí
# („Jůůů…“). Hráčova postava je po tu dobu neviditelná; velikost a natočení jí vrátí náměstí.
func _skok_dirou() -> void:
	var odkud: Vector2 = C.player.position
	var figura := SkokRudy.nova("naprah", C.player.scale.y)
	figura.position = odkud
	R.current.add_child(figura)
	C.player.modulate.a = 0.0
	var zaklad: Vector2 = figura.scale
	# nápřah: přidřepnutí a krátké zhoupnutí
	var napr := create_tween()
	napr.tween_property(figura, "scale", zaklad * Vector2(1.06, 0.9), 0.28) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	napr.tween_property(figura, "scale", zaklad * Vector2(0.96, 1.05), 0.12)
	await napr.finished
	# let: šipkou nahoru k díře, v díře se zmenší a zmizí
	figura.nastav("let")
	figura.scale = zaklad
	Zvuk.efekt("skluz")
	var let := create_tween().set_parallel()
	let.tween_method(_let.bind(figura, odkud, zaklad), 0.0, 1.0, 0.85) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	let.tween_property(figura, "modulate:a", 0.0, 0.22).set_delay(0.63)
	await C.player.say("ch1_byt_skluz")
	if let.is_running():
		await let.finished
	figura.queue_free()


# Dráha letu (k = 0–1): od chodidel obloukem doprava nahoru do středu díry; cestou se figura
# napřímí do vodorovna a ke konci se vzdaluje (zmenšuje)
func _let(k: float, figura: Sprite2D, odkud: Vector2, zaklad: Vector2) -> void:
	var cil := Vector2(1010, 470)
	var vrchol := Vector2(lerpf(odkud.x, cil.x, 0.45), 250)
	figura.position = odkud.lerp(vrchol, k).lerp(vrchol.lerp(cil, k), k)
	figura.rotation = lerpf(-0.55, 0.3, k)
	figura.scale = zaklad * lerpf(1.0, 0.5, smoothstep(0.55, 1.0, k))



func _on_right_click() -> void:
	await C.player.face_clicked()
	await C.player.say("ch1_byt_dira_prohlednout")


func _on_item_used(_item: PopochiuInventoryItem) -> void:
	PopochiuUtils.e.command_fallback()


func _on_double_click() -> void:
	PopochiuUtils.e.command_fallback()


func _on_middle_click() -> void:
	PopochiuUtils.e.command_fallback()


func _on_movement_started() -> void:
	pass


func _on_movement_ended() -> void:
	pass
