@tool
extends "res://addons/popochiu/engine/interfaces/i_character.gd"

# classes ----
const PCRuda := preload("res://game/characters/ruda/character_ruda.gd")
const PCPanZmena := preload("res://game/characters/pan_zmena/character_pan_zmena.gd")
const PCBara := preload("res://game/characters/bara/character_bara.gd")
const PCVratny := preload("res://game/characters/vratny/character_vratny.gd")
const PCPembok := preload("res://game/characters/pembok/character_pembok.gd")
const PCLumir := preload("res://game/characters/lumir/character_lumir.gd")
const PCStarosta := preload("res://game/characters/starosta/character_starosta.gd")
const PCBabicka := preload("res://game/characters/babicka/character_babicka.gd")
const PCKocour := preload("res://game/characters/kocour/character_kocour.gd")
const PCPredseda := preload("res://game/characters/predseda/character_predseda.gd")
const PCFramework := preload("res://game/characters/framework/character_framework.gd")
const PCRozhlas := preload("res://game/characters/rozhlas/character_rozhlas.gd")
const PCVeritel := preload("res://game/characters/veritel/character_veritel.gd")
const PCPepa := preload("res://game/characters/pepa/character_pepa.gd")
const PCVera := preload("res://game/characters/vera/character_vera.gd")
const PCNorbert := preload("res://game/characters/norbert/character_norbert.gd")
const PCKlara := preload("res://game/characters/klara/character_klara.gd")
const PCZdenda := preload("res://game/characters/zdenda/character_zdenda.gd")
const PCKrystof := preload("res://game/characters/krystof/character_krystof.gd")
const PCStamgasti := preload("res://game/characters/stamgasti/character_stamgasti.gd")
const PCObyvatele := preload("res://game/characters/obyvatele/character_obyvatele.gd")
# ---- classes

# nodes ----
var Ruda: PCRuda : get = get_Ruda
var PanZmena: PCPanZmena : get = get_PanZmena
var Bara: PCBara : get = get_Bara
var Vratny: PCVratny : get = get_Vratny
var Pembok: PCPembok : get = get_Pembok
var Lumir: PCLumir : get = get_Lumir
var Starosta: PCStarosta : get = get_Starosta
var Babicka: PCBabicka : get = get_Babicka
var Kocour: PCKocour : get = get_Kocour
var Predseda: PCPredseda : get = get_Predseda
var Framework: PCFramework : get = get_Framework
var Rozhlas: PCRozhlas : get = get_Rozhlas
var Veritel: PCVeritel : get = get_Veritel
var Pepa: PCPepa : get = get_Pepa
var Vera: PCVera : get = get_Vera
var Norbert: PCNorbert : get = get_Norbert
var Klara: PCKlara : get = get_Klara
var Zdenda: PCZdenda : get = get_Zdenda
var Krystof: PCKrystof : get = get_Krystof
var Stamgasti: PCStamgasti : get = get_Stamgasti
var Obyvatele: PCObyvatele : get = get_Obyvatele
# ---- nodes

# functions ----
func get_Ruda() -> PCRuda: return get_runtime_character("Ruda")
func get_PanZmena() -> PCPanZmena: return get_runtime_character("PanZmena")
func get_Bara() -> PCBara: return get_runtime_character("Bara")
func get_Vratny() -> PCVratny: return get_runtime_character("Vratny")
func get_Pembok() -> PCPembok: return get_runtime_character("Pembok")
func get_Lumir() -> PCLumir: return get_runtime_character("Lumir")
func get_Starosta() -> PCStarosta: return get_runtime_character("Starosta")
func get_Babicka() -> PCBabicka: return get_runtime_character("Babicka")
func get_Kocour() -> PCKocour: return get_runtime_character("Kocour")
func get_Predseda() -> PCPredseda: return get_runtime_character("Predseda")
func get_Framework() -> PCFramework: return get_runtime_character("Framework")
func get_Rozhlas() -> PCRozhlas: return get_runtime_character("Rozhlas")
func get_Veritel() -> PCVeritel: return get_runtime_character("Veritel")
func get_Pepa() -> PCPepa: return get_runtime_character("Pepa")
func get_Vera() -> PCVera: return get_runtime_character("Vera")
func get_Norbert() -> PCNorbert: return get_runtime_character("Norbert")
func get_Klara() -> PCKlara: return get_runtime_character("Klara")
func get_Zdenda() -> PCZdenda: return get_runtime_character("Zdenda")
func get_Krystof() -> PCKrystof: return get_runtime_character("Krystof")
func get_Stamgasti() -> PCStamgasti: return get_runtime_character("Stamgasti")
func get_Obyvatele() -> PCObyvatele: return get_runtime_character("Obyvatele")
# ---- functions

