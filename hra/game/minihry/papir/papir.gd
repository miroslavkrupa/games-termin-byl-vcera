# Jeden papír o Arše (M01, P1.11; úprava D99): překryvné okno s pěti kolonkami (proč, do kdy, jak
# poznáme úspěch, co na Archu nepatří, kdo rozhoduje) a útržky toho, co Ruda v kapitole slyšel
# nebo si sám načrtl.
# Útržky se nabízejí podle stavu hry (zadání, podpis, Bářina kritéria, nesmysly Pana Změny
# a Předsedy, „co nepatří“ od Báry) a k nim tři Rudovy vlastní formulace, které vypadají, že se
# hodí do víc kolonek. Okno předem nic neodmítá: do každé kolonky jde dát cokoli.
# Zkouška čtenáři: tlačítkem „Dát přečíst“ si Ruda představí, jak by papír četli tři lidé, kteří
# v něm hledají díru. Pan Změna čte „proč“ a „co nepatří“, starosta „do kdy“ a „kdo rozhoduje“,
# Bára „jak poznáme, že se to povedlo“. Vágní útržek čtenář zneužije po svém (hlasem, okno
# zůstává otevřené), útržek z jiné kolonky Ruda pozná sám („odpověď na jinou otázku“), kolonku
# bez díry čtenář nerad pochválí. Kolonky s dírou zůstanou označené a dají se přepsat.
# Papír jde dát přečíst třikrát; je-li bez díry, odevzdá se sám, po třetím čtení taky, a od
# prvního čtení ho jde odevzdat tlačítkem, jak je.
# Kvalita = kolik ze tří klíčových kolonek má dobrý útržek (c1_charter_kvalita), Bářin útržek
# v „co nepatří“ nastaví c1_mimo_rozsah. Zadání a podpis se spotřebují, vznikne předmět Papir.
# Rozpracované přiřazení a počet čtení zůstávají ve stavu Komise.
# Ovládání klepnutím (myš i prst): klepnutí na útržek ho vybere, klepnutí do kolonky ho tam dá,
# klepnutí na útržek v kolonce ho vrátí (v zásobníku zůstává vybledlý, tlačítka se nepřeskupují).
# Vytváří se celé v kódu (bez scény).
extends CanvasLayer

signal zavreno
## Další věta čtení (uplynula její doba, nebo ji hráč odklepl)
signal _dal

const KOLONKY := ["cil", "termin", "kriteria", "mimo", "kdo"]
## Tři klíčové kolonky, které určují kvalitu papíru
const KLICOVE := ["cil", "termin", "kriteria"]
## Kdo čte kterou kolonku (v tomhle pořadí)
const CTENARI := [
	{id = "zmena", jmeno = "postava_pan_zmena", kolonky = ["cil", "mimo"]},
	{id = "starosta", jmeno = "postava_starosta", kolonky = ["termin", "kdo"]},
	{id = "bara", jmeno = "postava_bara", kolonky = ["kriteria"]},
]
## Kolikrát jde papír dát přečíst; po posledním čtení se odevzdá, jak je
const NEJVIC_CTENI := 3
## Pořadí útržků v zásobníku: promíchané, aby vedle sebe neležely dva do stejné kolonky
const PORADI := ["vsichni", "termin_nesmysl", "kriteria", "ridim", "cil", "mimo_nesmysl", "kdo",
	"patek", "kriteria_nesmysl", "mimo", "cil_nesmysl", "termin", "kdo_nesmysl"]

# Paleta stylové bible: okr, rez, vybledlá petrolejová, tmavě hnědé obrysy, žlutý akcent
const Styl := preload("res://game/obrazovky/styl.gd")
const BARVA_PAPIR := Color("f3e4c2")
const BARVA_LISTEK := Color("fbf3dc")
const BARVA_POLE := Color("eddcb4")
const BARVA_OBRYS := Color("4a2e14")
const BARVA_TEXT := Color("3a2614")
const BARVA_VYBER := Color("e9b52a")
const BARVA_REZ := Color("c9743a")
const BARVA_PETROLEJ := Color("3f7d76")
## Barva linky kolonky, ve které čtenář našel díru (násobí hnědou linku), a inkoust útržku
const BARVA_DIRA := Color(2.6, 0.9, 0.5)
const BARVA_INKOUST := Color("2b3f7a")
## Šířka kolonky (tečkované linky); je pevná, aby se řádky listiny při vyplňování neposouvaly
const SIRKA_KOLONKY := 560.0

## Útržky dostupné v této hře: id → {kolonka, dobry, slabe, klic}
var utrzky := {}
var _vybrany := ""
var _okno: Control
## Kontejnery kolonek (id kolonky → HBoxContainer, kam se útržek přesune) a zásobník
var _pole: Dictionary = {}
var _zasobnik: HFlowContainer
var _tlacitka: Dictionary = {}
## Značky u kolonek (kdo v nich našel díru) a díry z posledního čtení: id kolonky → klíč jména
var _znacky: Dictionary = {}
var _diry: Dictionary = {}
## Pruh, kde se ukazuje, co čtenář říká
var _rec: Label
var _tl_precist: Button
## Kolikrát už se četlo (text vlevo od tlačítek)
var _pocet: Label
var _tl_hotovo: Button
## Právě se čte (nebo se papír odevzdává): útržky nejdou přesouvat
var _cte := false
var _zeton := 0


func _init() -> void:
	layer = 12


func _ready() -> void:
	utrzky = dostupne_utrzky()
	# Přiřazení, která už nedávají smysl (útržek zmizel), se zahodí
	var prirazeni: Dictionary = R.Komise.state.m01_prirazeni
	for kolonka in prirazeni.keys():
		if not utrzky.has(prirazeni[kolonka]):
			prirazeni.erase(kolonka)
	_postav()
	_prekresli()


#region Public #####################################################################################
## Ukáže okno a počká, až ho hráč zavře nebo papír odevzdá
func spust() -> void:
	G.block()
	await zavreno
	G.unblock()
	queue_free()


## Útržky podle stavu hry: [id, domovská kolonka, dobrý?, kolonky, kde je slabý, dostupný?].
## Dobrý útržek platí jen ve své kolonce, slabý (vágní, nezměřitelný, přehnaný) kolonku vyplní,
## ale čtenář v něm najde díru; kdekoli jinde je útržek odpověď na jinou otázku.
static func dostupne_utrzky() -> Dictionary:
	var namesti = R.Namesti.state
	var komise = R.Komise.state
	var seznam := [
		["cil", "cil", true, [], I.is_item_in_inventory("Zadani")],
		["cil_nesmysl", "cil", false, ["cil"], namesti.slysel_zmena_archa],
		["termin", "termin", true, [], I.is_item_in_inventory("Podpis")],
		["termin_nesmysl", "termin", false, ["termin"], komise.utrzek_termin_nesmysl],
		["kriteria", "kriteria", true, [], Globals.c1_bara_kriteria],
		["kriteria_nesmysl", "kriteria", false, ["kriteria"], namesti.slysel_zmena_archa],
		["mimo", "mimo", true, [], namesti.utrzek_mimo],
		["mimo_nesmysl", "mimo", false, ["mimo"], true],
		["kdo", "kdo", true, [], I.is_item_in_inventory("Podpis")],
		["kdo_nesmysl", "kdo", false, ["kdo"], komise.utrzek_kdo_nesmysl],
		# Rudovy vlastní formulace: znějí dobře a hodí se skoro všude, proto nikde pořádně
		["vsichni", "cil", false, ["cil", "termin", "kriteria"], true],
		["ridim", "kdo", false, ["cil", "kdo"], true],
		["patek", "termin", false, ["termin"], I.is_item_in_inventory("Podpis")],
	]
	var vysledek := {}
	for u in seznam:
		if u[4]:
			vysledek[u[0]] = {kolonka = u[1], dobry = u[2], slabe = u[3],
				klic = "ch1_m01_utrzek_%s" % u[0]}
	return vysledek


#endregion

func _exit_tree() -> void:
	Styl.sada = ""


#region Private ####################################################################################
func _postav() -> void:
	Styl.sada = "papir"
	var koren := Control.new()
	koren.set_anchors_preset(Control.PRESET_FULL_RECT)
	koren.theme = load("res://game/gui/resources/gui_theme.tres")
	add_child(koren)

	# Ztmavení scény; pohltí klepnutí, aby se nedostala k aktivním místům pod oknem
	var stin := ColorRect.new()
	stin.color = Color(0, 0, 0, 0.55)
	stin.set_anchors_preset(Control.PRESET_FULL_RECT)
	stin.mouse_filter = Control.MOUSE_FILTER_STOP
	koren.add_child(stin)

	var stred := CenterContainer.new()
	stred.set_anchors_preset(Control.PRESET_FULL_RECT)
	stred.mouse_filter = Control.MOUSE_FILTER_IGNORE
	koren.add_child(stred)
	# Papír je listina (D104): pergamen s erbem Archy, razítkem a pečetí. Na ní jsou jen kolonky
	# a hlas čtenáře; útržky a tlačítka leží pod ní na stole.
	var cele := VBoxContainer.new()
	cele.add_theme_constant_override("separation", 8)
	cele.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stred.add_child(cele)
	_okno = PanelContainer.new()
	_okno.add_theme_stylebox_override("panel", Styl.podklad("papir"))
	_okno.custom_minimum_size = Vector2(Styl.sirka_podkladu("papir"), 0)
	cele.add_child(_okno)

	var sloupec := VBoxContainer.new()
	sloupec.add_theme_constant_override("separation", 6)
	_okno.add_child(sloupec)

	# Erb je v levém horním rohu listiny, nadpis proto začíná hned nahoře
	sloupec.add_child(_popisek(tr("ch1_m01_nazev"), 42, HORIZONTAL_ALIGNMENT_CENTER))
	sloupec.add_child(_popisek(tr("ch1_m01_navod"), 24, HORIZONTAL_ALIGNMENT_CENTER))

	# Kolonky papíru: název vlevo, místo pro útržek uprostřed, vpravo značka čtenáře
	for id in KOLONKY:
		# Řádky jsou užší než listina: dole po stranách je razítko a pečeť
		var radek := HBoxContainer.new()
		radek.add_theme_constant_override("separation", 10)
		radek.alignment = BoxContainer.ALIGNMENT_CENTER
		sloupec.add_child(radek)
		var nazev := _popisek(tr("ch1_m01_kolonka_%s" % id), 27, HORIZONTAL_ALIGNMENT_RIGHT)
		nazev.size_flags_horizontal = Control.SIZE_FILL
		nazev.custom_minimum_size = Vector2(340, 0)
		nazev.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		radek.add_child(nazev)
		var pole := PanelContainer.new()
		pole.custom_minimum_size = Vector2(SIRKA_KOLONKY, 66)
		pole.mouse_filter = Control.MOUSE_FILTER_STOP
		pole.gui_input.connect(_vstup_pole.bind(id))
		radek.add_child(pole)
		var obsah := HBoxContainer.new()
		obsah.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pole.add_child(obsah)
		_pole[id] = obsah
		var znacka := _popisek("", 22, HORIZONTAL_ALIGNMENT_LEFT)
		znacka.size_flags_horizontal = Control.SIZE_FILL
		znacka.custom_minimum_size = Vector2(150, 0)
		znacka.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		znacka.add_theme_color_override("font_color", BARVA_REZ.darkened(0.3))
		radek.add_child(znacka)
		_znacky[id] = znacka

	# Co čtenář říká; klepnutí větu přeskočí
	var rec_okraj := MarginContainer.new()
	rec_okraj.add_theme_constant_override("margin_left", 160)
	rec_okraj.add_theme_constant_override("margin_right", 160)
	sloupec.add_child(rec_okraj)
	var rec_ram := PanelContainer.new()
	rec_ram.custom_minimum_size = Vector2(0, 74)
	# Hlas čtenáře se píše přímo na listinu (bez podkladu, takže prázdný není vidět)
	rec_ram.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	rec_ram.mouse_filter = Control.MOUSE_FILTER_STOP
	rec_ram.gui_input.connect(_vstup_rec)
	rec_okraj.add_child(rec_ram)
	_rec = _popisek("", 25, HORIZONTAL_ALIGNMENT_CENTER)
	_rec.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_rec.add_theme_color_override("font_color", BARVA_PETROLEJ.darkened(0.25))
	_rec.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rec_ram.add_child(_rec)

	# Zásobník útržků (dole); klepnutí do něj vrátí vybraný útržek z kolonky
	var zasobnik_ram := PanelContainer.new()
	zasobnik_ram.custom_minimum_size = Vector2(0, 112)
	# vnitřní okraj širší než malovaný rámeček, aby útržky nepřesahovaly přes jeho hranu
	zasobnik_ram.add_theme_stylebox_override("panel", Styl.malovany("pole", Vector2(20, 16)))
	zasobnik_ram.mouse_filter = Control.MOUSE_FILTER_STOP
	zasobnik_ram.gui_input.connect(_vstup_pole.bind(""))
	cele.add_child(zasobnik_ram)
	_zasobnik = HFlowContainer.new()
	_zasobnik.add_theme_constant_override("h_separation", 8)
	_zasobnik.add_theme_constant_override("v_separation", 6)
	_zasobnik.mouse_filter = Control.MOUSE_FILTER_IGNORE
	zasobnik_ram.add_child(_zasobnik)

	for id in PORADI:
		if not utrzky.has(id):
			continue
		var b := Button.new()
		b.custom_minimum_size = Vector2(0, 50)
		b.add_theme_font_size_override("font_size", 22)
		b.text = tr(utrzky[id].klic)
		b.pressed.connect(_na_utrzek.bind(id))
		_tlacitka[id] = b
		_zasobnik.add_child(b)

	var tlacitka := HBoxContainer.new()
	tlacitka.add_theme_constant_override("separation", 16)
	tlacitka.alignment = BoxContainer.ALIGNMENT_CENTER
	cele.add_child(tlacitka)
	_pocet = _popisek("", 26, HORIZONTAL_ALIGNMENT_LEFT)
	_pocet.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_pocet.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_pocet.autowrap_mode = TextServer.AUTOWRAP_OFF
	_pocet.add_theme_color_override("font_color", BARVA_LISTEK)
	tlacitka.add_child(_pocet)
	tlacitka.add_child(_tlacitko(tr("ui_zavrit"), BARVA_REZ, _zavrit))
	_tl_hotovo = _tlacitko(tr("ui_m01_hotovo"), BARVA_REZ, _odevzdat)
	tlacitka.add_child(_tl_hotovo)
	_tl_precist = _tlacitko(tr("ui_m01_precist"), BARVA_PETROLEJ, _precist)
	tlacitka.add_child(_tl_precist)


## Ukáže útržky v kolonkách podle stavu Komise a zvýrazní vybraný. Zásobník se nepřeskupuje:
## použitý útržek v něm zůstane vybledlý, aby tlačítka nelétala (myš i prst míří najisto).
func _prekresli() -> void:
	var stav = R.Komise.state
	var prirazeni: Dictionary = stav.m01_prirazeni
	for kolonka in KOLONKY:
		var obsah: HBoxContainer = _pole[kolonka]
		for dite in obsah.get_children():
			obsah.remove_child(dite)
			dite.queue_free()
		if prirazeni.has(kolonka):
			var id: String = prirazeni[kolonka]
			# Útržek v kolonce je text napsaný inkoustem na lince (klepnutí ho vrátí)
			var v := Button.new()
			v.flat = true
			v.custom_minimum_size = Vector2(0, 44)
			v.alignment = HORIZONTAL_ALIGNMENT_LEFT
			v.text = tr(utrzky[id].klic)
			# Kolonka má pevnou šířku, aby řádek při dlouhém útržku neuskočil: dlouhý text se
			# napíše menším písmem, a kdyby se nevešel ani tak, zkrátí se třemi tečkami
			var velikost := 26
			var rez: Font = _okno.get_theme_default_font()
			while velikost > 19 and rez.get_string_size(v.text, HORIZONTAL_ALIGNMENT_LEFT, -1, velikost).x > SIRKA_KOLONKY - 24:
				velikost -= 1
			v.add_theme_font_size_override("font_size", velikost)
			v.clip_text = true
			v.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			v.pressed.connect(_vratit.bind(kolonka))
			for podklad in ["normal", "hover", "pressed", "focus"]:
				v.add_theme_stylebox_override(podklad, StyleBoxEmpty.new())
			for pismo in ["font_color", "font_pressed_color", "font_focus_color"]:
				v.add_theme_color_override(pismo, BARVA_INKOUST)
			v.add_theme_color_override("font_hover_color", BARVA_REZ.darkened(0.2))
			obsah.add_child(v)
		# Kolonka je tečkovaná linka jako v papírovém formuláři; s dírou zčervená
		var dira: bool = _diry.has(kolonka)
		(obsah.get_parent() as PanelContainer).add_theme_stylebox_override("panel",
			Styl.linka(BARVA_DIRA if dira else Color.WHITE))
		_znacky[kolonka].text = ("✎ " + tr(_diry[kolonka])) if dira else ""
	for id in utrzky:
		var b: Button = _tlacitka[id]
		var pouzity: bool = prirazeni.values().has(id)
		b.disabled = pouzity
		_obarvi(b, id == _vybrany, pouzity)
	# Odevzdat, jak je, jde až po prvním čtení; číst jde, dokud zbývá pokus
	_tl_hotovo.visible = stav.m01_cteni > 0 and not _cte
	_tl_precist.visible = not _cte
	_pocet.text = tr("ch1_m01_cteni_pocet") % [stav.m01_cteni, NEJVIC_CTENI]


## Vzhled útržku: lístek s hnědým obrysem, vybraný žlutě, použitý vybledlý
func _obarvi(b: Button, vybrany: bool, pouzity: bool) -> void:
	for stav in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(stav, _ramecek(
			BARVA_PAPIR.darkened(0.08) if stav == "disabled" else (BARVA_LISTEK.lightened(0.3) if stav == "hover" else BARVA_LISTEK),
			BARVA_VYBER if vybrany else BARVA_OBRYS, 6 if vybrany else 3, 10))
	for stav in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(stav, BARVA_TEXT)
	b.add_theme_color_override("font_disabled_color", BARVA_TEXT.lightened(0.55) if pouzity else BARVA_TEXT)


## Klepnutí na útržek v zásobníku: vybere ho, nebo výběr zruší
func _na_utrzek(id: String) -> void:
	if _cte:
		return
	_vybrany = "" if _vybrany == id else id
	_prekresli()


## Klepnutí na útržek v kolonce: vrátí ho do zásobníku
func _vratit(kolonka: String) -> void:
	if _cte:
		return
	R.Komise.state.m01_prirazeni.erase(kolonka)
	_diry.erase(kolonka)
	_vybrany = ""
	_prekresli()


## Klepnutí do kolonky (id) nebo do zásobníku (""): dá tam vybraný útržek. Nic se nekontroluje,
## co kam patří, ukáže až čtení.
func _vstup_pole(udalost: InputEvent, kolonka: String) -> void:
	var klepnuti: bool = (udalost is InputEventMouseButton and udalost.pressed
		and udalost.button_index == MOUSE_BUTTON_LEFT) or (udalost is InputEventScreenTouch and udalost.pressed)
	if not klepnuti or _vybrany.is_empty() or _cte:
		return
	var id := _vybrany
	_vybrany = ""
	if not kolonka.is_empty():
		R.Komise.state.m01_prirazeni[kolonka] = id
		_diry.erase(kolonka)
		_rec.text = ""
	_prekresli()


## Jak útržek obstojí v kolonce: 2 = dobrý, 1 = slabý (čtenář v něm najde díru),
## 0 = odpověď na jinou otázku
func _hodnota(id: String, kolonka: String) -> int:
	var u: Dictionary = utrzky[id]
	if u.dobry and u.kolonka == kolonka:
		return 2
	return 1 if kolonka in u.slabe else 0


func _prazdna_kolonka() -> bool:
	for kolonka in KOLONKY:
		if not R.Komise.state.m01_prirazeni.has(kolonka):
			return true
	return false


## Zkouška čtenáři: každý projde své kolonky a v každé slabé najde díru
func _precist() -> void:
	if _cte:
		return
	if _prazdna_kolonka():
		_rec.text = tr("ch1_m01_neuplny")
		return
	var stav = R.Komise.state
	var prirazeni: Dictionary = stav.m01_prirazeni
	_cte = true
	_vybrany = ""
	_diry.clear()
	stav.m01_cteni += 1
	_prekresli()
	if stav.m01_cteni == 1:
		await _rekni("postava_ruda", "ch1_m01_cteni_uvod")
	for ctenar in CTENARI:
		var nasel := false
		for kolonka in ctenar.kolonky:
			var id: String = prirazeni[kolonka]
			var hodnota := _hodnota(id, kolonka)
			if hodnota == 2:
				continue
			nasel = true
			_diry[kolonka] = ctenar.jmeno
			_prekresli()
			Zvuk.efekt("spatne")
			if hodnota == 1:
				await _rekni(ctenar.jmeno, "ch1_m01_cte_%s_%s" % [id, kolonka])
			else:
				await _rekni("postava_ruda", "ch1_m01_reakce_spatna_kolonka")
		if not nasel:
			await _rekni(ctenar.jmeno, "ch1_m01_cte_%s_ok" % ctenar.id)
	if _diry.is_empty():
		await _dokonci()
		return
	if stav.m01_cteni >= NEJVIC_CTENI:
		await _rekni("postava_ruda", "ch1_m01_cteni_dost")
		await _dokonci()
		return
	await _rekni("postava_ruda", "ch1_m01_cteni_oprav")
	_cte = false
	_prekresli()


## Věta do pruhu řeči a hlasem; počká, až dozní, nebo ji hráč odklepne
func _rekni(jmeno: String, klic: String) -> void:
	_rec.text = "%s: %s" % [tr(jmeno), tr(klic)]
	var doba: float = Zvuk.rekni(klic)
	_zeton += 1
	var zeton := _zeton
	get_tree().create_timer(doba).timeout.connect(func() -> void:
		if zeton == _zeton:
			_dal.emit())
	await _dal


## Klepnutí do pruhu řeči během čtení: další věta hned
func _vstup_rec(udalost: InputEvent) -> void:
	var klepnuti: bool = (udalost is InputEventMouseButton and udalost.pressed
		and udalost.button_index == MOUSE_BUTTON_LEFT) or (udalost is InputEventScreenTouch and udalost.pressed)
	if klepnuti and _cte:
		_zeton += 1
		Zvuk.umlc()
		_dal.emit()


## Odevzdat papír, jak je (jde až po prvním čtení)
func _odevzdat() -> void:
	if _cte:
		return
	if _prazdna_kolonka():
		_rec.text = tr("ch1_m01_neuplny")
		return
	await _dokonci()


## Papír je hotový: kvalita podle klíčových kolonek, zadání a podpis se spotřebují
func _dokonci() -> void:
	_cte = true
	Zvuk.umlc()
	var prirazeni: Dictionary = R.Komise.state.m01_prirazeni
	visible = false
	if not Globals.c1_bara_kriteria:
		await I.Pembok.rada("ch1_m01_pembok_kriteria")
	var kvalita := 0
	for kolonka in KLICOVE:
		if prirazeni.get(kolonka, "") == kolonka:
			kvalita += 1
	Globals.c1_charter_kvalita = kvalita
	Globals.c1_mimo_rozsah = prirazeni.get("mimo", "") == "mimo"
	Zvuk.efekt("spravne")
	await C.player.say("ch1_m01_hotovo" if kvalita == 3 else "ch1_m01_hotovo_slabe")
	await I.Zadani.remove()
	await I.Podpis.remove()
	await I.Papir.add()
	zavreno.emit()


func _zavrit() -> void:
	if _cte:
		return
	Zvuk.umlc()
	zavreno.emit()


func _popisek(text: String, velikost: int, zarovnani: HorizontalAlignment) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", velikost)
	l.add_theme_color_override("font_color", BARVA_TEXT)
	l.horizontal_alignment = zarovnani
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


func _ramecek(vypln: Color, obrys: Color, sirka: int, zaobleni: int) -> StyleBox:
	# Malované podklady společné pro minihry a obrazovky (D89)
	return Styl.podle_barvy(vypln, obrys, sirka, zaobleni)


func _tlacitko(text: String, barva: Color, akce: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 66)
	b.add_theme_font_size_override("font_size", 30)
	b.add_theme_stylebox_override("normal", _ramecek(barva, BARVA_OBRYS, 4, 14))
	b.add_theme_stylebox_override("hover", _ramecek(barva.lightened(0.15), BARVA_OBRYS, 4, 14))
	b.add_theme_stylebox_override("pressed", _ramecek(barva.darkened(0.15), BARVA_OBRYS, 4, 14))
	b.add_theme_stylebox_override("focus", _ramecek(barva, BARVA_OBRYS, 4, 14))
	for stav in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(stav, Color.WHITE)
	b.pressed.connect(akce)
	return b


#endregion
