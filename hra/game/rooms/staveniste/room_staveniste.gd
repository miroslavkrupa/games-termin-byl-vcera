# @popochiu-docs-ignore-class
@tool
extends PopochiuRoom
# Staveniště rampy a brána hangáru (kapitola 2, S2; hlavní scéna kapitoly 3). Posuvná scéna:
# vlevo brána hangáru se slonem (P2.1, M04), uprostřed rampa, jeřáb s prasklým lanem,
# domíchávač a dveře skladu, vpravo babiččin plot s kocourem a ulička na náměstí.
# Podle docs/kapitoly/02-mistnosti.md (S2) a prototypu (prototyp/kapitola2.js, scéna staveniste).
# Aktivní místa mají společný skript (game/kapitola2/misto.gd) a volají funkci misto.

const Data := preload('room_staveniste_state.gd')
const Slon := preload("res://game/minihry/slon/slon.gd")
## Kocour sedí na zemi u konce plotu (stejně jako u chaloupky, D96)
const KOCOUR := Vector2(2050, 866)
## Kde stojí vrátný na konci kapitoly (u jeřábu)
const VRATNY := Vector2(400, 884)

var state: Data = load("res://game/rooms/staveniste/room_staveniste.tres")


#region Virtual ####################################################################################
func _on_room_entered() -> void:
	K2.obsad("Kocour", KOCOUR, true, self)
	K2.obsad("Vratny", VRATNY, state.vratny_prisel, self)
	K2.vratny_jerabnik(true)
	nastav_scenu()
	if C.player.last_room == "Hangar":
		C.player.position = get_hotspot("Brana").walk_to_point
		C.player.face_right()
	else:
		C.player.position = get_hotspot("Ulicka").walk_to_point
		C.player.face_left()


func _on_room_exited() -> void:
	K2.vratny_jerabnik(false)


func _on_room_transition_finished() -> void:
	if state.konec:
		return
	if not state.navstivena:
		state.navstivena = true
		await K2.rekni("ch2_staveniste_prichod")


#endregion

#region Public #####################################################################################
## Kulisy a aktivní místa podle stavu kapitoly (slon v bráně, plot podle babičky, lano, beton)
func nastav_scenu() -> void:
	var slon: bool = Globals.k2_slon_videl and not Globals.k2_m04_hotovo
	K2.ukaz_kulisu("SlonVBrane", slon, self)
	K2.ukaz_misto("Slon", slon, self)
	K2.ukaz_kulisu("BranaOtevrena", Globals.k2_m04_hotovo, self)
	var babicka: String = Globals.c1_babicka
	K2.ukaz_kulisu("BabickaMava", babicka == "spojenec", self)
	K2.ukaz_kulisu("Buchta", babicka == "spojenec" and not Globals.k2_buchta_vzata, self)
	K2.ukaz_kulisu("Zaclona", babicka == "odmitnuta", self)
	K2.ukaz_kulisu("Pradlo", not babicka in ["spojenec", "odmitnuta"], self)
	K2.ukaz_kulisu("LanoNove", Globals.c2_riziko_predem == "lano", self)
	K2.ukaz_kulisu("Beton", state.beton, self)


func misto(nazev: String, akce: String, predmet: PopochiuInventoryItem) -> bool:
	var p := predmet.script_name if predmet else ""
	match nazev:
		"Rampa", "Domichavac":
			if akce == "prohlednout":
				await K2.rekni("ch2_%s_prohlednout" % nazev.to_lower())
				return true
		"Jerab":
			if akce == "prohlednout":
				await K2.rekni("ch2_jerab_prohlednout")
				if not Globals.k2_vratny_stopa:
					await K2.rekni("ch2_jerab_cedule_stopa")
					Globals.k2_vratny_stopa = true
				else:
					await K2.rekni("ch2_jerab_vratny_pozdeji")
				return true
			if akce == "pouzit":
				await K2.rekni("ch2_jerab_pouzit")
				return true
		"Lano":
			if akce == "prohlednout" or p == "Krabice":
				await K2.rekni("ch2_lano_prohlednout")
				await K2.zapsat("lano")
				return true
			if p == "Obalka":
				await K2.rekni("ch2_obalka_lano_jinde")
				return true
		"Brana":
			if akce == "prohlednout":
				await K2.rekni("ch2_brana_prohlednout")
				return true
			if akce == "pouzit":
				return await vychod(nazev)
			if p == "Klic":
				if Globals.k2_slon_videl:
					await K2.rekni("ch2_brana_slon")
				else:
					await K2.rekni("ch2_brana_klic")
					Globals.k2_slon_videl = true
					nastav_scenu()
					await K2.rekni("ch2_brana_slon_objeven")
				return true
		"Slon":
			if akce == "prohlednout":
				await K2.stridej("slon_prohlednout", ["ch2_slon_prohlednout", "ch2_slon_cara"], false)
				return true
			if akce == "pouzit":
				await K2.stridej("slon_strcit", ["ch2_slon_strcit", "ch2_slon_strcit_2"])
				return true
			if p == "Kreda":
				await K2.rekni("ch2_slon_kreda")
				await _slon()
				return true
			var reakce := {"Klic": "ch2_slon_klic", "KavovePero": "ch2_slon_pero", "Kava": "ch2_slon_kava",
				"Buchta": "ch2_slon_buchta"}
			if reakce.has(p):
				await K2.rekni(reakce[p])
				return true
		"Plot":
			if akce == "prohlednout":
				match Globals.c1_babicka:
					"spojenec":
						await K2.rekni("ch2_plot_spojenec")
					"odmitnuta":
						await K2.rekni("ch2_plot_odmitnuta")
					_:
						await K2.rekni("ch2_plot_pradlo")
				return true
			if akce == "pouzit":
				if Globals.c1_babicka == "spojenec" and not Globals.k2_buchta_vzata:
					await K2.rekni("ch2_plot_buchta")
					Globals.k2_buchta_vzata = true
					await K2.dej("Buchta")
					nastav_scenu()
				else:
					await K2.rekni("ch2_plot_nic")
				return true
		"DvereSkladu":
			if akce in ["prohlednout", "pouzit"]:
				await K2.rekni("ch2_sklad_prohlednout")
				return true
		"Ulicka":
			if akce == "pouzit":
				return await vychod(nazev)
	return false


func vychod(nazev: String) -> bool:
	match nazev:
		"Ulicka":
			R.goto_room("Namesti")
		"Brana":
			if Globals.k2_m04_hotovo:
				R.goto_room("Hangar")
			elif Globals.k2_slon_videl:
				await K2.rekni("ch2_brana_slon")
			else:
				await K2.rekni("ch2_brana_zamceno")
		_:
			return false
	return true


func postava(kdo: String, akce: String, predmet: PopochiuInventoryItem) -> bool:
	var p := predmet.script_name if predmet else ""
	if kdo == "Kocour":
		if akce == "prohlednout":
			await K2.rekni("ch2_kocour_prohlednout")
			return true
		if akce == "pouzit":
			Zvuk.efekt("kocour")
			await K2.rekni("ch2_kocour_mluvit")
			return true
		if p in ["Krabice", "Obalka"]:
			await K2.rekni("ch2_kocour_krysy")
			return true
	return false


#endregion

#region Private ####################################################################################
## M04 Jak sníst slona; po ní je brána volná, klíč zůstane v zámku a křída se spotřebuje
func _slon() -> void:
	var okno: CanvasLayer = Slon.new()
	get_tree().root.add_child(okno)
	if await okno.spust() == null:
		return
	Globals.k2_m04_hotovo = true
	nastav_scenu()
	await K2.rekni("ch2_m04_brana_volna")
	await K2.vezmi("Kreda")
	await K2.vezmi("Klic")


#endregion
