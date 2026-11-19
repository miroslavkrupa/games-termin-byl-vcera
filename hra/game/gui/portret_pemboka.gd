# Mluvící kniha v rohu obrazovky (připomínka z hraní). Prof. Pembok je předmět v inventáři a ve
# scéně ho není vidět: jeho repliky se ukazovaly u Rudy a nebylo poznat, kdo mluví. Když Pembok
# promluví, vyjede vlevo dole jeho portrét a po dobu repliky hýbe pusou; mezi replikami (když
# odpovídá Ruda) zůstává s pusou zavřenou a zmizí, až se kniha vrátí do inventáře
# (character_pembok.gd: uklid()).
# Uzel přidává rozhraní (gui.gd); klepnutí propouští.
extends Control

const SNIMEK := "res://grafika/gui/pembok_mluvi_%d.png"
## Zavřená pusa, pootevřená, otevřená
const SNIMKU := 3
const VELIKOST := 190.0
const OKRAJ := Vector2(26, 22)
## Jak dlouho drží jeden tvar pusy (s)
const TVAR_OD := 0.09
const TVAR_DO := 0.17

var _obraz: TextureRect
var _snimky: Array[Texture2D] = []
var _mluvi := false
var _videt := false
var _do_zmeny := 0.0
var _tvar := 0
var _cas := 0.0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in SNIMKU:
		_snimky.append(load(SNIMEK % (i + 1)))
	_obraz = TextureRect.new()
	_obraz.texture = _snimky[0]
	_obraz.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_obraz.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_obraz.size = Vector2(VELIKOST, VELIKOST)
	_obraz.pivot_offset = Vector2(VELIKOST / 2.0, VELIKOST)
	_obraz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_obraz.modulate.a = 0.0
	add_child(_obraz)
	PopochiuUtils.c.character_spoke.connect(_na_repliku)
	PopochiuUtils.g.dialog_line_finished.connect(func() -> void: _mluvi = false)


func _process(delta: float) -> void:
	# Portrét je vidět, dokud je kniha „venku“ (postava Pembok je ve scéně)
	if _videt and not _mluvi and not _kniha_venku():
		_videt = false
	var cil := 1.0 if _videt else 0.0
	_obraz.modulate.a = move_toward(_obraz.modulate.a, cil, delta * 5.0)
	if _obraz.modulate.a <= 0.0:
		return
	_cas += delta
	# vyjíždí zpod okraje a při řeči se lehce pohupuje
	var dole := get_viewport_rect().size.y - VELIKOST - OKRAJ.y
	var houpani := sin(_cas * 9.0) * 4.0 if _mluvi else 0.0
	_obraz.position = Vector2(OKRAJ.x, dole + (1.0 - _obraz.modulate.a) * 90.0 + houpani)
	if not _mluvi:
		_nastav(0)
		return
	_do_zmeny -= delta
	if _do_zmeny <= 0.0:
		_do_zmeny = randf_range(TVAR_OD, TVAR_DO)
		# další tvar pusy je vždycky jiný než ten právě ukázaný
		_nastav((_tvar + 1 + randi() % (SNIMKU - 1)) % SNIMKU)


func _na_repliku(postava: Node, _text: String) -> void:
	_mluvi = postava != null and "script_name" in postava and postava.script_name == "Pembok"
	if _mluvi:
		_videt = true
		_do_zmeny = 0.0


func _kniha_venku() -> bool:
	if not is_instance_valid(PopochiuUtils.r.current):
		return false
	var postavy := PopochiuUtils.r.current.get_node_or_null("Characters")
	return postavy != null and postavy.has_node("CharacterPembok")


func _nastav(tvar: int) -> void:
	if tvar == _tvar:
		return
	_tvar = tvar
	_obraz.texture = _snimky[tvar]
