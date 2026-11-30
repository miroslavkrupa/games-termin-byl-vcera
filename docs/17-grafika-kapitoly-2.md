# Grafika kapitoly 2: postup a stav

> Finální grafika kapitoly 2, scénu po scéně (schváleno autorem 2026-11-20, útrata do 5 USD).
> Obsah scén je v [místnostech kapitoly 2](kapitoly/02-mistnosti.md), odhad rozsahu
> v [plánu výroby](16-plan-kapitoly-2.md#finální-grafika-a-zvuk-až-na-pokyn), styl ve
> [stylové bibli](06-stylova-bible.md). Postup navazuje na [doplnění grafiky kapitoly 1 přes API](11-grafika-kapitoly-1.md#krok-5-doplnění-přes-api-d89).
> Stav: **ve hře celé, čeká na schválení** (D103, D104): 4 pozadí, kulisy a stavy scén, postavy
> s mluvením; ikony předmětů a podklady miniher jsou v [samostatném dokumentu](18-podklady-miniher-a-ikony.md)

## Postup pro jednu scénu

1. **Rozvržená předloha** bez nápisů (`tools/grafika/predlohy_kap2.py <scéna>` →
   `tools/vzorky/predlohy/<scéna>_predloha.png`, 2224 × 1024; staveniště 3072 × 1024). Věci stojí tam, kde má hra aktivní
   místa; pro skupiny postav, které budou samostatnou vrstvou, zůstává v pozadí volné místo.
2. **Zadání** v `tools/vzorky/zadani-kap2.json`: předloha jako první obrázek, dvě hotová pozadí
   (vestibul, pracovna) jako vzor stylu. Místo nápisů piktogramy a čárky křídou, aby obraz
   fungoval česky i anglicky.
3. **Generování** (placené, firemní klíč):

   ```bash
   python3 tools/generuj_vzorky.py --spec tools/vzorky/zadani-kap2.json --klic OPENAI_API_KEY_EDSYSTEM --only <id>
   ```

4. **Do hry:** oříznout na 2218 × 1024 (staveniště zůstává 3072 × 1024) do `hra/grafika/mistnosti/`, v rozvržení
   `tools/grafika/skici_kap2.py` dát místnosti klíč `"pozadi"` a posadit aktivní místa podle
   malby, pak `skici_kap2.py rozmisti` (přepíše obrysy, body docházení, pochozí plochu a pozadí)
   a `godot --headless --path hra --import`.
5. **Kontrola:** snímek se zvýrazněnými místy (`mista=1`), průchod `kapitola2`, schválení autorem.

## Stav

| Scéna | Obrázek | Pokusů | Cena | Stav |
|---|---|---|---|---|
| Hospoda U Odhadu | `k2-hospoda_v01` → `hra/grafika/mistnosti/hospoda.png` | 1 | 0,07 USD | ☐ ve hře, čeká na schválení |
| Hangár s Archou (posuvný) | `k2-hangar_v01` → `hra/grafika/mistnosti/hangar.png` | 1 | 0,07 USD | ☐ ve hře, čeká na schválení |
| Staveniště rampy (posuvné, jeden obraz 3072 × 1024) | `k2-staveniste_v01` → `hra/grafika/mistnosti/staveniste.png` | 1 | 0,07 USD | ☐ ve hře, čeká na schválení |
| Mlžná pláň | `k2-mlzna-plan_v01` → `hra/grafika/mistnosti/mlzna_plan.png` | 1 | 0,07 USD | ☐ ve hře, čeká na schválení |
| Kulisy a stavy staveniště (8) | `k2-staveniste-slon`, `-brana`, `-lano-beton`, `-babicka`, `-zaclona` | 5 | 0,35 USD | ☐ ve hře, čeká na schválení |
| Kulisy hangáru (5) a štít hospody | `k2-hangar-kulisy`, `k2-hangar-krabice`, `k2-namesti-stit` | 3 | 0,21 USD | ☐ ve hře, čeká na schválení |
| Šest kandidátů (Pepa a Norbert i vsedě) | `k2-postavy-a`, `k2-postavy-b` | 2 | 0,10 USD | ☐ ve hře, čeká na schválení |
| Štamgasti, obyvatelé s kufry | `k2-stamgasti`, `k2-obyvatele` | 2 | 0,11 USD | ☐ ve hře, čeká na schválení |
| Vrátný s přilbou jeřábníka | `k2-vratny-jerabnik` | 1 | 0,06 USD | ☐ ve hře, čeká na schválení |
| Fáze úst (8 postav po třech, 2 skupiny po dvou) | `k2-<postava>-<póza>-mluveni` | 12 | 0,65 USD | ☐ ve hře, čeká na schválení |
| Ikony předmětů (10, spolu se 17 z kapitoly 1) | `ikony-a`, `-b`, `-c` | 3 | 0,21 USD | ☐ ve hře, [podklady a ikony](18-podklady-miniher-a-ikony.md) |
| Podklady miniher (4, spolu se 4 z kapitoly 1) a lístky | `podklad-<název>`, `prvky-miniher` | 10 | 0,67 USD | ☐ ve hře, [podklady a ikony](18-podklady-miniher-a-ikony.md) |

**Utraceno celkem:** 2,65 USD z 5 USD: 1,78 USD za scény, kulisy a postavy (29 obrázků, všechny
na první pokus) a 0,88 USD za podklady miniher, lístky a ikony obou kapitol (13 obrázků).

## Poznámky ke scénám

**Hospoda:** vyšla napoprvé. Místo nápisů má tabule „Odhad dne“ dvě čárky křídou (dva dny),
sázková tabule pět přeškrtnutých řádků se dvěma čárkami a cedule nad výčepem přeškrtnutý podnos
(obsluha není). Pod tabulemi je volná zeď pro štamgasty u kulatého stolu, kteří budou
samostatná vrstva i se stolem. Lavice u okna přesahuje vpravo za prostřední pás 3:2, většina je
uvnitř.

**Hangár:** vyšel napoprvé. Model posadil boční dveře a bránu ven dál od středu, než byly na
předloze, takže leží mimo prostřední pás 3:2. Místo nového pokusu je hangár **posuvná scéna**
široká jako pozadí (2218 px, stejně jako nově Komise): vejde se do něj 13 aktivních míst
i osm postav a východy jsou vidět na každé obrazovce. Zleva: boční dveře (Bářin kout, pro
kapitolu 3), zadní vrata do mlhy, výkresy, Archa s kokpitem, žebříkem a kabely, holá zeď pro
Rudův Gantt, kalendář, stůl, tabule s magnety, brána ven.

**Staveniště:** vyšlo napoprvé a drží rozvržení z předlohy. Místo středu a dvou domalovaných
stran (jako náměstí, D96) je to **jeden souvislý obraz 3072 × 1024**: model tu šířku umí, obraz
nemá švy a stál jako jedno běžné pozadí. Místnost je proto široká 3072 px (dvě obrazovky, dřív
3434 px se zástupnou skicou); místnost x = obrázek x − 768. Zleva: hangár se zavřenou bránou
a cedulkou se zákazem, rampa stoupající doprava s ulomeným koncem a lešením, jeřáb s kabinou
u země, naviják s prasklým lanem, domíchávač, sklad se zámkem, babiččin dvorek s prázdnou
šňůrou, roh chaloupky s oknem, ulička na náměstí. Šikmá rampa a jeřáb mají obrys aktivního místa
podle malby (`skici_kap2.py`, klíč `obrysy`).

**Mlžná pláň:** vyšla napoprvé. Vlevo zadní stěna hangáru s pootevřenými vraty (model je
nakreslil jako křídlo na pantech, ne posuvná), rozcestník se třemi prázdnými tabulkami bez šipek,
uprostřed velký plochý kámen jako stůl na mapu, jinak jen mlha bez nebe a obzoru. Rozcestník je
bez nápisu „Sem“; ten říká jen Rudova replika, aby obraz fungoval česky i anglicky.

**Velikost Rudy:** nové scény převzaly měřítko hloubky z Komise (0,3–0,56) a Ruda v nich byl
o třetinu větší než Předseda, Framework i Bára. Teď mají 0,26–0,4: Bára je zhruba 80 % Rudy jako
jinde ve hře. Platí pro hospodu, hangár, staveniště i Mlžnou pláň (`skici_kap2.py`, klíč `hloubka`).

## Kulisy a stavy scén

Kulisa, která mění kus pozadí, se nekreslí zvlášť na purpurovém pozadí, ale jako **úprava výřezu
hotového pozadí** (stejně jako dokreslení pozadí v kapitole 1, D92):

1. `tools/grafika/kulisy_kap2.py predloha` uloží výřez pozadí 1024 × 1024 a tentýž výřez
   s červenými obdélníky na místech úprav (`tools/vzorky/predlohy/<id>.png`, `<id>_znacka.png`).
2. Model dostane oba obrázky se zadáním „změň jen označená místa“ (`tools/vzorky/zadani-kap2.json`).
   Jedna úprava může nést víc kulis, když se nepřekrývají (prádlo, buchta a babička v okně).
3. `kulisy_kap2.py vloz <id>` upravený výřez srovná s původním (posun, barvy), uvnitř každého
   obdélníku najde, co se opravdu změnilo, a uloží to jako průhlednou kulisu do
   `hra/grafika/mistnosti/<místnost>_<kulisa>.png`. Střed kulisy v místnosti zapíše do
   `tools/grafika/kulisy_kap2.json`; do scény ho přenese `skici_kap2.py rozmisti`.

Mimo označená místa se upravený výřez od původního lišil jen zrnem (střední rozdíl asi 2 z 255),
takže kulisy sedí na pozadí bez viditelného okraje. Jemná kresba křídou (Gantt) se bere jako celý
obdélník, protože hledání změn by z ní našlo jen nejsilnější tahy.

| Scéna | Kulisy | Kdy jsou vidět |
|---|---|---|
| Staveniště | slon z rozdělané práce v pootevřené bráně | po odemčení, do M04 |
| | otevřená brána s Archou uvnitř | po M04 |
| | nové lano s hákem na navijáku | `c2_riziko_predem` = `lano` |
| | beton teče z domíchávače do kolečka | konec kapitoly |
| | babička mává z okna, buchta na plotě | `c1_babicka` = `spojenec` |
| | zatažená záclona | `c1_babicka` = `odmitnuta` |
| | prádlo na šňůře | ostatní hodnoty `c1_babicka` |
| Hangár | Gantt křídou na stěně, krabice od bot v kokpitu, zbytek mlžné půlky slona | podle postupu |
| | cíl nad tabulí (loďka plná panáčků místo nápisu) | `c1_charter_kvalita` = 3 |
| | Frameworkova krabice přes tabuli | `c2_rozdeleni` = `krabice` |
| Náměstí | štít hospody (půllitr a dvě čárky křídou) | v kapitole 2 |

## Postavy

- **Kandidáti:** dva listy po čtyřech figurách na purpurovém pozadí, vzorem stylu jsou vrátný,
  Bára a Framework. `tools/grafika/postavy_kap2.py rozdel` je rozřeže do
  `hra/grafika/postavy/<postava>_<póza>/` (stojící 600 px vysoká) a `sceny` zapíše obrázek,
  měřítko a obrys do scén postav. Pepa a Norbert mají i **sedící pózu**: v hospodě sedí (Pepa
  na barové stoličce u automatu, Norbert rovně na židli s normou), v hangáru stojí. Pózu
  přepíná `K2.obsad` podle místnosti (`hra/game/kapitola2/postava.gd`, `nastav_pozu`).
- **Skupiny:** štamgasti u kulatého stolu a obyvatelé s kufry jsou každý jeden obrázek.
- **Mluvení** postupem D89 (`postavy_kap2.py predlohy` a `usta`): jednotlivci tři fáze úst
  z jedné úpravy, skupiny dvě fáze ze dvou úprav jedné velké kopie (pokaždé mluví někdo jiný).
- **Vrátný jeřábník:** schválený vrátný, jen s přilbou místo čepice (`postavy_kap2.py vratny`).
  Z úpravy se bere jen pokrývka hlavy nad očima a vkládá se i do jeho tří fází úst, takže
  obličej a mluvení zůstávají stejné. Přilbu má jen na staveništi (`K2.vratny_jerabnik`).
- **Loga:** model Pepovi sám přikreslil značku na botu a logo na notebook; `postavy_kap2.py`
  je při řezání přemaluje (seznam `LOGA`).
- **Velikost:** kandidáti mají ve hře 330–395 px (Ruda vpředu scény asi 355 px, vrátný 300 px).
  První zkouška s 300–355 px působila vedle Rudy dětsky.
