@tool
extends "simple_click_settings_popup.gd"

# Přepínač jazyka (krok K6 prototypu). Názvy jazyků se nepřekládají, každý je ve svém jazyce.
# Dotyk (D43, I6): podržení prstu = prohlédnout (výchozí), nebo nabídka po ťuknutí (game/gui/dotyk.gd).
# Rozložení (připomínky z hraní): okno je větší, hlasitost má řádek pro hudbu, zvuky a dabing
# (game/gui/components/sound_volumes), posun replik jsou dvě tlačítka jako u jazyka, ikony
# šablony nad popisky jsou pryč a nápověda ovládání má vlastní stránku pod tlačítkem vlevo.
# V hlavním menu (I6) chybí levý sloupec (uložit, načíst, historie, hlavní menu): menu má vlastní
# tlačítka a uložit tam není co. Tlačítko „Hlavní menu“ (dřív Quit) se zeptá a vrátí hru do menu.

const Dotyk := preload("res://game/gui/dotyk.gd")

@onready var cestina: Button = %Cestina
@onready var english: Button = %English
@onready var podrzet: Button = %Podrzet
@onready var nabidka: Button = %Nabidka
@onready var levy_sloupec: Control = $Overlay/PanelContainer/VBoxContainer/BodyContainer/LeftContainer
@onready var oddelovac: Control = $Overlay/PanelContainer/VBoxContainer/BodyContainer/VSeparator
@onready var pravy_sloupec: VBoxContainer = $Overlay/PanelContainer/VBoxContainer/BodyContainer/RightContainer

## Stránka s ovládáním (místo nastavení v pravé části) a tlačítko, které ji přepíná
var _ovladani: VBoxContainer
var _tl_ovladani: Button
## Posun replik: dvě tlačítka místo přepínače šablony
var _tl_rucne: Button
var _tl_samo: Button


func _ready() -> void:
	super()
	if Engine.is_editor_hint(): return
	cestina.pressed.connect(_vyber_jazyk.bind("cs"))
	english.pressed.connect(_vyber_jazyk.bind("en"))
	Jazyk.zmenen.connect(func(_jazyk): _oznac_jazyk())
	_oznac_jazyk()
	podrzet.pressed.connect(_vyber_dotyk.bind(false))
	nabidka.pressed.connect(_vyber_dotyk.bind(true))
	_oznac_dotyk()
	# Rychlost textu slovy: šablona ukazovala sekundy na znak jako „0.10x“, což nic neříká
	text_speed.value_changed.connect(func(_hodnota: float) -> void: _popis_rychlost())
	text_speed_label.custom_minimum_size = Vector2(150, 0)
	text_speed_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_popis_rychlost()
	_uprav_rozlozeni()


func _open() -> void:
	_popis_rychlost()
	var v_menu: bool = is_instance_valid(R.current) and R.current.script_name == "Menu"
	levy_sloupec.visible = not v_menu
	oddelovac.visible = not v_menu
	_oznac_dotyk()
	_oznac_posun()
	_ukaz_ovladani(false)


# Větší okno, jednotné řádky, stránka ovládání
func _uprav_rozlozeni() -> void:
	$Overlay/PanelContainer.custom_minimum_size = Vector2(1260, 0)
	levy_sloupec.custom_minimum_size.x = 310
	levy_sloupec.add_theme_constant_override("separation", 16)
	pravy_sloupec.custom_minimum_size = Vector2(800, 560)
	pravy_sloupec.add_theme_constant_override("separation", 16)
	# Ikony šablony seděly nad popiskem jako kus textu; ostatní řádky je nemají
	for cesta in ["VolumeContainer/HBoxContainer/Icon", "ContinueContainer/HBoxContainer/Icon",
			"DialogueSpeedContainer/HBoxContainer/Icon"]:
		var ikona := pravy_sloupec.get_node_or_null(cesta)
		if ikona:
			ikona.visible = false
	# Volba ovládání dotykem dává smysl jen tam, kde dotyk je
	pravy_sloupec.get_node("DotykContainer").visible = DisplayServer.is_touchscreen_available()
	# Posun replik: dvě tlačítka jako u jazyka; přepínač šablony zůstává schovaný a drží stav
	var posun := pravy_sloupec.get_node("ContinueContainer")
	posun.get_node("DialogueAdvancementHighRes").visible = false
	var volby := HBoxContainer.new()
	volby.add_theme_constant_override("separation", 16)
	posun.add_child(volby)
	_tl_rucne = _prepinac("Manual", volby)
	_tl_samo = _prepinac("Auto", volby)
	_tl_rucne.pressed.connect(_vyber_posun.bind(false))
	_tl_samo.pressed.connect(_vyber_posun.bind(true))
	_oznac_posun()
	# Ovládání (klávesy a myš) má vlastní stránku; jen tam, kde je klávesnice a myš
	if DisplayServer.is_touchscreen_available():
		return
	# kopie tlačítka Historie (stejná velikost, písmo a zarovnání), jen bez ikony a bez jeho akce
	_tl_ovladani = history.duplicate(0)
	_tl_ovladani.name = "Ovladani"
	_tl_ovladani.unique_name_in_owner = false
	_tl_ovladani.text = "ui_ovladani"
	_tl_ovladani.icon = null
	_tl_ovladani.pressed.connect(func() -> void: _ukaz_ovladani(not _ovladani.visible))
	levy_sloupec.add_child(_tl_ovladani)
	levy_sloupec.move_child(_tl_ovladani, history.get_index() + 1)
	_ovladani = VBoxContainer.new()
	_ovladani.name = "OvladaniStrana"
	_ovladani.custom_minimum_size = pravy_sloupec.custom_minimum_size
	_ovladani.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ovladani.add_theme_constant_override("separation", 14)
	_ovladani.visible = false
	pravy_sloupec.get_parent().add_child(_ovladani)
	var nadpis := Label.new()
	nadpis.text = "ui_ovladani"
	nadpis.add_theme_font_size_override("font_size", 40)
	_ovladani.add_child(nadpis)
	for i in range(1, 7):
		var radek := HBoxContainer.new()
		radek.add_theme_constant_override("separation", 20)
		_ovladani.add_child(radek)
		var klavesa := Label.new()
		klavesa.text = "ui_ovladani_%d_klavesa" % i
		klavesa.custom_minimum_size = Vector2(290, 0)
		klavesa.add_theme_font_size_override("font_size", 32)
		radek.add_child(klavesa)
		var popis := Label.new()
		popis.text = "ui_ovladani_%d" % i
		popis.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		popis.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		popis.add_theme_font_size_override("font_size", 32)
		radek.add_child(popis)


func _prepinac(text: String, rodic: Control) -> Button:
	var b := Button.new()
	b.text = text
	b.toggle_mode = true
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rodic.add_child(b)
	return b


func _vyber_posun(samo: bool) -> void:
	# stav drží (a hře předává) schovaný přepínač šablony
	var prepinac := pravy_sloupec.get_node("ContinueContainer/DialogueAdvancementHighRes")
	prepinac.input_button.button_pressed = samo
	E.settings.auto_continue_text = samo
	_oznac_posun()


func _oznac_posun() -> void:
	if _tl_rucne == null:
		return
	_tl_rucne.set_pressed_no_signal(not E.settings.auto_continue_text)
	_tl_samo.set_pressed_no_signal(E.settings.auto_continue_text)


# Pravá část okna ukazuje buď nastavení, nebo ovládání; tlačítko vlevo říká, kam se přepne
func _ukaz_ovladani(ukazat: bool) -> void:
	if _ovladani == null:
		return
	_ovladani.visible = ukazat
	pravy_sloupec.visible = not ukazat
	_tl_ovladani.text = "ui_ovladani_zpet" if ukazat else "ui_ovladani"


# E.text_speed jsou sekundy na jeden znak: 0,1 je nejpomalejší, 0 ukáže celý text hned
func _popis_rychlost() -> void:
	var na_znak: float = E.text_speed
	var klic := "ui_rychlost_hned"
	if na_znak >= 0.07:
		klic = "ui_rychlost_pomalu"
	elif na_znak >= 0.035:
		klic = "ui_rychlost_stredne"
	elif na_znak > 0.005:
		klic = "ui_rychlost_rychle"
	text_speed_label.text = klic


func _vyber_jazyk(jazyk: String) -> void:
	Jazyk.nastav(jazyk)


func _oznac_jazyk() -> void:
	cestina.button_pressed = Jazyk.aktualni() == "cs"
	english.button_pressed = Jazyk.aktualni() == "en"


func _vyber_dotyk(nabidka_po_tuknuti: bool) -> void:
	Dotyk.nastav_nabidku(nabidka_po_tuknuti)
	_oznac_dotyk()


func _oznac_dotyk() -> void:
	podrzet.set_pressed_no_signal(not Dotyk.nabidka_po_tuknuti)
	nabidka.set_pressed_no_signal(Dotyk.nabidka_po_tuknuti)
