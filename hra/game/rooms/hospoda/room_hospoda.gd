# @popochiu-docs-ignore-class
@tool
extends PopochiuRoom
# Hospoda U Odhadu (kapitola 2, S4): šest kandidátů do týmu (R2.1, obsluha game/kapitola2/
# kandidati.gd), křída na slona (P2.1), tácky a sázková tabule (P2.3 odhad bez kotvy),
# štamgasti a inzerát s kočkou. Tým se potvrzuje u dveří, až když Ruda viděl hangár (K2).
# Členové potvrzeného týmu tu zůstanou, dokud nepadne odhad; pak čekají v hangáru.
# Aktivní místa mají společný skript (game/kapitola2/misto.gd) a volají funkci misto.

const Data := preload('room_hospoda_state.gd')
## Kde kdo v hospodě stojí
const MISTA := {
	"Norbert": Vector2(290, 965), "Vera": Vector2(530, 965), "Zdenda": Vector2(815, 878),
	"Krystof": Vector2(1050, 965), "Pepa": Vector2(1250, 925), "Klara": Vector2(1470, 960),
}
## Štamgasti sedí u zdi pod tabulemi (v pozadí je pro ně volné místo)
const STAMGASTI := Vector2(370, 772)

var state: Data = load("res://game/rooms/hospoda/room_hospoda.tres")


#region Virtual ####################################################################################
func _on_room_entered() -> void:
	K2.obsad("Stamgasti", STAMGASTI, true, self)
	for jmeno: String in MISTA:
		# Potvrzený tým po odhadu odešel do hangáru
		var odesel: bool = K2.v_tymu(jmeno.to_lower()) and not Globals.c2_odhad.is_empty()
		K2.obsad(jmeno, MISTA[jmeno], not odesel, self)
	C.player.position = get_hotspot("Dvere").walk_to_point
	C.player.face_right()


func _on_room_transition_finished() -> void:
	if not state.navstivena:
		state.navstivena = true
		await K2.rekni("ch2_hospoda_prichod")


#endregion

#region Public #####################################################################################
func misto(nazev: String, akce: String, predmet: PopochiuInventoryItem) -> bool:
	var p := predmet.script_name if predmet else ""
	match nazev:
		"TabuleOdhad":
			if akce == "prohlednout":
				await K2.rekni("ch2_tabule_odhad_prohlednout")
				return true
			if akce == "pouzit":
				if not K2.ma("Kreda") and not Globals.k2_m04_hotovo:
					await K2.rekni("ch2_kreda_vzit")
					await K2.dej("Kreda")
				else:
					await K2.rekni("ch2_kreda_uz")
				return true
		"Sazky":
			if akce == "prohlednout" or p == "Krabice":
				await K2.rekni("ch2_sazky_prohlednout")
				await K2.zapsat("odhad")
				return true
			if akce == "pouzit":
				if not Globals.c2_odhad.is_empty():
					await K2.rekni("ch2_sazky_hotovo")
				elif not Globals.k2_tym_potvrzen:
					await K2.rekni("ch2_sazky_bez_tymu")
				else:
					await _sazka()
				return true
			if p == "Tacky":
				await K2.rekni("ch2_tacky_stamgasti")
				return true
		"Vycep":
			if akce == "pouzit" and not K2.ma("Tacky") and Globals.c2_odhad.is_empty():
				await K2.rekni("ch2_tacky_vzit")
				await K2.dej("Tacky")
				return true
			if akce in ["prohlednout", "pouzit"]:
				await K2.rekni("ch2_vycep_prohlednout")
				return true
		"Automat", "Hasicak", "Lavice", "Inzerat":
			if akce == "prohlednout":
				await K2.rekni("ch2_%s_prohlednout" % nazev.to_lower())
				return true
		"ViklavyStul":
			if akce == "prohlednout":
				await K2.rekni("ch2_viklavy_prohlednout")
				return true
		"Dvere":
			if akce == "pouzit":
				return await vychod(nazev)
	return false


## Dveře ven: s vybranými čtyřmi se u nich potvrzuje tým (R2.1), ale až po prvním příchodu do
## hangáru (K2); jinak rovnou na náměstí
func vychod(_nazev: String) -> bool:
	if not Globals.k2_tym_potvrzen and K2.pocet(Globals.k2_kandidati) == 4:
		if Globals.k2_hangar_videl:
			if not await _potvrzeni_tymu():
				return true
		else:
			await K2.rekni("ch2_dvere_nejdriv_archa")
	R.goto_room("Namesti")
	return true


func postava(kdo: String, akce: String, predmet: PopochiuInventoryItem) -> bool:
	if kdo != "Stamgasti":
		return false
	var p := predmet.script_name if predmet else ""
	if akce == "prohlednout":
		await K2.rekni("ch2_stamgasti_prohlednout")
		return true
	if akce == "pouzit":
		await K2.rozhovor_s("stamgasti", "ch2_stamgasti_uvod", [
			{id = "Co", t = "ch2_stamgasti_volba_co", jednou = true,
				akce = func(): await K2.rekni("ch2_stamgasti_co")},
			{id = "Jerab", t = "ch2_stamgasti_volba_jerab", jednou = true, akce = func():
				await K2.rekni(["ch2_stamgasti_jerab", "ch2_ruda_vratny_pozdeji"])
				Globals.k2_vratny_stopa = true},
			{id = "Konec", t = "ch2_volba_konec", konec = true,
				akce = func(): await K2.rekni("ch2_stamgasti_konec")},
		], "ch2_stamgasti_vse")
		return true
	var reakce := {"Tacky": "ch2_tacky_stamgasti", "Krabice": "ch2_stamgasti_krabice", "Kava": "ch2_stamgasti_kava"}
	if reakce.has(p):
		await K2.rekni(reakce[p])
		return true
	return false


#endregion

#region Private ####################################################################################
## „Tým: …, platí?“ Vrátí true, když má Ruda po rozhovoru odejít ven.
func _potvrzeni_tymu() -> bool:
	var jmena: Array = []
	for k: String in K2.KANDIDATI:
		if K2.v(Globals.k2_kandidati, k):
			jmena.append(tr("postava_" + k))
	await K2.rekni("ch2_tym_otazka", jmena)
	var ven := [false]
	await K2.rozhovor("tym", [
		{id = "Plati", t = "ch2_tym_volba_plati", akce = func():
			K2.potvrd_tym()
			await K2.rekni("ch2_tym_vyhlaseni")
			if Globals.c2_tym_pokryti < 3:
				await K2.rekni("ch2_tym_pembok_mezera")
			return true},
		{id = "Jeste", t = "ch2_tym_volba_jeste", akce = func():
			await K2.rekni("ch2_tym_jeste")
			return true},
		{id = "Ven", t = "ch2_tym_volba_ven", akce = func():
			ven[0] = true
			return true},
	])
	return ven[0]


## Sázka na rampu (P2.3): štamgasti a Pepa kotví „dva dny“; Ruda může kotvu přijmout
func _sazka() -> void:
	await K2.rozhovor_s("sazka", ["ch2_sazka_1", "ch2_sazka_pepa", "ch2_sazka_stamgasti_1",
			"ch2_sazka_stamgasti_2"], [
		{id = "Kotva", t = "ch2_sazka_volba_kotva", akce = func():
			await K2.rekni(["ch2_sazka_kotva_ruda", "ch2_sazka_kotva_stamgasti"])
			Globals.c2_odhad = "kotva"
			await K2.vezmi("Tacky")
			await K2.dej("Odhad")
			return true},
		{id = "Vsichni", t = "ch2_sazka_volba_vsichni", jednou = true,
			akce = func(): await K2.rekni(["ch2_sazka_vsichni", "ch2_sazka_pepa"])},
		{id = "Ne", t = "ch2_sazka_volba_ne", konec = true,
			akce = func(): await K2.rekni("ch2_sazka_ne")},
	], "", "ch2_sazka_znovu")


#endregion
