extends Node
# Předměty v kapitole 2: prohlédnutí nových předmětů, nové popisy kávy a klíče a kombinace
# dvou předmětů (matice v docs/kapitoly/02-mistnosti.md). Volá K2.predmet; false = výchozí
# chování předmětu (u předmětů z kapitoly 1 jejich původní skript, např. propiska + káva).

## Prohlédnutí: předmět → klíč textu
const POPISY := {
	"Kava": "ch2_kava_prohlednout", "Klic": "ch2_klic_prohlednout", "Kreda": "predmet_kreda_prohlednout",
	"Tacky": "predmet_tacky_prohlednout", "Krabice": "predmet_krabice_prohlednout",
	"Obalka": "predmet_obalka_prohlednout", "ListKalendare": "predmet_list_prohlednout",
	"PlanCesty": "predmet_plan_prohlednout", "Buchta": "predmet_buchta_prohlednout",
	"Kopie": "ch2_kopie_prohlednout",
}
## Kombinace dvou předmětů s vlastní reakcí (na pořadí nezáleží)
const KOMBINACE := [
	["Kreda", "Tacky", "ch2_kombinace_kreda_tacky"],
	["Obalka", "Pembok", "ch2_kombinace_obalka_pembok"],
	["Odhad", "PlanCesty", "ch2_kombinace_odhad_plan"],
]


func predmet(co: String, akce: String, druhy: String) -> bool:
	match akce:
		"prohlednout":
			if co == "Odhad":
				await K2.rekni("predmet_odhad_kotva" if Globals.c2_odhad == "kotva" else "predmet_odhad_realny")
				return true
			if co == "Formular":
				await K2.rekni("predmet_formular_podepsany" if Globals.k2_formular_podepsan else "predmet_formular_prohlednout")
				return true
			if POPISY.has(co):
				await K2.rekni(POPISY[co])
				return true
		"pouzit":
			if co == "Buchta":
				# Buchta se dá sníst kdekoli (gag)
				await K2.rekni("ch2_buchta_snist")
				await K2.vezmi("Buchta")
				return true
			if co == "Klic":
				# V kapitole 1 klíč nejde vzít do ruky (dostane ho až na konci), tady odemyká bránu
				I.Klic.set_active()
				return true
		"predmet":
			for k: Array in KOMBINACE:
				if (co == k[0] and druhy == k[1]) or (co == k[1] and druhy == k[0]):
					await K2.rekni(k[2])
					return true
	return false
