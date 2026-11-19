# Deník projektového manažera (D93, vzhled podle připomínek z hraní): zápisník v kožených
# deskách se záložkami kapitol na pravém okraji. Otevírá se tlačítkem s knihou v horní liště
# nebo klávesou D (J) a zavírá stejnou klávesou nebo klepnutím mimo něj (tlačítko Zavřít nemá).
# Název je jen na deskách: při prvním otevření po spuštění hry leží zápisník zavřený a klepnutím
# se otevře na rozehrané kapitole; příště se otevírá rovnou na ní.
#   - Levá stránka: název a úkol kapitoly a její kroky: hotové jsou přeškrtnuté, k tomu první
#     nehotový; další kroky se neukazují, aby deník nevyzrazoval, co hráče čeká (nápovědy dává
#     Pembok).
#   - Pravá stránka: kolik dní zbývá do dopadu komety a co si Nedostavěnice z kapitoly
#     zapamatovala (zapisuje se až na jejím konci).
#   - Záložky 1–5 přepínají kapitoly. Rozehraná kapitola je otevřená, dohraná ukazuje všechny
#     kroky odškrtnuté a paměť města, ta, která ještě nezačala, má stránky prázdné.
# Kroky kapitoly 1 jsou tady (kroky_kapitoly_1), kroky kapitoly 2 dává game/kapitola2.
# Vytváří se celý v kódu jako ostatní překryvná okna; zápisník je grafika/gui/zapisnik.png.
extends CanvasLayer

const Styl := preload("res://game/obrazovky/styl.gd")
const CESTA := "res://game/obrazovky/denik.gd"
const ZAPISNIK := preload("res://grafika/gui/zapisnik.png")
const DESKY := preload("res://grafika/gui/zapisnik_desky.png")
## Štítek na deskách (místo pro název) v bodech obrázku desek a výška desek na obrazovce
const DESKY_STITEK := Rect2(215, 198, 494, 250)
const DESKY_VYSKA := 860.0
## Vnitřek stránek v bodech obrázku zápisníku (bez okrajů a kroužků)
const LEVA := Rect2(138, 70, 556, 730)
const PRAVA := Rect2(796, 70, 552, 730)
## Záložky: vyčnívají zpod pravého okraje desek
const KAPITOL := 5
const ZALOZKA := Vector2(150, 112)
const ZALOZKY_X := 1380.0
## O kolik je vybraná záložka vysunutá dál než ostatní
const VYSUNUTI := 26.0
## Zmenšení celého zápisníku, aby se i se záložkami vešel na obrazovku
const MERITKO := 0.9
const BARVY_ZALOZEK := [Color("c9743a"), Color("3f7d76"), Color("d9a52a"), Color("7d8a4a"),
	Color("8a5a7a")]

var _koren: Control
var _plocha: Control
var _leva: VBoxContainer
var _prava: VBoxContainer
var _zalozky: Array[Button] = []
var _vybrana := 1
var _obal: Control
var _desky: Control
## Desky už hráč od spuštění hry viděl: deník se otevírá rovnou na rozehrané kapitole
static var _desky_videny := false


func _init() -> void:
	layer = 13
	# Při návratu do menu nebo načtení hry se deník zavře spolu s ostatními překryvy (rámec, I6)
	add_to_group(&"prekryv_ramce")
	add_to_group(&"denik")


func _ready() -> void:
	_koren = Styl.koren()
	_koren.gui_input.connect(_vstup)
	add_child(_koren)

	var stin := ColorRect.new()
	stin.color = Color(0, 0, 0, 0.55)
	stin.set_anchors_preset(Control.PRESET_FULL_RECT)
	stin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_koren.add_child(stin)

	var stred := CenterContainer.new()
	stred.set_anchors_preset(Control.PRESET_FULL_RECT)
	stred.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_koren.add_child(stred)
	# Zápisník se záložkami je o něco širší než obrazovka 3:2, proto se celý zmenší; rozměry
	# uvnitř zůstávají v bodech obrázku
	var cela := Vector2(ZALOZKY_X + ZALOZKA.x + VYSUNUTI, ZAPISNIK.get_height())
	var obal := Control.new()
	obal.custom_minimum_size = cela * MERITKO
	obal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stred.add_child(obal)
	_obal = obal
	_plocha = Control.new()
	_plocha.size = cela
	_plocha.scale = Vector2(MERITKO, MERITKO)
	_plocha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	obal.add_child(_plocha)

	# Záložky leží pod zápisníkem: vidět (a klepnout) jde jen část, která vyčnívá z desek
	for i in KAPITOL:
		var z := Button.new()
		z.text = str(i + 1)
		z.size = ZALOZKA
		z.alignment = HORIZONTAL_ALIGNMENT_RIGHT
		z.add_theme_font_size_override("font_size", 50)
		z.pressed.connect(_vyber.bind(i + 1))
		_plocha.add_child(z)
		_zalozky.append(z)

	var zapisnik := TextureRect.new()
	zapisnik.texture = ZAPISNIK
	zapisnik.mouse_filter = Control.MOUSE_FILTER_STOP
	_plocha.add_child(zapisnik)

	_leva = _stranka(LEVA)
	_prava = _stranka(PRAVA)

	_vybrana = _rozehrana()
	_prekresli()
	if not _desky_videny:
		_poloz_desky(stred)
	_koren.modulate = Color(1, 1, 1, 0)
	create_tween().tween_property(_koren, "modulate", Color.WHITE, 0.2)


func _unhandled_key_input(udalost: InputEvent) -> void:
	if udalost.is_pressed() and not udalost.is_echo() \
			and udalost.keycode in [KEY_D, KEY_J, KEY_ESCAPE]:
		get_viewport().set_input_as_handled()
		queue_free()


#region Public #####################################################################################
## Otevře deník, nebo ho zavře, když už je otevřený
static func prepni() -> void:
	var strom: SceneTree = PopochiuUtils.e.get_tree()
	var otevreny := strom.get_first_node_in_group(&"denik")
	if otevreny:
		otevreny.queue_free()
	else:
		strom.root.add_child(load(CESTA).new())


## Kroky kapitoly 1 v pořadí, v jakém je hráč obvykle plní: klíč textu a jestli je krok hotový.
## Podmínky jsou stejné jako u nápověd Pemboka (inventory_item_pembok.gd).
static func kroky() -> Array:
	return _kroky(_rozehrana())


## Kroky kapitoly 1 (i když už se hraje další kapitola: deník ji pak ukazuje celou odškrtnutou)
static func kroky_kapitoly_1() -> Array:
	var namesti = PopochiuUtils.r.Namesti.state
	var archiv = PopochiuUtils.r.Archiv.state
	var komise = PopochiuUtils.r.Komise.state
	var g = PopochiuUtils.e.get_node("/root/Globals")
	var ma := func(p: String) -> bool: return PopochiuUtils.i.is_item_in_inventory(p)
	var papir: bool = ma.call("Papir") or komise.fronta_hotova or komise.razitko_hotovo
	return [
		{klic = "ch1_denik_krok_kdo", hotovo = namesti.vratny_rekl_starosta or g.c1_cislo_projektu},
		{klic = "ch1_denik_krok_cislo", hotovo = g.c1_cislo_projektu},
		{klic = "ch1_denik_krok_archiv", hotovo = archiv.archiv_vstup},
		{klic = "ch1_denik_krok_zadani", hotovo = ma.call("Zadani") or papir},
		{klic = "ch1_denik_krok_vytah", hotovo = g.tlacitko_zapojeno},
		{klic = "ch1_denik_krok_podpis", hotovo = ma.call("Podpis") or papir},
		{klic = "ch1_denik_krok_papir", hotovo = papir},
		{klic = "ch1_denik_krok_fronta", hotovo = komise.fronta_hotova},
		{klic = "ch1_denik_krok_razitko", hotovo = komise.razitko_hotovo},
	]


#endregion

#region Private ####################################################################################
# Která kapitola se právě hraje
static func _rozehrana() -> int:
	return 2 if PopochiuUtils.e.get_node("/root/K2").je() else 1


# Zavřený zápisník s názvem na štítku; klepnutím se otevře
func _poloz_desky(stred: CenterContainer) -> void:
	_obal.visible = false
	var meritko := DESKY_VYSKA / DESKY.get_height()
	_desky = Control.new()
	_desky.custom_minimum_size = Vector2(DESKY.get_size()) * meritko
	_desky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stred.add_child(_desky)
	var obraz := TextureRect.new()
	obraz.texture = DESKY
	obraz.scale = Vector2(meritko, meritko)
	obraz.mouse_filter = Control.MOUSE_FILTER_STOP
	obraz.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	obraz.gui_input.connect(_vstup_desky)
	_desky.add_child(obraz)
	var texty := VBoxContainer.new()
	texty.position = DESKY_STITEK.position
	texty.size = DESKY_STITEK.size
	texty.alignment = BoxContainer.ALIGNMENT_CENTER
	texty.add_theme_constant_override("separation", 6)
	texty.mouse_filter = Control.MOUSE_FILTER_IGNORE
	obraz.add_child(texty)
	var nazev := Styl.popisek("ui_denik", 58, Styl.TEXT)
	nazev.mouse_filter = Control.MOUSE_FILTER_IGNORE
	texty.add_child(nazev)
	var podtitul := Styl.popisek("ui_denik_podtitul", 34, Styl.REZ.darkened(0.3))
	podtitul.mouse_filter = Control.MOUSE_FILTER_IGNORE
	texty.add_child(podtitul)


func _vstup_desky(udalost: InputEvent) -> void:
	if udalost is InputEventMouseButton and udalost.pressed \
			and udalost.button_index == MOUSE_BUTTON_LEFT:
		_otevri()


func _otevri() -> void:
	_desky_videny = true
	if is_instance_valid(_desky):
		_desky.queue_free()
	_obal.visible = true
	_obal.modulate = Color(1, 1, 1, 0)
	create_tween().tween_property(_obal, "modulate", Color.WHITE, 0.18)


func _stranka(obdelnik: Rect2) -> VBoxContainer:
	var s := VBoxContainer.new()
	s.position = obdelnik.position
	s.size = obdelnik.size
	s.add_theme_constant_override("separation", 8)
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_plocha.add_child(s)
	return s


func _vyber(kapitola: int) -> void:
	_vybrana = kapitola
	_prekresli()


func _prekresli() -> void:
	for i in _zalozky.size():
		var z := _zalozky[i]
		var vybrana := i + 1 == _vybrana
		var zacala := i + 1 <= _rozehrana()
		# vybraná záložka je vysunutá o kus dál; kapitoly, které ještě nezačaly, jsou vybledlé
		z.position = Vector2(ZALOZKY_X + (VYSUNUTI if vybrana else 0.0), 96.0 + i * (ZALOZKA.y + 22.0))
		var barva: Color = BARVY_ZALOZEK[i]
		if not zacala:
			barva = barva.lerp(Color("b9a98a"), 0.65)
		for stav in ["normal", "focus", "hover", "pressed"]:
			var odstin := barva.lightened(0.12) if stav in ["hover", "pressed"] else barva
			var ram := Styl.ramecek(odstin, Styl.OBRYS, 5 if vybrana else 4, 16, Vector2(22, 6))
			z.add_theme_stylebox_override(stav, ram)
		for stav in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			z.add_theme_color_override(stav, Color.WHITE if zacala else Color(1, 1, 1, 0.7))
	for stranka in [_leva, _prava]:
		for dite in stranka.get_children():
			stranka.remove_child(dite)
			dite.queue_free()
	_obsah()


func _obsah() -> void:
	var rozehrana := _rozehrana()
	if _vybrana > rozehrana:
		# kapitola ještě nezačala
		var nadpis := _radek("", 44, Styl.TEXT)
		nadpis.text = tr("ui_denik_kapitola") % _vybrana
		_leva.add_child(nadpis)
		_leva.add_child(_radek("ui_denik_nezacala", 30, Styl.TEXT.lightened(0.25)))
		return
	_leva.add_child(_radek("ch%d_ui_kapitola" % _vybrana, 42, Styl.TEXT))
	_leva.add_child(_nadpis("ui_denik_ukol"))
	_leva.add_child(_radek("ch%d_ui_ukol" % _vybrana, 30, Styl.TEXT))

	var seznam := RichTextLabel.new()
	seznam.bbcode_enabled = true
	seznam.fit_content = true
	seznam.scroll_active = false
	seznam.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	seznam.add_theme_font_size_override("normal_font_size", 28)
	seznam.add_theme_color_override("default_color", Styl.TEXT)
	seznam.add_theme_constant_override("line_separation", 4)
	seznam.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var radky: PackedStringArray = []
	var dalsi := ""
	var dohrana := _vybrana < rozehrana
	for krok in _kroky(_vybrana):
		if krok.hotovo or dohrana:
			radky.append("[color=#8f7d60][s]%s[/s][/color]" % tr(krok.klic))
		elif dalsi == "":
			dalsi = tr(krok.klic)
	if dalsi != "":
		radky.append("» %s" % dalsi)
	else:
		radky.append(tr("ui_denik_vse_hotovo"))
	seznam.text = "\n".join(radky)
	_leva.add_child(seznam)

	# Pravá stránka: kometa a paměť města
	var dny := _radek("", 36, Styl.REZ.darkened(0.25))
	dny.text = tr("ch1_ui_kometa_dny") % Globals.dny
	_prava.add_child(dny)
	_prava.add_child(_nadpis("ui_denik_pamet"))
	if _vybrana == 1 and rozehrana > 1:
		# co si město zapamatovalo z kapitoly 1 (zapisuje se na jejím konci, konec_kapitoly.gd)
		for klic: String in load("res://game/obrazovky/konec_kapitoly.gd").pamet_kapitoly():
			if klic != "ch1_pamet_pokracovani":
				_prava.add_child(_radek(klic, 25, Styl.TEXT))
	else:
		_prava.add_child(_radek("ui_denik_pamet_nic", 28, Styl.TEXT))


# Kroky kapitoly: rozehranou a dohranou kapitolu 1 dává tenhle skript, kapitolu 2 její obsluha
static func _kroky(kapitola: int) -> Array:
	if kapitola == 1:
		return kroky_kapitoly_1()
	if kapitola == 2:
		return PopochiuUtils.e.get_node("/root/K2").obsluha("napovedy2").kroky()
	return []


func _radek(klic: String, velikost: int, barva: Color) -> Label:
	var l := Styl.popisek(klic, velikost, barva, HORIZONTAL_ALIGNMENT_LEFT)
	l.add_theme_constant_override("line_spacing", 0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _nadpis(klic: String) -> Label:
	var l := _radek(klic, 26, Styl.PETROLEJ.darkened(0.2))
	l.custom_minimum_size = Vector2(0, 44)
	l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	return l


# Klepnutí mimo zápisník deník zavře
func _vstup(udalost: InputEvent) -> void:
	if udalost is InputEventMouseButton and udalost.pressed:
		queue_free()


#endregion
