extends Node
# Kandidáti do týmu (R2.1, P2.2): Pepa, Věra, Norbert, Klára, Zdenda a Kryštof. Všichni mají
# stejně stavěný rozhovor (co umí, zkouška u věci v hospodě, třetí téma, do týmu / z týmu),
# liší se jen texty (ch2_<jméno>_*). Vybrat jde čtyři; tým se potvrzuje u dveří hospody.
# Členové týmu pak píšou odhad na tácek (P2.3) a podepisují formulář (P2.6).
# Podle prototypu (prototyp/kapitola2.js: dialogy kandidátů, TACEK, PODPIS).

## Vlastní reakce na předměty (matice v docs/kapitoly/02-mistnosti.md)
const REAKCE := {
	"pepa": {"Kava": "ch2_pepa_kava", "Odhad": "ch2_pepa_odhad", "Buchta": "ch2_pepa_buchta"},
	"norbert": {"Kava": "ch2_norbert_kava", "KavovePero": "ch2_norbert_pero"},
	"zdenda": {"Kava": "ch2_zdenda_kava", "Obalka": "ch2_zdenda_obalka", "Buchta": "ch2_zdenda_buchta"},
	"krystof": {"KavovePero": "ch2_krystof_pero"},
}


func postava(kdo: String, akce: String, predmet: PopochiuInventoryItem) -> bool:
	var k := kdo.to_lower()
	var p := predmet.script_name if predmet else ""
	if akce == "prohlednout" or (k == "pepa" and p == "Krabice"):
		await K2.rekni("ch2_%s_prohlednout" % k)
		if k == "pepa":
			await K2.zapsat("odhad")
		return true
	if akce == "pouzit":
		await _rozhovor(k)
		return true
	if p == "Tacky":
		await _tacek(k)
		return true
	if p == "Formular":
		await podpis(k)
		return true
	if REAKCE.get(k, {}).has(p):
		await K2.rekni(REAKCE[k][p])
		return true
	return false


## Podpis formuláře „k uznání hnědé barvy“ (P2.6): tři podpisy lidí z týmu, Bára se počítá taky
func podpis(k: String) -> void:
	if k != "bara" and not K2.v_tymu(k):
		await K2.rekni("ch2_formular_neni_v_tymu")
	elif K2.v(Globals.k2_podpisy, k):
		await K2.rekni("ch2_formular_uz_podepsal")
	else:
		await K2.rekni("ch2_podpis_%s" % k)
		Globals.k2_podpisy = K2.pridej(Globals.k2_podpisy, k)
		if K2.pocet(Globals.k2_podpisy) >= 3 and not Globals.k2_formular_podepsan:
			Globals.k2_formular_podepsan = true
			await K2.rekni("ch2_formular_podepsan")


func _rozhovor(k: String) -> void:
	var vybran := func() -> bool: return K2.v(Globals.k2_kandidati, k)
	await K2.rozhovor_s(k, "ch2_%s_uvod" % k, [
		{id = "Umite", t = "ch2_kandidat_volba_umite", jednou = true,
			akce = func(): await K2.rekni("ch2_%s_umi" % k)},
		{id = "Zkouska", t = "ch2_kandidat_volba_zkouska", jednou = true,
			# věci ke zkoušce (automat, viklavý stůl…) jsou v hospodě, v hangáru se nezkouší
			kdy = func(): return R.current.script_name == "Hospoda",
			akce = func(): await K2.rekni(["ch2_%s_zkouska_1" % k, "ch2_%s_zkouska_2" % k])},
		{id = "Tema", t = "ch2_%s_volba_tema" % k, jednou = true, akce = func():
			await K2.rekni("ch2_%s_tema" % k)
			if k == "zdenda":
				await K2.rekni("ch2_ruda_vratny_pozdeji")
				Globals.k2_vratny_stopa = true},
		{id = "Tym", t = "ch2_kandidat_volba_tym",
			kdy = func(): return not vybran.call() and not Globals.k2_tym_potvrzen,
			akce = func():
				if K2.pocet(Globals.k2_kandidati) >= 4:
					await K2.rekni("ch2_tym_plno")
				else:
					await K2.rekni("ch2_%s_ano" % k)
					Globals.k2_kandidati = K2.pridej(Globals.k2_kandidati, k)},
		{id = "Ne", t = "ch2_kandidat_volba_ne",
			kdy = func(): return vybran.call() and not Globals.k2_tym_potvrzen,
			akce = func():
				await K2.rekni("ch2_%s_ne" % k)
				Globals.k2_kandidati = K2.uber(Globals.k2_kandidati, k)},
		{id = "Konec", t = "ch2_volba_konec", konec = true,
			akce = func(): await K2.rekni("ch2_kandidat_konec")},
	], "ch2_%s_vse" % k)


## Tácek (P2.3): každý z týmu napíše odhad potají; po čtvrtém je Ruda otočí všechny najednou
## (12 Ruda, 14, 15, 15, 18; kdo nic neumí, napíše nesmysl a prostřední z čísel je pořád 15)
func _tacek(k: String) -> void:
	if not Globals.k2_tym_potvrzen:
		await K2.rekni("ch2_tacky_pred_tymem")
	elif not K2.v(Globals.k2_kandidati, k):
		await K2.rekni("ch2_tacky_neni_v_tymu")
	elif not Globals.c2_odhad.is_empty():
		await K2.rekni("ch2_tacky_uz")
	elif K2.v(Globals.k2_tacky, k):
		await K2.rekni("ch2_tacky_uz_ma")
	else:
		await K2.rekni("ch2_tacek_%s" % k)
		Globals.k2_tacky = K2.pridej(Globals.k2_tacky, k)
		if K2.pocet(Globals.k2_tacky) >= 4:
			await K2.rekni(["ch2_tacky_otocit", "ch2_tacky_cisla", "ch2_tacky_ruda_15"])
			Globals.c2_odhad = "realny"
			await K2.vezmi("Tacky")
			await K2.dej("Odhad")
