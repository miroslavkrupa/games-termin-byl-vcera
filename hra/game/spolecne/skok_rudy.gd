# Rudův skok dírou ve zdi a dopad na náměstí (připomínka z hraní: dřív jen naklopená stojící
# postava). Malované pózy (grafika/postavy/ruda_skok): nápřah, let šipkou, pád, dosednutí a tři
# fáze vstávání,
# překreslené podle fází, které Ruda ve hře má (předloha tools/vzorky/predlohy/ruda_ve_hre.png),
# aby měl stejné proporce a obličej jako při chůzi a akcích.
# Po dobu skoku je hráčova postava neviditelná a místo ní se ukazuje jeden obrázek, který si
# místnost sama posouvá (byt: nápřah a let do díry; náměstí: pád a dosednutí).
extends Sprite2D

const POZA := "res://grafika/postavy/ruda_skok/%s.png"
## Kolik bodů by v těchhle kresbách měřil stojící Ruda (jsou kreslené podle herních fází, jen
## asi o čtvrtinu větší); ve hře měří 988 bodů v měřítku 1
const VYSKA_V_KRESBE := 600.0
const VYSKA_RUDY := 988.0


## Založí figuru v dané póze ve velikosti hráčovy postavy s měřítkem [param meritko_hrace]
static func nova(poza: String, meritko_hrace: float) -> Sprite2D:
	var s: Sprite2D = load("res://game/spolecne/skok_rudy.gd").new()
	s.z_index = 20
	s.scale = Vector2.ONE * meritko_hrace * VYSKA_RUDY / VYSKA_V_KRESBE
	s.nastav(poza)
	return s


## Vymění pózu; obrázek stojí spodním okrajem na své pozici (jako postava na chodidlech)
func nastav(poza: String) -> void:
	texture = load(POZA % poza)
	offset = Vector2(0, -texture.get_height() / 2.0)
