extends CanvasLayer
# Společný základ překryvných oken kapitoly 2 (M04 slon, tabule R2.2, M07 krabice, M06 mapa).
# Okno se staví celé v kódu ve vzhledu miniher kapitoly 1 (game/obrazovky/styl.gd), ovládá se
# klepnutím (myš i prst). Když někdo mluví, okno se schová a po replice zase ukáže.
# Potomek přepíše _obsah (postaví vnitřek) a volá hotovo() nebo _zavrit().
#   var okno := Slon.new(); get_tree().root.add_child(okno); var vysledek = await okno.spust()

signal zavreno

const Styl := preload("res://game/obrazovky/styl.gd")

## Klíče textů nadpisu a návodu, šířka okna
var nazev := ""
var navod := ""
var sirka := 1400.0
## Malovaný podklad okna (D104, Styl.PODKLADY); šířku okna pak určuje obrázek. Tlačítka leží
## pod podkladem zarovnaná na střed (D105); nadpis s návodem jdou dát nad něj, když je uvnitř
## málo místa.
var podklad := ""
var nadpis_venku := false
var tlacitka_venku := true
## O kolik je řádek návodu užší než okno (ozdoby v rozích podkladu)
var navod_okraj := 240.0
## Nejmenší výška lístku (okna s hodně lístky si ji zmenší, aby se vešla na obrazovku)
var vyska_listku := 52.0
## Co okno vrátí ze spust(): null = hráč ho jen zavřel
var vysledek: Variant = null
## Sloupec pro obsah a řada tlačítek dole
var _sloupec: VBoxContainer
var _rada: HBoxContainer
var _mluvi := false


func _init() -> void:
	layer = 12
	add_to_group(&"prekryv_ramce")


func _exit_tree() -> void:
	Styl.sada = ""


func _ready() -> void:
	Styl.sada = podklad
	var koren := Styl.koren()
	add_child(koren)
	var stin := ColorRect.new()
	stin.color = Color(0, 0, 0, 0.55)
	stin.set_anchors_preset(Control.PRESET_FULL_RECT)
	stin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	koren.add_child(stin)
	var stred := CenterContainer.new()
	stred.set_anchors_preset(Control.PRESET_FULL_RECT)
	stred.mouse_filter = Control.MOUSE_FILTER_IGNORE
	koren.add_child(stred)
	var cele := VBoxContainer.new()
	cele.add_theme_constant_override("separation", 6)
	cele.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stred.add_child(cele)
	var panel := PanelContainer.new()
	if podklad:
		sirka = Styl.sirka_podkladu(podklad)
		panel.add_theme_stylebox_override("panel", Styl.podklad(podklad))
	else:
		panel.add_theme_stylebox_override("panel", Styl.podle_barvy(Styl.PAPIR, Styl.OBRYS, 6, 22))
	panel.custom_minimum_size = Vector2(sirka, 0)
	var okraj := MarginContainer.new()
	for strana in ["left", "right", "top", "bottom"]:
		okraj.add_theme_constant_override("margin_" + strana, 0 if podklad else 18)
	panel.add_child(okraj)
	_sloupec = VBoxContainer.new()
	_sloupec.add_theme_constant_override("separation", 8)
	okraj.add_child(_sloupec)
	# Nadpis a návod: na podkladu tmavým písmem, nad ním světlým (leží na ztmavené scéně)
	var kam: Control = cele if nadpis_venku else _sloupec
	var barva := Styl.LISTEK if nadpis_venku else Styl.TEXT
	if nazev:
		kam.add_child(Styl.popisek(nazev, 36 if nadpis_venku else 40, barva))
	if navod:
		var n := Styl.popisek(navod, 24, barva)
		n.custom_minimum_size = Vector2(sirka - navod_okraj, 0)
		n.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		kam.add_child(n)
	cele.add_child(panel)
	_obsah()
	_rada = HBoxContainer.new()
	_rada.add_theme_constant_override("separation", 16)
	_rada.alignment = BoxContainer.ALIGNMENT_CENTER if tlacitka_venku else BoxContainer.ALIGNMENT_END
	(cele if tlacitka_venku else _sloupec).add_child(_rada)
	_tlacitka()
	_prekresli()


#region Public #####################################################################################
## Ukáže okno a počká na konec; vrátí výsledek (null, když ho hráč jen zavřel)
func spust() -> Variant:
	G.block()
	await zavreno
	G.unblock()
	queue_free()
	return vysledek


## Zavře okno s výsledkem
func hotovo(co: Variant = true) -> void:
	vysledek = co
	zavreno.emit()


## Řekne repliky (mluvčí podle tabulky textů); okno se na tu dobu schová
func rekni(klice: Variant, dosad: Variant = null) -> void:
	_mluvi = true
	visible = false
	await K2.rekni(klice, dosad)
	G.block()
	visible = true
	_mluvi = false


#endregion

#region K přepsání ##################################################################################
func _obsah() -> void:
	pass


## Tlačítka dole; výchozí je jen Zavřít
func _tlacitka() -> void:
	_rada.add_child(tlacitko("ui_zavrit", _zavrit))


func _prekresli() -> void:
	pass


#endregion

#region Pomůcky #####################################################################################
func tlacitko(klic: String, akce: Callable, barva := Styl.REZ) -> Button:
	var b := Styl.tlacitko(klic, 30, barva)
	b.pressed.connect(func():
		if not _mluvi:
			akce.call())
	return b


## Lístek (karta, magnet, dlaždice): tlačítko s textem [param klic]; [param vybrany] ho zvýrazní
func listek(klic: String, akce: Callable, velikost := 24) -> Button:
	var b := Button.new()
	b.text = klic
	b.custom_minimum_size = Vector2(0, vyska_listku)
	b.add_theme_font_size_override("font_size", velikost)
	b.pressed.connect(func():
		if not _mluvi:
			akce.call())
	obarvi(b, false)
	return b


func obarvi(b: Button, vybrany: bool, vybledly := false) -> void:
	var obrys := Styl.ZLUTA if vybrany else Styl.OBRYS
	var tloustka := 6 if vybrany else 3
	var vypln := Styl.LISTEK if not vybledly else Styl.PAPIR.darkened(0.08)
	b.add_theme_stylebox_override("normal", Styl.podle_barvy(vypln, obrys, tloustka, 10))
	b.add_theme_stylebox_override("hover", Styl.podle_barvy(vypln.lightened(0.3), obrys, tloustka, 10))
	b.add_theme_stylebox_override("pressed", Styl.podle_barvy(vypln, obrys, tloustka, 10))
	b.add_theme_stylebox_override("focus", Styl.podle_barvy(vypln, obrys, tloustka, 10))
	b.add_theme_stylebox_override("disabled", Styl.podle_barvy(Styl.PAPIR.darkened(0.08), Styl.OBRYS, 3, 10))
	var barva := Styl.TEXT.lightened(0.45) if vybledly else Styl.TEXT
	for stav in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color"]:
		b.add_theme_color_override(stav, barva)


## Pole s nadpisem; vrátí kontejner, kam se dávají lístky. Bez rámečku ([param ramecek] false)
## leží lístky přímo na podkladu (magnetická tabule, dno krabice).
func pole(nadpis: String, kam: Control, vyska := 70.0, ramecek := true) -> HFlowContainer:
	var ram := PanelContainer.new()
	if ramecek:
		# vnitřní okraj je širší než malovaný rámeček pole, aby lístky nepřesahovaly přes hranu
		ram.add_theme_stylebox_override("panel", Styl.malovany("pole", Vector2(16, 12)))
	else:
		var prazdny := StyleBoxEmpty.new()
		prazdny.set_content_margin_all(10)
		ram.add_theme_stylebox_override("panel", prazdny)
	ram.custom_minimum_size = Vector2(0, vyska)
	ram.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kam.add_child(ram)
	var sloupec := VBoxContainer.new()
	sloupec.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ram.add_child(sloupec)
	if nadpis:
		sloupec.add_child(Styl.popisek(nadpis, 24, Styl.PETROLEJ.darkened(0.2), HORIZONTAL_ALIGNMENT_LEFT))
	var obsah := HFlowContainer.new()
	obsah.add_theme_constant_override("h_separation", 8)
	obsah.add_theme_constant_override("v_separation", 6)
	obsah.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sloupec.add_child(obsah)
	return obsah


func _zavrit() -> void:
	vysledek = null
	zavreno.emit()


#endregion
