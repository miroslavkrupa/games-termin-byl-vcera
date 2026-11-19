extends "simple_click_bar.gd"

# Na dotykovém zařízení není najetí myší, takže se lišta s inventářem a nastavením
# nikdy neukáže sama. Proto je tam trvale viditelná (krok K8 prototypu).


func _ready() -> void:
	if DisplayServer.is_touchscreen_available():
		always_visible = true
	super()


# Kurzor na samém horním okraji (nebo nad ním, na záhlaví okna) má svislou souřadnici těsně pod
# nulou. Vysunutá lišta začíná na nule, takže ho „neměla pod sebou“ a zavřela se; schovaná ho pod
# sebou zase měla, otevřela se, a tak blikala. Nahoře nad lištou proto platí, že je kurzor na ní.
func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and not always_visible:
		var mys := get_global_mouse_position()
		var obrys := panel_container.get_rect()
		if mys.y < 1.0 and mys.x >= obrys.position.x and mys.x < obrys.end.x:
			if _is_hidden:
				_open()
			return
	super(event)
