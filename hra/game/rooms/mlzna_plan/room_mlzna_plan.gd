# @popochiu-docs-ignore-class
@tool
extends PopochiuRoom
# Mlžná pláň (kapitola 2, S5): okraj pláně za zadními vraty hangáru, rozcestník bez šipek, velký
# kámen a mlha. Na kameni se kreslí Mapa do neznáma (M06, P2.7); potřebuje rozdělení Archy
# (R2.2), krabici od bot (M07) a odhad rampy (P2.3), jinak Pembok řekne, co chybí.
# Podle docs/kapitoly/02-mistnosti.md (S5) a prototypu (prototyp/kapitola2.js, scéna plan).

const Data := preload('room_mlzna_plan_state.gd')
const Mapa := preload("res://game/minihry/mapa/mapa.gd")
const BARA := Vector2(1095, 838)

var state: Data = load("res://game/rooms/mlzna_plan/room_mlzna_plan.tres")


#region Virtual ####################################################################################
func _on_room_entered() -> void:
	K2.obsad("Bara", BARA, true, self)
	C.player.position = get_hotspot("ZadniVrata").walk_to_point
	C.player.face_right()


func _on_room_transition_finished() -> void:
	if not state.navstivena:
		state.navstivena = true
		await K2.rekni("ch2_plan_prichod")


#endregion

#region Public #####################################################################################
func misto(nazev: String, akce: String, predmet: PopochiuInventoryItem) -> bool:
	var p := predmet.script_name if predmet else ""
	match nazev:
		"Mlha", "Rozcestnik":
			if akce == "prohlednout":
				await K2.rekni("ch2_%s_prohlednout" % nazev.to_lower())
				return true
		"Kamen":
			if akce == "prohlednout":
				await K2.rekni("ch2_kamen_prohlednout")
				return true
			if akce == "pouzit" or p == "Odhad":
				await _mapa()
				return true
		"ZadniVrata":
			if akce == "pouzit":
				return await vychod(nazev)
	return false


func vychod(_nazev: String) -> bool:
	R.goto_room("Hangar")
	return true


func postava(kdo: String, akce: String, predmet: PopochiuInventoryItem) -> bool:
	if kdo != "Bara":
		return false
	if akce == "prohlednout":
		await K2.rekni("ch2_bara_plan_prohlednout")
		return true
	if akce == "pouzit":
		await K2.rekni("ch2_bara_plan_mluvit")
		return true
	return await K2.bara_predmet(predmet.script_name if predmet else "")


#endregion

#region Private ####################################################################################
## M06 Mapa do neznáma: jde otevřít až s rozdělením, krabicí a odhadem; výsledkem je plán cesty
func _mapa() -> void:
	if Globals.k2_m06_hotovo:
		await K2.rekni("ch2_kamen_hotovo")
	elif not Globals.k2_r22_hotovo:
		await K2.rekni("ch2_mapa_chybi_rozdeleni")
	elif not Globals.k2_m07_hotovo:
		await K2.rekni("ch2_mapa_chybi_krabice")
	elif Globals.c2_odhad.is_empty():
		await K2.rekni("ch2_mapa_chybi_odhad")
	else:
		await K2.rekni("ch2_bara_mapa_vysvetli" if Globals.c1_bara_vyslechnuta >= 2 else "ch2_bara_mapa_mlci")
		var okno: CanvasLayer = Mapa.new()
		get_tree().root.add_child(okno)
		if await okno.spust() == null:
			return
		Globals.k2_m06_hotovo = true
		await K2.dej("PlanCesty")


#endregion
