# Kapitola 1: obsah místností a matice předmětů

> Krok N3a a N3d [postupu návrhu](../12-postup-navrhu.md). Co je v každé scéně kapitoly 1,
> jaké předměty kapitola má a jak hra reaguje na jejich použití. Návrh kapitoly je
> v [01-iniciace.md](01-iniciace.md), puzzly v [01-puzzly.md](01-puzzly.md).
> Stav: **návrh**, verze 0.1

Sloupec *Prohlédnout* uvádí podstatu repliky, ne finální text. Finální texty vzniknou v kroku N6.

## Mapa scén

```mermaid
flowchart LR
  U["Ú Rudův byt (úvod)"] -->|skluz na suť, jen jednou| S1["S1 Náměstí"]
  S1 <-->|dveře radnice| S2["S2 Vestibul"]
  S2 <-->|schody dolů| S3["S3 Archiv"]
  S2 <-->|výtah: 1½| S5["S5 Kancelář Komise"]
  S2 <-->|výtah: 2, s tlačítkem| S4["S4 Starostova pracovna"]
  S4 <-->|výtah| S5
  S1 <-->|ulička k rampě| S6["S6 Babiččina chaloupka"]
```

Výtah ve vestibulu jezdí do 1½. patra (Komise). Do 2. patra (starosta) až s tlačítkem „2“
z archivu. Ze S4 a S5 se jezdí výtahem zpátky do vestibulu nebo mezi sebou.

## Ú Rudův byt (úvod, nové pozadí)

Rozestavěný panelák: chybí jedna stěna, výtah vede do 3½. patra. Úvod učí ovládání:
prohlédnout, sebrat, použít, rozhovor.

| Prvek | Druh | Prohlédnout (podstata) | Použít / mluvit | Podmínka | Poznámka |
|---|---|---|---|---|---|
| Stůl | aktivní místo | hrnek kávy a zkušenosti ze čtrnácti projektů, „funguje jen ta káva“ | – | – | |
| Hrnek kávy | aktivní místo | na stole, jediná věc v bytě, která funguje | sebrat → **hrnek kávy** | – | učí sebrat; po sebrání zmizí |
| Police s knihou | aktivní místo | dárek k narozeninám, nikdy neotevřený | sebrat → **Prof. Pembok** | – | Pembok zatím mlčí |
| Zeď slávy | aktivní místo | 14 diplomů za 14 projektů; č. 9 „týdenní výměna žárovek, 6 let, probíhá“, pod ním Gantt na výměnu žárovek (šest let, jeden řádek) | Ruda: „To nebyl projekt, to byl provoz.“; ★ Gantt: „Jeden řádek. Šest let. Pořád platí.“ (D81, text v N6) | – | V01, volitelné; Gantt od kap. 1 (H26) |
| Dveře | aktivní místo | buší na ně věřitelé | rozhovor přes dveře; volba „Co chcete?“: pode dveřmi „stížnost“ a propiska, Ruda podepíše (propiska nepíše) a ukápne na papír kávu → **dekret** a **propiska** | podpis jen s hrnkem kávy | učí rozhovor; vznik dekretu; propisku si Ruda nechá |
| Škvíra pode dveřmi | aktivní místo | chodí jí účty, upomínky a průvan | – | – | jen k prohlédnutí |
| Díra ve zdi | východ | chybějící stěna, výhled na město, skluz na suť | → S1 | dekret, káva a Pembok v inventáři (propiska přijde s dekretem) | jen jednou |

## S1 Náměstí (den, večer)

| Prvek | Druh | Prohlédnout (podstata) | Použít / mluvit | Podmínka | Poznámka |
|---|---|---|---|---|---|
| Kašna | aktivní místo | „Voda v kašně“ ve fázi 2 od 1994 | mince: přání zamítnuto | – | popředí (D50); hotovo v I1 |
| Telefonní budka | aktivní místo | jediná věc s jasným rozsahem | linka pomoci: „jste 4 812. v pořadí“ | – | běžecký vtip 4 812; hotovo v I1 |
| Kometa | aktivní místo | malá tečka, každý den větší | – | – | v I1 přepíná den a večer (jen prototyp) |
| Amplion na lampě | aktivní místo | městský rozhlas, hlásí jen špatné zprávy | – | – | v úvodu ohlásí kometu a jmenování |
| Stánek Pana Změny | aktivní místo | prodává všechno, nikdy dvakrát to samé; zboží balí do plakátu Archy | kávové pero → požadavek | – | P1.3; hotovo v I1 |
| Pan Změna | postava | dvě tužky za každým uchem, žádnou nepoužil | dialog `zmena` | – | |
| Bára | postava | jediná, kdo měří | první rozhovor (R1.3), pak dialog `bara` | – | P1.2; hotovo v I1 |
| Kocour | postava | zrzavý, natržené ucho, soudí | prohlédnout obojek: „Pozemková, pozemek pod rampou“ | – | odhalí babičku (P1.10); toulá se u kašny |
| Dveře radnice | východ | lešení je tu tak dlouho, že je nosné | → S2 | – | v I1 je hlídá vrátný (dočasně) |
| Ulička k rampě | východ | rovná rampa trčí nad křivými střechami | → S6 | – | |

## S2 Vestibul radnice

| Prvek | Druh | Prohlédnout (podstata) | Použít / mluvit | Podmínka | Poznámka |
|---|---|---|---|---|---|
| Vrátný | postava | hlídá dveře, termosku a křížovku | dialog `vratny` | – | P1.1; v I1 zatím na náměstí |
| Výtah | aktivní místo | tlačítka 1 a 1½, místo „2“ díra | → S5; s tlačítkem „2“ → S4 | – | P1.6 |
| Schody nahoru | aktivní místo | „ve fázi 2“, zatarasené páskou | Ruda: nejdou | – | gag, ne puzzle |
| Úřední deska | aktivní místo | „Komise: úřední hodiny příští fáze“ | – | – | náznak Předsedy |
| Schody do sklepa | východ | odtud se nic nevrací, jen lístky | → S3 | – | volné, archiv hlídá Lumír |
| Dveře ven | východ | – | → S1 | – | |

## S3 Archiv zkrachovalých projektů

| Prvek | Druh | Prohlédnout (podstata) | Použít / mluvit | Podmínka | Poznámka |
|---|---|---|---|---|---|
| Archivář Lumír | postava | hrdý na každý dokončený lístek | dialog `lumir` | – | P1.4 |
| Kartotéka | aktivní místo | seřazená podle plánovaného dokončení, všude „příští rok“ | číst lístky (výtah s krabicí 87/3, most); seřadit pět lístků | vstup do archivu | P1.5, P1.6; část hotova v I1 |
| Lumírova kniha | aktivní místo | kniha skutečných dat zahájení | číst | – | klíč k P1.5 |
| Regál s krabicemi | aktivní místo | krabice podle čísel lístků | Lumír vydá krabici podle čísla z lístku | číslo krabice z kartotéky | P1.6 |
| Mapník | aktivní místo | katastrální mapy, „mapy nejsou projekty“ | sebrat → **katastrální mapa** | vstup do archivu | P1.9 |
| Krabička Poučení | aktivní místo | jediná karta, Lumír ji hlídá | výpůjčka kávovým perem → **karta poučení** | vstup do archivu | P1.7 |
| Hluboký regál | aktivní místo | zvenku hlubší než zevnitř (jen Bára si všimne) | Bára: metr → přihrádka | úsek za Báru | P1.12 |
| Schody | východ | zábradlí končí v půlce | → S2 | – | hotovo v I1 |

Dokud Ruda nemá číslo projektu, Lumír ho zastaví u každého prvku archivu („Číslo projektu.“).

## S4 Starostova pracovna (2. patro)

| Prvek | Druh | Prohlédnout (podstata) | Použít / mluvit | Podmínka | Poznámka |
|---|---|---|---|---|---|
| Starosta Bohumil | postava | stuha a nůžky vždy po ruce | dialog `starosta`, M03 | – | P1.8 |
| Noviny na stole | aktivní místo | starosta na titulní straně, vždy u nedokončené stavby | – | – | nápověda: chce být v novinách |
| Fotky na zdi | aktivní místo | starosta stříhá pásky u 40 nedokončených staveb | – | – | gag |
| Okno | aktivní místo | výhled na kometu | – | – | |
| Výtah | východ | – | → S2, S5 | – | |

## S5 Kancelář Komise (1½. patro)

Rozložení (D102): místnost je širší než obrazovka a posouvá se. Zleva doprava jdou tři kroky
žadatele, stejně jako na tabuli „Postup pro žadatele“ na zdi: **pult pro žadatele** vpředu vlevo
(psací pult s formuláři, nad ním nástěnka s kartami a provázky), **fronta na frontu** vzadu
uprostřed (turniket s automatem na lístky, ulička ze šňůr, čekací židle) a **okénko Předsedy**
vpravo, kde na pultu leží razítko s vyschlou poduškou. Výtah je mezi pultem a frontou.

| Prvek | Druh | Prohlédnout (podstata) | Použít / mluvit | Podmínka | Poznámka |
|---|---|---|---|---|---|
| Předseda Věčný | postava | vlídný, vše „důkladně odloží“ | dialog `predseda` | – | P1.13, R1.4 |
| Fronta na frontu | aktivní místo | fronta, do které se stojí ve frontě | postavit se → úsek za Báru | charter hotový | P1.11 |
| Ing. Framework | postava | kufr krabic s metodikami | dialog `framework` | – | jen ve frontě |
| Postup pro žadatele | aktivní místo | tabule se třemi obrázky: papír, fronta, razítko | – | – | říká pořadí kroků |
| Razítko a poduška | aktivní místo | poduška vyschlá „ve fázi 2“ | babiččina poduška / káva → razítko | papír o Arše a Předsedův souhlas; kávu jde nalít i dřív | P1.13 |
| Pult pro žadatele | aktivní místo | tady se sepisuje charter | M02, pak M01 | podpis sponzora, původní zadání | P1.9, P1.11 |
| Telefon | aktivní místo | – | – | – | konec kapitoly |
| Výtah | východ | – | → S2, S4 | – | |

## S6 Babiččina chaloupka (pod rampou)

| Prvek | Druh | Prohlédnout (podstata) | Použít / mluvit | Podmínka | Poznámka |
|---|---|---|---|---|---|
| Babička Pozemková | postava | jediná dokončená stavba ve městě je její | dialog `babicka` | o pozemku jen se znalostí (mapa / obojek) | P1.10, R1.2 |
| Kocour | postava | sedí na plotě, když není na náměstí | – | – | |
| Plot | aktivní místo | suť končí přesně u plotu | – | – | gag: jediná hranice rozsahu ve městě |
| Rampa | aktivní místo | jediná rovná stavba ve městě (D34) | – | – | zárodek kap. 2 |
| Lavička u dveří | aktivní místo | – | sednout: babička nabídne buchtu | spojenec | gag |
| Ulička | východ | – | → S1 | – | |

## Předměty

Ruda má 15 předmětů, Bára 2 (ikony 1–17, D52).

| # | Předmět | Kde vznikne | Kdy | Spotřebuje se | Ikona |
|---|---|---|---|---|---|
| 1 | Jmenovací dekret | Ú, škvíra pode dveřmi | úvod | ne (důkaz, kdo je Ruda); zůstane v kap. 1, kap. 2 ho uloží | ikony-1 #1 |
| 2 | Hrnek kávy | Ú, stůl | úvod | nikdy (nekonečný) | ikony-1 #2 |
| 3 | Propiska bez inkoustu | Ú, pode dveřmi s dekretem | úvod | kombinací s kávou | ikony-1 #3 |
| 4 | Kávové pero | propiska + káva | kdykoli | ne | ikony-1 #4 |
| 5 | Prof. Pembok | Ú, police | úvod | ne (nápověda) | ikony-1 #5 |
| 6 | Plakát Archy | S1, Pan Změna | cesta B k číslu | ne; zůstane v kap. 1 | ikony-1 #6 |
| 7 | Požadavek Pana Změny | S1, kávové pero na stánek | cesta B | ne; zůstane v kap. 1, kap. 3 čte jen `c1_zmena_dohoda` | ikony-1 #7 |
| 8 | Tlačítko „2“ | S3, krabice výtahu | po vstupu do archivu | ve výtahu | ikony-1 #8 |
| 9 | Původní zadání Archy | S3, kartotéka | po seřazení | v M01 (útržek cíle) | ikony-1 #9 |
| 10 | Karta poučení (Most 1974) | S3, Lumírova krabička Poučení | po výpůjčce kávovým perem | ne (replika do M03); zůstane v kap. 1, v kap. 4 připluje jako první lahev v M11 | ikony-2 #1 |
| 11 | Katastrální mapa | S3, mapník | po vstupu do archivu | ne (M02, babička); zůstane v kap. 1 | ikony-2 #2 |
| 12 | Razítková poduška | S6, babička | jen spojenec (R1.2) | při razítku | ikony-2 #3 |
| 13 | Podpis sponzora | S4, starosta | po M03 | v M01 | ikony-2 #4 |
| 14 | Charter | S5, M01 | po M02 | při razítku | ikony-2 #5 |
| 15 | Klíč od hangáru | S5, Předseda | konec | ne (kap. 2) | ikony-2 #6 |
| 16 | Metr (Bára) | Bářin inventář | úsek za Báru | ne | ikony-2 #7 |
| 17 | Seznam pasažérů (Bára) | S3, skrytá přihrádka | úsek za Báru | ne (kap. 4, D59) | ikony-2 #8 |

**Kontrola slepých uliček:** žádný předmět nejde ztratit, prodat ani dát pryč dřív, než je
potřeba. Pan Změna o předměty žádá, ale nikdy si žádný nevezme. Káva je nekonečná, propiska
zanikne jen v kávovém peru. Tlačítko „2“ zůstane ve výtahu natrvalo. Podpis sponzora a zadání
zůstávají v charteru.

## Matice předmětů

✔ = řešení, ★ = vlastní reakce (vtip), – = výchozí reakce (`obecne_pouzit_s`). Přepínat
předměty mezi sebou: propiska + káva ✔ (kávové pero), dekret + káva ★, plakát + dekret ★,
požadavek + Pembok ★, karta poučení + Pembok ★.

| Předmět ↓ / cíl → | Bára | Pan Změna / stánek | Vrátný | Lumír | Kartotéka / regál | Výtah | Starosta | Předseda | Razítko | Babička | Kocour | Framework |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Dekret | ★ (změří skvrnu) | ★ | ★ (luští dál) | ★ (založí ho) | – | – | ★ (nepozná vlastní podpis) | ★ | – | ★ | – | ★ |
| Hrnek kávy | ★ | ★ (nedám) | ★ (má termosku) | ★ (ne v archivu!) | – | – | ★ | ★ | ✔ (hnědé razítko) | ★ | ★ (kocour pohrdá) | ★ |
| Propiska | ★ | ★ (prázdná) | – | ★ | – | – | – | ★ | – | – | – | – |
| Kávové pero | ★ | ✔ (požadavek) | ★ (křížovka) | ✔ (výpůjčka karty) | – | – | ★ | ★ | ★ (pero není razítko) | – | – | ★ |
| Plakát | ★ (číslo sedí) | ★ | ★ | ✔ (číslo projektu) | – | – | ★ | – | – | – | – | – |
| Požadavek | ★ | ★ (hrdě ho pozná) | – | ★ | – | – | – | ★ | – | – | – | ★ |
| Tlačítko „2“ | – | – | ★ | – | – | ✔ | – | – | – | – | – | – |
| Původní zadání | ★ (pozná ho) | – | – | ★ | – | – | ✔ (replika M03) | ★ (zbledne) | – | – | – | – |
| Karta poučení | ★ | – | – | ★ | – | – | ✔ (replika M03) | – | – | ★ (rybáři) | – | – |
| Katastrální mapa | – | – | – | – | – | – | – | – | – | ✔ (téma pozemek) | – | – |
| Podpis sponzora | – | – | – | – | – | – | ★ | ★ | – | – | – | – |
| Charter | ★ | ★ | – | – | – | – | – | ✔ (razítko) | ✔ | – | – | ★ |
| Razítková poduška | – | – | – | – | – | – | – | ★ | ✔ (modré razítko) | – | – | – |

Cíl matice: každá kombinace, kterou hráči při playtestu prototypu (N8) zkusí víckrát,
dostane ★. Odhad: 45 vlastních reakcí.
