extends Node
# Kapitola 2 „Plán na všechno“ (autoload K2): společná logika kapitoly podle návrhu
# docs/kapitoly/02-*.md a šedého prototypu (prototyp/kapitola2.js). Plán výroby je
# v docs/16-plan-kapitoly-2.md.
#
# Jak je kapitola postavená:
# - Stav je v Globals (c2_* výsledky pro další kapitoly, k2_* průběh), ukládá se s hrou.
# - Aktivní místa nových místností mají společný skript (misto.gd), nové postavy postava.gd
#   a nové předměty predmet.gd; všechny jen volají K2.misto / K2.postava / K2.predmet.
#   Místa a postavy z kapitoly 1 (náměstí, Komise, Bára, Předseda…) volají totéž na začátku
#   svých funkcí a v kapitole 1 dostanou hned „nevyřízeno“.
# - Co se má stát, ví obsluha: skript nové místnosti (funkce misto a postava), u společných
#   místností namesti2.gd a komise2.gd, u kandidátů do týmu kandidati.gd.
# - Repliky se říkají přes K2.rekni(klíč): kdo mluví, určuje tabulka textů (texty/mluvci.json,
#   zapisuje nastroje/mluvci.py), ne skript.
# - Rozhovory jsou nabídky přímo ze skriptu (K2.rozhovor), volby mají vlastní id.

const Karta := preload("res://game/obrazovky/karta.gd")
const Usta := preload("res://game/spolecne/usta.gd")
const MLUVCI := "res://texty/mluvci.json"
## Jméno mluvčího v tabulce textů → postava ve hře
const POSTAVY := {
	"Bára": "Bara", "Předseda": "Predseda", "Framework": "Framework", "Pan Změna": "PanZmena",
	"Vrátný": "Vratny", "Štamgasti": "Stamgasti", "Obyvatelé": "Obyvatele", "Pepa": "Pepa",
	"Věra": "Vera", "Norbert": "Norbert", "Klára": "Klara", "Zdenda": "Zdenda", "Kryštof": "Krystof",
}
## Kandidáti do týmu (R2.1) v pořadí, v jakém se vyjmenují
const KANDIDATI := ["vera", "pepa", "norbert", "klara", "zdenda", "krystof"]
const JMENA_KANDIDATU := {
	"vera": "Vera", "pepa": "Pepa", "norbert": "Norbert", "klara": "Klara", "zdenda": "Zdenda",
	"krystof": "Krystof",
}
## Co Rudovi zůstane z kapitoly 1 (návrh kapitoly 2, Výchozí stav); ostatní nechá „v budce“
const NESE := ["Pembok", "Kava", "KavovePero", "Propiska", "Klic"]
## Startovní stavy z kapitoly 1 pro ladění a průchody (prototyp: predvolby)
const PREDVOLBY := {
	"dobra": {
		priznaky = {c1_bara_vyslechnuta = 3, c1_slib_vseho = 0, c1_mimo_rozsah = true, c1_faze2 = false,
			c1_razitko = "poduska", c1_babicka = "spojenec", c1_zmena_dohoda = true,
			c1_charter_kvalita = 3, c1_seznam_pasazeru = true, c1_cislo_projektu = true,
			c1_bara_kriteria = true},
		predmety = ["Pembok", "Kava", "KavovePero", "Klic"],
	},
	"spatna": {
		priznaky = {c1_bara_vyslechnuta = 0, c1_slib_vseho = 4, c1_mimo_rozsah = false, c1_faze2 = true,
			c1_razitko = "kava", c1_babicka = "prehlizena", c1_zmena_dohoda = false,
			c1_charter_kvalita = 1, c1_seznam_pasazeru = true, c1_cislo_projektu = true},
		predmety = ["Pembok", "Kava", "Propiska", "Klic"],
	},
}

## Místa kapitoly 1, jejichž prohlédnutí platí i v kapitole 2 (nemají nový text)
const PUVODNI := ["Vyveska", "Zastavka", "Cedule"]
## Postavy kapitoly 1, které v kapitole 2 obsluhuje K2 (jejich původní chování se nespustí)
const STARE_POSTAVY := ["Bara", "Predseda", "Framework", "PanZmena", "Kocour", "Vratny"]

var _mluvci := {}
var _obsluhy := {}
## Postava, kterou K2.rekni dočasně přidala do místnosti (mluví, ale ve scéně nestojí)
var _docasne: Array[PopochiuCharacter] = []


func _ready() -> void:
	var soubor := FileAccess.open(MLUVCI, FileAccess.READ)
	if soubor:
		var data = JSON.parse_string(soubor.get_as_text())
		if data is Dictionary:
			_mluvci = data
	if _mluvci.is_empty():
		push_warning("K2: chybí %s (spusť python3 hra/nastroje/mluvci.py)" % MLUVCI)
	for nazev in ["namesti2", "komise2", "kandidati", "predmety2", "napovedy2", "konec2"]:
		var cesta := "res://game/kapitola2/%s.gd" % nazev
		if ResourceLoader.exists(cesta):
			var uzel: Node = load(cesta).new()
			uzel.name = nazev
			add_child(uzel)
			_obsluhy[nazev] = uzel


#region Stav #######################################################################################
## Hraje se kapitola 2
func je() -> bool:
	return Globals.kapitola == 2


## Seznamy v příznacích jsou texty s pomlčkami ("vera-pepa"), aby je Popochiu uložil sám
func v(seznam: String, co: String) -> bool:
	return co in seznam.split("-", false)


func pridej(seznam: String, co: String) -> String:
	return seznam if v(seznam, co) else (co if seznam.is_empty() else seznam + "-" + co)


func uber(seznam: String, co: String) -> String:
	var casti := Array(seznam.split("-", false))
	casti.erase(co)
	return "-".join(casti)


func pocet(seznam: String) -> int:
	return seznam.split("-", false).size()


func ma(predmet: String) -> bool:
	return I.is_item_in_inventory(predmet)


func dej(predmet: String) -> void:
	if not ma(predmet):
		await I.get_item_instance(predmet).add()


func vezmi(predmet: String) -> void:
	if ma(predmet):
		await I.get_item_instance(predmet).remove()


## Kolikrát už zazněla střídaná replika [param nazev] (počítadla jsou v Globals.k2_citace)
func citac(nazev: String, pricist := 0) -> int:
	var slovnik := _slovnik(Globals.k2_citace)
	var hodnota := int(slovnik.get(nazev, "0"))
	if pricist != 0:
		slovnik[nazev] = str(hodnota + pricist)
		Globals.k2_citace = _text(slovnik)
	return hodnota


## Vybraní kandidáti (před potvrzením) nebo potvrzený tým, malými písmeny
func tym() -> Array:
	return Array(Globals.k2_kandidati.split("-", false))


func v_tymu(kdo: String) -> bool:
	return Globals.k2_tym_potvrzen and v(Globals.k2_kandidati, kdo)


## Potvrdí tým (R2.1): seznam a pokrytí (stavba = Věra, zkoušení = Pepa nebo Klára, podpis
## startu = Norbert)
func potvrd_tym() -> void:
	var vybrani: Array = []
	for k: String in KANDIDATI:
		if v(Globals.k2_kandidati, k):
			vybrani.append(k)
	Globals.k2_kandidati = "-".join(vybrani)
	Globals.c2_tym = Globals.k2_kandidati
	Globals.c2_tym_pokryti = int("vera" in vybrani) + int("pepa" in vybrani or "klara" in vybrani) \
		+ int("norbert" in vybrani)
	Globals.k2_tym_potvrzen = true


func _slovnik(text: String) -> Dictionary:
	var slovnik := {}
	for cast in text.split(",", false):
		var c := cast.split("=")
		slovnik[c[0]] = c[1] if c.size() > 1 else "1"
	return slovnik


func _text(slovnik: Dictionary) -> String:
	var casti: PackedStringArray = []
	for klic in slovnik:
		casti.append("%s=%s" % [klic, slovnik[klic]])
	return ",".join(casti)


#endregion

#region Řeč a rozhovory ############################################################################
## Řekne jednu nebo víc replik; mluvčího určí tabulka textů. Pembok se po sérii zase zavře.
func rekni(klice: Variant, dosad: Variant = null, mluvi := "") -> void:
	var seznam: Array = klice if klice is Array else [klice]
	for klic: String in seznam:
		# [param mluvi] přebije tabulku (námitku u tabule řekne Ruda, když Věra v týmu není)
		var kdo: String = mluvi if mluvi else _mluvci.get(klic, "Ruda")
		if kdo == "Ruda":
			await C.player.say(klic, dosad)
		elif kdo == "Pembok":
			await C.get_character("Pembok").rekni(klic, dosad)
		elif kdo == "Rozhlas":
			await C.get_character("Rozhlas").hlas(klic)
		else:
			var postava: PopochiuCharacter = C.get_character(POSTAVY.get(kdo, kdo))
			if postava.get_parent() == null:
				# Postava ve scéně nestojí: promluví „zpoza rohu“ vedle Rudy a zase zmizí
				R.current.add_character(postava)
				postava.position = C.player.position + Vector2(-90, 0)
				postava.visible = false
				_docasne.append(postava)
			await postava.say(klic, dosad)
	uklid()


## Schová Pemboka a postavy, které promluvily jen hlasem
func uklid() -> void:
	var kniha: PopochiuCharacter = C.get_character("Pembok")
	if kniha.has_method("uklid"):
		kniha.uklid()
	for postava in _docasne:
		if is_instance_valid(R.current) and postava.get_parent() == R.current.get_node("Characters"):
			R.current.remove_character(postava)
		postava.visible = true
	_docasne.clear()


## Střídá repliky ze seznamu; [param dokola] false = poslední se opakuje
func stridej(nazev: String, klice: Array, dokola := true) -> void:
	var i := citac(nazev, 1)
	await rekni(klice[i % klice.size()] if dokola else klice[mini(i, klice.size() - 1)])


## Rozhovor jako nabídka voleb. Volba je slovník: id, t (klíč textu volby), akce (funkce;
## když vrátí true, rozhovor skončí), kdy (funkce, volba se ukáže jen když platí), jednou
## (po vybrání zmizí), konec (rozloučení). Když zbude jen rozloučení, zazní [param vycerpano]
## a rozhovor se ani neotevře (prototyp: „vycerpano“).
func rozhovor(nazev: String, volby: Array, vycerpano := "") -> void:
	while true:
		var nabidka: Array = []
		for volba: Dictionary in volby:
			if volba.has("kdy") and not volba.kdy.call():
				continue
			if volba.get("jednou", false) and pouzita(nazev, volba.id):
				continue
			nabidka.append(volba)
		if not nabidka.any(func(x: Dictionary) -> bool: return not x.get("konec", false)):
			if vycerpano:
				await rekni(vycerpano)
			return
		var moznosti: Array = []
		for volba: Dictionary in nabidka:
			var moznost := PopochiuDialogOption.new()
			moznost.id = volba.id
			moznost.text = volba.t
			moznosti.append(moznost)
		var vybrana: PopochiuDialogOption = await D.show_inline_dialog(moznosti)
		var volba: Dictionary = {}
		for x: Dictionary in nabidka:
			if x.id == vybrana.id:
				volba = x
		if volba.is_empty():
			return
		oznac(nazev, volba.id)
		await C.player.say(volba.t)
		var skoncit := false
		if volba.has("akce"):
			skoncit = (await volba.akce.call()) == true
		if skoncit or volba.get("konec", false):
			return


func pouzita(nazev: String, id: String) -> bool:
	return ("%s.%s" % [nazev, id]) in Globals.k2_volby.split(",", false)


func oznac(nazev: String, id: String) -> void:
	if not pouzita(nazev, id):
		Globals.k2_volby += ("" if Globals.k2_volby.is_empty() else ",") + "%s.%s" % [nazev, id]


## Krabice od bot (P2.5): s krabicí v inventáři se podezřelá věc zapíše na lístek
func zapsat(listek: String) -> void:
	if ma("Krabice") and not v(Globals.k2_listky, listek) and not Globals.k2_m07_hotovo:
		await rekni(["ch2_krabice_zapisu", "ch2_listek_%s_zapsan" % listek])
		Globals.k2_listky = pridej(Globals.k2_listky, listek)


#endregion

#region Obsluha míst, postav a předmětů ############################################################
## Klepnutí na aktivní místo: "pouzit", "prohlednout", "predmet" (s předmětem), "hned" (dvojité
## klepnutí). Vrátí true, když ho obsluha místnosti vyřídila.
func misto(kde: PopochiuClickable, akce: String, predmet: PopochiuInventoryItem = null) -> bool:
	if not je():
		return false
	var obsluha := _obsluha_mistnosti()
	if obsluha == null or not obsluha.has_method("misto"):
		return false
	if akce == "hned":
		# Dvojité klepnutí: východ bez docházení, jinak jako obyčejné použití
		if kde.get_meta("vychod", false) and obsluha.has_method("vychod"):
			return await obsluha.vychod(kde.script_name)
		akce = "pouzit"
	if akce == "prohlednout":
		await C.player.face_clicked()
	else:
		await C.player.walk_to_clicked()
		await C.player.face_clicked()
	if (await obsluha.misto(kde.script_name, akce, predmet)) == true:
		return true
	# Místa nových místností si výchozí reakci řeknou sama (misto.gd). Místa z kapitoly 1 by
	# jinak spustila chování kapitoly 1, proto výchozí reakce zazní tady; jen prohlédnutí míst,
	# která kapitola 2 nezměnila (vývěska, zastávka, cedule Komise), zůstává původní.
	if obsluha == R.current:
		return false
	if akce == "prohlednout" and kde.script_name in PUVODNI:
		return false
	E.command_fallback()
	return true


## Klepnutí na postavu; kandidáti mají vlastní obsluhu, ostatní řeší místnost
func postava(kdo: PopochiuCharacter, akce: String, predmet: PopochiuInventoryItem = null) -> bool:
	if not je():
		return false
	var obsluha: Node = null
	if kdo.script_name.to_lower() in KANDIDATI:
		obsluha = _obsluhy.get("kandidati")
	else:
		obsluha = _obsluha_mistnosti()
	if obsluha == null or not obsluha.has_method("postava"):
		return false
	if akce == "prohlednout":
		await C.player.face_clicked()
	else:
		await C.player.walk_to_clicked()
		await C.player.face_clicked()
	if (await obsluha.postava(kdo.script_name, akce, predmet)) == true:
		return true
	# Postavy z kapitoly 1 by jinak spustily rozhovor kapitoly 1
	if kdo.script_name in STARE_POSTAVY:
		E.command_fallback()
		return true
	return false


## Klepnutí na předmět v inventáři a kombinace dvou předmětů
func predmet(co: PopochiuInventoryItem, akce: String, druhy: PopochiuInventoryItem = null) -> bool:
	if not je() or not _obsluhy.has("predmety2"):
		return false
	return (await _obsluhy.predmety2.predmet(co.script_name, akce, druhy.script_name if druhy else "")) == true


## Obsluha pojmenovaná podle souboru v game/kapitola2 (namesti2, komise2, kandidati, konec2…)
func obsluha(nazev: String) -> Node:
	return _obsluhy.get(nazev)


func _obsluha_mistnosti() -> Node:
	if not is_instance_valid(R.current):
		return null
	if R.current.has_method("misto"):
		return R.current
	return _obsluhy.get(R.current.script_name.to_lower() + "2")


## Postaví postavu do současné místnosti na [param kde], nebo ji z ní odebere ([param ano] false).
## Volá se z _on_room_entered: kdo ve scéně stojí, záleží na stavu kapitoly.
func obsad(kdo: String, kde := Vector2.ZERO, ano := true, mistnost: PopochiuRoom = null) -> void:
	var m: PopochiuRoom = mistnost if mistnost else R.current
	var p: PopochiuCharacter = C.get_character(kdo)
	var je_tu: bool = p.get_parent() == m.get_node("Characters")
	if ano:
		if not je_tu:
			if p.get_parent():
				p.get_parent().remove_child(p)
			m.add_character(p)
		p.position = kde
		p.visible = true
		# nové postavy kapitoly 2 v hospodě sedí (kdo má sedící obrázek), jinde stojí
		if p.has_method("nastav_pozu"):
			p.nastav_pozu("sedi" if m.script_name == "Hospoda" else "stoji")
	elif je_tu:
		m.remove_character(p)


## Vrátný na staveništi nosí přilbu jeřábníka: jiný stojící obrázek a fáze úst (obličej je stejný,
## tools/grafika/postavy_kap2.py vratny). Při odchodu ze staveniště se vrací ke své čepici.
func vratny_jerabnik(ano: bool) -> void:
	var v: PopochiuCharacter = C.get_character("Vratny")
	var sada := "vratny_jerabnik" if ano else "vratny"
	var textura: Texture2D = load("res://grafika/postavy/%s_stoji/%s_stoji.png" % [sada, sada])
	if v.has_meta("usta_stoji") and v.get_meta("usta_stoji") == textura:
		return
	var stare = v.get("_usta")
	if is_instance_valid(stare):
		stare.free()
	(v.get_node("Sprite2D") as Sprite2D).texture = textura
	v.set_meta("usta_stoji", textura)
	v.set("_usta", Usta.pripoj(v, null, sada))


## Bářiny reakce na předměty (hangár i Mlžná pláň); vrátí true, když zareagovala
func bara_predmet(p: String) -> bool:
	if p == "Krabice":
		await rekni(["ch2_bara_krabice_1", "ch2_bara_krabice_2"])
		return true
	if p == "Formular":
		await _obsluhy.kandidati.podpis("bara")
		return true
	var reakce := {"Obalka": "ch2_bara_obalka", "Kava": "ch2_bara_kava", "KavovePero": "ch2_bara_pero",
		"Odhad": "ch2_bara_odhad", "PlanCesty": "ch2_bara_plan", "Buchta": "ch2_bara_buchta"}
	if reakce.has(p):
		await rekni(reakce[p])
		return true
	return false


## Předseda je v Komisi vidět od pasu nahoru za stolem (výřez obrázku, D92); v hangáru stojí celý.
## Postava je ve hře jen jedna, proto se podoba nastavuje při vstupu do obou místností.
func predseda_stoji(cely: bool) -> void:
	var p: PopochiuCharacter = C.get_character("Predseda")
	var obrazek: Sprite2D = p.get_node("Sprite2D")
	obrazek.region_enabled = not cely
	obrazek.offset = Vector2(0, -210) if cely else Vector2(0, -306.5)
	var obrys := PackedVector2Array([Vector2(-45, -302), Vector2(45, -302), Vector2(45, 0 if cely else -139),
		Vector2(-45, 0 if cely else -139)])
	p.interaction_polygon = obrys
	(p.get_node("InteractionPolygon") as CollisionPolygon2D).polygon = obrys
	p.walk_to_point = Vector2(-110, 30) if cely else Vector2(-85, 274)


## Ukáže nebo schová kulisu a aktivní místo (když v místnosti jsou). [param mistnost] je potřeba
## z _on_room_entered, kde R.current ještě může být předchozí místnost.
func ukaz_kulisu(nazev: String, ano: bool, mistnost: PopochiuRoom = null) -> void:
	var kde: PopochiuRoom = mistnost if mistnost else R.current
	var kulisa: PopochiuProp = kde.get_prop(nazev)
	if kulisa:
		kulisa.visible = ano


func ukaz_misto(nazev: String, ano: bool, mistnost: PopochiuRoom = null) -> void:
	var kde: PopochiuRoom = mistnost if mistnost else R.current
	var m: PopochiuHotspot = kde.get_hotspot(nazev)
	if m:
		m.visible = ano
		m.clickable = ano


#endregion

#region Začátek kapitoly ###########################################################################
## Začne kapitolu 2. Bez [param predvolba] pokračuje ze stavu dohrané kapitoly 1; "dobra" nebo
## "spatna" nastaví výsledek kapitoly 1 podle průchodu (ladění, průchody). [param bez_uvodu]
## přeskočí úvodní scénu (ladění).
func zacni(predvolba := "", bez_uvodu := false) -> void:
	if PREDVOLBY.has(predvolba):
		for nazev: String in PREDVOLBY[predvolba].priznaky:
			Globals.set(nazev, PREDVOLBY[predvolba].priznaky[nazev])
	Globals.kapitola = 2
	Globals.dny = 27
	Globals.k2_uvod = bez_uvodu
	var ruda: PopochiuCharacter = C.get_character("Ruda")
	if C.player != ruda:
		C.player = ruda
	# Inventář: zůstane Pembok, káva, pero nebo propiska a klíč od hangáru. Mění se potichu
	# (bez animace lišty), jako při načítání hry.
	var ponechat: Array = NESE.duplicate()
	if PREDVOLBY.has(predvolba):
		ponechat = PREDVOLBY[predvolba].predmety
	I.set_active_item(null)
	I.is_restoring = true
	for cesta: String in PopochiuResources.get_section("inventory_items"):
		var nazev: String = load(cesta).script_name
		if ma(nazev) and not nazev in ponechat:
			await I.get_item_instance(nazev).remove()
	for nazev: String in ["Pembok", "Kava", "Klic"] if not PREDVOLBY.has(predvolba) else ponechat:
		if not ma(nazev):
			await I.get_item_instance(nazev).add()
	I.is_restoring = false
	R.Namesti.state.vecer = false
	R.Namesti.state.pembok_otevren = true
	R.Namesti.state.vybava_dana = true
	R.goto_room("Namesti")


#endregion


#region Uložený začátek kapitoly ###################################################################
## Pozice, kam se sám uloží začátek kapitoly 2 (mimo čtyři pozice hráče); hlavní menu z ní
## nabízí „Kapitola 2“ se stavem dohrané kapitoly 1
const POZICE_ZACATKU := 9


## Uloží hru po úvodu kapitoly 2. Ladicí běhy a průchody (hra spuštěná s parametry) neukládají.
func uloz_zacatek() -> void:
	if OS.get_cmdline_user_args().is_empty():
		E.save_game(POZICE_ZACATKU, tr("ch2_ui_kapitola"))


#endregion

#region Pomůcky rozhovorů ##########################################################################
## Rozhovor s uvítáním: poprvé zazní [param poprve], potom případně [param znovu]; vyčerpaný
## rozhovor (zbylo jen rozloučení) řekne jen [param vycerpano].
func rozhovor_s(nazev: String, poprve: Variant, volby: Array, vycerpano := "", znovu: Variant = null) -> void:
	if not pouzita(nazev, "_uvod"):
		oznac(nazev, "_uvod")
		await rekni(poprve)
	elif znovu != null:
		await rekni(znovu)
	await rozhovor(nazev, volby, vycerpano)


#endregion
