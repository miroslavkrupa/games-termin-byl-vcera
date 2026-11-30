# Rozdělení Archy (R2.2, P2.4): tabule s magnety v hangáru. Tři cesty (K4):
# - „Nechat, jak to je“: všech osm částí zůstane v Rudově sloupci (c2_rozdeleni = gantt),
# - „Vzít Frameworkovu krabici“: krabice přikryje celou tabuli (krabice),
# - „Rozdělit část po části“: magnety se sundají doprostřed a hráč dá každý do Rudova, nebo
#   Bářina sloupce (povaha). Běžná část ve špatném sloupci dostane při potvrzení námitku a vrátí
#   se doprostřed; výjimky (bezpečnostní systém, interiér) projdou bez námitky kamkoli a právě
#   na nich je volba (c2_vyjimky = bezpečnostní systém u Rudy + interiér u Báry).
# Nesmysly od starosty (fontána, bazén, terasa; jen po „slibu všeho“ bez dobré kolonky „co na
# Archu nepatří“) se musí sundat pryč z tabule. Rozpracované rozmístění zůstává v Globals.k2_tabule.
# Pravidla podle prototypu (prototyp/kapitola2.js, minihra tabule). Vrací true po potvrzení.
extends "res://game/kapitola2/okno.gd"

const CASTI := ["rampa", "trup", "pohon", "bezpecnost", "rizeni", "aplikace", "nastup", "interier"]
const NESMYSLY := ["fontana", "bazen", "terasa"]
## Kam patří běžné části; výjimky tu nejsou
const BEZNE := {"rampa": "ruda", "trup": "ruda", "pohon": "ruda", "rizeni": "bara",
	"aplikace": "bara", "nastup": "bara"}

## Magnety na tabuli a kde jsou: "ruda", "bara", "stred", "pryc"
var _magnety: Array[String] = []
var _kde := {}
var _vybrany := ""
## Hráč zvolil „rozdělit část po části“ (magnety jsou sundané)
var _rozdeluje := false
var _pole := {}
var _tl_rozdelit: Button
var _tl_potvrdit: Button


## Barvy lepicích lístků (násobí světlý lístek) a odstín vybraného
const BARVY_MAGNETU := [Color("ffe873"), Color("ffb2c4"), Color("b4e6a0"), Color("a4d8f2"), Color("ffc48a")]
const ODSTIN_VYBRANEHO := Color(1.0, 0.62, 0.2)


func _init() -> void:
	super()
	nazev = "ch2_tabule_nazev"
	navod = "ch2_tabule_navod"
	podklad = "tabule"
	navod_okraj = 400.0
	_magnety.assign(CASTI)
	if Globals.c1_slib_vseho >= 3 and not Globals.c1_mimo_rozsah:
		_magnety.append_array(NESMYSLY)
	for m in _magnety:
		_kde[m] = "ruda"
	# Rozpracované rozmístění z minula
	for cast: String in Globals.k2_tabule.split(",", false):
		var c := cast.split("=")
		if c.size() == 2 and _kde.has(c[0]):
			_kde[c[0]] = c[1]
			_rozdeluje = true


func _obsah() -> void:
	var sloupce := HBoxContainer.new()
	sloupce.add_theme_constant_override("separation", 12)
	_sloupec.add_child(sloupce)
	# Sloupce jsou na tabuli jen oddělené čarou fixou; lístky se lepí přímo na ni
	for id: String in ["ruda", "stred", "bara"]:
		var nadpis: String = {"ruda": "ch2_tabule_sloupec_ruda", "stred": "ui_tabule_stred",
			"bara": "ch2_tabule_sloupec_bara"}[id]
		if id != "ruda":
			var cara := VSeparator.new()
			var fixa := StyleBoxLine.new()
			fixa.color = Styl.PETROLEJ.darkened(0.25)
			fixa.thickness = 4
			fixa.vertical = true
			cara.add_theme_stylebox_override("separator", fixa)
			sloupce.add_child(cara)
		var obsah := pole(tr(nadpis), sloupce, 290, false)
		_pole[id] = obsah
		_klikaci(obsah, id)
	if _magnety.size() > CASTI.size():
		var pryc := pole(tr("ui_tabule_pryc"), _sloupec, 80, false)
		_pole["pryc"] = pryc
		_klikaci(pryc, "pryc")


func _tlacitka() -> void:
	_rada.add_child(tlacitko("ui_zavrit", _zavrit))
	_rada.add_child(tlacitko("ui_tabule_nechat", _gantt, Styl.PETROLEJ))
	_rada.add_child(tlacitko("ui_tabule_krabice", _krabice, Styl.PETROLEJ))
	_tl_rozdelit = tlacitko("ui_tabule_rozdelit", _rozdelit)
	_rada.add_child(_tl_rozdelit)
	_tl_potvrdit = tlacitko("ui_tabule_potvrdit", _potvrdit)
	_rada.add_child(_tl_potvrdit)


func _prekresli() -> void:
	for id: String in _pole:
		for dite in _pole[id].get_children():
			_pole[id].remove_child(dite)
			dite.queue_free()
	for i in _magnety.size():
		var m: String = _magnety[i]
		var b := listek(tr("ch2_magnet_%s" % m), _na_magnet.bind(m), 26)
		b.disabled = not _rozdeluje
		obarvi(b, m == _vybrany)
		# Části Archy jsou barevné lepicí lístky, i dokud se nedají přesouvat
		var odstin: Color = ODSTIN_VYBRANEHO if m == _vybrany else BARVY_MAGNETU[i % BARVY_MAGNETU.size()]
		for stav in ["normal", "hover", "pressed", "focus", "disabled"]:
			b.add_theme_stylebox_override(stav, Styl.malovany("listek", Vector2(16, 14),
				odstin.lightened(0.25) if stav == "hover" else odstin))
		b.add_theme_color_override("font_disabled_color", Styl.TEXT)
		_pole[_kde[m]].add_child(b)
	_tl_rozdelit.visible = not _rozdeluje
	_tl_potvrdit.visible = _rozdeluje
	var casti: PackedStringArray = []
	if _rozdeluje:
		for m in _magnety:
			casti.append("%s=%s" % [m, _kde[m]])
	Globals.k2_tabule = ",".join(casti)


## Celé pole přijímá klepnutí: vybraný magnet se do něj přesune
func _klikaci(obsah: Control, id: String) -> void:
	var ram: Control = obsah.get_parent().get_parent()
	ram.mouse_filter = Control.MOUSE_FILTER_STOP
	ram.gui_input.connect(func(udalost: InputEvent):
		var klepnuti: bool = (udalost is InputEventMouseButton and udalost.pressed
			and udalost.button_index == MOUSE_BUTTON_LEFT) or (udalost is InputEventScreenTouch and udalost.pressed)
		if klepnuti and not _vybrany.is_empty() and not _mluvi:
			_kde[_vybrany] = id
			_vybrany = ""
			Zvuk.efekt("polozit")
			_prekresli())


func _na_magnet(m: String) -> void:
	_vybrany = "" if _vybrany == m else m
	_prekresli()


func _rozdelit() -> void:
	_rozdeluje = true
	for m in _magnety:
		_kde[m] = "stred"
	_prekresli()


func _gantt() -> void:
	await rekni(["ch2_tabule_gantt_ruda", "ch2_tabule_gantt_bara"])
	Globals.c2_rozdeleni = "gantt"
	Globals.c2_vyjimky = 0
	Globals.c2_bezpecnost = "ruda"
	Globals.c2_interier = "ruda"
	hotovo(true)


func _krabice() -> void:
	await rekni(["ch2_tabule_krabice", "ch2_tabule_krabice_bara"])
	Globals.c2_rozdeleni = "krabice"
	Globals.c2_vyjimky = 0
	Globals.c2_bezpecnost = "krabice"
	Globals.c2_interier = "krabice"
	hotovo(true)


func _potvrdit() -> void:
	for m in _magnety:
		if _kde[m] == "stred":
			await rekni("ch2_tabule_nedokonceno")
			return
	for m in _magnety:
		if m in NESMYSLY and _kde[m] != "pryc":
			await rekni("ch2_tabule_nesmysl")
			_kde[m] = "stred"
			_prekresli()
			return
	var spatne: Array[String] = []
	for m: String in BEZNE:
		if _kde[m] != BEZNE[m]:
			spatne.append(m)
	if not spatne.is_empty():
		# Ozve se ten, komu část patří: Věra (jen když je v týmu, jinak Ruda), Ruda, Bára
		# (při nízké důvěře za ni mluví Pembok)
		var klic := "ch2_tabule_namitka_%s" % spatne[0]
		var mluvi := ""
		if spatne[0] in ["rampa", "trup"] and not K2.v_tymu("vera"):
			mluvi = "Ruda"
		elif BEZNE[spatne[0]] == "bara" and Globals.c1_bara_vyslechnuta < 2:
			mluvi = "Pembok"
		_mluvi = true
		visible = false
		await K2.rekni(klic, null, mluvi)
		G.block()
		visible = true
		_mluvi = false
		for m in spatne:
			_kde[m] = "stred"
		_prekresli()
		return
	var vyjimky := int(_kde["bezpecnost"] == "ruda") + int(_kde["interier"] == "bara")
	Globals.c2_rozdeleni = "povaha"
	Globals.c2_vyjimky = vyjimky
	Globals.c2_bezpecnost = _kde["bezpecnost"]
	Globals.c2_interier = _kde["interier"]
	await rekni(["ch2_tabule_povaha", "ch2_tabule_povaha_bara" if vyjimky == 2 else "ch2_tabule_povaha_zelezo"])
	hotovo(true)
