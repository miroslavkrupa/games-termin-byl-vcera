# @popochiu-docs-ignore-class
@tool
extends PopochiuRoom

const Data := preload('room_namesti_state.gd')

var state: Data = load("res://game/rooms/namesti/room_namesti.tres")

# Den a večer (paleta A a C, stylová bible). Postavy jsou kreslené v denním světle a do večerní
# scény je ladí barva světla (produkční zásady, Postavy ve scéně).
const POZADI_DEN := preload("res://grafika/mistnosti/namesti_den_siroke.png")
const POZADI_VECER := preload("res://grafika/mistnosti/namesti_vecer_siroke.png")
## Kašna jako popředí (postava za ní se schová), vyříznutá z pozadí nástrojem vyrez_popredi.gd
const KASNA_DEN := preload("res://grafika/mistnosti/namesti_den_kasna_popredi.png")
const KASNA_VECER := preload("res://grafika/mistnosti/namesti_vecer_kasna_popredi.png")
const SVETLO_DEN := Color(1, 1, 1)
const Karta := preload("res://game/obrazovky/karta.gd")
## Kam Ruda dopadne ze skluzu z bytu: vpředu vlevo od Báry (ta stojí u kašny na 790, 818),
## aby ji při dopadu ani při prvních replikách nezakrýval
const PRISTANI := Vector2(520, 940)
## Z jaké výšky padá: celá postava je před pádem nad horním okrajem obrazovky
const VYSKA_PADU := Vector2(0, 960)
const SVETLO_VECER := Color(0.66, 0.5, 0.64)
const SkokRudy := preload("res://game/spolecne/skok_rudy.gd")


#region Virtual ####################################################################################
# Called when Popochiu loads the room. At this point the room is in the scene tree but not yet
# visible.
# Add any code you want to setup the stage before the room is shown to the player (e.g. setting
# character position and facing direction, active walkable area, props visibility, etc.).
func _on_room_entered() -> void:
	# Ulice k hospodě a její štít jsou jen v kapitole 2 (game/kapitola2/namesti2.gd)
	K2.ukaz_misto("UliceHospoda", K2.je(), self)
	K2.ukaz_kulisu("StitHospody", K2.je(), self)
	if K2.je():
		K2.obsluha("namesti2").vstup(self)
		_nastav_svetlo()
		return
	if C.player.last_room == "Vestibul":
		# Návrat z radnice: Ruda stojí u dveří radnice
		C.player.position = Vector2(950, 748)
		C.player.face_down()
	elif C.player.last_room == "Byt":
		# Skluzem z bytu (úvod): Ruda je zatím nad obrazovkou, dopadne v _pristani()
		C.player.position = PRISTANI - VYSKA_PADU if not state.vybava_dana else PRISTANI
		C.player.rotation = 0.0
		C.player.scale = _velikost_v(PRISTANI)
		C.player.face_down()
	elif C.player.last_room == "Chaloupka":
		# Návrat uličkou od rampy: ulička ústí na levém okraji posuvného náměstí (D96)
		C.player.position = Vector2(-800, 905)
		C.player.face_right()
	else:
		# Začátek hry: Ruda stojí vpředu vedle kašny
		C.player.position = Vector2(640, 960)
	_nastav_svetlo()


# Called after the room transition completes; the room is now visible.
# Implement this to start cutscenes, play sounds, etc.
# NOTE: this is NOT called when loading a saved game. Use [_on_restore_from_savegame] for that.
func _on_room_transition_finished() -> void:
	if K2.je():
		await K2.obsluha("namesti2").po_prichodu()
		return
	# Příchod z úvodu v bytě (I6): přistání, rozhlas, Pembok se otevře, karta úkolu
	if C.player.last_room == "Byt" and not state.vybava_dana:
		await _pristani()
		return
	# Hra spuštěná rovnou na náměstí (ladicí běhy bez úvodu): výchozí věci z úvodu (návrh
	# kapitoly 1, Výchozí stav) se dají tady a Pembok hned vysvětlí úkol, jako před I6
	if not state.vybava_dana:
		state.vybava_dana = true
		await I.Dekret.add()
		await I.Kava.add()
		await I.Propiska.add()
		await I.Pembok.add()
		await C.player.say("ch1_ruda_001")
		await I.Pembok.napoveda()


# Called before Popochiu unloads the room.
# At this point the screen is black, processing is disabled, and characters
# have been removed from the $Characters node.
# Implement cleanup code, handle custom data or states before leaving the room, etc. if needed.
func _on_room_exited() -> void:
	pass


# Called after loading a saved game. The state of the room and all its objects is
# completely restored at this point. Use this to resume ongoing events,
# re-establish connections, or restart ambient audio.
# NOTE: `_on_room_transition_finished()` is NOT called when loading a savegame.
# If you need to run its code when loading a savegame, you can call it explicitly from this method.
func _on_restore_from_savegame() -> void:
	pass


#endregion


#region Public #####################################################################################
## Přepne náměstí mezi dnem a večerem (s krátkým zatmíváním)
func prepni_den_vecer() -> void:
	var tween := create_tween()
	tween.tween_property(self, "modulate", Color.BLACK, 0.6)
	await tween.finished
	state.vecer = not state.vecer
	_nastav_svetlo()
	tween = create_tween()
	tween.tween_property(self, "modulate", Color.WHITE, 0.6)
	await tween.finished


#endregion

#region Private ####################################################################################
## Konec úvodu (prototyp byt.dira po „>namesti“): Ruda dopadne ze skluzu, rozhlas ohlásí kometu
## a jeho jmenování, Pembok se poprvé otevře a vysvětlí úkol, nakonec karta úkolu kapitoly.
## Věci (dekret, káva, propiska, Pembok) má Ruda z bytu.
func _pristani() -> void:
	state.vybava_dana = true
	G.block()
	var svetlo: Color = SVETLO_VECER if state.vecer else SVETLO_DEN
	# Místo hráčovy postavy padá malovaná figura: roztažený pád, tvrdé dosednutí na zadek.
	# Postava je zatím schovaná (průhlednost nestačí: oblast Hloubka jí při vstupu vrací svůj
	# odstín) a má velikost místa dopadu, protože nahoře oblast hloubky není.
	var velikost := _velikost_v(PRISTANI)
	C.player.visible = false
	var figura := SkokRudy.nova("pad", velikost.y)
	figura.modulate = svetlo
	add_child(figura)
	var zaklad: Vector2 = figura.scale
	var pad := create_tween().set_parallel()
	pad.tween_property(figura, "position", PRISTANI, 0.75).from(PRISTANI - VYSKA_PADU) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	pad.tween_property(figura, "rotation", 0.0, 0.75).from(-0.5)
	await pad.finished
	C.player.position = PRISTANI
	C.player.scale = velikost
	# dosednutí: figura se splácne, pruží zpátky a scéna sebou trhne
	figura.nastav("dopad")
	figura.rotation = 0.0
	Zvuk.efekt("dopad")
	var naraz := create_tween()
	naraz.tween_property(figura, "scale", zaklad * Vector2(1.18, 0.74), 0.07)
	naraz.tween_property(figura, "scale", zaklad * Vector2(0.95, 1.07), 0.12)
	naraz.tween_property(figura, "scale", zaklad, 0.1)
	var otres := create_tween()
	for posun in [Vector2(0, 12), Vector2(0, -7), Vector2(0, 4), Vector2.ZERO]:
		otres.tween_property(self, "position", posun, 0.05)
	await naraz.finished
	await get_tree().create_timer(0.35).timeout
	G.unblock()
	# první větu řekne ještě vsedě, pak se zvedne: opře se, vyhoupne se do dřepu, narovná se
	# a teprve potom figuru vystřídá hráčova postava (dřív jen problikl ze sedu do stoje)
	await C.player.say("ch1_byt_pristani")
	G.block()
	for faze in [["vstava_1", 0.2], ["vstava_2", 0.18], ["vstava_3", 0.16]]:
		figura.nastav(faze[0])
		figura.scale = zaklad * Vector2(1.0, 0.96)
		create_tween().tween_property(figura, "scale", zaklad, faze[1] * 0.6)
		await get_tree().create_timer(faze[1]).timeout
	G.unblock()
	figura.queue_free()
	C.player.modulate = svetlo
	C.player.visible = true
	C.player.update_scale()
	await C.player.say("ch1_ruda_001")
	var rozhlas := C.get_character("Rozhlas")
	for klic in ["ch1_rozhlas_001", "ch1_rozhlas_002", "ch1_rozhlas_003", "ch1_rozhlas_004"]:
		await rozhlas.hlas(klic)
	await C.player.face_up()
	await C.player.say("ch1_rozhlas_ruda_1")
	await C.player.face_down()
	await C.player.say("ch1_rozhlas_ruda_2")
	var kniha := C.get_character("Pembok")
	await kniha.rekni("ch1_pembok_otevreni_1")
	await C.player.say("ch1_pembok_otevreni_ruda")
	await kniha.rekni("ch1_pembok_otevreni_2")
	await kniha.rekni("ch1_pembok_001")
	await kniha.rekni("ch1_pembok_ukol")
	await C.player.say("ch1_pembok_ukol_ruda")
	await kniha.rekni("ch1_pembok_ukol_2")
	await kniha.rekni("ch1_pembok_ukol_3")
	kniha.uklid()
	await C.player.say("ch1_ruda_002")
	state.pembok_otevren = true
	await Karta.ukaz("ch1_ui_ukol")


## Velikost postavy na místě [param bod] podle oblasti hloubky (stejný výpočet jako v Popochiu)
func _velikost_v(bod: Vector2) -> Vector2:
	var hloubka: PopochiuRegion = get_region("Hloubka")
	if hloubka == null or not hloubka.scaling:
		return C.player.default_scale
	var vysky: Array = Array(hloubka.interaction_polygon).map(func(b: Vector2) -> float: return b.y)
	var podil := clampf(inverse_lerp(vysky.min(), vysky.max(), bod.y), 0.0, 1.0)
	return Vector2.ONE * lerpf(hloubka.scale_top, hloubka.scale_bottom, podil)


func _nastav_svetlo() -> void:
	get_prop("Background").texture = POZADI_VECER if state.vecer else POZADI_DEN
	get_prop("KasnaPopredi").texture = KASNA_VECER if state.vecer else KASNA_DEN
	# Koš a lampa zakrývají postavu, která za nimi prochází na pravou stranu náměstí. Večerní
	# pozadí je jiná kresba (lampa je o kus vedle) a večer se tudy nechodí, tak se neukazují.
	for kulisa in ["KosPopredi", "LampaPopredi"]:
		get_prop(kulisa).visible = not state.vecer
	var svetlo := SVETLO_VECER if state.vecer else SVETLO_DEN
	# Oblast Hloubka pokrývá celou dlažbu, takže její barva tónuje každou postavu na náměstí
	get_region("Hloubka").tint = svetlo
	for postava in get_characters():
		postava.modulate = svetlo


#endregion
