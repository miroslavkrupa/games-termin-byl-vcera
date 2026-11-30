# @popochiu-docs-ignore-class
@tool
extends PopochiuRoom
# Hangár s Archou (kapitola 2, S3): Archa je vrak, Rudův Gantt na stěně, tabule s magnety
# (R2.2, okno game/minihry/tabule), krabice od bot z kokpitu a stůl (M07, R2.3), kalendář
# s listem „Den dopadu“ (P2.8), výkresy z roku 1994 a cíl nad tabulí (stopy R2.2). Stojí tu Bára,
# do potvrzení R2.2 Předseda na „kontrolní návštěvě“ a po prvním použití tabule Ing. Framework;
# potvrzený tým přijde z hospody, jakmile má odhad. Zadní vrata vedou na Mlžnou pláň.
# Místnost je široká jako pozadí (2218 px) a posouvá se za postavou.
# Podle docs/kapitoly/02-mistnosti.md (S3) a prototypu (prototyp/kapitola2.js, scéna hangar).

const Data := preload('room_hangar_state.gd')
const Tabule := preload("res://game/minihry/tabule/tabule.gd")
const Krabice := preload("res://game/minihry/krabice/krabice.gd")
const BARA := Vector2(585, 812)
const PREDSEDA := Vector2(1490, 835)
const FRAMEWORK := Vector2(1225, 885)
## Kde stojí čtyři lidé z týmu (v pořadí K2.KANDIDATI)
const TYM := [Vector2(-40, 940), Vector2(110, 965), Vector2(260, 940), Vector2(410, 965)]

var state: Data = load("res://game/rooms/hangar/room_hangar.tres")


#region Virtual ####################################################################################
func _on_room_entered() -> void:
	K2.predseda_stoji(true)
	K2.obsad("Bara", BARA, true, self)
	nastav_scenu()
	if C.player.last_room == "MlznaPlan":
		C.player.position = get_hotspot("ZadniVrata").walk_to_point
		C.player.face_down()
	else:
		C.player.position = get_hotspot("Brana").walk_to_point
		C.player.face_left()


func _on_room_transition_finished() -> void:
	if not Globals.k2_hangar_videl:
		await _prvni_prichod()


#endregion

#region Public #####################################################################################
## Kdo v hangáru stojí a které kulisy jsou vidět, podle stavu kapitoly
func nastav_scenu() -> void:
	K2.obsad("Predseda", PREDSEDA, not Globals.k2_r22_hotovo, self)
	K2.obsad("Framework", FRAMEWORK, Globals.k2_framework_prisel and not Globals.k2_r22_hotovo, self)
	var i := 0
	for k: String in K2.KANDIDATI:
		var tady: bool = tym_je_tu() and K2.v_tymu(k)
		K2.obsad(K2.JMENA_KANDIDATU[k], TYM[mini(i, 3)], tady, self)
		if tady:
			i += 1
	K2.ukaz_kulisu("GanttNaStene", Globals.k2_hangar_videl, self)
	K2.ukaz_misto("Gantt", Globals.k2_hangar_videl, self)
	K2.ukaz_kulisu("CilNadTabuli", Globals.c1_charter_kvalita >= 3, self)
	K2.ukaz_misto("Cil", Globals.c1_charter_kvalita >= 3, self)
	K2.ukaz_kulisu("KrabiceVKokpitu", not Globals.k2_krabice_vzata, self)
	K2.ukaz_kulisu("KrabiceNaTabuli", Globals.c2_rozdeleni == "krabice", self)


## Potvrzený tým čeká v hospodě, dokud nepadne odhad na rampu (tácky, nebo kotva)
func tym_je_tu() -> bool:
	return Globals.k2_tym_potvrzen and not Globals.c2_odhad.is_empty()


func misto(nazev: String, akce: String, predmet: PopochiuInventoryItem) -> bool:
	var p := predmet.script_name if predmet else ""
	match nazev:
		"Archa":
			if akce == "prohlednout":
				await K2.rekni("ch2_archa_prohlednout")
				return true
		"Kokpit":
			if akce == "prohlednout":
				await K2.rekni("ch2_kokpit_prohlednout")
				return true
			if akce == "pouzit":
				if not Globals.k2_krabice_vzata:
					await K2.rekni("ch2_kokpit_krabice")
					Globals.k2_krabice_vzata = true
					nastav_scenu()
					await K2.dej("Krabice")
					await K2.dej("Obalka")
				else:
					await K2.rekni("ch2_kokpit_prazdny")
				return true
		"Kabely":
			if akce == "prohlednout" or p == "Krabice":
				await K2.rekni("ch2_kabely_prohlednout")
				await K2.zapsat("krysy")
				return true
		"Vykresy":
			if akce == "prohlednout":
				await K2.rekni(["ch2_vykresy_1", "ch2_vykresy_2"])
				return true
		"Gantt":
			if akce == "prohlednout":
				await K2.rekni("ch2_gantt_preskrtany" if Globals.c2_rozdeleni == "povaha" else "ch2_gantt_prohlednout")
				return true
		"Tabule":
			if akce == "prohlednout":
				await K2.rekni("ch2_tabule_hotovo" if Globals.k2_r22_hotovo else "ch2_tabule_prohlednout")
				return true
			if akce == "pouzit":
				await _tabule()
				return true
			var reakce := {"KavovePero": "ch2_tabule_pero", "Kreda": "ch2_tabule_kreda", "Odhad": "ch2_tabule_odhad"}
			if reakce.has(p):
				await K2.rekni(reakce[p])
				return true
		"Cil":
			if akce == "prohlednout":
				await K2.rekni("ch2_cil_prohlednout")
				return true
		"Kalendar":
			if akce == "pouzit" and not Globals.k2_list_vzat:
				await K2.rekni("ch2_kalendar_vzit")
				Globals.k2_list_vzat = true
				await K2.dej("ListKalendare")
				return true
			if akce in ["prohlednout", "pouzit"]:
				await K2.rekni("ch2_kalendar_prohlednout")
				return true
		"Stul":
			if akce == "prohlednout" or (akce == "pouzit" and not K2.ma("Krabice") and not Globals.k2_m07_hotovo):
				await K2.rekni("ch2_stul_prohlednout")
				return true
			if akce == "pouzit" or p == "Krabice":
				await _krabice()
				return true
		"Dilna", "Zebrik":
			if akce in ["prohlednout", "pouzit"]:
				await K2.rekni("ch2_%s_prohlednout" % nazev.to_lower())
				return true
		"ZadniVrata":
			if akce == "prohlednout":
				await K2.rekni("ch2_vrata_prohlednout")
				return true
			if akce == "pouzit":
				return await vychod(nazev)
		"Brana":
			if akce == "pouzit":
				return await vychod(nazev)
	return false


func vychod(nazev: String) -> bool:
	match nazev:
		"ZadniVrata":
			R.goto_room("MlznaPlan")
		"Brana":
			R.goto_room("Staveniste")
		_:
			return false
	return true


func postava(kdo: String, akce: String, predmet: PopochiuInventoryItem) -> bool:
	var p := predmet.script_name if predmet else ""
	match kdo:
		"Bara":
			if akce == "prohlednout":
				await K2.rekni("ch2_bara_prohlednout")
				return true
			if akce == "pouzit":
				await _bara()
				return true
			if await K2.bara_predmet(p):
				return true
		"Predseda":
			if akce == "prohlednout" or p == "Krabice":
				await K2.rekni("ch2_predseda_prohlednout")
				await K2.zapsat("usmev")
				return true
			if akce == "pouzit":
				await K2.rozhovor_s("predseda_hangar", "ch2_predseda_hangar_uvod", [
					{id = "Co", t = "ch2_predseda_volba_co", jednou = true,
						akce = func(): await K2.rekni("ch2_predseda_hangar_co")},
					{id = "Formular", t = "ch2_predseda_volba_formular", jednou = true,
						kdy = func(): return K2.ma("Formular"),
						akce = func(): await K2.rekni("ch2_predseda_hangar_formular")},
					{id = "Konec", t = "ch2_volba_konec", konec = true,
						akce = func(): await K2.rekni("ch2_predseda_hangar_konec")},
				], "ch2_predseda_vse")
				return true
			var reakce := {"Obalka": "ch2_predseda_obalka", "Kava": "ch2_predseda_kava", "Klic": "ch2_predseda_klic"}
			if reakce.has(p):
				await K2.rekni(reakce[p])
				return true
		"Framework":
			if akce == "prohlednout":
				await K2.rekni("ch2_framework_prohlednout")
				return true
			if akce == "pouzit":
				await K2.rozhovor_s("framework", "ch2_framework_uvod", [
					{id = "Krabice", t = "ch2_framework_volba_krabice", jednou = true,
						akce = func(): await K2.rekni(["ch2_framework_krabice_1", "ch2_framework_krabice_2"])},
					{id = "Beton", t = "ch2_framework_volba_beton", jednou = true,
						akce = func(): await K2.rekni("ch2_framework_beton")},
					{id = "Krystof", t = "ch2_framework_volba_krystof", jednou = true,
						kdy = func(): return K2.v_tymu("krystof"),
						akce = func(): await K2.rekni("ch2_framework_krystof")},
					{id = "Konec", t = "ch2_volba_konec", konec = true,
						akce = func(): await K2.rekni("ch2_framework_konec")},
				], "ch2_framework_vse")
				return true
			var reakce := {"Obalka": "ch2_framework_obalka", "Kava": "ch2_framework_kava",
				"PlanCesty": "ch2_framework_plan", "Krabice": "ch2_framework_krabice"}
			if reakce.has(p):
				await K2.rekni(reakce[p])
				return true
	return false


#endregion

#region Private ####################################################################################
## První příchod: Archa je vrak, Ruda nakreslí zbytkem křídy Gantt, Bára měří (přišla zadem přes
## mlhu), Předseda je na „kontrolní návštěvě“ a po kávovém razítku rovnou předá formulář (P2.6)
func _prvni_prichod() -> void:
	await K2.rekni(["ch2_hangar_prichod", "ch2_hangar_gantt_zbytek"])
	Globals.k2_hangar_videl = true
	nastav_scenu()
	await K2.rekni("ch2_hangar_gantt")
	await K2.rekni("ch2_bara_prvni_duvera" if Globals.c1_bara_vyslechnuta >= 2 else "ch2_bara_prvni_mlci")
	await K2.rekni("ch2_predseda_navsteva")
	if Globals.c1_razitko == "kava":
		await K2.rekni(["ch2_predseda_formular_1", "ch2_predseda_formular_2"])
		await K2.dej("Formular")


func _bara() -> void:
	var duvera: bool = Globals.c1_bara_vyslechnuta >= 2
	await K2.rozhovor_s("bara", "ch2_bara_uvod_duvera" if duvera else "ch2_bara_uvod_mlci", [
		{id = "Cesta", t = "ch2_bara_volba_cesta", jednou = true,
			akce = func(): await K2.rekni("ch2_bara_cesta")},
		{id = "Mereni", t = "ch2_bara_volba_mereni", jednou = true,
			akce = func(): await K2.rekni(["ch2_bara_mereni_1", "ch2_bara_mereni_2"])},
		{id = "Gantt", t = "ch2_bara_volba_gantt", jednou = true,
			akce = func(): await K2.rekni("ch2_bara_gantt")},
		{id = "Tym", t = "ch2_bara_volba_tym", jednou = true,
			kdy = func(): return not Globals.k2_tym_potvrzen,
			akce = func(): await K2.rekni("ch2_bara_tym_rada" if duvera else "ch2_bara_mlci")},
		{id = "Odhad", t = "ch2_bara_volba_odhad", jednou = true,
			kdy = func(): return Globals.k2_tym_potvrzen and Globals.c2_odhad.is_empty(),
			akce = func(): await K2.rekni("ch2_bara_odhad_rada" if duvera else "ch2_bara_mlci")},
		{id = "Tabule", t = "ch2_bara_volba_tabule", jednou = true,
			kdy = func(): return Globals.k2_r22_hotovo,
			akce = func(): await K2.rekni("ch2_bara_r22_%s" % Globals.c2_rozdeleni)},
		{id = "Konec", t = "ch2_volba_konec", konec = true,
			akce = func(): await K2.rekni("ch2_bara_konec")},
	], "ch2_bara_vse")


## Tabule (R2.2): při prvním použití přijde Ing. Framework s kufrem; potvrdit jde až s týmem
func _tabule() -> void:
	if Globals.k2_r22_hotovo:
		await K2.rekni("ch2_tabule_hotovo")
		return
	if not Globals.k2_framework_prisel:
		Globals.k2_framework_prisel = true
		nastav_scenu()
		await K2.rekni(["ch2_framework_prichod_1", "ch2_framework_prichod_2", "ch2_framework_prichod_ruda"])
		if Globals.c1_bara_vyslechnuta >= 2:
			await K2.rekni("ch2_bara_tabule_rada")
	if not tym_je_tu():
		await K2.rekni("ch2_tabule_bez_tymu")
		return
	var okno: CanvasLayer = Tabule.new()
	get_tree().root.add_child(okno)
	if await okno.spust() == null:
		return
	Globals.k2_r22_hotovo = true
	await K2.rekni("ch2_tabule_odchod")
	nastav_scenu()


## Stůl (M07): s krabicí a aspoň třemi lístky se krabice vysype a rozhodne se o obálce
func _krabice() -> void:
	if Globals.k2_m07_hotovo:
		await K2.rekni("ch2_stul_hotovo")
	elif K2.pocet(Globals.k2_listky) < 3:
		await K2.rekni("ch2_stul_malo")
	else:
		await K2.rekni("ch2_stul_krabice")
		var okno: CanvasLayer = Krabice.new()
		get_tree().root.add_child(okno)
		if await okno.spust() == null:
			return
		Globals.k2_m07_hotovo = true
		await K2.vezmi("Obalka")


#endregion
