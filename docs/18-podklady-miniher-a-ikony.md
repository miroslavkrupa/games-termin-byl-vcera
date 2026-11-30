# Podklady miniher a ikony předmětů

> Malované podklady oken miniher a nové ikony předmětů pro kapitoly 1 a 2 (D104–D107, 2026-11-20 až 30).
> Autorovi se nelíbil společný papír na kartonu ve všech minihrách ani dosavadní ikony; vzorem
> byl malovaný [deník projektového manažera](00-rozhodnuti.md) (D93). Navazuje na
> [grafiku kapitoly 1](11-grafika-kapitoly-1.md) a [grafiku kapitoly 2](17-grafika-kapitoly-2.md).
> Stav: **ve hře, čeká na schválení autorem**

## Podklady miniher

Každá minihra má místo společného okna vlastní malovaný předmět, který říká, co hráč dělá:

| Minihra | Podklad | Lístky a pole |
|---|---|---|
| M01 Jeden papír o Arše (`papir`) | **listina**: pergamen s erbem Archy v levém horním rohu, razítkem a pečetí se stuhami; útržky leží pod ní | kolonky jsou **tečkované linky** jako v papírovém formuláři, útržek je na lince napsaný inkoustem; hlas čtenáře se píše přímo na listinu (prázdný není vidět); v zásobníku útržky s roztrhaným okrajem |
| Kartotéka (`razeni`) | **jeden velký šuplík** viděný zepředu a trochu shora | šest **barevných závěsných složek** (dva listy, háčky na kolejích) visí za sebou a vykukují jedna přes druhou, zadní je výš a užší; přední deska šuplíku je nakreslená přes ně. Klepnutí složku povytáhne a vedle šuplíku se položí její lístek; šipky na lístku ji posunou dozadu nebo dopředu |
| M03 Souboj argumenty (`souboj`) | titulní strana městských novin: nůžky s páskou, radnice pod kometou, mikrofon | – |
| M02 Kdo tu vlastně velí (`kdo_veli`) | **černá školní tabule** s křídami a houbou, vedle ní **Rudův zápisník** (desky a stránka z deníku projektového manažera) | kvadranty odděluje jen **kříž křídou** a mají pevnou velikost, takže tabule při rozmísťování neposkakuje; nadpis, osy i jména jsou psané křídou, vybrané jméno je žluté a zakroužkované. Zápisník leží zavřený a po výběru jména se otevře na stránce s poznámkami. Po dokončení Pembok vyloží kvadranty jeden po druhém, dál se jde klepnutím |
| M04 Jak sníst slona (`slon`) | deska: vlevo kámen, vpravo mlha; na předělu nahoře stojí malý slon (půl kamenný, půl mlžný), vlevo dole kolečko | – |
| Rozdělení Archy (`tabule`) | bílá tabule v dřevěném rámu s fixami a houbou | sloupce jsou oddělené jen čarou fixou, části Archy jsou **barevné lepicí lístky** |
| M07 Krabice od bot (`krabice`) | otevřená krabice shora, víko se štítkem boty, provázek, jízdenka | útržky leží přímo na dně krabice, bez rámečku |
| M06 Mapa do neznáma (`mapa`) | mapa na svitku: mraky mlhy, mosty, kompas, říční had | – |

Tlačítka („Zavřít“, „Hotovo“ a další) leží u všech miniher **pod podkladem, zarovnaná na střed**,
ne na něm. Lístky a texty nesmí přesahovat přes okraj podkladu ani přes rámeček pole.

**Jak to funguje**

1. Model nakreslí předmět na purpurovém pozadí (`tools/vzorky/zadani-minihry.json`, vzorky
   `podklad-<název>`): zepředu, bez perspektivy, s prázdným světlým vnitřkem a ozdobami jen při
   okrajích. Vzorem stylu je zápisník deníku a jedno pozadí.
2. `tools/grafika/podklady_miniher.py` ho vyřízne, zmenší na šířku okna a uloží do
   `hra/grafika/minihry/<název>.png`. Slon a mapa se stlačí asi o sedminu na výšku, aby jejich
   ozdobné pásy nezabraly tolik místa.
3. Hra ho používá jako texturu s pevným horním a dolním pásem (`Styl.podklad`, slovník
   `PODKLADY` v `hra/game/obrazovky/styl.gd`): obrázek je široký jako okno, takže se vodorovně
   neroztahuje, svisle se roztahuje jen prostý střed. `pasy` jsou výšky pásů s ozdobami, `obsah`
   odsazení textu a tlačítek.
4. Okna kapitoly 2 (`hra/game/kapitola2/okno.gd`) mají volby `podklad`, `nadpis_venku`
   (nadpis a návod světlým písmem nad podkladem), `navod_okraj`
   a `vyska_listku`; okna kapitoly 1 mají podklad zapojený každé zvlášť. Tlačítka jsou vždy pod podkladem na středu.
5. **Lístky podle minihry:** minihra při otevření nastaví `Styl.sada` a obyčejný „lístek“ se
   v ní kreslí jako kartotéční lístek, útržek nebo barevný lepicí lístek (`hra/grafika/gui/listek_<druh>.png`,
   list `prvky-miniher`, `podklady_miniher.py prvky`). Složka kartotéky je z listu
   `prvky-kartoteka`: záložka a tělo zvlášť, barvu dává hra odstínem. Tečkovaná linka listiny
   (`Styl.linka`), křídová čára a rámeček (`cara_krida.png`, `Styl.krida`) a lepicí lístek se
   nemalují, počítá je tentýž skript.

**Na co si dát pozor**

- Ozdobný pás nahoře bere výšku. Listina v01 měla erb přes čtvrtinu výšky a obsah se nevešel,
  v02 erb uprostřed nad nadpisem; **v03 má erb v levém horním rohu**, nadpis začíná hned nahoře
  a kolonky mají víc místa (připomínka autora).
- Slon v01 byl roztažený přes celou šířku („jezevčík“); v02 je malý kompaktní slon, který stojí
  nahoře na předělu obou půlek a do obsahu nezasahuje.
- Kartotéka v01 byla řada malých zásuvek s lístky na psací podložce, „Kdo tu velí“ korková
  nástěnka; po připomínkách autora je to jeden šuplík se složkami a černá tabule (D105).
- Čtvrté kolo (D107): šuplík je viděný zepředu a složky jsou celé a plastické (šuplík v02 shora
  působil ploše a složky v něm vypadaly oříznuté); kolonky listiny mají pevnou šířku, takže název
  kolonky při dlouhém útržku neuskočí; tabule má pevné kvadranty a zápisník vedle sebe.
- Třetí kolo (D106) už nestálo nic: kříž místo rámečků na tabuli, složky přes celý šuplík,
  whiteboard a krabice bez béžových polí a listina bez bílého štítku jsou jen změny v kódu.
- Všechna okna jsou vyzkoušená česky i anglicky na obrazovce 1536 × 1024. Anglické texty jsou
  delší: slon má proto nižší lístky a mapa menší dlaždice a písmo u mostů.
- Texty na podkladech nejsou, nadpis a návod kreslí hra (čeština i angličtina).

## Ikony předmětů

Všech 27 ikon (17 z kapitoly 1, 10 z kapitoly 2) je nově namalovaných ve stejném stylu jako
postavy a zápisník: tři listy po devíti (`tools/vzorky/zadani-ikony.json`, vzorky `ikony-a`,
`-b`, `-c`), rozřezání `tools/grafika/ikony_predmetu.py` do `hra/grafika/predmety/`
(128 × 128 jako dřív). Papír o Arše je listina s pečetí, krabice od bot a plán cesty odpovídají
podkladům svých miniher. Obálka „Na nepředvídané“ má místo nápisu deštník, list kalendáře kometu.
Složka `hra/grafika/skici/` se zástupnými obrázky je prázdná a zrušená.

## Útrata

| Co | Obrázků | Cena |
|---|---|---|
| Podklady miniher, první kolo (listina na dva pokusy) | 9 | 0,60 USD |
| Lístky miniher | 1 | 0,07 USD |
| Ikony předmětů | 3 listy | 0,21 USD |
| Druhé kolo po připomínkách: listina s erbem v rohu, slon, černá tabule, šuplík, složka | 5 | 0,33 USD |
| Čtvrté kolo: šuplík zepředu a plastická složka | 2 | 0,13 USD |
| **Celkem** | 20 | **1,34 USD** |

Spolu s grafikou kapitoly 2 (1,78 USD) a novou Bářinou chůzí (0,09 USD, D107) je z odsouhlasených
5 USD utraceno **3,21 USD**.
