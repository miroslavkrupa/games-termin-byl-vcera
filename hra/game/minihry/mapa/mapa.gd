# Mapa do neznáma (M06, P2.7): Ruda kreslí cestu, Bára řeku, mezi nimi tři mosty (trup se
# zavírá, zkouška nástupu na rampě, start). Mapa má 8 sloupců po třech dnech, nahoře cestu,
# dole řeku. Mlha ustupuje po mostech: u každého hráč vybere bod na cestě (přesný, nebo
# mlhavý) a dlaždici řeky (podrobnou, nebo hrubou) a tlačítkem „Mlha ustoupí“ zjistí, jestli
# most drží. Pravidla podle prototypu (prototyp/kapitola2.js, minihra m06; plán výroby
# docs/16-plan-kapitoly-2.md, otázka Q1):
# - most drží, když má cesta přesný bod a řeka k němu dorazila hrubou dlaždicí;
# - podrobná dlaždice řeky se v mlze rozplyne, mlhavý bod cesty most neudrží; tyhle chyby jde
#   dvakrát opravit (Bára při důvěře poradí),
# - kotva „dva dny“ (K5): rampa se natáhne o sloupec později a most u nástupu nemá pevný bod,
# - bezpečnostní systém u Báry: start nestihne podpis; interiér u Rudy se jen překresluje,
# - Gantt na všechno (bez řeky) a krabice na všechno (bez pevných bodů): drží jen start.
# Výsledek: c2_mosty (seznam mostů, které drží, nebo "zadny"). Přeskočení: Pembok nakreslí
# rovnou čáru, drží jen start. Vrací true, když je mapa nakreslená.
extends "res://game/kapitola2/okno.gd"

## Kolik dní zbývá v jednotlivých sloupcích mapy
const SLOUPCE := [25, 22, 19, 16, 13, 10, 7, 4]
## Mosty: id, sloupec (od nuly), klíče dlaždic cesty (přesná, mlhavá) a řeky (podrobná, hrubá)
const MOSTY := [
	{id = "trup", sloupec = 2, presna = "ch2_m06_cesta_trup", mlhava = "ch2_m06_cesta_trup_mlhava",
		podrobna = "ch2_m06_reka_rizeni_podrobna", hruba = "ch2_m06_reka_rizeni_hruba"},
	{id = "nastup", sloupec = 5, presna = "ch2_m06_cesta_rampa", mlhava = "ch2_m06_cesta_rampa_mlhava",
		podrobna = "ch2_m06_reka_nastup_podrobna", hruba = "ch2_m06_reka_nastup_hruba"},
	{id = "start", sloupec = 7, presna = "ch2_m06_cesta_podpis", mlhava = "ch2_m06_cesta_podpis_mlhava",
		podrobna = "ch2_m06_reka_aplikace_podrobna", hruba = "ch2_m06_reka_aplikace_hruba"},
]
const BARVA_CESTA := Color("d9b98a")
const BARVA_REKA := Color("9cc4c8")
const BARVA_MLHA := Color("ecefe8")

## U kterého mostu hráč je (0–2), co u něj vybral a co už je na mapě položené
var _krok := 0
var _cesta := ""
var _reka := ""
var _pokusy := 0
## id mostu → {cesta, reka, drzi}
var _polozeno := {}
var _bunky_cesta: Array[PanelContainer] = []
var _bunky_reka: Array[PanelContainer] = []
var _bunky_most: Array[Label] = []
var _nabidka_cesta: HFlowContainer
var _nabidka_reka: HFlowContainer
var _tl_mlha: Button
var _rampa: Label


func _init() -> void:
	super()
	nazev = "ch2_m06_nazev"
	navod = "ch2_m06_navod"
	podklad = "mapa"
	nadpis_venku = true


func _obsah() -> void:
	_rampa = Styl.popisek("ch2_m06_rampa_kotva" if Globals.c2_odhad == "kotva" else "ch2_m06_rampa_realna",
		24, Styl.REZ.darkened(0.3))
	_sloupec.add_child(_rampa)
	var mrizka := GridContainer.new()
	mrizka.columns = SLOUPCE.size() + 1
	mrizka.add_theme_constant_override("h_separation", 4)
	mrizka.add_theme_constant_override("v_separation", 4)
	_sloupec.add_child(mrizka)
	# záhlaví: kolik dní zbývá
	mrizka.add_child(Control.new())
	for dny: int in SLOUPCE:
		var l := Styl.popisek("", 22, Styl.TEXT)
		l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		l.text = tr("ui_m06_zbyva") % dny
		mrizka.add_child(l)
	mrizka.add_child(_nadpis_radku("ui_m06_cesta"))
	for i in SLOUPCE.size():
		_bunky_cesta.append(_bunka(mrizka))
	mrizka.add_child(Control.new())
	for i in SLOUPCE.size():
		var l := Styl.popisek("", 18, Styl.PETROLEJ.darkened(0.25))
		l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		l.custom_minimum_size = Vector2(136, 54)
		mrizka.add_child(l)
		_bunky_most.append(l)
	mrizka.add_child(_nadpis_radku("ui_m06_reka"))
	for i in SLOUPCE.size():
		_bunky_reka.append(_bunka(mrizka))
	# nabídka dlaždic pro most, u kterého mlha zrovna stojí
	_nabidka_cesta = pole(tr("ui_m06_cesta"), _sloupec, 64)
	_nabidka_reka = pole(tr("ui_m06_reka"), _sloupec, 64)


func _tlacitka() -> void:
	_rada.add_child(tlacitko("ui_zavrit", _zavrit))
	_rada.add_child(tlacitko("ui_preskocit", _preskocit, Styl.PETROLEJ))
	_tl_mlha = tlacitko("ui_m06_mlha", _mlha)
	_rada.add_child(_tl_mlha)


func _prekresli() -> void:
	var most: Dictionary = MOSTY[mini(_krok, MOSTY.size() - 1)]
	# Mapa: odkryté sloupce (po současný most) mají barvu cesty a řeky, zbytek je mlha
	for i in SLOUPCE.size():
		var odkryto: bool = i <= most.sloupec
		_vypln(_bunky_cesta[i], BARVA_CESTA if odkryto else BARVA_MLHA, "")
		_vypln(_bunky_reka[i], BARVA_REKA if odkryto and _reka_je() else BARVA_MLHA, "")
		_bunky_most[i].text = ""
	for m: Dictionary in MOSTY:
		_bunky_most[m.sloupec].text = "⌒ " + tr("ch2_m06_most_%s" % m.id)
		if _polozeno.has(m.id):
			var p: Dictionary = _polozeno[m.id]
			_vypln(_bunky_cesta[m.sloupec], BARVA_CESTA, tr(m[p.cesta]) if p.cesta else "")
			_vypln(_bunky_reka[m.sloupec], BARVA_REKA if _reka_je() else BARVA_MLHA, tr(m[p.reka]) if p.reka else "")
			_bunky_most[m.sloupec].text += "\n" + tr("ui_m06_most_drzi" if p.drzi else "ui_m06_most_nedrzi")
	# Nabídka dlaždic pro současný most
	for nabidka: Control in [_nabidka_cesta, _nabidka_reka]:
		for dite in nabidka.get_children():
			nabidka.remove_child(dite)
			dite.queue_free()
	if _krok < MOSTY.size():
		for druh: String in _druhy_cesty():
			var b := listek(tr(most[druh]), _vyber.bind("cesta", druh))
			obarvi(b, _cesta == druh)
			_nabidka_cesta.add_child(b)
		if _reka_je():
			for druh: String in ["podrobna", "hruba"]:
				var b := listek(tr(most[druh]), _vyber.bind("reka", druh))
				obarvi(b, _reka == druh)
				_nabidka_reka.add_child(b)
		else:
			var b := listek(tr("ch2_m06_reka_zadna"), func(): pass)
			b.disabled = true
			_nabidka_reka.add_child(b)
	# Řeku jde nechat prázdnou (most pak nedrží: „Řeka k mostu nedotekla.“), cestu ne
	_tl_mlha.disabled = _cesta.is_empty()


## Řeka na mapě není, když zůstal Gantt na všechno
func _reka_je() -> bool:
	return Globals.c2_rozdeleni != "gantt"


## V krabici na všechno nejsou pevné body: cesta má jen mlhavé dlaždice
func _druhy_cesty() -> Array:
	return ["mlhava"] if Globals.c2_rozdeleni == "krabice" else ["presna", "mlhava"]


func _vyber(co: String, druh: String) -> void:
	if co == "cesta":
		_cesta = "" if _cesta == druh else druh
	else:
		_reka = "" if _reka == druh else druh
	Zvuk.efekt("polozit")
	_prekresli()


## Mlha ustoupí: vyhodnotí most, u kterého hráč stojí, a odkryje mapu k dalšímu
func _mlha() -> void:
	var most: Dictionary = MOSTY[_krok]
	var jedna_metodika: bool = Globals.c2_rozdeleni in ["gantt", "krabice"]
	var drzi := false
	var chyba := ""
	var opravitelna := false
	if jedna_metodika:
		drzi = most.id == "start"
	elif _cesta != "presna":
		chyba = "ch2_m06_chyba_cesta"
		opravitelna = true
	elif _reka == "podrobna":
		chyba = "ch2_m06_chyba_podrobna"
		opravitelna = true
	elif _reka.is_empty():
		chyba = "ch2_m06_chyba_reka"
		opravitelna = true
	elif most.id == "nastup" and Globals.c2_odhad == "kotva":
		chyba = "ch2_m06_kotva"
	elif most.id == "start" and Globals.c2_bezpecnost != "ruda":
		chyba = "ch2_m06_bezpecnost_reka"
	else:
		drzi = true
	if opravitelna and _pokusy < 2:
		# Opravitelnou chybu jde zkusit znovu (nejvýš dvakrát za celou mapu)
		_pokusy += 1
		Zvuk.efekt("spatne")
		await _rekni_bez_bary(chyba)
		if Globals.c1_bara_vyslechnuta >= 2:
			await rekni("ch2_m06_bara_rada")
		_cesta = ""
		_reka = ""
		_prekresli()
		return
	_polozeno[most.id] = {cesta = _cesta, reka = _reka if _reka_je() else "", drzi = drzi}
	Zvuk.efekt("spravne" if drzi else "spatne")
	if chyba:
		await _rekni_bez_bary(chyba)
	if _krok == 0:
		# Po prvním kroku mlhy je vidět, co s mapou udělalo rozdělení Archy
		if Globals.c2_rozdeleni == "gantt":
			await rekni("ch2_m06_gantt")
		elif Globals.c2_rozdeleni == "krabice":
			await rekni("ch2_m06_krabice")
		elif Globals.c2_interier == "ruda":
			await rekni("ch2_m06_interier_cesta")
	_krok += 1
	_cesta = ""
	_reka = ""
	if _krok < MOSTY.size():
		_prekresli()
		return
	var drzi_mosty: Array = []
	for m: Dictionary in MOSTY:
		if _polozeno[m.id].drzi:
			drzi_mosty.append(m.id)
	_dokonci(drzi_mosty)


## Bářina věta o rozplynuté dlaždici: při nízké důvěře ji řekne Pembok (Bára kreslí mlčky)
func _rekni_bez_bary(klic: String) -> void:
	if klic == "ch2_m06_chyba_podrobna" and Globals.c1_bara_vyslechnuta < 2:
		_mluvi = true
		visible = false
		await K2.rekni(klic, null, "Pembok")
		G.block()
		visible = true
		_mluvi = false
	else:
		await rekni(klic)


func _preskocit() -> void:
	await rekni("ch2_m06_preskocit")
	_dokonci(["start"], true)


func _dokonci(mosty: Array, preskoceno := false) -> void:
	Globals.c2_mosty = "-".join(mosty) if not mosty.is_empty() else "zadny"
	if not preskoceno:
		_prekresli()
		# Bářino „tomuhle plánu věřím“ při nízké důvěře nezazní; mapu zhodnotí Pembok
		if mosty.size() >= 2 and Globals.c1_bara_vyslechnuta >= 2:
			await rekni("ch2_m06_hotovo")
		elif mosty.size() < 2:
			await rekni("ch2_m06_hotovo_slabe")
	hotovo(true)


func _nadpis_radku(klic: String) -> Label:
	var l := Styl.popisek(klic, 26, Styl.TEXT, HORIZONTAL_ALIGNMENT_RIGHT)
	l.custom_minimum_size = Vector2(110, 0)
	return l


func _bunka(kam: Control) -> PanelContainer:
	var b := PanelContainer.new()
	b.custom_minimum_size = Vector2(136, 74)
	var l := Label.new()
	l.add_theme_font_size_override("font_size", 18)
	l.add_theme_color_override("font_color", Styl.TEXT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(130, 0)
	b.add_child(l)
	kam.add_child(b)
	return b


func _vypln(bunka: PanelContainer, barva: Color, text: String) -> void:
	bunka.add_theme_stylebox_override("panel", Styl.ramecek(barva, Styl.OBRYS, 2, 6, Vector2(4, 4)))
	(bunka.get_child(0) as Label).text = text
