extends "sound_volumes.gd"
# Hlasitosti v nastavení: řádek pro každou zvukovou sběrnici (Celkem, Hudba, Zvuky, Dabing):
# název, posuvník a hodnota slovy. Posuvník úplně vlevo sběrnici vypne („vypnuto“).
# Šablona skládala názvy a posuvníky do dvou sloupců vedle sebe, které se při víc řádcích
# rozcházely; tady je jedna mřížka se třemi sloupci.

var _posuvniky: Array[HSlider] = []
var _hodnoty := {}


func update_sliders() -> void:
	for posuvnik in _posuvniky:
		var sbernice: String = posuvnik.get_meta("bus_name")
		posuvnik.value = _na_posuvnik(PopochiuUtils.e.am.volume_settings[sbernice])
		dflt_volumes[sbernice] = posuvnik.value
		_popis(sbernice, posuvnik.value)


func restore_last_volumes() -> void:
	for posuvnik in _posuvniky:
		var sbernice: String = posuvnik.get_meta("bus_name")
		_on_volume_slider_changed(dflt_volumes[sbernice], sbernice)


func _on_audio_manager_ready() -> void:
	PopochiuUtils.e.am.load_sound_settings()
	$ChannelsContainer.visible = false
	$SlidersContainer.visible = false
	columns = 3
	add_theme_constant_override("h_separation", 18)
	add_theme_constant_override("v_separation", 10)
	for i in AudioServer.get_bus_count():
		var sbernice := AudioServer.get_bus_name(i)
		var nazev := Label.new()
		nazev.text = sbernice
		nazev.custom_minimum_size = Vector2(150, 0)
		add_child(nazev)
		var posuvnik := HSlider.new()
		posuvnik.min_value = MIN_VOLUME
		posuvnik.max_value = 0
		posuvnik.value = _na_posuvnik(PopochiuUtils.e.am.volume_settings[sbernice])
		posuvnik.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		posuvnik.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		posuvnik.custom_minimum_size = Vector2(300, 40)
		posuvnik.set_meta("bus_name", sbernice)
		posuvnik.value_changed.connect(_zmena.bind(sbernice))
		add_child(posuvnik)
		_posuvniky.append(posuvnik)
		var hodnota := Label.new()
		hodnota.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		hodnota.custom_minimum_size = Vector2(150, 0)
		hodnota.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		add_child(hodnota)
		_hodnoty[sbernice] = hodnota
		_popis(sbernice, posuvnik.value)


func _zmena(hodnota: float, sbernice: String) -> void:
	_on_volume_slider_changed(hodnota, sbernice)
	_popis(sbernice, hodnota)


# Uložená hlasitost vypnuté sběrnice je hluboko pod rozsahem posuvníku
func _na_posuvnik(db: float) -> float:
	return maxf(db, MIN_VOLUME)


func _popis(sbernice: String, hodnota: float) -> void:
	var stitek: Label = _hodnoty[sbernice]
	if hodnota <= MIN_VOLUME:
		stitek.text = tr("ui_hlasitost_vypnuto")
	else:
		stitek.text = "%d %%" % roundi(100.0 * (hodnota - MIN_VOLUME) / -MIN_VOLUME)
