extends Node
# Konec kapitoly 2 (návrh docs/kapitoly/02-planovani.md, Konec kapitoly): Předseda orazítkuje
# plán cesty (při obálce na úsměv si Ruda odnese kopie jeho podpisů, D81), na staveništi čeká
# domíchaný beton a jeřáb nemá kdo řídit, přijde vrátný s průkazem z roku 1994, první beton teče
# na rampu a zbývá 25 dní. Pak obrazovka „Co si Nedostavěnice zapamatovala“ a „Pokračování příště“.
# Běží v autoloadu K2, protože skripty místností při přechodu zanikají.

const KonecKapitoly := preload("res://game/obrazovky/konec_kapitoly.gd")
## Paměť kapitoly 2: klíč textu a podmínka (prototyp: pamet)
const PAMET := ["tym_3", "tym_mezera", "povaha", "povaha_zelezo", "gantt", "krabice", "krysy", "lano",
	"usmev", "odhad_realny", "odhad_kotva", "mosty", "mosty_malo"]
## Kam se Ruda na staveništi postaví (u domíchávače) a kde stojí Bára
const RUDA := Vector2(1010, 900)
const BARA := Vector2(1250, 880)


func spust() -> void:
	G.block()
	Zvuk.efekt("razitko")
	await K2.rekni("ch2_predseda_razitko")
	Globals.k2_plan_orazitkovan = true
	if Globals.c2_riziko_predem == "usmev":
		await K2.rekni("ch2_predseda_kopie")
		await K2.dej("Kopie")
	var stav = R.Staveniste.state
	stav.konec = true
	stav.vratny_prisel = false
	stav.beton = false
	R.goto_room("Staveniste")
	while not E.in_room or R.current.script_name != "Staveniste":
		await get_tree().process_frame
	G.block()
	C.player.position = RUDA
	C.player.face_left()
	K2.obsad("Bara", BARA)
	await get_tree().create_timer(0.4).timeout
	await K2.rekni(["ch2_konec_beton", "ch2_konec_kdo_jerab", "ch2_konec_ticho"])
	# Vrátný z radnice v čepici jeřábníka
	stav.vratny_prisel = true
	K2.obsad("Vratny", R.current.VRATNY)
	await K2.rekni("ch2_konec_vratny_stopa" if Globals.k2_vratny_stopa else "ch2_konec_vratny")
	await K2.rekni("ch2_konec_lano_nove" if Globals.c2_riziko_predem == "lano" else "ch2_konec_lano_drzi")
	stav.beton = true
	R.current.nastav_scenu()
	await K2.rekni(["ch2_konec_beton_tece", "ch2_konec_ruda_faze1", "ch2_konec_bara_25"])
	Globals.dny = 25
	G.block()
	print("[konec kapitoly 2] paměť: %s" % [", ".join(pamet())])
	KonecKapitoly.ukaz_pamet("ch2_pamet_nadpis", pamet(), "ch3_ui_kapitola")


## Klíče paměti kapitoly 2, které platí pro současný stav
func pamet() -> Array:
	var mostu: int = 0 if Globals.c2_mosty in ["", "zadny"] else K2.pocet(Globals.c2_mosty)
	var plati := {
		"tym_3": Globals.c2_tym_pokryti >= 3,
		"tym_mezera": Globals.c2_tym_pokryti < 3,
		"povaha": Globals.c2_rozdeleni == "povaha" and Globals.c2_vyjimky >= 2,
		"povaha_zelezo": Globals.c2_rozdeleni == "povaha" and Globals.c2_vyjimky < 2,
		"gantt": Globals.c2_rozdeleni == "gantt",
		"krabice": Globals.c2_rozdeleni == "krabice",
		"krysy": Globals.c2_riziko_predem == "krysy",
		"lano": Globals.c2_riziko_predem == "lano",
		"usmev": Globals.c2_riziko_predem == "usmev",
		"odhad_realny": Globals.c2_odhad == "realny",
		"odhad_kotva": Globals.c2_odhad == "kotva",
		"mosty": mostu >= 2,
		"mosty_malo": mostu < 2,
	}
	var klice := []
	for kdy: String in PAMET:
		if plati[kdy]:
			klice.append("ch2_pamet_%s" % kdy)
	return klice
