# Jak sníst slona (M04, P2.1): slon z rozdělané práce stojí v bráně hangáru a praskne tam, kde
# Ruda nakreslí křídou čáru. Pravidla a texty podle návrhu (docs/kapitoly/02-planovani.md, M04)
# a prototypu (prototyp/kapitola2.js, minihra m04):
# - kamenná půlka (rampa, trup, pohon, bezpečnostní systém): hráč vybírá kusy, které se odvezou.
#   Kus „celý naráz“ slon odmítne hned (nevejde se do kolečka). Kus, který krájí něco podruhé
#   (pilíře a motory, poklopy a pojistky), projde, ale při odvozu se drolí: překryv. Správný kus,
#   který zůstal na slonovi, je mezera. c2_rozpad = mezery + překryvy (nejvýš 3).
# - mlžná půlka (řídicí systém, aplikace, nástup, interiér): ukousnout jde jen nejbližší kousek,
#   kus z hloubi mlhy se rozplyne. Výsledek to nemění, jen ukazuje rozdíl obou půlek.
# Tlačítko „Stačí, odvezte to!“ jde stisknout kdykoli, přeskočení nechá porcovat Pemboka
# (c2_rozpad = 3). Vrací true, když je brána volná.
extends "res://game/kapitola2/okno.gd"

## Kamenná půlka: část → kusy [id, druh]; druh "" = správný kus, "velky", "prekryv"
const KAMEN := [
	["rampa", [["draha", ""], ["pilire", ""], ["plosina", ""], ["rampa_cela", "velky"]]],
	["trup", [["kostra", ""], ["plast", ""], ["poklopy", ""], ["trup_cely", "velky"]]],
	["pohon", [["motory", ""], ["nadrze", ""], ["pilire_motory", "prekryv"]]],
	["bezpecnost", [["pojistky", ""], ["vypnuti", ""], ["poklopy_pojistky", "prekryv"]]],
]
const MLHA := ["rizeni", "aplikace", "nastup", "interier"]

## Vybrané kusy kamenné půlky a ukousnuté části mlžné půlky
var _vybrano: Array[String] = []
var _ukousnuto: Array[String] = []
var _rozplynuti := 0
var _kusy := {}
var _blizke := {}


func _init() -> void:
	super()
	nazev = "ch2_m04_nazev"
	navod = "ch2_m04_navod"
	# Podklad: vlevo kamenná deska, vpravo mlha, přes obě křídou nakreslený slon
	podklad = "slon"
	nadpis_venku = true
	# anglické názvy kusů jsou delší a zalamují se do dvou řad: lístky jsou proto nižší
	vyska_listku = 40.0


func _obsah() -> void:
	var pulky := HBoxContainer.new()
	pulky.add_theme_constant_override("separation", 44)
	_sloupec.add_child(pulky)
	var kamen := VBoxContainer.new()
	kamen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pulky.add_child(kamen)
	kamen.add_child(Styl.popisek("ui_m04_kamen", 30, Styl.REZ.darkened(0.3)))
	for cast: Array in KAMEN:
		var obsah := pole(tr("ch2_m04_cast_%s" % cast[0]), kamen)
		for kus: Array in cast[1]:
			var b := listek(tr("ch2_m04_kus_%s" % kus[0]), _na_kus.bind(kus[0], kus[1]), 21)
			_kusy[kus[0]] = b
			obsah.add_child(b)
	# vlevo dole stojí na desce kolečko: kusy končí nad ním
	var kolecko := Control.new()
	kolecko.custom_minimum_size = Vector2(0, 54)
	kamen.add_child(kolecko)
	var mlha := VBoxContainer.new()
	mlha.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pulky.add_child(mlha)
	mlha.add_child(Styl.popisek("ui_m04_mlha", 30, Styl.PETROLEJ.darkened(0.2)))
	for cast: String in MLHA:
		var obsah := pole(tr("ch2_m04_cast_%s" % cast), mlha)
		var blizko := listek(tr("ch2_m04_mlha_%s_blizko" % cast), _na_mlhu.bind(cast, true), 21)
		_blizke[cast] = blizko
		obsah.add_child(blizko)
		var daleko := listek(tr("ch2_m04_mlha_%s_daleko" % cast), _na_mlhu.bind(cast, false), 21)
		obarvi(daleko, false, true)
		obsah.add_child(daleko)


func _tlacitka() -> void:
	_rada.add_child(tlacitko("ui_zavrit", _zavrit))
	_rada.add_child(tlacitko("ui_preskocit", _preskocit, Styl.PETROLEJ))
	_rada.add_child(tlacitko("ui_m04_odvezte", _odvezt))


func _prekresli() -> void:
	for id: String in _kusy:
		obarvi(_kusy[id], id in _vybrano)
	for cast: String in _blizke:
		obarvi(_blizke[cast], cast in _ukousnuto)


func _na_kus(id: String, druh: String) -> void:
	if druh == "velky":
		Zvuk.efekt("spatne")
		await rekni("ch2_m04_velky")
		return
	if id in _vybrano:
		_vybrano.erase(id)
	else:
		_vybrano.append(id)
		Zvuk.efekt("polozit")
	_prekresli()


func _na_mlhu(cast: String, blizko: bool) -> void:
	if not blizko:
		_rozplynuti += 1
		await rekni("ch2_m04_rozplynuti" if _rozplynuti % 2 == 1 else "ch2_m04_rozplynuti_2")
		return
	if cast in _ukousnuto:
		_ukousnuto.erase(cast)
	else:
		_ukousnuto.append(cast)
		Zvuk.efekt("polozit")
		# Ruda to okomentuje jen u prvního kousku, ať se replika neopakuje čtyřikrát
		if _ukousnuto.size() == 1:
			await rekni("ch2_m04_mlha_ok")
	_prekresli()


func _odvezt() -> void:
	var mezery := 0
	var prekryvy := 0
	for cast: Array in KAMEN:
		for kus: Array in cast[1]:
			if kus[1] == "" and not kus[0] in _vybrano:
				mezery += 1
			elif kus[1] == "prekryv" and kus[0] in _vybrano:
				prekryvy += 1
	if prekryvy > 0:
		await rekni("ch2_m04_prekryv")
	if mezery > 0:
		await rekni("ch2_m04_mezera")
	Globals.c2_rozpad = mini(3, mezery + prekryvy)
	Zvuk.efekt("spravne" if mezery + prekryvy == 0 else "spatne")
	await rekni("ch2_m04_hotovo" if mezery + prekryvy == 0 else "ch2_m04_hotovo_slabe")
	hotovo(true)


func _preskocit() -> void:
	await rekni("ch2_m04_preskocit")
	Globals.c2_rozpad = 3
	hotovo(true)
