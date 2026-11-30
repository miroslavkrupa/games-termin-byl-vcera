#!/bin/sh
# Spustí hru rovnou ve vybrané místnosti, bez menu a bez úvodu, normální rychlostí a se zvukem.
# Hodí se na vyzkoušení jedné scény po úpravě. Jde spustit odkudkoli:
#   sh hra/nastroje/hraj.sh komise          Komise se vším, co Ruda má, když do ní poprvé přijde
#                                           s podpisem starosty a zadáním (obě minihry, fronta,
#                                           úsek za Báru i razítko se dají dohrát)
#   sh hra/nastroje/hraj.sh bara            úsek za Báru v archivu hned (na vyzkoušení její chůze
#                                           a měření regálu); Ruda mezitím čeká ve frontě v Komisi
#   sh hra/nastroje/hraj.sh Archiv [parametry]   jiná místnost; další parametry jako u ladicího
#                                           běhu (predmety=…, stav=…, priznaky=…, viz ladeni.gd)
set -e

KOREN=$(cd "$(dirname "$0")/../.." && pwd)
KDE=${1:-komise}
[ $# -gt 0 ] && shift

case "$KDE" in
komise|Komise)
	exec godot --path "$KOREN/hra" -- start=Komise \
		predmety=Pembok,Kava,Dekret,Propiska,Mapa,Karta,Zadani,Podpis \
		priznaky=c1_cislo_projektu=1,c1_bara_kriteria=1,tlacitko_zapojeno=1 \
		stav=Namesti.vybava_dana=1,Namesti.pembok_otevren=1,Namesti.bara_mluvila=1,Namesti.bara_rekla_cislo=1,Namesti.vratny_rekl_starosta=1,Namesti.slysel_zmena_archa=1,Namesti.utrzek_mimo=1,Archiv.archiv_vstup=1,Archiv.listky_ctene=1,Archiv.zadani_vydano=1,Archiv.karta_pujcena=1,Byt.uvod_videl=1,Byt.kava_vzata=1,Byt.kniha_vzata=1,Byt.dekret_prevzat=1 \
		"$@"
	;;
bara|Bara)
	# Stav jako po obou minihrách v Komisi: Ruda má papír a stojí ve frontě, Bára má metr
	exec godot --path "$KOREN/hra" -- start=Archiv hrac=Bara \
		predmety=Metr \
		priznaky=c1_cislo_projektu=1,c1_bara_kriteria=1,tlacitko_zapojeno=1,m02_hotovo=1 \
		stav=Namesti.vybava_dana=1,Namesti.pembok_otevren=1,Namesti.bara_mluvila=1,Namesti.bara_rekla_cislo=1,Namesti.vratny_rekl_starosta=1,Namesti.slysel_zmena_archa=1,Namesti.utrzek_mimo=1,Namesti.archiv_navstiven=1,Archiv.archiv_vstup=1,Archiv.listky_ctene=1,Archiv.zadani_vydano=1,Archiv.karta_pujcena=1,Byt.uvod_videl=1,Byt.kava_vzata=1,Byt.kniha_vzata=1,Byt.dekret_prevzat=1 \
		"$@"
	;;
*)
	exec godot --path "$KOREN/hra" -- start="$KDE" "$@"
	;;
esac
