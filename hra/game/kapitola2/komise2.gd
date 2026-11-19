extends Node
# Kancelář Komise v kapitole 2 (S6): stejná místnost jako v kapitole 1. Předseda schvaluje plán
# cesty ke startu (P2.8): po kávovém razítku chce napřed podepsaný formulář (P2.6), s „následnými
# fázemi“ z kapitoly 1 chce za start připsat fázi 2 a hráč ji zastaví posledním listem kalendáře.
# Razítkem kapitola končí (konec2.gd). Ing. Framework tu ve frontě nestojí (je v hangáru).
# Podle prototypu (prototyp/kapitola2.js, scéna komise, dialog predseda, SCHVALENI).


## Příprava scény při vstupu (z _on_room_entered místnosti)
func vstup(mistnost: PopochiuRoom) -> void:
	K2.predseda_stoji(false)
	K2.obsad("Framework", Vector2.ZERO, false, mistnost)
	C.player.position = mistnost.PRICHOD
	C.get_character("Predseda").walk_to_point = mistnost.U_PREDSEDY
	C.player.face_down()


func po_prichodu(mistnost: PopochiuRoom) -> void:
	if not mistnost.state.navstivena_k2:
		mistnost.state.navstivena_k2 = true
		await K2.rekni("ch2_komise_prichod")


func misto(nazev: String, akce: String, _predmet: PopochiuInventoryItem) -> bool:
	match nazev:
		"Fronta":
			if akce == "prohlednout":
				await K2.rekni("ch2_fronta_prohlednout")
				return true
		"Razitko":
			if akce == "prohlednout":
				await K2.rekni("ch2_razitko_kava" if Globals.c1_razitko == "kava" else "ch2_razitko_poduska")
				return true
		"Telefon":
			if akce == "prohlednout":
				await K2.rekni("ch2_telefon_prohlednout")
				return true
		"Vytah":
			if akce == "pouzit":
				return await vychod(nazev)
	return false


func vychod(_nazev: String) -> bool:
	await K2.rekni("ch2_vytah_dolu")
	R.goto_room("Namesti")
	return true


func postava(kdo: String, akce: String, predmet: PopochiuInventoryItem) -> bool:
	if kdo != "Predseda":
		return false
	var p := predmet.script_name if predmet else ""
	if akce == "prohlednout":
		await K2.rekni("ch2_predseda_komise_prohlednout")
		return true
	if akce == "pouzit":
		await _rozhovor()
		return true
	match p:
		"PlanCesty":
			await schvaleni()
			return true
		"ListKalendare":
			if Globals.k2_faze_pozadovana and not Globals.k2_faze_pozastavena:
				await K2.rekni(["ch2_predseda_list_1", "ch2_predseda_list_ruda", "ch2_predseda_list_2"])
				await K2.vezmi("ListKalendare")
				Globals.k2_faze_pozastavena = true
				await schvaleni()
			else:
				await K2.rekni("ch2_predseda_list_ne")
			return true
		"Formular":
			await _formular()
			return true
		"Kava":
			await K2.rekni("ch2_predseda_kava_plan")
			return true
		"Obalka":
			await K2.rekni("ch2_predseda_obalka")
			return true
	return false


## Schválení plánu (P2.8): formulář po kávovém razítku, fáze 2, razítko a konec kapitoly
func schvaleni() -> void:
	if not K2.ma("PlanCesty"):
		await K2.rekni("ch2_predseda_komise_bez_planu")
		return
	if Globals.c1_razitko == "kava" and not Globals.k2_formular_odevzdan:
		if not await _formular():
			return
	if Globals.c1_faze2 and not Globals.k2_faze_pozastavena:
		await K2.rekni(["ch2_predseda_faze_1", "ch2_predseda_faze_ruda", "ch2_predseda_faze_2"])
		Globals.k2_faze_pozadovana = true
		return
	K2.obsluha("konec2").spust()


## Odevzdání formuláře; vrátí true, když ho Předseda přijal
func _formular() -> bool:
	if Globals.k2_formular_odevzdan:
		return true
	if not Globals.k2_formular_podepsan or not K2.ma("Formular"):
		await K2.rekni("ch2_predseda_formular_chybi")
		return false
	await K2.rekni("ch2_predseda_formular_prijat")
	await K2.vezmi("Formular")
	Globals.k2_formular_odevzdan = true
	return true


func _rozhovor() -> void:
	if not K2.ma("PlanCesty") and not Globals.k2_faze_pozadovana:
		await K2.rekni("ch2_predseda_komise_bez_planu")
		return
	await K2.rekni("ch2_predseda_komise_uvod")
	await K2.rozhovor("predseda", [
		{id = "Plan", t = "ch2_predseda_volba_plan", kdy = func(): return K2.ma("PlanCesty"),
			akce = func():
				await schvaleni()
				return true},
		{id = "Faze", t = "ch2_predseda_volba_faze", jednou = true,
			kdy = func(): return Globals.k2_faze_pozadovana and not Globals.k2_faze_pozastavena,
			akce = func(): await K2.rekni(["ch2_predseda_faze_odmitnout", "ch2_predseda_papir_nazor"])},
		{id = "Mosty", t = "ch2_predseda_volba_mosty", jednou = true, kdy = func(): return K2.ma("PlanCesty"),
			akce = func(): await K2.rekni("ch2_predseda_mosty")},
		{id = "Konec", t = "ch2_volba_konec", konec = true,
			akce = func(): await K2.rekni("ch2_predseda_konec")},
	], "ch2_predseda_vse")
