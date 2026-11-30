# Řazení kartotéky (P1.5, malá hádanka; D99, vzhled D105): překryvné okno s jedním velkým
# šuplíkem viděným zepředu a trochu shora, ve kterém visí za sebou šest barevných závěsných
# složek, každá jeden projekt. Složky jsou celé a vykukují jedna přes druhou; přední deska
# šuplíku je nakreslená přes ně, takže v něm opravdu stojí. Na záložce je jen název; klepnutí
# složku povytáhne a vedle šuplíku se položí lístek, který v ní je. Letopočty na lístcích nejsou.
# Každý lístek říká, kvůli čemu projekt začal, a ten důvod je vždycky jiný projekt: při stavbě
# mostu spadla římsa (lešení), po lešení se nechtělo lézt (výtah), výtah nejel (rozhlas), rozhlas
# ohlásil kometu (Archa), Archa odčerpala vodu (kašna). Hráč složky řadí od příčiny k následku
# šipkami na vytaženém lístku (posunou vybranou složku dozadu nebo dopředu). Kde řetěz začíná,
# řekne Lumírova kniha (most je první zápis).
# Vyhodnocení: Lumír čte řetěz odshora, dokud dává smysl. Čísla složek, které na sebe navazují,
# zezelenají, první, která nenavazuje, zčervená a Lumír řekne, co mu chybí. Správné pořadí vydá
# původní zadání, abecední pořadí Lumír okomentuje zvlášť.
# Okno se při replikách schová, aby byly vidět, a po nich se zase ukáže; rozpracované pořadí
# zůstává ve stavu archivu i po zavření. Vytváří se celé v kódu (bez scény), ovládání myší i prstem.
extends CanvasLayer

signal zavreno

## Lístky v pořadí, v jakém leží v kartotéce na začátku, s klíči textů
const LISTKY := {
	"kasna": "ch1_listek_kasna",
	"archa": "ch1_listek_archa",
	"vytah": "ch1_listek_vytah",
	"rozhlas": "ch1_listek_rozhlas",
	"most": "ch1_listek_most",
	"leseni": "ch1_listek_leseni",
}
## Od příčiny k následku
const SPRAVNE := ["most", "leseni", "vytah", "rozhlas", "archa", "kasna"]
## Seřazeno abecedně podle názvů projektů (chybný pokus: „Jsme archiv, ne telefonní seznam.“)
const ABECEDNE := ["archa", "leseni", "rozhlas", "vytah", "most", "kasna"]

# Paleta stylové bible: okr, rez, tmavě hnědé obrysy, žlutý akcent
const Styl := preload("res://game/obrazovky/styl.gd")
const BARVA_PAPIR := Color("f3e4c2")
const BARVA_LISTEK := Color("fbf3dc")
const BARVA_OBRYS := Color("4a2e14")
const BARVA_TEXT := Color("3a2614")
const BARVA_VYBER := Color("e9b52a")
const BARVA_TLACITKO := Color("c9743a")
const BARVA_TLACITKO_HLAVNI := Color("3f7d76")
## Barva čísla složek, které na sebe podle Lumíra navazují, a první, která nenavazuje
const BARVA_NAVAZUJE := Color("1f6b2a")
const BARVA_ZLOM := Color("b3261a")
## Složky: barva (odstín světlé složky) a místo záložky (0 vlevo, 1 uprostřed, 2 vpravo).
## Patří projektu, ne místu v šuplíku, takže se složka pozná i po přeřazení.
const SLOZKY := {
	"most": [Color("9cc3d8"), 0], "leseni": [Color("e6c36e"), 1], "vytah": [Color("dd9a6a"), 2],
	"rozhlas": [Color("a8c68a"), 0], "archa": [Color("dc8f84"), 1], "kasna": [Color("8fd0c6"), 2],
}
const ZALOZKA := preload("res://grafika/minihry/slozka_zalozka.png")
const TELO := preload("res://grafika/minihry/slozka_telo.png")
const SUPLIK := preload("res://grafika/minihry/razeni.png")
const PREDEK := preload("res://grafika/minihry/suplik_predek.png")
## Kde v obrázku šuplíku začíná přední deska (kreslí se přes složky) a o kolik je šuplík
## v ploše posunutý dolů, aby nad ním bylo místo na záložky zadních složek
const PREDEK_Y := 362.0
const NAD_SUPLIKEM := 46.0
## Koleje, na kterých složky visí: levá a pravá, vzadu a vpředu (body obrázku šuplíku,
## tools/grafika/podklady_miniher.py prvky je vypíše)
const KOLEJ_LEVA := [Vector2(158, 19), Vector2(38, 366)]
const KOLEJ_PRAVA := [Vector2(833, 19), Vector2(961, 366)]
## Hloubka první (zadní) složky a rozestup dalších, v podílu délky kolejí
const HLOUBKA_PRVNI := 0.09
const HLOUBKA_KROK := 0.158
## Tyčka s háčky je v obrázku těla složky takhle hluboko pod horním okrajem (při plné šířce)
const TYCKA := 24.0
## Záložka: štítek na ní, a jak hluboko pod jejím vrškem je horní hrana zadního listu složky
const STITEK := Rect2(22, 14, 183, 39)
const ZALOZKA_NAD_HRANOU := 39.0
const MISTA_ZALOZEK := [0.2, 0.5, 0.8]

var poradi: Array = []
var _vybrany := 0
var _radky: Array = []
var _nahled_nazev: Label
var _nahled_text: Label
var _sipka_vys: Button
var _sipka_niz: Button
var _okno: Control
## Kolik lístků odshora na sebe při posledním čtení navazovalo; -1 = od posledního čtení se
## pořadí změnilo a značky se neukazují
var _navazuje := -1


func _init() -> void:
	layer = 12


func _ready() -> void:
	var stav = R.Archiv.state
	var ulozene: Array = stav.razeni_poradi
	var plati: bool = ulozene.size() == LISTKY.size() \
		and ulozene.all(func(id) -> bool: return LISTKY.has(id))
	poradi = ulozene.duplicate() if plati else LISTKY.keys()
	_postav()
	_prekresli()


#region Public #####################################################################################
## Ukáže okno a počká, až ho hráč zavře (nebo až lístky seřadí)
func spust() -> void:
	G.block()
	await zavreno
	G.unblock()
	queue_free()


#endregion

func _exit_tree() -> void:
	Styl.sada = ""


#region Private ####################################################################################
func _postav() -> void:
	Styl.sada = "razeni"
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
	# Shora: nadpis a návod (světlým písmem na ztmavené scéně), šuplík, tlačítka na střed
	var cele := VBoxContainer.new()
	cele.add_theme_constant_override("separation", 6)
	cele.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stred.add_child(cele)

	var titulek := Label.new()
	titulek.text = tr("ch1_hs_kartoteka")
	titulek.add_theme_font_size_override("font_size", 40)
	titulek.add_theme_color_override("font_color", BARVA_LISTEK)
	titulek.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cele.add_child(titulek)

	var navod := Label.new()
	navod.text = tr("ch1_kartoteka_navod")
	navod.add_theme_font_size_override("font_size", 24)
	navod.add_theme_color_override("font_color", BARVA_LISTEK)
	navod.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	navod.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	navod.custom_minimum_size = Vector2(1100, 0)
	cele.add_child(navod)

	# Podklad (D107): šuplík zepředu a trochu shora. Složky v něm visí za sebou na kolejích,
	# zadní je výš a užší (perspektiva), každá přední zakrývá spodek té za ní a všechny zakrývá
	# přední deska šuplíku. Lístek z vybrané složky leží vedle šuplíku.
	var radek := HBoxContainer.new()
	radek.add_theme_constant_override("separation", 18)
	radek.alignment = BoxContainer.ALIGNMENT_CENTER
	cele.add_child(radek)
	_okno = Control.new()
	_okno.custom_minimum_size = Vector2(SUPLIK.get_width(), SUPLIK.get_height() + NAD_SUPLIKEM)
	# složky jsou vyšší než šuplík: co by čouhalo pod jeho přední deskou, se ořízne
	_okno.clip_contents = true
	radek.add_child(_okno)
	var suplik := TextureRect.new()
	suplik.texture = SUPLIK
	suplik.position = Vector2(0, NAD_SUPLIKEM)
	suplik.mouse_filter = Control.MOUSE_FILTER_STOP
	_okno.add_child(suplik)
	for i in LISTKY.size():
		var telo := TextureRect.new()
		telo.texture = TELO
		telo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		telo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_okno.add_child(telo)
		var zalozka := TextureRect.new()
		zalozka.texture = ZALOZKA
		zalozka.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_okno.add_child(zalozka)
		var napis := Label.new()
		napis.size = STITEK.size
		napis.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		napis.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		napis.clip_text = true
		napis.add_theme_color_override("font_color", BARVA_TEXT)
		napis.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_okno.add_child(napis)
		# pořadí je napsané vlevo na zadním listu složky
		var cislo := Label.new()
		cislo.size = Vector2(40, 30)
		cislo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_okno.add_child(cislo)
		_radky.append({cislo = cislo, telo = telo, zalozka = zalozka, napis = napis})
	# přední deska šuplíku přes spodky složek
	var predek := TextureRect.new()
	predek.texture = PREDEK
	predek.position = Vector2(0, NAD_SUPLIKEM + PREDEK_Y)
	predek.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_okno.add_child(predek)
	# Klepnutí kamkoli na viditelný pruh složky (záložku i hřbet) ji povytáhne a ukáže lístek
	for i in LISTKY.size():
		var klik := Button.new()
		klik.flat = true
		for stav in ["normal", "hover", "pressed", "focus"]:
			klik.add_theme_stylebox_override(stav, StyleBoxEmpty.new())
		klik.pressed.connect(_na_listek.bind(i))
		_okno.add_child(klik)
		_radky[i].klik = klik

	# Lístek z vybrané složky: název projektu, co je na něm napsáno, a šipky, kterými se
	# složka posune v šuplíku dozadu (nahoru) nebo dopředu
	var karta := PanelContainer.new()
	karta.custom_minimum_size = Vector2(300, 540)
	karta.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	karta.add_theme_stylebox_override("panel", Styl.malovany("listek", Vector2(26, 22)))
	radek.add_child(karta)
	var na_karte := VBoxContainer.new()
	na_karte.add_theme_constant_override("separation", 16)
	karta.add_child(na_karte)
	_nahled_nazev = Label.new()
	_nahled_nazev.add_theme_font_size_override("font_size", 31)
	_nahled_nazev.add_theme_color_override("font_color", BARVA_TLACITKO.darkened(0.3))
	_nahled_nazev.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	na_karte.add_child(_nahled_nazev)
	_nahled_text = Label.new()
	_nahled_text.add_theme_font_size_override("font_size", 26)
	_nahled_text.add_theme_color_override("font_color", BARVA_TEXT)
	_nahled_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_nahled_text.custom_minimum_size = Vector2(240, 0)
	_nahled_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	na_karte.add_child(_nahled_text)
	var sipky := HBoxContainer.new()
	sipky.add_theme_constant_override("separation", 14)
	sipky.alignment = BoxContainer.ALIGNMENT_CENTER
	na_karte.add_child(sipky)
	_sipka_vys = _sipka("▲", func() -> void: _posun(_vybrany, -1))
	_sipka_vys.set_meta("klic", "nahoru")
	sipky.add_child(_sipka_vys)
	_sipka_niz = _sipka("▼", func() -> void: _posun(_vybrany, 1))
	_sipka_niz.set_meta("klic", "dolu")
	sipky.add_child(_sipka_niz)

	var tlacitka := HBoxContainer.new()
	tlacitka.add_theme_constant_override("separation", 16)
	tlacitka.alignment = BoxContainer.ALIGNMENT_CENTER
	cele.add_child(tlacitka)
	tlacitka.add_child(_tlacitko(tr("ui_zavrit"), BARVA_TLACITKO, _zavrit))
	tlacitka.add_child(_tlacitko(tr("ui_razeni_archa"), BARVA_TLACITKO, _vzit_archu))
	tlacitka.add_child(_tlacitko(tr("ui_razeni_hotovo"), BARVA_TLACITKO_HLAVNI, _vyhodnotit))


## Název projektu (první věta lístku) a zbytek textu lístku
func _casti(id: String) -> PackedStringArray:
	var text := tr(LISTKY[id])
	var konec := text.find(". ")
	if konec < 0:
		return [text, ""]
	return [text.substr(0, konec), text.substr(konec + 2)]


func _prekresli() -> void:
	var pismo: Font = _okno.get_theme_default_font()
	var pocet := _radky.size()
	for i in pocet:
		var r: Dictionary = _radky[i]
		var id: String = poradi[i]
		var vybrany := i == _vybrany
		var barva: Color = SLOZKY[id][0]
		if vybrany:
			barva = barva.lightened(0.45)
		# Složka visí na kolejích v hloubce t: vzadu je výš a užší, vpředu níž a širší
		var t := HLOUBKA_PRVNI + i * HLOUBKA_KROK
		var levy: Vector2 = KOLEJ_LEVA[0].lerp(KOLEJ_LEVA[1], t)
		var pravy: Vector2 = KOLEJ_PRAVA[0].lerp(KOLEJ_PRAVA[1], t)
		var sirka := pravy.x - levy.x + 20.0
		var meritko := sirka / TELO.get_width()
		# vybraná složka je povytažená nahoru
		var horni := NAD_SUPLIKEM + levy.y - TYCKA * meritko - (16.0 if vybrany else 0.0)
		r.telo.position = Vector2(levy.x - 10.0, horni)
		r.telo.size = Vector2(sirka, TELO.get_height() * meritko)
		r.telo.modulate = barva
		var x: float = levy.x - 10.0 + sirka * MISTA_ZALOZEK[SLOZKY[id][1]] - ZALOZKA.get_width() / 2.0
		r.zalozka.position = Vector2(x, horni - ZALOZKA_NAD_HRANOU + 4.0 * meritko)
		r.zalozka.modulate = barva
		# název na štítku záložky; dlouhý (anglický) se zmenší, aby se vešel
		var nazev := _casti(id)[0]
		var velikost := 23
		while velikost > 15 and pismo.get_string_size(nazev, HORIZONTAL_ALIGNMENT_LEFT, -1, velikost).x > STITEK.size.x - 6:
			velikost -= 1
		r.napis.text = nazev
		r.napis.add_theme_font_size_override("font_size", velikost)
		r.napis.position = r.zalozka.position + STITEK.position
		r.cislo.text = "%d." % (i + 1)
		r.cislo.add_theme_font_size_override("font_size", roundi(30.0 * meritko))
		r.cislo.position = Vector2(levy.x + 34.0 * meritko, horni + 5.0 * meritko)
		var barva_cisla := BARVA_TEXT
		if _navazuje >= 0 and i < _navazuje:
			barva_cisla = BARVA_NAVAZUJE
		elif _navazuje >= 0 and i == _navazuje:
			barva_cisla = BARVA_ZLOM
		r.cislo.add_theme_color_override("font_color", barva_cisla)
		# Klepací plocha: od vršku záložky po vršek další složky (u přední po přední desku)
		var dalsi_t := HLOUBKA_PRVNI + (i + 1) * HLOUBKA_KROK
		var spodek := NAD_SUPLIKEM + (KOLEJ_LEVA[0].lerp(KOLEJ_LEVA[1], dalsi_t).y - TYCKA * meritko \
			if i < pocet - 1 else PREDEK_Y)
		var vrsek := NAD_SUPLIKEM + levy.y - TYCKA * meritko - ZALOZKA_NAD_HRANOU
		r.klik.position = Vector2(levy.x - 10.0, vrsek)
		r.klik.size = Vector2(sirka, maxf(spodek - vrsek, 30.0))
		# pro automatický průchod (krok klepni): složka podle klíče lístku
		r.klik.set_meta("klic", LISTKY[id])
	_vybrany = clampi(_vybrany, 0, poradi.size() - 1)
	var casti := _casti(poradi[_vybrany])
	_nahled_nazev.text = casti[0]
	_nahled_text.text = casti[1]
	_sipka_vys.disabled = _vybrany == 0
	_sipka_niz.disabled = _vybrany == poradi.size() - 1
	R.Archiv.state.razeni_poradi = poradi.duplicate()


## Klepnutí na složku: povytáhne ji a ukáže její lístek
func _na_listek(i: int) -> void:
	_vybrany = i
	_prekresli()


## Šipka na lístku: posune vybranou složku o místo dozadu (nahoru) nebo dopředu; výběr jde s ní
func _posun(i: int, o: int) -> void:
	var j := i + o
	if j < 0 or j >= poradi.size():
		return
	var p = poradi[i]
	poradi[i] = poradi[j]
	poradi[j] = p
	_vybrany = j
	_navazuje = -1
	_prekresli()


## Lumír čte řetěz odshora, dokud lístky navazují; u prvního, který nenavazuje, řekne proč
func _vyhodnotit() -> void:
	visible = false
	if poradi == SPRAVNE:
		Zvuk.efekt("spravne")
		await C.Lumir.say("ch1_kartoteka_retez_1")
		await C.Lumir.say("ch1_kartoteka_retez_2")
		await C.player.say("ch1_kartoteka_retez_ruda")
		await C.player.say("ch1_kartoteka_hotovo_1")
		await C.Lumir.say("ch1_kartoteka_hotovo_2")
		await I.Zadani.add()
		R.Archiv.state.zadani_vydano = true
		R.Archiv.state.razeni_poradi = []
		zavreno.emit()
		return
	Zvuk.efekt("spatne")
	if poradi == ABECEDNE:
		_navazuje = -1
		await C.Lumir.say("ch1_kartoteka_abecedne")
	else:
		var zlom := 0
		while poradi[zlom] == SPRAVNE[zlom]:
			zlom += 1
		_navazuje = zlom
		if zlom == 0:
			# nahoře není most: řetěz nemá kde začít
			await C.Lumir.say("ch1_kartoteka_zacatek")
		else:
			# lístek, který přišel moc brzo: jeho příčina v řadě nad ním chybí
			await C.Lumir.say("ch1_kartoteka_zlom_%s" % poradi[zlom])
	_prekresli()
	visible = true


## Vzít lístek Archy bez řazení: Lumír přílohu nevydá (chybný pokus z karty puzzlu)
func _vzit_archu() -> void:
	visible = false
	await C.Lumir.say("ch1_lumir_priloha_stop")
	visible = true


func _zavrit() -> void:
	zavreno.emit()


func _sipka(znak: String, akce: Callable) -> Button:
	var b := Button.new()
	b.text = znak
	b.custom_minimum_size = Vector2(72, 64)
	b.add_theme_font_size_override("font_size", 30)
	Styl.malovane_tlacitko(b, "tlacitko", Vector2(8, 4))
	for stav in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(stav, BARVA_TEXT)
	b.add_theme_color_override("font_disabled_color", BARVA_TEXT.lightened(0.5))
	b.pressed.connect(akce)
	return b


func _tlacitko(text: String, barva: Color, akce: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 70)
	b.add_theme_font_size_override("font_size", 30)
	Styl.malovane_tlacitko(b, "stitek_petrolej" if barva == BARVA_TLACITKO_HLAVNI else "stitek_rez",
		Vector2(26, 8))
	for stav in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(stav, Color.WHITE)
	b.pressed.connect(akce)
	return b


#endregion
