# Krabice od bot (M07, P2.5, R2.3): na stůl v hangáru se vysypou lístky s podezřelými věcmi,
# které si Ruda s krabicí zapsal (aspoň tři z pěti). Obálka „Na nepředvídané“ stačí na jednu:
# krysy, lano, nebo Předsedův úsměv (c2_riziko_predem). Lístky z mlžné povahy (nástup, Pepovy
# dva dny) obálku nepotřebují: dostanou razítko „Zkusíme“. Ostatní lístky zůstanou zapsané
# (c2_rizika_zapsana). Podle prototypu (prototyp/kapitola2.js, minihra m07). Vrací true po volbě.
extends "res://game/kapitola2/okno.gd"

const LISTKY := ["krysy", "lano", "usmev", "nastup", "odhad"]
## Lístky, na které se peníze nedávají (stačí levný pokus)
const ZKUSIME := ["nastup", "odhad"]

var _vybrany := ""
var _razitka: Array[String] = []
var _listky := {}
var _zasobnik: HFlowContainer
var _tl_obalka: Button


func _init() -> void:
	super()
	nazev = "ch2_m07_nazev"
	navod = "ch2_m07_navod"
	podklad = "krabice"


func _obsah() -> void:
	# lístky leží přímo na dně krabice
	_zasobnik = pole("", _sloupec, 200, false)
	for id: String in LISTKY:
		if K2.v(Globals.k2_listky, id):
			var b := listek("", _na_listek.bind(id), 28)
			b.custom_minimum_size = Vector2(330, 90)
			_listky[id] = b
			_zasobnik.add_child(b)


func _tlacitka() -> void:
	_rada.add_child(tlacitko("ui_zavrit", _zavrit))
	_tl_obalka = tlacitko("ui_m07_obalka", _obalka)
	_rada.add_child(_tl_obalka)


func _prekresli() -> void:
	for id: String in _listky:
		var b: Button = _listky[id]
		b.text = tr("ch2_m07_listek_%s" % id) + ("\n✔ " + tr("ui_m07_zkusime") if id in _razitka else "")
		obarvi(b, id == _vybrany)
	_tl_obalka.disabled = _vybrany.is_empty()


func _na_listek(id: String) -> void:
	_vybrany = "" if _vybrany == id else id
	_prekresli()


func _obalka() -> void:
	var id := _vybrany
	if id.is_empty():
		return
	if id in ZKUSIME:
		if not id in _razitka:
			_razitka.append(id)
		_vybrany = ""
		Zvuk.efekt("razitko")
		_prekresli()
		await rekni("ch2_m07_zkusime")
		return
	Globals.c2_riziko_predem = id
	Globals.c2_rizika_zapsana = Globals.k2_listky
	Zvuk.efekt("polozit")
	await rekni(["ch2_m07_obalka_%s" % id, "ch2_m07_hotovo"])
	hotovo(true)
