extends Node
# Náměstí v kapitole 2 (S1, ráno): stejná místnost jako v kapitole 1, jiné chování.
# Bára a kocour tu nejsou, přibyli obyvatelé s kufry; ulička vlevo vede na staveniště rampy,
# ulice vpravo k hospodě U Odhadu a dveře radnice střihem rovnou do Komise (návrh
# docs/kapitoly/02-mistnosti.md, S1). Volá ho room_namesti.gd a K2.misto / K2.postava.

## Kde stojí obyvatelé s kufry (před schody radnice)
const OBYVATELE := Vector2(1110, 800)


## Příprava scény při vstupu (z _on_room_entered místnosti)
func vstup(mistnost: PopochiuRoom) -> void:
	K2.obsad("Bara", Vector2.ZERO, false)
	K2.obsad("Kocour", Vector2.ZERO, false)
	K2.obsad("Obyvatele", OBYVATELE)
	mistnost.get_hotspot("Ulicka").description = "ch2_hs_ulicka_rampa"
	match C.player.last_room:
		"Hospoda":
			C.player.position = mistnost.get_hotspot("UliceHospoda").walk_to_point
			C.player.face_left()
		"Staveniste":
			C.player.position = mistnost.get_hotspot("Ulicka").walk_to_point
			C.player.face_right()
		"Komise":
			C.player.position = mistnost.get_hotspot("DvereRadnice").walk_to_point + Vector2(0, 30)
			C.player.face_down()
		_:
			# Začátek kapitoly: Ruda přespal v telefonní budce
			C.player.position = mistnost.get_hotspot("Budka").walk_to_point
			C.player.face_down()


## Po příchodu: úvod kapitoly (jen jednou)
func po_prichodu() -> void:
	if Globals.k2_uvod:
		return
	Globals.k2_uvod = true
	# Karta sama rozhraní neblokuje; bez toho by šlo během ní klikat do scény
	G.block()
	await K2.Karta.ukaz("ch2_ui_kapitola")
	await K2.rekni("ch2_uvod_budka")
	await K2.rekni("ch2_uvod_amplion")
	await K2.rekni("ch2_uvod_vzkaz_vse" if Globals.c1_slib_vseho >= 3 else "ch2_uvod_vzkaz_noviny")
	await C.player.face_up()
	await K2.rekni("ch2_uvod_ruda_30")
	await C.player.face_down()
	await K2.rekni(["ch2_uvod_pembok_fronta", "ch2_uvod_pembok_ukol", "ch2_uvod_ruda_plan",
		"ch2_uvod_pembok_naco", "ch2_uvod_ruda_vsechno"])
	G.block()
	await K2.Karta.ukaz("ch2_ui_ukol")
	G.unblock()
	K2.uloz_zacatek()


func misto(nazev: String, akce: String, predmet: PopochiuInventoryItem) -> bool:
	var p := predmet.script_name if predmet else ""
	match nazev:
		"Kometa":
			if akce == "prohlednout":
				await K2.rekni("ch2_kometa_prohlednout")
				return true
			if p in ["Krabice", "Obalka"]:
				await K2.rekni("ch2_krabice_kometa")
				return true
		"Amplion":
			if akce == "prohlednout":
				await K2.rekni("ch2_amplion_prohlednout")
				return true
		"Kasna":
			if akce == "prohlednout":
				await K2.rekni("ch2_kasna_prohlednout")
				return true
		"Budka":
			if akce == "prohlednout":
				await K2.rekni("ch2_budka_prohlednout")
				return true
			if akce == "pouzit":
				await K2.rekni(["ch2_budka_pouzit_1", "ch2_budka_pouzit_2"])
				return true
		"Stanek":
			if akce == "prohlednout":
				await K2.rekni("ch2_stanek_prohlednout")
				return true
			if p == "Obalka":
				await K2.rekni("ch2_zmena_obalka")
				return true
		"Ulicka":
			if akce == "prohlednout":
				await K2.rekni("ch2_ulicka_prohlednout")
				return true
			if akce == "pouzit":
				return await vychod(nazev)
		"UliceHospoda":
			if akce == "prohlednout":
				await K2.rekni("ch2_ulice_prohlednout")
				return true
			if akce == "pouzit":
				return await vychod(nazev)
		"DvereRadnice":
			if akce == "prohlednout":
				await K2.rekni("ch2_dvere_prohlednout")
				return true
			if akce == "pouzit":
				return await vychod(nazev)
	return false


## Odchod východem (i dvojitým klepnutím bez docházení)
func vychod(nazev: String) -> bool:
	match nazev:
		"Ulicka":
			R.goto_room("Staveniste")
		"UliceHospoda":
			R.goto_room("Hospoda")
		"DvereRadnice":
			# Vestibul se v kapitole 2 přeskakuje: „výtah do 1½. patra“
			await K2.rekni("ch2_vytah_strih")
			R.goto_room("Komise")
		_:
			return false
	return true


func postava(kdo: String, akce: String, predmet: PopochiuInventoryItem) -> bool:
	var p := predmet.script_name if predmet else ""
	match kdo:
		"PanZmena":
			if akce == "prohlednout":
				await K2.rekni("ch2_zmena_prohlednout")
				return true
			if akce == "pouzit":
				await _zmena()
				return true
			var reakce := {"Obalka": "ch2_zmena_obalka", "Kava": "ch2_zmena_kava",
				"KavovePero": "ch2_zmena_pero", "PlanCesty": "ch2_zmena_plan"}
			if reakce.has(p):
				await K2.rekni(reakce[p])
				return true
		"Obyvatele":
			if akce == "prohlednout" or p == "Krabice":
				await K2.rekni("ch2_obyvatele_prohlednout")
				await K2.zapsat("nastup")
				return true
			if akce == "pouzit":
				await K2.rekni(["ch2_obyvatele_ruda", "ch2_obyvatele_odpoved"])
				await K2.zapsat("nastup")
				return true
			if p == "Obalka":
				await K2.rekni("ch2_obalka_zkusime")
				return true
	return false


func _zmena() -> void:
	await K2.rozhovor_s("zmena", "ch2_zmena_uvod", [
		{id = "Prodej", t = "ch2_zmena_volba_prodej", jednou = true,
			akce = func(): await K2.rekni("ch2_zmena_prodej")},
		{id = "Archa", t = "ch2_zmena_volba_archa", jednou = true, akce = func():
			if Globals.c1_zmena_dohoda:
				await K2.rekni("ch2_zmena_archa_dohoda")
			else:
				await K2.rekni(["ch2_zmena_archa_1", "ch2_zmena_archa_2"])},
		{id = "Konec", t = "ch2_volba_konec", konec = true,
			akce = func(): await K2.rekni("ch2_zmena_konec")},
	], "ch2_zmena_vse")
