# Plán výroby kapitoly 2 (Plán na všechno)

> Jak postavit kapitolu 2 v Godotu stejným postupem jako kapitolu 1 ([plán kapitoly 1](10-plan-kapitoly-1.md),
> krok N7 [postupu návrhu](12-postup-navrhu.md)). Obsah kapitoly je v [návrhu](kapitoly/02-planovani.md),
> [místnostech](kapitoly/02-mistnosti.md), [kartách puzzlů](kapitoly/02-puzzly.md),
> [průchodu](kapitoly/02-pruchod.md) a [scénáři](kapitoly/02-scenar.md); logiku už jednou
> ověřil šedý prototyp (`prototyp/kapitola2.js`).
> Stav: **schváleno** autorem 2026-11-19 včetně doporučení Q1–Q6; Q7 změněno: staveniště je posuvné.
> **Postaveno se zástupnou grafikou** (D100, 2026-11-19): iterace J0–J7 hotové, průchod `kapitola2`
> prochází ve všech sedmi variantách. Verze 0.3

## Cíl

Kapitola 2 hratelná od konce kapitoly 1 do svého konce, česky i anglicky, nejdřív se zástupnou
grafikou (D87). Finální grafika, zvuk a dabing přijdou až na pokyn autora (stojí peníze).

**Hotovo je, když:**
- `sh hra/nastroje/pruchod.sh kapitola2` projde ve všech variantách a `kapitola1` prochází dál,
- deník a nápovědy Pemboka mají kroky kapitoly 2,
- `kontrola_textu.py` je bez chyb, hra funguje v obou jazycích, myší i prstem,
- rozhodnutí jsou zapsaná v [00-rozhodnuti.md](00-rozhodnuti.md) (D100).

**Mimo rozsah (jen na výslovný pokyn):** finální grafika, dabing, zmenšování balíku hry,
commit a nasazení na web.

## Co se staví

| Položka | Počet | Poznámka |
|---|---|---|
| Místnosti | 4 nové + 2 převzaté | Staveniště, Hangár, Hospoda, Mlžná pláň; Náměstí a Komise se chovají podle kapitoly |
| Postavy | 8 nových | 6 kandidátů (Pepa, Věra, Norbert, Klára, Zdenda, Kryštof), skupiny Štamgasti a Obyvatelé s kufry |
| Postavy převzaté | 8 | Ruda, Bára, Pembok, Předseda, Framework, Pan Změna, vrátný (konec), kocour; rozhlas hlásí úvod |
| Předměty | 10 nových | křída, tácky, odhad na tácku, krabice od bot, obálka, formulář, list „Den dopadu“, plán cesty, buchta, kopie podpisů |
| Dialogy | asi 14 | Změna, Bára, Předseda v hangáru, Předseda v Komisi, Framework, štamgasti, sázka, potvrzení týmu, 6 kandidátů (jeden společný skript) |
| Aktivní místa | asi 45 | podle [obsahu místností](kapitoly/02-mistnosti.md) |
| Okna miniher | 4 | M04 Jak sníst slona, tabule (R2.2), M07 Krabice od bot, M06 Mapa do neznáma |
| Texty | 569 hotových | klíče `ch2_*` v `texty.csv` (D83); dopíšu asi 15 (kroky deníku, tlačítka pokračování a miniher) |

**Stav hry:** nové příznaky `c2_*` v `Globals` (`c2_tym`, `c2_tym_pokryti`, `c2_rozdeleni`,
`c2_vyjimky`, `c2_interier`, `c2_bezpecnost`, `c2_riziko_predem`, `c2_rizika_zapsana`,
`c2_rozpad`, `c2_odhad`, `c2_mosty`) a `Globals.kapitola` (1 nebo 2), podle které se chovají
společné místnosti, deník a Pembok. Průběžné stavy (lístky, tácky, podpisy, kandidáti) jsou ve
stavech místností, jako v kapitole 1.

## Co se převezme z kapitoly 1

- **Náměstí** (posuvné, D96): stejná scéna, v kapitole 2 bez Báry a kocoura, s obyvateli
  s kufry. Ulička vlevo vede místo k chaloupce na staveniště; nový východ k hospodě je ulice
  vpravo za zastávkou (hned vedle budky, ze které Ruda vyleze). Dveře radnice vedou střihem
  rovnou do Komise.
- **Komise:** stejná scéna, Předseda má nový rozhovor, Framework ve frontě nestojí (je v hangáru).
- **Okna miniher:** vzhled a ovládání klepnutím z M01 a M02 (`styl.gd`, vybrat kartu, pak pole),
  karta kapitoly, obrazovka „Co si Nedostavěnice zapamatovala“, závěrečná obrazovka.
- **Rámec:** ukládání, deník, Pembok se třemi stupni nápovědy, ukazatel dnů (27 → 25), zvuk
  podle místnosti, ladicí běhy a automatický průchod.
- **Postavy:** hotové výřezy a mluvení Báry, Předsedy, Frameworka, Pana Změny, vrátného a kocoura.

## Iterace

Každá končí hratelným úsekem a během průchodu po poslední hotový krok.

| Iterace | Obsah | Hotovo, když |
|---|---|---|
| **J0 Rámec** | `Globals.kapitola`, přechod z konce kapitoly 1, úvod na náměstí (budka, amplion, Pembok, karta úkolu), inventář (zůstane Pembok, káva, pero nebo propiska, klíč), deník a Pembok podle kapitoly, ladicí start kapitoly 2 s dobrou a špatnou kapitolou 1 | po kapitole 1 jde pokračovat a úvod doběhne |
| **J1 Náměstí a hospoda** | aktivní místa náměstí pro kapitolu 2, Pan Změna, obyvatelé; hospoda: křída, tácky, 6 kandidátů se zkouškami, štamgasti, inzerát | kandidáty jde vyzkoušet a vybrat, křída a tácky jdou vzít |
| **J2 Staveniště a slon** | brána, klíč, slon, **M04**, jeřáb, lano, domíchávač, babiččin plot podle `c1_babicka`, kocour, dveře skladu | slona jde naporcovat i přeskočit, brána se otevře |
| **J3 Hangár** | Archa, Gantt na stěně, Bára, Předseda na návštěvě, krabice a obálka, kalendář, výkresy; potvrzení týmu (R2.1), odhad na táccích a kotva (P2.3), **tabule** (R2.2) s Frameworkem, formulář (P2.6) | všechny tři cesty tabule fungují, tým jde potvrdit až po hangáru |
| **J4 Krabice od bot** | zapisování pěti podezřelých věcí ve čtyřech scénách, **M07** u stolu | obálka jde dát na krysy, lano i úsměv |
| **J5 Mlžná pláň** | scéna, Bára, kontrola vstupů (Pembok řekne, co chybí), **M06**, plán cesty | mapa jde dokončit ve všech variantách R2.2 i s kotvou, jde přeskočit |
| **J6 Komise a konec** | schválení (P2.8: formulář, fáze 2 a list kalendáře), kopie podpisů, závěr na staveništi s vrátným, paměť kapitoly, „Pokračování příště“ s názvem kapitoly 3; deník ukáže paměť kapitoly 1 | kapitola jde dohrát z dobré i špatné kapitoly 1 |
| **J7 Kontrola** | průchod `kapitola2.txt` se všemi variantami, matice předmětů (★), oba jazyky, `kontrola_textu.py`, zápis rozhodnutí | viz Hotovo je, když |

## Automatický průchod

`hra/nastroje/pruchody/kapitola2.txt` podle [průchodu](kapitoly/02-pruchod.md):

| Varianta | Co ověřuje |
|---|---|
| `zaklad` | nejkratší cesta z dobré kapitoly 1 (32 kroků), 3 mosty |
| `S` | špatná kapitola 1: nesmysly na tabuli, formulář, fáze 2 a list kalendáře, obálka na úsměv a kopie |
| `A` | Gantt na všechno |
| `B` | krabice na všechno |
| `D` | kotva „dva dny“, nejvýš 2 mosty |
| `E` | tým z kamarádů (Zdenda a Kryštof), pokrytí 2 |
| `I` | přeskočené minihry M04 a M06 |

Do `ladeni.gd` přibudou klepnutí do oken nových miniher a kontrola paměti kapitoly 2.

## Zástupná grafika a zvuk

Podle D87 SVG skici v paletě stylové bible v `hra/grafika/skici/`: 4 pozadí, 8 postav, slon,
10 ikon předmětů, podklady miniher kreslené kódem. Zvuk: nové místnosti hrají zatím aranži
„město“ (staveniště, pláň) a „radnice“ (hangár, hospoda), efekty stávající. Vše se pak vymění
1:1 za finální.

## Finální grafika a zvuk (až na pokyn)

Odhad pro pozdější zadání; ceny podle kapitoly 1 (0,05–0,07 USD za obrázek přes
`tools/generuj_vzorky.py --klic OPENAI_API_KEY_EDSYSTEM`).

| Položka | Obrázků | Poznámka |
|---|---|---|
| Pozadí | 6 | staveniště s branou (posuvné: střed a dvě strany), hangár s Archou, hospoda, Mlžná pláň (levná, hlavně mlha) |
| Kulisy a stavy scén | asi 14 | slon v bráně, otevřená brána, nové lano, první beton, plot (buchta, záclona, prádlo), Gantt na stěně, zbytek mlžné půlky slona, cíl nad tabulí, krabice v kokpitu, štít hospody a obyvatelé na náměstí, poduška v Komisi |
| Postavy | 12 | 6 kandidátů: stojící obrázek a list mluvení (postup D89) |
| Skupiny a úpravy | 3 | štamgasti, obyvatelé s kufry, vrátný v čepici jeřábníka |
| Ikony předmětů | 2 listy | 10 ikon |
| Minihry | asi 5 | slon (kamenná a mlžná půlka), tabule s magnety, mapa a dlaždice, lístky a obálka |
| **Celkem** | **asi 42** | s opakováním nepovedených do 60, tedy **asi 3–4 USD** |

**Zvuk:** 3 nové aranže tématu (hospoda, staveniště a hangár, Mlžná pláň) ze `tools/hudba/sloz.py`,
zdarma; asi 8 efektů CC0 (křída, plechová brána, domíchávač, jeřáb, tácky, razítko „Zkusíme“,
mlha, beton). **Dabing:** 416 replik, odhadem 22 tisíc znaků na jazyk, tedy asi 9–10 tisíc
kreditů ElevenLabs; 6 nových hlasů kandidátů a hlasy štamgastů a obyvatel k výběru.

## Odchylky od návrhu a otázky k rozhodnutí

| # | Otázka | Doporučení |
|---|---|---|
| Q1 | **M06 Mapa do neznáma:** návrh popisuje 8 sloupců s posouvanou mlhou, texty a prototyp znají jednodušší verzi po třech mostech (u každého bod na cestě a dlaždice řeky) | pravidla z prototypu, zobrazená jako mapa s 8 sloupci, cestou nahoře a řekou dole; mlha ustupuje po mostech (tlačítko *Mlha ustoupí*), takže kotva i rozplynutí podrobné dlaždice jsou vidět. Plná verze s volným pokládáním dlaždic by potřebovala nová pravidla i texty |
| Q2 | **Pokračování z kapitoly 1:** dnes končí obrazovkou „Pokračování příště“ | na ní tlačítko *Pokračovat kapitolou 2*; začátek kapitoly 2 se sám uloží a hlavní menu nabídne *Kapitola 2* (stav z dohrané hry). Pro ladění navíc start s dobrou a špatnou kapitolou 1 |
| Q3 | **Kde je tým po potvrzení (R2.1):** odhad na táccích se dělá v hospodě u sázkové tabule, tabule R2.2 chce tým v hangáru | tým zůstane v hospodě, dokud nepadne odhad (tácky, nebo kotva), pak přijde do hangáru. Tabuli tedy nejde potvrdit před odhadem; nejkratší cesta to tak dělá, graf se zúží o jednu větev |
| Q4 | **Kocour na staveništi:** texty říkají „sedí na plotě“, u chaloupky sedí od D96 na zemi u konce plotu | na staveništi stejně jako u chaloupky, na zemi u plotu; text upravit na „sedí u plotu a soudí“ (cs i en) |
| Q5 | **Ranní náměstí:** návrh nechává na grafice, jestli má jiné světlo | denní verze beze změny; ráno řekne amplion a kašna |
| Q6 | **Průchod od nové hry:** README chce průchod bez podstrkování stavu, kapitola 2 ale začíná stavem z kapitoly 1 | `zaklad` a `S` projdou napřed kapitolu 1 (ověří i přenos stavu), ostatní varianty začnou krokem `kapitola2 dobra` nebo `spatna`, aby běh netrval zbytečně dlouho |
| Q7 | **Staveniště** je hlavní scéna kapitoly 3 a D93 u něj počítá s posuvnou scénou | **rozhodnuto: posuvné už v kapitole 2** (šířka jako náměstí, 3434 px; s malovaným pozadím 3072 px, jeden obraz, viz [grafika kapitoly 2](17-grafika-kapitoly-2.md)); hangár, hospoda a Mlžná pláň na jednu obrazovku, hangár se rozšíří, kdyby byl se zástupnou grafikou přeplněný |

## Co se při stavbě ukázalo

- **Kapitola 2 je postavená jinak než kapitola 1:** chování není rozdrobené do skriptů jednotlivých
  míst, ale je pohromadě ve skriptu místnosti (funkce `misto` a `postava`) a v obsluhách
  `hra/game/kapitola2/`. Dobře se to čte proti prototypu a kapitoly 3–5 můžou postup převzít.
- **Tácky (P2.3)** se otočí samy po čtvrtém tácku, bez návratu k sázkové tabuli (jako v prototypu).
- **Formulář (P2.6)** Předseda přijme rovnou při odevzdání plánu a pokračuje ke schválení; kdo má
  ještě fázi 2, vrací se s listem kalendáře.
- **Námitku u tabule** říká podle textů Věra a Bára; když Věra v týmu není, řekne ji Ruda, při
  nízké Bářině důvěře Pembok (návrh P2.4).
- **Zkouška kandidáta** jde jen v hospodě, kde jsou věci ke zkoušení; v hangáru volba chybí.
- **Kombinace z matice bez vlastního textu** (např. klíč na jeřáb, krabice na slona) říkají výchozí
  reakci hry; doplní se podle playtestu.
- **Zástupné scény** mají aktivní místa jako popsané obdélníky a přerušované čáry na hranici
  prostředního pásu 3:2. Postavy v hospodě stojí tak, aby žádné místo nezakryly celé.

## Rizika

| Riziko | Opatření |
|---|---|
| Hospoda má 6 kandidátů a 124 replik, nejvíc logiky na jednu scénu | jeden společný skript dialogu kandidáta, data podle prototypu |
| M06 má nejsložitější pravidla kapitoly | pravidla z ověřeného prototypu (Q1), každá varianta má průchod |
| Společné místnosti (náměstí, Komise) se rozbijí pro kapitolu 1 | po každé iteraci běží i `pruchod.sh kapitola1` |
| Uložené hry z kapitoly 1 přestanou jít načíst | nové proměnné mají výchozí hodnoty; ověřit načtení pozice uložené před změnou, jinak zvýšit verzi uložení a říct to |
