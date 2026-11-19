# @popochiu-docs-ignore-class
@tool
extends PopochiuRoom
# Ú Rudův byt (úvod kapitoly 1, I6; prototyp scéna „byt“ a start, návrh 01-mistnosti.md):
# karta kapitoly a telefonát, pak hráč učí ovládání: vezme hrnek kávy a knihu (Prof. Pembok, zatím
# mlčí), přes dveře mluví s věřiteli (dialog Veritel: s kávou podepíše „stížnost“, z níž je dekret,
# a dostane propisku) a dírou ve zdi sjede skluzem na náměstí. Přistání, rozhlas a první slova
# Pemboka jsou v místnosti Namesti (tahle místnost při přechodu zanikne).
# Pozadí je malované (grafika/mistnosti/byt.png, široké 2218 × 1024), hrnek a kniha jsou kulisy,
# které zmizí.

const Data := preload('room_byt_state.gd')
const Karta := preload("res://game/obrazovky/karta.gd")
## Telefonát na začátku (prototyp start.akce)
const UVOD := ["ch1_uvod_001", "ch1_uvod_002", "ch1_uvod_003", "ch1_uvod_004", "ch1_uvod_005"]
## Doporučený dopis, který věřitelé strčí pode dveře: kde leží a odkud ho Ruda zvedá
const DOPIS := "res://grafika/mistnosti/byt_dopis.png"
const DOPIS_KDE := Vector2(1392, 822)
const DOPIS_SIRKA := 150.0
const U_DOPISU := Vector2(1236, 872)

var state: Data = load("res://game/rooms/byt/room_byt.tres")


#region Virtual ####################################################################################
func _on_room_entered() -> void:
	# Ruda stojí u stolu, kde právě telefonoval
	C.player.position = Vector2(620, 905)
	C.player.face_down()
	C.player.modulate = Color.WHITE
	nastav_veci()


func _on_room_transition_finished() -> void:
	if state.uvod_videl:
		return
	state.uvod_videl = true
	await Karta.ukaz("ch1_ui_kapitola")
	# Telefon zazvoní a Ruda ho zvedne (zvonění utichne s první replikou)
	var zvoneni: AudioStreamPlayer = Zvuk.efekt("telefon")
	await get_tree().create_timer(1.4).timeout
	Zvuk.ztis(zvoneni)
	for klic in UVOD:
		await C.player.say(klic)


func _on_room_exited() -> void:
	pass


func _on_restore_from_savegame() -> void:
	pass


#endregion

#region Public #####################################################################################
## Hrnek a kniha zmizí, když je Ruda vezme (aktivní místo hrnku také)
func nastav_veci() -> void:
	get_prop("Hrnek").visible = not state.kava_vzata
	get_prop("Kniha").visible = not state.kniha_vzata
	var hrnek: PopochiuHotspot = get_hotspot("Kava")
	hrnek.visible = not state.kava_vzata
	hrnek.clickable = not state.kava_vzata
	_dopis().visible = state.dopis_lezi


## Věřitelé strčí dopis pode dveře: vyjede zpod nich a zůstane ležet u škvíry
func prisel_dopis() -> void:
	if state.dopis_lezi:
		return
	state.dopis_lezi = true
	var dopis := _dopis()
	dopis.visible = true
	Zvuk.efekt("polozit")
	var t := create_tween().set_parallel()
	t.tween_property(dopis, "position", DOPIS_KDE, 0.45).from(DOPIS_KDE + Vector2(40, -34)) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(dopis, "modulate:a", 1.0, 0.25).from(0.0)
	await t.finished


## Ruda dojde ke dveřím, otočí se k nim, sehne se pro dopis a podepíše převzetí (propiska nepíše,
## ukápne káva): z „stížnosti“ je jmenovací dekret, propisku si nechá. Bez kávy nepodepíše nic
## a dopis zůstane ležet. Volá se z rozhovoru s věřiteli i klepnutím na škvíru.
func prevezmi_dopis() -> void:
	if not I.is_item_in_inventory("Kava"):
		await C.player.say("ch1_veritel_bez_kavy")
		return
	await C.player.walk_to(U_DOPISU)
	await C.player.face_right()
	await C.player.animuj_akci("zvednuti")
	state.dopis_lezi = false
	nastav_veci()
	await C.player.say("ch1_veritel_podpis_ruda")
	await C.player.animuj_akci("pouziti")
	await C.player.say("ch1_veritel_podpis_kava")
	await C.player.say("ch1_veritel_podpis_cteni")
	await C.player.say("ch1_veritel_podpis_ruda_2")
	await veritel("ch1_veritel_odchod")
	await I.Dekret.add()
	await C.player.say("ch1_byt_propiska_vzit")
	await I.Propiska.add()
	state.dekret_prevzat = true


# Kulisa dopisu: obrázek se zakládá až za běhu (scéna se kvůli němu nemění)
func _dopis() -> Sprite2D:
	var dopis := get_node_or_null("Props/Dopis") as Sprite2D
	if dopis == null:
		dopis = Sprite2D.new()
		dopis.name = "Dopis"
		dopis.texture = load(DOPIS)
		dopis.position = DOPIS_KDE
		dopis.scale = Vector2.ONE * DOPIS_SIRKA / dopis.texture.get_width()
		dopis.visible = false
		$Props.add_child(dopis)
	return dopis


## Věřitelé mluví zpoza dveří (neviditelná postava u dveří)
func veritel(klic: String) -> void:
	await C.get_character("Veritel").hlas(klic)


#endregion
