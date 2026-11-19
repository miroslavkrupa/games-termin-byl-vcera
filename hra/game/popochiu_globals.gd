extends Node
# Stav hry, který platí napříč místnostmi a ukládá se s hrou (Popochiu ukládá všechny proměnné).
# Příznaky c1_* jsou z návrhu kapitoly 1 (docs/kapitoly/01-iniciace.md, Rozhodnutí kapitoly),
# c2_* z návrhu kapitoly 2; k2_* je průběh kapitoly 2.

## Ruda zná číslo projektu (od Báry, nebo z plakátu Pana Změny)
var c1_cislo_projektu := false
## R1.3: kolikrát Ruda nechal Báru v prvním rozhovoru domluvit (0–3)
var c1_bara_vyslechnuta := 0
## Bára řekla, kolik lidí musí Archa uvézt (dobrý útržek „kritéria úspěchu“ pro M01)
var c1_bara_kriteria := false
## Pan Změna podepsal požadavek (přestal měnit názor)
var c1_zmena_dohoda := false
## Tlačítko „2“ je zapojené ve výtahu (P1.6; nastaví vestibul v I3). Čte ho Lumír a Pembokova nápověda.
var tlacitko_zapojeno := false
## P1.8 / R1.1: kolik replik v souboji M03 byly rychlé sliby (0–5); od 3 Ruda „slíbil všechno“
## (starosta přidá fontánu, podpis zní jinak, kapitola 3 to připomene). Nastaví souboj (I3).
var c1_slib_vseho := 0
## P1.9 / P1.10: stav babičky Pozemkové: "" (hra o ní ještě neví), "odhalena" (M02 s mapou nebo
## po obojku), "spojenec" (R1.2 vyslechnuta, dala podušku), "odmitnuta" (Ruda spěchal nebo
## sliboval, okno zůstane zavřené), "prehlizena" / "neodhalena" (nastaví konec kapitoly v I5).
## Čtou kapitoly 2 a 4. Nastavuje I4.
var c1_babicka := ""
## Ruda četl obojek kocoura („Pozemková, pozemek pod rampou“): odemyká téma pozemku u babičky
## a kartu babičky v M02 (náměstí i chaloupka, I4)
var obojek_videl := false
## M02 Kdo tu vlastně velí (P1.9): hotová (Pembok přijal rozmístění)
var m02_hotovo := false
## M02: Pembok už upozornil, že v mřížce chybí někdo pod rampou (bez mapy a obojku)
var m02_babicka_upozorneni := false
## M02: počet chybných pokusů (od 3. radí ke kartě, od 5. říká, kam ji dát)
var m02_pokusy := 0
## M02: rozmístění karet (id karty → [může Archu zastavit, záleží mu na ní]); zůstává i po zavření okna
var m02_umisteni := {}
## P1.13: čím je razítko Komise obarvené: "" (ještě není), "poduska" (modré, babiččina poduška),
## "kava" (hnědé, Předseda si to pamatuje). Nastaví Komise (I5), čte kapitola 2.
var c1_razitko := ""
## R1.4: Ruda přijal Předsedovo „…a následné fáze“ (true), nebo odmítl (false). Čte kapitola 2.
var c1_faze2 := false
## M01 (P1.11): kolik ze tří klíčových kolonek papíru (cíl, termín, kritéria) má dobrý útržek (0–3)
var c1_charter_kvalita := 0
## M01: v kolonce „co na Archu nepatří“ je útržek od Báry (bazén, terasa, fontána); v R1.4 pak jde
## odmítnout „následné fáze“ s odkazem na rozsah
var c1_mimo_rozsah := false
## P1.12: Bára má seznam pasažérů ze skryté přihrádky (čte kapitola 4, D59)
var c1_seznam_pasazeru := false
## Dny do dopadu komety (prototyp: 30 na začátku, 28 po frontě na frontu); ukazuje je
## gui/ukazatel_dnu.gd (I6)
var dny := 30


# --- Kapitola 2 (docs/kapitoly/02-planovani.md, plán výroby docs/16-plan-kapitoly-2.md) ---
## Kterou kapitolu hráč hraje (1 nebo 2). Společné místnosti (náměstí, Komise), postavy z kapitoly 1,
## deník a Pembok se podle ní chovají (game/kapitola2/k2.gd).
var kapitola := 1
## R2.1: tým (seznam jmen malými písmeny oddělený pomlčkou, např. "vera-pepa-norbert-klara")
## a pokrytí 0–3 (stavba = Věra, zkoušení = Pepa nebo Klára, podpis startu = Norbert). Čte kap. 3 a 5.
var c2_tym := ""
var c2_tym_pokryti := 0
## R2.2: "povaha" (část po části), "gantt" (nechat, jak to je), "krabice" (Frameworkova krabice);
## výjimky 0–2 (bezpečnostní systém u Rudy, interiér u Báry) a kam šly ("ruda" / "bara")
var c2_rozdeleni := ""
var c2_vyjimky := 0
var c2_interier := ""
var c2_bezpecnost := ""
## R2.3: na co šla obálka „Na nepředvídané“ ("krysy" / "lano" / "usmev") a co je zapsané v krabici
var c2_riziko_predem := ""
var c2_rizika_zapsana := ""
## M04: mezery + překryvy při porcování slona (0–3, 0 je nejlepší)
var c2_rozpad := 0
## P2.3: "realny" (tácky, 15 dní) nebo "kotva" (dva dny)
var c2_odhad := ""
## M06: mosty, které drží ("trup-nastup-start", nebo "zadny")
var c2_mosty := ""
# Průběh kapitoly 2 (šedý prototyp: příznaky bez předpony). Seznamy jsou texty s pomlčkami.
## Úvod kapitoly 2 na náměstí už proběhl
var k2_uvod := false
## Za bránou je slon (klíč použitý), M04 hotová (brána volná), Ruda už viděl hangár
var k2_slon_videl := false
var k2_m04_hotovo := false
var k2_hangar_videl := false
## Kandidáti vybraní do týmu (před potvrzením jdou měnit), tým potvrzen u dveří hospody
var k2_kandidati := ""
var k2_tym_potvrzen := false
## Kdo už napsal odhad na tácek, kdo podepsal formulář, které lístky jsou v krabici
var k2_tacky := ""
var k2_podpisy := ""
var k2_formular_podepsan := false
var k2_formular_odevzdan := false
var k2_listky := ""
## Hráč slyšel, že průkaz na jeřáb má vrátný (K15)
var k2_vratny_stopa := false
## Věci vzaté ze scén: krabice z kokpitu, list kalendáře, buchta z plotu
var k2_krabice_vzata := false
var k2_list_vzat := false
var k2_buchta_vzata := false
## Framework přišel k tabuli, R2.2 potvrzeno, M07 a M06 hotové
var k2_framework_prisel := false
var k2_r22_hotovo := false
var k2_m07_hotovo := false
var k2_m06_hotovo := false
## Předseda chce za start připsat fázi 2 (jen c1_faze2), hráč ji listem kalendáře pozastavil
var k2_faze_pozadovana := false
var k2_faze_pozastavena := false
## Plán cesty má razítko (konec kapitoly)
var k2_plan_orazitkovan := false
## Použité volby rozhovorů kapitoly 2 ("dialog.volba" oddělené čárkou) a uvítání postav
var k2_volby := ""
## Střídané repliky (kolikrát už zazněla která skupina: "slon_prohlednout=1,…")
var k2_citace := ""
## Rozpracovaná tabule R2.2 ("rampa=ruda,…") a stupně nápověd Pemboka v kapitole 2
var k2_tabule := ""


## Ukládání hry (I6): Popochiu ukládá proměnné jednoduchých typů sám, slovníky ne; ty jdou sem.
## Navíc verze uložené hry (obrazovky/ramec.gd, starší uložené hry se nenačítají).
## Rámec se načítá až tady, ne přes preload: Popochiu načítá tenhle skript při startu a preload
## by přes rámec natáhl jádro Popochiu dřív, než je připravené (v exportu pak skript nejde přeložit).
func on_save() -> Dictionary:
	return {
		verze_ulozeni = load("res://game/obrazovky/ramec.gd").VERZE_ULOZENI,
		m02_umisteni = m02_umisteni,
	}


func on_load(data: Dictionary) -> void:
	m02_umisteni = data.get("m02_umisteni", {})
