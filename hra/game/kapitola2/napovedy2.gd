extends Node
# Nápovědy Prof. Pemboka a kroky deníku v kapitole 2. Nápověda má tři stupně a radí k prvnímu
# nehotovému puzzlu v pořadí prototypu (prototyp/kapitola2.js, napovedy; karty puzzlů
# docs/kapitoly/02-puzzly.md). Stupně se počítají ve stavu předmětu Pembok (ukládá se s hrou).


## Řekne další stupeň nápovědy k prvnímu puzzlu, který ještě není hotový
func napoveda() -> void:
	var stupne: Dictionary = I.Pembok.state.stupne
	for n: Dictionary in _napovedy():
		if not n.kdy.call():
			continue
		var i: int = stupne.get("k2_" + n.id, 0)
		stupne["k2_" + n.id] = i + 1
		await K2.rekni(n.stupne[mini(i, n.stupne.size() - 1)])
		return


## Kroky deníku: klíč textu a jestli je krok hotový (formulář a fáze 2 jen když se hráče týkají)
func kroky() -> Array:
	var kroky := [
		{klic = "ch2_denik_krok_slon", hotovo = Globals.k2_m04_hotovo},
		{klic = "ch2_denik_krok_tym", hotovo = Globals.k2_tym_potvrzen},
		{klic = "ch2_denik_krok_odhad", hotovo = not Globals.c2_odhad.is_empty()},
		{klic = "ch2_denik_krok_rozdeleni", hotovo = Globals.k2_r22_hotovo},
		{klic = "ch2_denik_krok_krabice", hotovo = Globals.k2_m07_hotovo},
	]
	if Globals.c1_razitko == "kava" and Globals.k2_hangar_videl:
		kroky.append({klic = "ch2_denik_krok_formular", hotovo = Globals.k2_formular_podepsan})
	kroky.append({klic = "ch2_denik_krok_mapa", hotovo = Globals.k2_m06_hotovo})
	if Globals.k2_faze_pozadovana:
		kroky.append({klic = "ch2_denik_krok_faze", hotovo = Globals.k2_faze_pozastavena})
	kroky.append({klic = "ch2_denik_krok_razitko", hotovo = Globals.k2_plan_orazitkovan})
	return kroky


func _napovedy() -> Array:
	var tri := func(nazev: String) -> Array:
		return ["ch2_rada_%s_1" % nazev, "ch2_rada_%s_2" % nazev, "ch2_rada_%s_3" % nazev]
	return [
		{id = "slon", kdy = func(): return not Globals.k2_m04_hotovo, stupne = tri.call("slon")},
		{id = "tym", kdy = func(): return not Globals.k2_tym_potvrzen, stupne = tri.call("tym")},
		{id = "formular", kdy = func(): return K2.ma("Formular") and not Globals.k2_formular_podepsan,
			stupne = tri.call("formular")},
		{id = "odhad", kdy = func(): return Globals.c2_odhad.is_empty(), stupne = tri.call("odhad")},
		{id = "krabice", kdy = func(): return not Globals.k2_m07_hotovo, stupne = tri.call("krabice")},
		{id = "tabule", kdy = func(): return not Globals.k2_r22_hotovo, stupne = tri.call("tabule")},
		{id = "mapa", kdy = func(): return not Globals.k2_m06_hotovo, stupne = tri.call("mapa")},
		{id = "faze", kdy = func(): return Globals.k2_faze_pozadovana and not Globals.k2_faze_pozastavena,
			stupne = tri.call("faze")},
		{id = "komise", kdy = func(): return not Globals.k2_plan_orazitkovan, stupne = ["ch2_rada_komise"]},
		{id = "nic", kdy = func(): return true, stupne = ["ch1_pembok_rada_nic"]},
	]
