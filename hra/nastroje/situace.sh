#!/bin/sh
# Dohraje hru automaticky do vybrané situace a předá ji hráči. Hra běží v okně zrychleně a potichu
# podle ověřeného průchodu (hra/nastroje/pruchody/), před zvoleným krokem se vrátí na normální
# rychlost se zvukem a dál hraješ ty. Stav hry je tedy přesně takový, jaký v tom místě opravdu je.
#   sh hra/nastroje/situace.sh                 vypíše situace
#   sh hra/nastroje/situace.sh kartoteka       otevřená kartotéka v archivu (kapitola 1)
#   sh hra/nastroje/situace.sh tabule en       anglicky
#   sh hra/nastroje/situace.sh slon A          jiná varianta průchodu (písmena viz soubor průchodu)
# RYCHLOST=4 zpomalí dohrávání (výchozí 6). Dohrání trvá od pár vteřin po asi dvě minuty.
set -e

KOREN=$(cd "$(dirname "$0")/../.." && pwd)

# název | soubor průchodu | varianta | krok, před kterým se hra předá | popis
SITUACE='
namesti|kapitola1|zaklad|mistnost Namesti|Kapitola 1: Ruda vyjde z bytu na náměstí
vestibul|kapitola1|zaklad|mistnost Vestibul|Kapitola 1: první příchod do vestibulu radnice
archiv|kapitola1|zaklad|mistnost Archiv|Kapitola 1: první příchod do archivu
kartoteka|kapitola1|zaklad|klepni ui_razeni_hotovo|Kapitola 1: otevřená kartotéka, složky neseřazené
pracovna|kapitola1|zaklad|mistnost Pracovna|Kapitola 1: starostova pracovna před soubojem
souboj|kapitola1|zaklad|klepni ch1_m03_k1|Kapitola 1: otevřený Souboj argumenty, první kolo
komise|kapitola1|zaklad|mistnost Komise|Kapitola 1: první příchod do Komise s podpisem starosty
kdo-veli|kapitola1|zaklad|klepni postava_vratny|Kapitola 1: otevřená tabule Kdo tu vlastně velí
papir|kapitola1|zaklad|klepni ch1_m01_utrzek_cil|Kapitola 1: otevřená listina Jeden papír o Arše
chaloupka|kapitola1|B|mistnost Chaloupka|Kapitola 1: u babiččiny chaloupky (varianta s babičkou)
bara|kapitola1|zaklad|hrac Bara|Kapitola 1: úsek za Báru v archivu
razitko|kapitola1|zaklad|volby Razitko|Kapitola 1: u Předsedy před razítkem (konec kapitoly)
kapitola2|kapitola2|D|mistnost Namesti|Kapitola 2: náměstí po úvodu
hospoda|kapitola2|D|mistnost Hospoda|Kapitola 2: první příchod do hospody U Odhadu
staveniste|kapitola2|D|mistnost Staveniste|Kapitola 2: první příchod na staveniště
slon|kapitola2|D|klepni ch2_m04_kus|Kapitola 2: otevřená minihra Jak sníst slona
hangar|kapitola2|D|mistnost Hangar|Kapitola 2: první příchod do hangáru (po slonovi)
tym|kapitola2|D|mistnost Hangar#2|Kapitola 2: hangár s potvrzeným týmem, před tabulí
tabule|kapitola2|D|klepni ui_tabule_rozdelit|Kapitola 2: otevřená tabule Rozdělení Archy
krabice|kapitola2|D|klepni ch2_m07_listek|Kapitola 2: otevřená Krabice od bot
plan|kapitola2|E|mistnost MlznaPlan|Kapitola 2: Mlžná pláň s Bárou, před mapou
mapa|kapitola2|E|klepni ch2_m06_cesta|Kapitola 2: otevřená Mapa do neznáma
konec2|kapitola2|D|volby Mosty|Kapitola 2: u Předsedy před razítkem na plán (konec kapitoly)
'

RADEK=$(printf '%s\n' "$SITUACE" | grep "^$1|" || true)
if [ -z "$1" ] || [ -z "$RADEK" ]; then
	echo "Použití: sh hra/nastroje/situace.sh <situace> [en] [varianta]"
	printf '%s\n' "$SITUACE" | awk -F'|' 'NF > 1 { printf "  %-11s %s\n", $1, $5 }'
	exit 1
fi
shift
SOUBOR=$(echo "$RADEK" | cut -d'|' -f2)
VARIANTA=$(echo "$RADEK" | cut -d'|' -f3)
KROK=$(echo "$RADEK" | cut -d'|' -f4)
JAZYK=cs
for ARG in "$@"; do
	case "$ARG" in
	en|cs) JAZYK=$ARG ;;
	*) VARIANTA=$ARG ;;
	esac
done

# Kdo říká kterou repliku (kapitola 2 bere mluvčího z tabulky textů)
python3 "$KOREN/hra/nastroje/mluvci.py"
echo "Hra se teď sama zrychleně dohraje do situace ($(echo "$RADEK" | cut -d'|' -f5))."
echo "Začíná od začátku kapitoly a potrvá to od pár vteřin do dvou minut. Okno nezavírej, až bude na řadě hráč, nápis nahoře zmizí."
exec godot ${SITUACE_HEADLESS:+--headless} --path "$KOREN/hra" -- pruchod "$SOUBOR" varianta="$VARIANTA" \
	rychlost="${RYCHLOST:-6}" jazyk="$JAZYK" "hraj=$KROK"
