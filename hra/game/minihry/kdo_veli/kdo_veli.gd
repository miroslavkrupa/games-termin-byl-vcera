# Kdo tu vlastně velí (M02, P1.9; úprava D99): překryvné okno s mřížkou vliv × zájem. Hráč
# rozmístí sedm karet postav do čtyř polí: nahoru ty, kdo můžou Archu zastavit, doprava ty, komu
# na ní záleží.
# Proč která karta kam patří, se dá vyčíst ze hry:
#   - Rudův zápisník leží vedle tabule (vypadá jako deník projektového manažera). Zavřený je,
#     dokud není vybrané žádné jméno; po výběru se otevře na stránce se dvěma poznámkami o postavě,
#     jedna k tomu, jestli může Archu zastavit, druhá k tomu, jestli jí na ní záleží. O postavě,
#     se kterou Ruda nemluvil, v něm nic není („O téhle postavě víš málo.“).
#   - Pembokův komentář: hned po položení karty řekne, proč tam patří, nebo proč ne (hlasem,
#     okno zůstává otevřené; text je křídou pod křížem).
#   - Po dokončení Pembok projde kvadranty jeden po druhém: u každého se křídou objeví, co
#     s takovými lidmi dělat, a krátký výklad proč. Dál se jde až klepnutím (tlačítko Dál nebo
#     kamkoli na tabuli), nic nezmizí samo.
# Tabule má pevné rozměry: kvadranty ani nabídka jmen se s počtem jmen neposouvají (D107).
# Babička se dá umístit jen s katastrální mapou nebo po přečtení kocourova obojku (jinak je to
# šedá karta „Někdo pod rampou?“). Tlačítko Hotovo zkontroluje všechny karty; kdyby hráč
# komentáře přeslechl, Pembok radí jako dřív: 1. a 2. pokus obecně, 3. a 4. ukáže kartu a osu,
# od 5. řekne, kam kartu dát. Bez babičky jde minihru dokončit (Pembok jednou upozorní), babička
# pak zůstane neodhalená. S babičkou nastaví c1_babicka = odhalena. Rozmístění a počet pokusů
# se pamatují v Globals, takže zavřené okno jde otevřít znovu. Ovládání klepnutím (myš i prst):
# klepnutí na kartu ji vybere, klepnutí do pole ji tam položí, klepnutí do zásobníku ji vrátí.
# Vytváří se celé v kódu (bez scény).
extends CanvasLayer

signal zavreno
## Hráč odklepl výklad kvadrantu (tlačítko Dál nebo klepnutí na tabuli)
signal _dal

## Karty v pořadí zásobníku a klíče jmen
const KARTY := ["starosta", "predseda", "babicka", "zmena", "bara", "obyvatele", "vratny"]
const NAZVY := {
	"starosta": "postava_starosta",
	"predseda": "postava_predseda",
	"babicka": "postava_babicka",
	"zmena": "postava_pan_zmena",
	"bara": "postava_bara",
	"obyvatele": "ch1_m02_obyvatele",
	"vratny": "postava_vratny",
}
## Správné umístění [může Archu zastavit, záleží mu na ní]; null = na téhle ose nezáleží
const SPRAVNE := {
	"starosta": [true, true],
	"predseda": [true, true],
	"babicka": [true, false],
	"zmena": [false, true],
	"bara": [false, true],
	"obyvatele": [false, true],
	"vratny": [false, false],
}
## Pořadí, v jakém se hledá první špatná karta (prototyp)
const KONTROLA := ["predseda", "starosta", "babicka", "zmena", "bara", "obyvatele", "vratny"]
## Pole mřížky zleva nahoře po řádcích: [může zastavit, záleží mu]
const POLE := [[true, false], [true, true], [false, false], [false, true]]

# Paleta stylové bible: okr, rez, vybledlá petrolejová, tmavě hnědé obrysy, žlutý akcent
const Styl := preload("res://game/obrazovky/styl.gd")
const BARVA_PAPIR := Color("f3e4c2")
const BARVA_LISTEK := Color("fbf3dc")
const BARVA_POLE := Color("eddcb4")
const BARVA_OBRYS := Color("4a2e14")
const BARVA_TEXT := Color("3a2614")
const BARVA_KRIDA_ZLUTA := Color("f2d98a")
const CARA := preload("res://grafika/gui/cara_krida.png")
## Rudův zápisník vedle tabule: desky a stránka z deníku projektového manažera
const DESKY := preload("res://grafika/gui/zapisnik_desky.png")
const ZAPISNIK := preload("res://grafika/gui/zapisnik.png")
const SIRKA_ZAPISNIKU := 330.0
## Pravá stránka otevřeného zápisníku i s kroužky (výřez obrázku) a místo pro text na ní
const STRANKA := Rect2(690, 0, 775, 962)
const STRANKA_TEXT := Rect2(112, 78, 540, 700)
## Štítek na deskách (místo pro název) v bodech obrázku desek
const DESKY_STITEK := Rect2(215, 198, 494, 250)
## Velikost kvadrantu a nabídky jmen: pevná, aby se tabule při přidávání jmen neposouvala
const KVADRANT := Vector2(424, 168)
const VYSKA_NABIDKY := 104.0
## Pořadí, ve kterém Pembok po dokončení kvadranty vykládá (od nejdůležitějších lidí)
const PORADI_VYKLADU := [1, 0, 3, 2]
const BARVA_VYBER := Color("e9b52a")
const BARVA_REZ := Color("c9743a")
const BARVA_PETROLEJ := Color("3f7d76")

## Babička je známá (mapa nebo obojek): karta jde položit
var znama := false
var _vybrana := ""
var _okno: Control
## Čtyři pole mřížky a zásobník: kontejnery, do kterých se karty přesouvají
var _pole: Array = []
var _zasobnik: HFlowContainer
var _karty: Dictionary = {}
## Zápisník: jméno vybrané postavy a dvě poznámky; pod ním Pembokův komentář
var _zapis_jmeno: Label
var _zapis_vliv: Label
var _zapis_zajem: Label
var _komentar: Label
## Popisy polí (co s takovými lidmi dělat); ukážou se po dokončení
var _stitky: Array = []
## Minihra je dokončená a dobíhá závěr: karty už nejdou přesouvat
var _konec := false
var _desky: Control
var _stranka: Control
var _tlacitka_hry: Array = []
var _tl_dal: Button


func _init() -> void:
	layer = 12


func _ready() -> void:
	znama = I.is_item_in_inventory("Mapa") or Globals.obojek_videl
	_postav()
	_prekresli()


#region Public #####################################################################################
## Ukáže okno a počká, až ho hráč zavře nebo rozmístění dokončí
func spust() -> void:
	G.block()
	await zavreno
	G.unblock()
	queue_free()


## Stůl pro žadatele podle prototypu (scéna komise, místo stul) bez M01: bez podpisu starosty
## a původního zadání se nic neskládá, jinak Pembok vyzve k M02 a otevře ji. Vrací true, když je
## M02 hotová (I5 pak naváže M01). Papír o Arše (M01) zatím není, proto se zkouší jen jménem.
static func u_stolu() -> bool:
	var papir: bool = I.is_item_in_inventory("Papir")
	if not I.is_item_in_inventory("Podpis") and not papir:
		await C.player.say("ch1_stul_bez_podpisu")
		return false
	if not I.is_item_in_inventory("Zadani") and not papir:
		await C.player.say("ch1_stul_bez_zadani")
		return false
	if not Globals.m02_hotovo:
		await I.Pembok.rada("ch1_pembok_m02_vyzva")
		await C.player.say("ch1_pembok_m02_ruda")
		await I.Pembok.rada("ch1_pembok_m02_2")
		var okno: CanvasLayer = load("res://game/minihry/kdo_veli/kdo_veli.gd").new()
		E.get_tree().root.add_child(okno)
		await okno.spust()
	return Globals.m02_hotovo


#endregion

func _exit_tree() -> void:
	Styl.sada = ""


#region Private ####################################################################################
func _postav() -> void:
	Styl.sada = "kdo_veli"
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
	# Shora: tabule a vedle ní Rudův zápisník, pod nimi tlačítka na střed
	var cele := VBoxContainer.new()
	cele.add_theme_constant_override("separation", 8)
	cele.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stred.add_child(cele)
	var vedle := HBoxContainer.new()
	vedle.add_theme_constant_override("separation", 14)
	vedle.alignment = BoxContainer.ALIGNMENT_CENTER
	vedle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cele.add_child(vedle)

	# Podklad (D105): černá školní tabule; osy, kříž a jména jsou psané křídou
	_okno = PanelContainer.new()
	_okno.add_theme_stylebox_override("panel", Styl.podklad("kdo_veli"))
	_okno.custom_minimum_size = Vector2(Styl.sirka_podkladu("kdo_veli"), 0)
	_okno.mouse_filter = Control.MOUSE_FILTER_STOP
	_okno.gui_input.connect(_vstup_tabule)
	vedle.add_child(_okno)
	var sloupec := VBoxContainer.new()
	sloupec.add_theme_constant_override("separation", 6)
	sloupec.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_okno.add_child(sloupec)
	sloupec.add_child(_kridou(_popisek(tr("ch1_m02_nazev"), 38, HORIZONTAL_ALIGNMENT_CENTER)))
	sloupec.add_child(_kridou(_popisek(tr("ch1_m02_navod"), 22, HORIZONTAL_ALIGNMENT_CENTER)))

	# Mřížka se svislou osou vlevo (otočený popisek) a vodorovnou osou pod ní
	var radek := HBoxContainer.new()
	radek.add_theme_constant_override("separation", 8)
	radek.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sloupec.add_child(radek)
	var osa_svisla := Control.new()
	osa_svisla.custom_minimum_size = Vector2(44, 0)
	osa_svisla.size_flags_vertical = Control.SIZE_EXPAND_FILL
	osa_svisla.mouse_filter = Control.MOUSE_FILTER_IGNORE
	radek.add_child(osa_svisla)
	# Popisek je otočený o čtvrt kruhu doleva: nahoru v něm míří šipka „doprava“
	var svisly := _kridou(_popisek(tr("ch1_m02_osa_vliv") + "  →", 26, HORIZONTAL_ALIGNMENT_CENTER), BARVA_KRIDA_ZLUTA)
	svisly.autowrap_mode = TextServer.AUTOWRAP_OFF
	svisly.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	svisly.rotation = -PI / 2
	osa_svisla.add_child(svisly)
	osa_svisla.resized.connect(func() -> void:
		svisly.size = Vector2(osa_svisla.size.y, 44)
		svisly.position = Vector2(0, osa_svisla.size.y)
	)

	var pravy := VBoxContainer.new()
	pravy.add_theme_constant_override("separation", 6)
	pravy.mouse_filter = Control.MOUSE_FILTER_IGNORE
	radek.add_child(pravy)
	var mrizka := GridContainer.new()
	mrizka.columns = 2
	mrizka.add_theme_constant_override("h_separation", 26)
	mrizka.add_theme_constant_override("v_separation", 22)
	mrizka.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pravy.add_child(mrizka)
	# Kvadranty odděluje jen kříž nakreslený křídou (dvě čáry přes střed mřížky)
	mrizka.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	mrizka.draw.connect(func() -> void:
		var v: Vector2 = mrizka.size
		mrizka.draw_texture_rect(CARA, Rect2(0, v.y / 2 - 6, v.x, 12), true)
		mrizka.draw_set_transform(Vector2(v.x / 2 + 6, 0), PI / 2)
		mrizka.draw_texture_rect(CARA, Rect2(0, 0, v.y, 12), true)
		mrizka.draw_set_transform(Vector2.ZERO, 0.0)
	)
	for i in POLE.size():
		# Kvadrant je pevně velký (ne kontejner): jména se do něj skládají, ale jeho velikost
		# ani poloha se tím nemění
		var pole := Control.new()
		pole.custom_minimum_size = KVADRANT
		pole.mouse_filter = Control.MOUSE_FILTER_STOP
		pole.gui_input.connect(_vstup_pole.bind(i))
		mrizka.add_child(pole)
		var karty := HFlowContainer.new()
		karty.position = Vector2(8, 6)
		karty.size = KVADRANT - Vector2(16, 12)
		karty.add_theme_constant_override("h_separation", 4)
		karty.add_theme_constant_override("v_separation", 0)
		karty.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pole.add_child(karty)
		_pole.append(karty)
		# Co s takovými lidmi dělat: objeví se při závěrečném výkladu dole v kvadrantu
		var stitek := _popisek(tr("ch1_m02_pole_%d" % i), 30, HORIZONTAL_ALIGNMENT_RIGHT)
		stitek.autowrap_mode = TextServer.AUTOWRAP_OFF
		stitek.size = Vector2(KVADRANT.x - 16, 40)
		stitek.position = Vector2(8, KVADRANT.y - 44)
		stitek.add_theme_color_override("font_color", BARVA_KRIDA_ZLUTA)
		stitek.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stitek.visible = false
		pole.add_child(stitek)
		_stitky.append(stitek)
	pravy.add_child(_kridou(_popisek(tr("ch1_m02_osa_zajem") + "  →", 26, HORIZONTAL_ALIGNMENT_RIGHT), BARVA_KRIDA_ZLUTA))

	# Pembokův komentář k položené kartě a výklad kvadrantů: dva řádky křídou, pevná výška
	_komentar = _popisek("", 24, HORIZONTAL_ALIGNMENT_LEFT)
	_komentar.add_theme_color_override("font_color", BARVA_KRIDA_ZLUTA)
	_komentar.custom_minimum_size = Vector2(0, 66)
	_komentar.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_komentar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sloupec.add_child(_komentar)

	# Nabídka jmen (dole); klepnutí do ní vrátí vybrané jméno z mřížky. Pevná výška na dva řádky.
	var zasobnik_ram := Control.new()
	zasobnik_ram.custom_minimum_size = Vector2(0, VYSKA_NABIDKY)
	zasobnik_ram.mouse_filter = Control.MOUSE_FILTER_STOP
	zasobnik_ram.gui_input.connect(_vstup_pole.bind(-1))
	sloupec.add_child(zasobnik_ram)
	_zasobnik = HFlowContainer.new()
	_zasobnik.set_anchors_preset(Control.PRESET_FULL_RECT)
	_zasobnik.add_theme_constant_override("h_separation", 4)
	_zasobnik.add_theme_constant_override("v_separation", 0)
	_zasobnik.mouse_filter = Control.MOUSE_FILTER_IGNORE
	zasobnik_ram.add_child(_zasobnik)

	for id in KARTY:
		var b := Button.new()
		b.custom_minimum_size = Vector2(0, 46)
		b.add_theme_font_size_override("font_size", 26)
		if id == "babicka" and not znama:
			b.text = tr("ch1_m02_neznamy")
			b.disabled = true
		else:
			b.text = tr(NAZVY[id])
			b.pressed.connect(_na_kartu.bind(id))
		_karty[id] = b
		_zasobnik.add_child(b)

	# Rudův zápisník vedle tabule: zavřené desky, po výběru jména otevřená stránka s poznámkami
	var zapisnik := Control.new()
	var meritko_desek := SIRKA_ZAPISNIKU / DESKY.get_width()
	zapisnik.custom_minimum_size = Vector2(SIRKA_ZAPISNIKU, DESKY.get_height() * meritko_desek)
	zapisnik.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	zapisnik.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vedle.add_child(zapisnik)
	_desky = Control.new()
	_desky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	zapisnik.add_child(_desky)
	var obal := TextureRect.new()
	obal.texture = DESKY
	obal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	obal.size = zapisnik.custom_minimum_size
	obal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_desky.add_child(obal)
	var nazev_zapisniku := _popisek(tr("ch1_m02_zapisnik"), 27, HORIZONTAL_ALIGNMENT_CENTER)
	nazev_zapisniku.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nazev_zapisniku.position = DESKY_STITEK.position * meritko_desek + Vector2(6, 4)
	nazev_zapisniku.size = DESKY_STITEK.size * meritko_desek - Vector2(12, 8)
	nazev_zapisniku.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_desky.add_child(nazev_zapisniku)
	_stranka = Control.new()
	_stranka.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stranka.visible = false
	zapisnik.add_child(_stranka)
	var meritko_stranky := SIRKA_ZAPISNIKU / STRANKA.size.x
	var list := TextureRect.new()
	var vyrez := AtlasTexture.new()
	vyrez.atlas = ZAPISNIK
	vyrez.region = STRANKA
	list.texture = vyrez
	list.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	list.size = STRANKA.size * meritko_stranky
	list.position = Vector2(0, (zapisnik.custom_minimum_size.y - list.size.y) / 2)
	list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stranka.add_child(list)
	var zapisy := VBoxContainer.new()
	zapisy.add_theme_constant_override("separation", 10)
	zapisy.position = list.position + STRANKA_TEXT.position * meritko_stranky
	zapisy.size = STRANKA_TEXT.size * meritko_stranky
	zapisy.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stranka.add_child(zapisy)
	_zapis_jmeno = _popisek("", 27, HORIZONTAL_ALIGNMENT_LEFT)
	_zapis_jmeno.add_theme_color_override("font_color", BARVA_REZ.darkened(0.25))
	zapisy.add_child(_zapis_jmeno)
	_zapis_vliv = _popisek("", 23, HORIZONTAL_ALIGNMENT_LEFT)
	zapisy.add_child(_zapis_vliv)
	_zapis_zajem = _popisek("", 23, HORIZONTAL_ALIGNMENT_LEFT)
	zapisy.add_child(_zapis_zajem)
	_ukaz_zapis("")

	var tlacitka := HBoxContainer.new()
	tlacitka.add_theme_constant_override("separation", 16)
	tlacitka.alignment = BoxContainer.ALIGNMENT_CENTER
	cele.add_child(tlacitka)
	_tlacitka_hry = [_tlacitko(tr("ui_zavrit"), BARVA_REZ, _zavrit),
		_tlacitko(tr("ui_m02_hotovo"), BARVA_PETROLEJ, _vyhodnotit)]
	for b: Button in _tlacitka_hry:
		tlacitka.add_child(b)
	# Dál: jen při závěrečném výkladu kvadrantů (místo Zavřít a Hotovo)
	_tl_dal = _tlacitko(tr("ui_dal"), BARVA_PETROLEJ, func() -> void: _dal.emit())
	_tl_dal.visible = false
	tlacitka.add_child(_tl_dal)


## Klepnutí kamkoli na tabuli při závěrečném výkladu znamená Dál
func _vstup_tabule(udalost: InputEvent) -> void:
	var klepnuti: bool = (udalost is InputEventMouseButton and udalost.pressed
		and udalost.button_index == MOUSE_BUTTON_LEFT) or (udalost is InputEventScreenTouch and udalost.pressed)
	if klepnuti and _konec:
		_dal.emit()


## Přesune karty do polí podle Globals.m02_umisteni a zvýrazní vybranou
func _prekresli() -> void:
	for id in KARTY:
		var b: Button = _karty[id]
		var cil: Control = _zasobnik
		var u = Globals.m02_umisteni.get(id)
		if u is Array and u.size() == 2:
			cil = _pole[POLE.find([u[0], u[1]])]
		if b.get_parent() != cil:
			b.get_parent().remove_child(b)
			cil.add_child(b)
		var vybrana: bool = id == _vybrana
		# Jména jsou psaná křídou přímo na tabuli; vybrané je žluté a zakroužkované
		for stav in ["normal", "hover", "pressed", "focus", "disabled"]:
			var podklad: StyleBox = Styl.krida(Vector2(16, 6), Color(BARVA_KRIDA_ZLUTA, 0.95))
			if not vybrana:
				podklad = StyleBoxEmpty.new()
				podklad.content_margin_left = 16
				podklad.content_margin_right = 16
				podklad.content_margin_top = 6
				podklad.content_margin_bottom = 6
			b.add_theme_stylebox_override(stav, podklad)
		for stav in ["font_color", "font_pressed_color", "font_focus_color"]:
			b.add_theme_color_override(stav, BARVA_KRIDA_ZLUTA if vybrana else Styl.KRIDA)
		b.add_theme_color_override("font_hover_color", BARVA_KRIDA_ZLUTA)
		b.add_theme_color_override("font_disabled_color", Color(Styl.KRIDA, 0.4))


## Klepnutí na kartu: vybere ji, nebo výběr zruší; zápisník ukáže, co o ní Ruda ví
func _na_kartu(id: String) -> void:
	if _konec:
		return
	_vybrana = "" if _vybrana == id else id
	_ukaz_zapis(_vybrana)
	_prekresli()


## Ví Ruda o postavě dost, aby o ní měl poznámky? (mluvil s ní, nebo o ní má doklad)
func _znam(id: String) -> bool:
	match id:
		"babicka":
			return znama
		"predseda":
			return R.Komise.state.predseda_uvital
		"zmena":
			return R.Namesti.state.slysel_zmena_archa or R.Namesti.state.zmena_prani > 0
		"bara":
			return R.Namesti.state.bara_mluvila
	return true


## Zápisník vedle tabule: bez vybraného jména leží zavřený, s ním se otevře na stránce
## s poznámkami o té postavě
func _ukaz_zapis(id: String) -> void:
	_desky.visible = id.is_empty()
	_stranka.visible = not id.is_empty()
	if id.is_empty():
		return
	_zapis_jmeno.text = tr(NAZVY[id])
	if _znam(id):
		var vliv := "ch1_m02_zapis_%s_vliv" % id
		# O babičce ví Ruda jen z dokladu, který opravdu viděl: z mapy, nebo z kocourova obojku
		if id == "babicka" and not I.is_item_in_inventory("Mapa"):
			vliv = "ch1_m02_zapis_babicka_vliv_obojek"
		_zapis_vliv.text = "• " + tr(vliv)
		_zapis_zajem.text = "• " + tr("ch1_m02_zapis_%s_zajem" % id)
	else:
		_zapis_vliv.text = tr("ch1_m02_malo")
		_zapis_zajem.text = ""


## Pembokova věta křídou pod křížem a hlasem; okno zůstává otevřené. Vrátí dobu věty.
func _komentuj(klic: String) -> float:
	_komentar.text = "%s: %s" % [tr("postava_pembok"), tr(klic)]
	return Zvuk.rekni(klic)


## Klepnutí do pole mřížky (i = 0–3) nebo do zásobníku (i = -1): položí tam vybranou kartu
func _vstup_pole(udalost: InputEvent, i: int) -> void:
	var klepnuti: bool = (udalost is InputEventMouseButton and udalost.pressed
		and udalost.button_index == MOUSE_BUTTON_LEFT) or (udalost is InputEventScreenTouch and udalost.pressed)
	if not klepnuti or _vybrana.is_empty() or _konec:
		return
	var id := _vybrana
	if i < 0:
		Globals.m02_umisteni.erase(id)
		_komentar.text = ""
	else:
		Globals.m02_umisteni[id] = POLE[i].duplicate()
		# Pembok hned řekne, proč karta do pole patří, nebo proč ne (a podle které osy)
		var osa := _chyba(id)
		_komentuj("ch1_m02_k_%s_%s" % [id, "ok" if osa < 0 else ("vliv" if osa == 0 else "zajem")])
	_vybrana = ""
	_ukaz_zapis("")
	_prekresli()


## Které osy je karta špatně: 0 = může zastavit, 1 = záleží mu, -1 = sedí (prototyp: chyba)
func _chyba(id: String) -> int:
	var u = Globals.m02_umisteni.get(id)
	var ok: Array = SPRAVNE[id]
	if not (u is Array) or u[0] != ok[0]:
		return 0
	if ok[1] != null and u[1] != ok[1]:
		return 1
	return -1


## Odevzdání Pembokovi: první špatná karta určí radu podle počtu pokusů (prototyp: vyhodnot)
func _vyhodnotit() -> void:
	if _konec:
		return
	_vybrana = ""
	_komentar.text = ""
	_ukaz_zapis("")
	_prekresli()
	var spatne: Array = KONTROLA.filter(func(id: String) -> bool:
		return (id != "babicka" or znama) and _chyba(id) >= 0)
	if spatne.size() > 0:
		Zvuk.efekt("spatne")
		Globals.m02_pokusy += 1
		var id: String = spatne[0]
		var osa := _chyba(id)
		var pokusy: int = Globals.m02_pokusy
		var klic := "ch1_m02_spatne"
		if pokusy <= 2:
			if id == "predseda":
				klic = "ch1_m02_predseda_stred"
			elif id == "babicka" and not Globals.m02_umisteni.has("babicka"):
				klic = "ch1_m02_babicka_chybi"
			await _pembok(klic)
		elif pokusy <= 4:
			await _pembok("ch1_m02_rada_vliv" if osa == 0 else "ch1_m02_rada_zajem", [tr(NAZVY[id])])
		else:
			var ok: Array = SPRAVNE[id]
			if osa == 0:
				klic = "ch1_m02_rada_nahoru" if ok[0] else "ch1_m02_rada_dolu"
			else:
				klic = "ch1_m02_rada_doprava" if ok[1] else "ch1_m02_rada_doleva"
			await _pembok(klic, [tr(NAZVY[id])])
		return
	if not znama and not Globals.m02_babicka_upozorneni:
		# Bez mapy a obojku chybí karta pod rampou: Pembok jednou upozorní, pak to přijme
		Globals.m02_babicka_upozorneni = true
		await _pembok("ch1_m02_babicka_chybi")
		return
	# Hotovo: Pembok projde kvadranty jeden po druhém. U každého se křídou objeví, co s takovými
	# lidmi dělat, a krátký výklad proč; dál se jde až klepnutím (nic nezmizí samo).
	_konec = true
	Zvuk.efekt("spravne")
	_ukaz_zapis("")
	for b: Button in _tlacitka_hry:
		b.visible = false
	_tl_dal.visible = true
	for i: int in PORADI_VYKLADU:
		_stitky[i].visible = true
		_komentuj("ch1_m02_vyklad_%d" % i)
		await _dal
		Zvuk.umlc()
	_komentuj("ch1_m02_hotovo")
	await _dal
	Zvuk.umlc()
	visible = false
	await C.player.say("ch1_m02_hotovo_ruda")
	await I.Pembok.rada("ch1_m02_hotovo_pembok")
	Globals.m02_hotovo = true
	if znama and Globals.c1_babicka.is_empty():
		Globals.c1_babicka = "odhalena"
	zavreno.emit()


## Pembokova replika: okno se schová, aby byla vidět, a pak zase ukáže
func _pembok(klic: String, dosad: Variant = null) -> void:
	visible = false
	await I.Pembok.rada(klic, dosad)
	visible = true


func _zavrit() -> void:
	if _konec:
		return
	Zvuk.umlc()
	zavreno.emit()


## Popisek psaný křídou na tabuli (bílou, osy a poznámky žlutou)
func _kridou(l: Label, barva := Styl.KRIDA) -> Label:
	l.add_theme_color_override("font_color", barva)
	return l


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
