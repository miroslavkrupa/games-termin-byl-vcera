"""Rozvržené skici (předlohy) pro malovaná pozadí kapitoly 2: co kde ve scéně je.

Model (gpt-image-2) dostane skicu jako první obrázek a dvě hotová pozadí jako vzor stylu; ze
skici má vzít jen rozmístění (docs/11-grafika-kapitoly-1.md, krok 5). Skica je proto bez nápisů
a věci jsou nakreslené jako poznatelné tvary. Rozmístění odpovídá aktivním místům ve hře
(tools/grafika/skici_kap2.py): obrázek 2224 × 1024, prostřední pás 3:2 je x 344–1880 (staveniště 3072 × 1024, posuvné).

Spuštění (potřebuje Pillow):  venv/bin/python tools/grafika/predlohy_kap2.py hospoda
Výstup: tools/vzorky/predlohy/<scéna>_predloha.png
"""
import pathlib
import sys

from PIL import Image, ImageDraw

KOREN = pathlib.Path(__file__).resolve().parents[2]
VEN = KOREN / "tools" / "vzorky" / "predlohy"
OBRYS = "#4a2e14"
ZED = "#e2c27a"
PAS = "#7fa39a"
PODLAHA = "#a8784a"
DREVO = "#8a5a30"
TMAVE = "#5a3a1e"
TABULE = "#3f6f5f"
PAPIR = "#f3e6c8"
REZ = "#c9743a"
ZLUTA = "#e6b32a"
OX = 344  # posun: souřadnice místnosti → obrázek


def hospoda():
    img = Image.new("RGB", (2224, 1024), ZED)
    d = ImageDraw.Draw(img)
    r = lambda x, y, s, v, barva, sirka=6: d.rectangle([x, y, x + s, y + v], fill=barva, outline=OBRYS, width=sirka)
    # zeď s natřeným pásem, podlaha z prken
    d.rectangle([0, 430, 2224, 700], fill=PAS)
    d.line([0, 430, 2224, 430], fill=OBRYS, width=4)
    d.rectangle([0, 700, 2224, 1024], fill=PODLAHA)
    d.line([0, 700, 2224, 700], fill=OBRYS, width=8)
    for y in (790, 890):
        d.line([0, y, 2224, y], fill="#8a6038", width=3)
    for x in range(-200, 2500, 260):
        d.line([x + 110, 700, x, 1024], fill="#8a6038", width=3)
    # dveře ven (vlevo), s okénkem
    r(OX + 10, 290, 110, 410, REZ, 8)
    r(OX + 35, 320, 60, 90, "#a9cfd0", 5)
    d.ellipse([OX + 95, 500, OX + 113, 518], fill=ZLUTA, outline=OBRYS, width=3)
    # tabule „Odhad dne“: dvě čárky křídou, na liště křída
    r(OX + 160, 170, 210, 220, DREVO, 8)
    r(OX + 175, 185, 180, 180, TABULE, 4)
    for x in (OX + 240, OX + 275):
        d.line([x, 230, x - 8, 320], fill=PAPIR, width=10)
    r(OX + 160, 390, 210, 14, DREVO, 4)
    r(OX + 280, 380, 44, 12, PAPIR, 3)
    # sázková tabule: řádky, každý končí dvěma čárkami a je přeškrtnutý
    r(OX + 400, 150, 260, 240, DREVO, 8)
    r(OX + 415, 165, 230, 210, TABULE, 4)
    for i in range(5):
        y = 190 + i * 36
        d.line([OX + 430, y, OX + 560, y], fill=PAPIR, width=5)
        d.line([OX + 590, y - 10, OX + 588, y + 10], fill=PAPIR, width=5)
        d.line([OX + 610, y - 10, OX + 608, y + 10], fill=PAPIR, width=5)
        d.line([OX + 425, y + 8, OX + 630, y - 8], fill=REZ, width=3)
    # inzerát s kočkou
    r(OX + 690, 230, 90, 110, PAPIR, 4)
    d.ellipse([OX + 715, 262, OX + 755, 302], fill=REZ, outline=OBRYS, width=3)
    d.polygon([(OX + 717, 270), (OX + 722, 250), (OX + 733, 264)], fill=REZ, outline=OBRYS)
    d.polygon([(OX + 753, 270), (OX + 748, 250), (OX + 737, 264)], fill=REZ, outline=OBRYS)
    d.ellipse([OX + 730, 222, OX + 742, 234], fill=REZ, outline=OBRYS, width=2)
    # viklavý stůl s podloženou nohou
    d.polygon([(OX + 640, 600), (OX + 812, 588), (OX + 818, 612), (OX + 646, 624)], fill=DREVO, outline=OBRYS)
    for x in (OX + 662, OX + 790):
        d.polygon([(x, 618), (x + 16, 618), (x + 10, 712), (x - 6, 712)], fill=TMAVE, outline=OBRYS)
    r(OX + 778, 706, 34, 8, PAPIR, 2)
    # výčep: pult, pípa, sloupek tácků, nad ním cedulka s přeškrtnutým podnosem
    r(OX + 830, 500, 300, 200, DREVO, 8)
    r(OX + 820, 478, 320, 30, TMAVE, 6)
    r(OX + 880, 400, 24, 80, ZLUTA, 4)
    d.line([OX + 892, 400, OX + 930, 380], fill=OBRYS, width=8)
    for i in range(6):
        d.ellipse([OX + 1010, 462 - i * 8, OX + 1070, 480 - i * 8], fill=PAPIR, outline=OBRYS, width=3)
    d.line([OX + 900, 180, OX + 900, 250], fill=OBRYS, width=4)
    d.line([OX + 1060, 180, OX + 1060, 250], fill=OBRYS, width=4)
    r(OX + 870, 250, 220, 90, PAPIR, 6)
    d.ellipse([OX + 940, 272, OX + 1020, 318], fill="#c8c8c0", outline=OBRYS, width=4)
    d.line([OX + 930, 325, OX + 1030, 265], fill=REZ, width=8)
    # police s lahvemi limonády za výčepem
    r(OX + 850, 360, 20, 20, ZLUTA, 3)
    # hrací automat
    d.rounded_rectangle([OX + 1150, 300, OX + 1260, 700], radius=50, fill=REZ, outline=OBRYS, width=8)
    d.rounded_rectangle([OX + 1170, 330, OX + 1240, 430], radius=30, fill=ZLUTA, outline=OBRYS, width=5)
    r(OX + 1172, 470, 66, 90, TMAVE, 4)
    # hasicí přístroj na zdi
    d.rounded_rectangle([OX + 1288, 400, OX + 1334, 530], radius=16, fill="#b3402c", outline=OBRYS, width=6)
    r(OX + 1300, 380, 22, 24, TMAVE, 3)
    d.line([OX + 1322, 392, OX + 1350, 420], fill=OBRYS, width=6)
    # okno a pod ním lavice
    r(OX + 1370, 200, 150, 250, "#a9cfd0", 8)
    d.line([OX + 1445, 200, OX + 1445, 450], fill=OBRYS, width=6)
    d.line([OX + 1370, 325, OX + 1520, 325], fill=OBRYS, width=6)
    r(OX + 1350, 600, 186, 30, DREVO, 6)
    r(OX + 1350, 500, 186, 100, TMAVE, 6)
    for x in (OX + 1362, OX + 1510):
        r(x, 630, 16, 72, TMAVE, 4)
    # lampy
    for x in (OX + 300, OX + 760, OX + 1300):
        d.line([x, 0, x, 70], fill=OBRYS, width=4)
        d.polygon([(x - 50, 110), (x + 50, 110), (x + 24, 70), (x - 24, 70)], fill=ZLUTA, outline=OBRYS)
    # okraje mimo prostřední pás: věšák a květina
    d.line([150, 300, 150, 700], fill=OBRYS, width=12)
    d.line([110, 330, 190, 330], fill=OBRYS, width=8)
    r(2030, 590, 90, 110, REZ, 6)
    d.ellipse([2010, 470, 2140, 600], fill="#6f8a4a", outline=OBRYS, width=5)
    img.save(VEN / "hospoda_predloha.png")
    print("uloženo", VEN / "hospoda_predloha.png")


def hangar():
    """Hangár s Archou: zleva boční dveře, zadní vrata do mlhy, výkresy, Archa (příď s kokpitem
    vlevo, motory vpravo, žebřík, pod trupem kabely), holá zeď pro Rudův Gantt, kalendář, stůl,
    tabule s magnety a vpravo brána ven."""
    PLECH = "#9aa39c"
    img = Image.new("RGB", (2224, 1024), PLECH)
    d = ImageDraw.Draw(img)
    r = lambda x, y, s, v, barva, sirka=6: d.rectangle([x, y, x + s, y + v], fill=barva, outline=OBRYS, width=sirka)
    # vlnitý plech stěny, betonová podlaha
    for x in range(0, 2224, 60):
        d.line([x, 0, x, 740], fill="#868f88", width=3)
    d.rectangle([0, 740, 2224, 1024], fill="#8f8674")
    d.line([0, 740, 2224, 740], fill=OBRYS, width=8)
    for y in (820, 910):
        d.line([0, y, 2224, y], fill="#7c7464", width=3)
    for x in range(-200, 2500, 300):
        d.line([x + 120, 740, x, 1024], fill="#7c7464", width=3)
    # boční dveře (Bářin kout)
    r(OX + 10, 400, 110, 340, DREVO, 8)
    d.ellipse([OX + 96, 560, OX + 112, 576], fill=ZLUTA, outline=OBRYS, width=3)
    # zadní vrata pootevřená do mlhy
    r(OX + 140, 290, 200, 450, "#e8ece6", 8)
    r(OX + 140, 290, 80, 450, "#6f7a78", 8)
    # výkresy z roku 1994
    r(OX + 345, 130, 80, 110, "#9cc4d8", 4)
    r(OX + 350, 250, 76, 100, "#9cc4d8", 4)
    for y in (160, 190, 280, 310):
        d.line([OX + 357, y, OX + 415, y], fill=PAPIR, width=3)
    # Archa: trup lodi na kozách, kokpit na přídi vlevo, motory na zádi vpravo
    trup = [(OX + 430, 420), (OX + 520, 330), (OX + 940, 330), (OX + 940, 600), (OX + 850, 690), (OX + 540, 690)]
    d.polygon(trup, fill=REZ, outline=OBRYS)
    d.line(trup + [trup[0]], fill=OBRYS, width=8)
    d.pieslice([OX + 450, 250, OX + 610, 410], 180, 360, fill="#a9cfd0", outline=OBRYS, width=6)
    d.ellipse([OX + 500, 300, OX + 548, 348], fill=TMAVE, outline=OBRYS, width=4)
    for x in (OX + 640, OX + 715, OX + 850):
        d.ellipse([x, 440, x + 50, 490], fill="#a9cfd0", outline=OBRYS, width=5)
    for y in (350, 470):
        d.rounded_rectangle([OX + 890, y, OX + 1000, y + 90], radius=30, fill="#7a7a78", outline=OBRYS, width=6)
        d.polygon([(OX + 1000, y + 10), (OX + 1028, y - 5), (OX + 1028, y + 95), (OX + 1000, y + 80)], fill=TMAVE, outline=OBRYS)
    for x in (OX + 560, OX + 800):
        d.polygon([(x, 690), (x + 40, 690), (x + 60, 740), (x - 20, 740)], fill=DREVO, outline=OBRYS)
    # žebřík k trupu
    for x in (OX + 765, OX + 815):
        d.line([x, 400, x - 15, 742], fill=ZLUTA, width=9)
    for y in range(430, 740, 44):
        d.line([OX + 760, y, OX + 812, y], fill=ZLUTA, width=7)
    # okousané kabely pod trupem
    for x in (OX + 600, OX + 660, OX + 720):
        d.line([x, 690, x + 10, 720, x - 12, 748], fill=TMAVE, width=7)
    # kalendář (holá zeď nad ním je místo pro Rudův Gantt)
    r(OX + 1075, 320, 80, 120, PAPIR, 5)
    r(OX + 1075, 320, 80, 26, "#b3402c", 5)
    # stůl
    r(OX + 1040, 620, 180, 24, DREVO, 6)
    for x in (OX + 1052, OX + 1192):
        r(x, 644, 16, 100, TMAVE, 4)
    # tabule s magnety: dva sloupce, všech osm magnetů vlevo
    r(OX + 1235, 160, 190, 290, DREVO, 8)
    r(OX + 1248, 173, 164, 264, PAPIR, 4)
    d.line([OX + 1330, 173, OX + 1330, 437], fill=OBRYS, width=5)
    barvy = [REZ, ZLUTA, "#3f7d76", "#b3402c", REZ, ZLUTA, "#3f7d76", "#b3402c"]
    for i, barva in enumerate(barvy):
        r(OX + 1258 + (i % 2) * 34, 215 + (i // 2) * 52, 28, 38, barva, 3)
    # brána ven vpravo (pokračuje za prostřední pás)
    r(OX + 1445, 330, 320, 412, "#6f7a78", 10)
    r(OX + 1445, 330, 140, 412, "#c8b48a", 10)
    # střešní okna a trámy
    for x in (500, 1100, 1700):
        d.polygon([(x, 0), (x + 200, 0), (x + 170, 60), (x + 30, 60)], fill="#dfe6da", outline=OBRYS)
    img.save(VEN / "hangar_predloha.png")
    print("uloženo", VEN / "hangar_predloha.png")


def staveniste():
    """Staveniště rampy, jeden obraz 3072 × 1024 (místnost x = obrázek x − 768): zleva hangár
    se zavřenou bránou, rampa stoupající doprava a končící ve vzduchu, jeřáb s kabinou u země,
    naviják, domíchávač, sklad s dveřmi, babiččin plot s oknem chaloupky a ulička na náměstí."""
    NEBE, HLINA, BETON, PLECH = "#5fb3bd", "#d9b06a", "#b9b2a0", "#8f9a98"
    img = Image.new("RGB", (3072, 1024), NEBE)
    d = ImageDraw.Draw(img)
    r = lambda x, y, s, v, barva, sirka=6: d.rectangle([x, y, x + s, y + v], fill=barva, outline=OBRYS, width=sirka)
    # mraky a vzdálené domy
    for x, y in ((250, 150), (1050, 520), (1650, 330), (2500, 180), (2950, 120)):
        d.ellipse([x - 170, y - 70, x + 170, y + 70], fill="#f2c94c")
    for x in (760, 1000, 1480, 2060):
        r(x, 560, 150, 210, "#d9a45a", 4)
        d.polygon([(x - 12, 560), (x + 75, 500), (x + 162, 560)], fill="#c9502e", outline=OBRYS)
    # rampa: stoupá zleva doprava, konec trčí do vzduchu; pilíř a lešení
    r(830, 300, 130, 470, BETON, 8)
    d.polygon([(600, 330), (2300, 50), (2300, 160), (600, 440)], fill=BETON, outline=OBRYS)
    d.line([(600, 330), (2300, 50), (2300, 160), (600, 440), (600, 330)], fill=OBRYS, width=8)
    for x in (2300, 2320, 2340):
        d.line([x - 10, 75 + (x - 2300), x + 60, 55 + (x - 2300) * 2], fill=TMAVE, width=5)
    for x in (2140, 2240):
        d.line([x, 150, x, 560], fill=ZLUTA, width=10)
    for y in (240, 340, 440):
        d.line([2130, y, 2250, y], fill=ZLUTA, width=8)
    # zem
    d.rectangle([0, 770, 3072, 1024], fill=HLINA)
    d.line([0, 770, 3072, 770], fill=OBRYS, width=8)
    # hangár vlevo se zavřenou posuvnou bránou a prázdnou cedulí
    r(-10, 130, 700, 640, PLECH, 8)
    for x in range(20, 690, 55):
        d.line([x, 140, x, 765], fill="#7c8785", width=3)
    d.polygon([(-10, 130), (340, 40), (690, 130)], fill="#7f8a8c", outline=OBRYS)
    r(140, 300, 420, 470, "#6f7a78", 10)
    d.line([350, 300, 350, 770], fill=OBRYS, width=8)
    r(290, 380, 120, 70, PAPIR, 5)
    d.ellipse([325, 392, 375, 438], outline="#b3402c", width=7)
    d.line([333, 432, 367, 398], fill="#b3402c", width=7)
    # jeřáb: kabina u země, věž nahoru přes okraj, betonový základ
    r(1140, 700, 300, 70, BETON, 6)
    for x in (1240, 1330):
        d.line([x, 0, x, 480], fill=ZLUTA, width=12)
    for y in range(20, 480, 80):
        d.line([1240, y, 1330, y + 80], fill=ZLUTA, width=7)
        d.line([1330, y, 1240, y + 80], fill=ZLUTA, width=7)
    r(1170, 470, 240, 232, ZLUTA, 8)
    r(1190, 495, 110, 90, "#a9cfd0", 5)
    r(1320, 500, 70, 190, "#c99a22", 5)
    r(1326, 560, 44, 30, PAPIR, 3)
    # naviják s prasklým lanem a cedulkou
    r(1460, 690, 130, 80, TMAVE, 6)
    d.ellipse([1470, 610, 1580, 720], fill=REZ, outline=OBRYS, width=7)
    d.ellipse([1508, 648, 1542, 682], fill=TMAVE, outline=OBRYS, width=4)
    d.line([1525, 610, 1500, 560, 1540, 540, 1520, 500], fill=TMAVE, width=7)
    r(1550, 560, 46, 34, PAPIR, 3)
    # domíchávač: krátký náklaďák s bubnem
    r(1680, 560, 110, 170, REZ, 8)
    r(1695, 580, 70, 60, "#a9cfd0", 5)
    r(1680, 690, 380, 40, TMAVE, 6)
    d.ellipse([1790, 470, 2060, 700], fill="#3f7d76", outline=OBRYS, width=8)
    d.line([1830, 520, 2020, 650], fill=PAPIR, width=8)
    d.line([1800, 590, 1960, 690], fill=PAPIR, width=8)
    for x in (1730, 1960):
        d.ellipse([x - 42, 690, x + 42, 774], fill="#3a3a38", outline=OBRYS, width=6)
    # sklad s dveřmi
    r(2120, 400, 300, 370, DREVO, 8)
    d.polygon([(2100, 400), (2270, 330), (2440, 400)], fill="#c9502e", outline=OBRYS)
    r(2200, 460, 140, 310, TMAVE, 8)
    d.ellipse([2212, 600, 2230, 618], fill=ZLUTA, outline=OBRYS, width=3)
    r(2290, 590, 40, 40, ZLUTA, 4)
    # babiččin dvorek: šňůra na prádlo, roh chaloupky s oknem, laťkový plot
    d.rectangle([2440, 640, 2910, 770], fill="#7fa04a")
    d.line([2470, 480, 2470, 700], fill=DREVO, width=10)
    d.line([2630, 480, 2630, 700], fill=DREVO, width=10)
    d.line([2470, 500, 2630, 500], fill=OBRYS, width=3)
    r(2650, 330, 260, 330, "#e9c860", 8)
    d.polygon([(2630, 330), (2780, 220), (2930, 330)], fill="#c9502e", outline=OBRYS)
    r(2710, 400, 130, 130, "#5a4a3a", 6)
    d.line([2775, 400, 2775, 530], fill=OBRYS, width=5)
    r(2690, 400, 24, 130, "#3f7d76", 4)
    r(2836, 400, 24, 130, "#3f7d76", 4)
    for x in range(2440, 2910, 34):
        d.polygon([(x, 770), (x, 622), (x + 12, 606), (x + 24, 622), (x + 24, 770)], fill=PAPIR, outline=OBRYS)
    d.line([2440, 660, 2910, 660], fill=OBRYS, width=4)
    # ulička na náměstí
    r(2940, 300, 140, 470, "#d9a45a", 8)
    d.polygon([(2915, 770), (2945, 480), (3010, 480), (3072, 770)], fill="#bfae8e", outline=OBRYS)
    r(2945, 380, 65, 100, "#e2c27a", 4)
    img.save(VEN / "staveniste_predloha.png")
    print("uloženo", VEN / "staveniste_predloha.png")


def mlzna_plan():
    """Mlžná pláň (2224 × 1024, místnost x = obrázek x − 344): vlevo zadní stěna hangáru
    s pootevřenými vraty, rozcestník s prázdnými tabulkami, velký plochý kámen, jinak jen mlha."""
    MLHA, TRAVA, PLECH = "#eef0ea", "#8fa45a", "#8f9a98"
    img = Image.new("RGB", (2224, 1024), MLHA)
    d = ImageDraw.Draw(img)
    r = lambda x, y, s, v, barva, sirka=6: d.rectangle([x, y, x + s, y + v], fill=barva, outline=OBRYS, width=sirka)
    # mlha: jen pár světlých chuchvalců, žádný obzor
    for x, y in ((900, 300), (1400, 180), (1900, 380), (1200, 520), (1700, 600)):
        d.ellipse([x - 260, y - 90, x + 260, y + 90], fill="#f8f9f5")
    # tráva: vpředu sytá, dozadu a doprava se ztrácí v mlze
    d.rectangle([0, 780, 2224, 1024], fill=TRAVA)
    d.polygon([(0, 780), (1250, 780), (2224, 860), (2224, 780)], fill="#c9d2b4")
    d.line([0, 780, 1100, 780], fill=OBRYS, width=6)
    # vyšlapaná pěšina od vrat do mlhy
    d.polygon([(470, 800), (560, 800), (1500, 700), (1480, 680)], fill="#c8b48a")
    # zadní stěna hangáru (vlevo, přes okraj) s posuvnými vraty pootevřenými dovnitř do tmy
    r(-10, 120, 560, 660, PLECH, 8)
    for x in range(20, 550, 55):
        d.line([x, 130, x, 775], fill="#7c8785", width=3)
    r(344, 330, 170, 450, "#3a3632", 8)
    r(300, 330, 90, 450, "#6f7a78", 8)
    # rozcestník: kůl a tři prázdné tabulky bez šipek
    d.line([OX + 355, 380, OX + 355, 790], fill=DREVO, width=16)
    r(OX + 300, 390, 120, 44, PAPIR, 5)
    r(OX + 290, 450, 110, 40, PAPIR, 5)
    r(OX + 320, 506, 100, 40, PAPIR, 5)
    # velký plochý kámen (místo na mapu)
    d.polygon([(OX + 640, 800), (OX + 660, 690), (OX + 720, 640), (OX + 860, 632), (OX + 915, 690), (OX + 925, 800)],
              fill="#b9b2a0", outline=OBRYS)
    d.line([(OX + 640, 800), (OX + 660, 690), (OX + 720, 640), (OX + 860, 632), (OX + 915, 690), (OX + 925, 800)],
           fill=OBRYS, width=8)
    d.line([OX + 665, 690, OX + 910, 690], fill=OBRYS, width=4)
    # trsy trávy mizející v mlze
    for x, y in ((1450, 770), (1650, 740), (1850, 760), (2050, 730)):
        d.polygon([(x, y), (x + 14, y - 40), (x + 28, y), (x + 40, y - 30), (x + 52, y)], fill="#b4c09a")
    img.save(VEN / "mlzna_plan_predloha.png")
    print("uloženo", VEN / "mlzna_plan_predloha.png")


if __name__ == "__main__":
    {"hospoda": hospoda, "hangar": hangar, "staveniste": staveniste, "mlzna_plan": mlzna_plan}[sys.argv[1] if len(sys.argv) > 1 else "hospoda"]()
