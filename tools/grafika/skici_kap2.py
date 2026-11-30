"""Zástupná grafika a založení objektů kapitoly 2 (D87, plán docs/16-plan-kapitoly-2.md).

Jeden zdroj rozvržení pro čtyři nové místnosti (Staveniště, Hangár, Hospoda, Mlžná pláň), nová
aktivní místa na náměstí, nové postavy a předměty:
  - `obrazky`: nakreslí zástupná pozadí, kulisy, postavy a ikony do hra/grafika/skici/
    (ploché tvary v paletě stylové bible s popisky, ať je ve scéně poznat, co je co),
  - `zaloz`: založí objekty Popochiu nástrojem `godot --headless --path hra -- vytvor …`
    (jen ty, které ještě nejsou) a doplní jim popisek, východ, obrázek a společný skript,
  - `rozmisti`: u existujících místností přepíše obrysy míst, body docházení, pochozí plochu
    a pozadí podle rozvržení tady. Místnost s malovaným pozadím má klíč "pozadi" a místa
    posazená podle malby; její skica se už nekreslí.

Spuštění z kořene repozitáře (potřebuje Pillow: python3 -m venv venv && venv/bin/pip install pillow):
  venv/bin/python tools/grafika/skici_kap2.py obrazky
  venv/bin/python tools/grafika/skici_kap2.py zaloz
Po obou krocích: godot --headless --path hra --import

Souřadnice jsou souřadnice místnosti: prostřední pás 3:2 je x 0–1536, pozadí na jednu obrazovku
(2218 px) sahá od -341 do 1877, posuvné staveniště (3072 px) od -768 do 2304. Místnosti už mají
malovaná pozadí (klíč "pozadi"), malované kulisy (kulisy_kap2.json) a postavy (postavy_kap2.py);
zástupné skici se kreslí jen pro to, co malované ještě není (ikony předmětů).
"""
import json
import pathlib
import re
import subprocess
import sys

KOREN = pathlib.Path(__file__).resolve().parents[2]
HRA = KOREN / "hra"
SKICI = HRA / "grafika" / "skici"
PISMO = HRA / "grafika" / "pisma" / "PatrickHand-Regular.ttf"
# Malované kulisy (tools/grafika/kulisy_kap2.py): {Mistnost: {Kulisa: [x, y středu v místnosti]}};
# obrázek je hra/grafika/mistnosti/<mistnost>_<kulisa>.png a zástupná skica se už nekreslí
_MALOVANE = pathlib.Path(__file__).with_name("kulisy_kap2.json")
MALOVANE = json.loads(_MALOVANE.read_text()) if _MALOVANE.exists() else {}

# Paleta stylové bible (styl.gd)
PAPIR = "#f3e4c2"
LISTEK = "#fbf3dc"
POLE = "#eddcb4"
OBRYS = "#4a2e14"
PETROLEJ = "#3f7d76"
REZ = "#c9743a"
ZLUTA = "#e9b52a"
NEBE = "#a9cfd0"
ZED = "#d9c59a"
PODLAHA = "#b79a6a"
MLHA = "#e6e9e4"
KAMEN = "#9c978c"
TRAVA = "#8fa56a"
TMA = "#3a2614"

# --- Místnosti ------------------------------------------------------------------------------
# misto: (Nazev, x, y, š, v, klíč popisku, (kam dojít), východ?, popisek skici, barva)
# kulisa: (Nazev, x, y, š, v, popisek skici, barva)  – samostatný obrázek, hra ho ukazuje podle stavu
MISTNOSTI = {
    "Staveniste": {
        # Malované pozadí (k2-staveniste_v01): jeden obraz 3072 × 1024, místa jsou podle malby.
        # Místnost je široká jako pozadí (dvě obrazovky) a posouvá se: místnost x = obrázek x − 768.
        "pozadi": "res://grafika/mistnosti/staveniste.png", "sirka_mistnosti": 3072,
        "sirka": 3072, "nebe": NEBE, "zem": "#c8b48a", "zem_y": 840,
        "pochozi": "-690,868 2250,868 2250,1010 -690,1010",
        "hloubka": ("-768,640 2304,640 2304,1024 -768,1024", 0.26, 0.4),
        "kresba": [],
        "mista": [
            ("Rampa", 532, 80, 990, 290, "ch2_hs_rampa", (900, 900), False, "Rampa z roku 1994 (končí ve vzduchu)", KAMEN),
            ("Brana", -568, 410, 400, 415, "ch2_hs_brana", (-368, 880), False, "Brána hangáru", "#7f8a8c"),
            ("Slon", -425, 425, 270, 405, "ch2_hs_slon", (-300, 884), False, None, None),
            ("Jerab", 320, 445, 252, 345, "ch2_hs_jerab", (540, 884), False, "Jeřáb", ZLUTA),
            ("Lano", 612, 525, 150, 315, "ch2_hs_lano", (690, 884), False, "Naviják", REZ),
            ("Domichavac", 784, 575, 385, 285, "ch2_hs_domichavac", (975, 886), False, "Domíchávač", PETROLEJ),
            ("DvereSkladu", 1294, 600, 135, 250, "ch2_hs_dvere_skladu", (1360, 880), False, "Dveře skladu", "#7a5a3a"),
            ("Plot", 1542, 705, 527, 135, "ch2_hs_plot", (1800, 884), False, "Babiččin plot", "#a9825a"),
            ("Ulicka", 2074, 600, 190, 260, "ch2_hs_ulicka_namesti", (2170, 886), True, "Ulička\nna náměstí", TMA),
        ],
        # Šikmá rampa a jeřáb (kabina, základ a kus věže pod rampou) mají obrys podle malby
        "obrysy": {
            "Rampa": [(-43, 355), (1487, 75), (1527, 200), (704, 385), (-43, 530)],
            "Jerab": [(392, 440), (517, 440), (517, 548), (572, 548), (572, 785), (597, 785), (597, 840),
                      (282, 840), (282, 785), (320, 785), (320, 548), (392, 548)],
        },
        "kulisy": [
            ("SlonVBrane", -520, 470, 290, 355, "SLON\n(rozdělaná práce)", "#b9b2a4"),
            ("BranaOtevrena", -565, 415, 395, 410, "Otevřená brána", TMA),
            ("Buchta", 1804, 672, 70, 40, "Buchta", ZLUTA),
            ("BabickaMava", 1905, 478, 92, 124, "Babička\nmává", REZ),
            ("Zaclona", 1905, 478, 92, 124, "Záclona", POLE),
            ("Pradlo", 1598, 588, 180, 110, "Prádlo", LISTEK),
            ("LanoNove", 640, 520, 110, 110, "Nové lano", PETROLEJ),
            ("Beton", 1290, 62, 230, 50, "První beton", KAMEN),
        ],
    },
    "Hangar": {
        # Malované pozadí (k2-hangar_v01); místa jsou podle malby. Místnost je široká jako pozadí
        # a posouvá se (boční dveře a brána ven leží mimo prostřední pás 3:2).
        "pozadi": "res://grafika/mistnosti/hangar.png", "sirka_mistnosti": 2218,
        "sirka": 2218, "nebe": "#8f9a98", "zem": "#8d8676", "zem_y": 730,
        "pochozi": "-200,785 1720,785 1720,1010 -200,1010",
        "hloubka": ("-341,640 1877,640 1877,1024 -341,1024", 0.26, 0.4),
        "kresba": [],
        "mista": [
            ("Archa", 416, 335, 665, 365, "ch2_hs_archa", (700, 810), False, "ARCHA (vrak)", REZ),
            ("Kokpit", 451, 238, 210, 112, "ch2_hs_kokpit", (520, 805), False, "Kokpit", PETROLEJ),
            ("Zebrik", 764, 400, 94, 360, "ch2_hs_zebrik", (790, 805), False, "Žebřík", ZLUTA),
            ("Kabely", 581, 690, 180, 72, "ch2_hs_kabely", (660, 810), False, "Okousané kabely", TMA),
            ("Dilna", -94, 432, 100, 296, "ch2_hs_dilna", (-40, 795), False, "Boční\ndveře", "#7a5a3a"),
            ("ZadniVrata", 150, 270, 150, 460, "ch2_hs_zadni_vrata", (230, 795), True, "Zadní vrata\n(mlha)", MLHA),
            ("Vykresy", 326, 200, 110, 300, "ch2_hs_vykresy", (390, 800), False, "Výkresy\n1994", LISTEK),
            ("Gantt", 990, 190, 250, 155, "ch2_hs_gantt", (1100, 800), False, None, None),
            ("Kalendar", 1116, 357, 80, 118, "ch2_hs_kalendar", (1150, 800), False, "Kalendář", LISTEK),
            ("Stul", 1081, 615, 313, 140, "ch2_hs_stul", (1240, 810), False, "Stůl", "#7a5a3a"),
            ("Tabule", 1258, 280, 160, 240, "ch2_hs_tabule", (1330, 800), False, "Tabule s magnety", PETROLEJ),
            ("Cil", 1258, 205, 160, 65, "ch2_hs_cil", (1330, 800), False, None, None),
            ("Brana", 1560, 280, 160, 460, "ch2_hs_brana_ven", (1640, 800), True, "Brána\nven", TMA),
        ],
        "kulisy": [
            ("GanttNaStene", 990, 190, 250, 155, "Rudův Gantt\n(214 řádků)", LISTEK),
            ("CilNadTabuli", 1258, 205, 160, 65, "Odvézt všechny", LISTEK),
            ("MlznaPulka", 950, 610, 120, 150, "Zbytek\nmlžné půlky", MLHA),
            ("KrabiceVKokpitu", 583, 298, 56, 40, "Krabice", "#a9825a"),
            ("KrabiceNaTabuli", 1258, 280, 160, 240, "Frameworkova\nkrabice", "#a9825a"),
        ],
    },
    "Hospoda": {
        # Malované pozadí (k2-hospoda_v01, tools/vzorky/zadani-kap2.json); místa jsou podle malby
        "pozadi": "res://grafika/mistnosti/hospoda.png",
        "sirka": 2218, "nebe": "#c9a97a", "zem": "#8a6a44", "zem_y": 740,
        "pochozi": "150,775 1520,775 1520,1010 40,1010 40,800",
        "hloubka": ("-341,640 1877,640 1877,1024 -341,1024", 0.26, 0.4),
        "kresba": [],
        "mista": [
            ("Dvere", -20, 310, 152, 425, "ch2_hs_dvere_hospody", (165, 800), True, "Dveře\nna náměstí", TMA),
            ("TabuleOdhad", 176, 200, 210, 240, "ch2_hs_tabule_odhad", (290, 790), False, "Odhad dne", PETROLEJ),
            ("Sazky", 411, 175, 250, 265, "ch2_hs_sazky", (540, 790), False, "Sázková tabule", PETROLEJ),
            ("Inzerat", 696, 250, 86, 120, "ch2_hs_inzerat", (690, 790), False, "Inzerát", LISTEK),
            ("ViklavyStul", 596, 615, 176, 150, "ch2_hs_viklavy_stul", (680, 800), False, "Viklavý stůl", "#7a5a3a"),
            ("Vycep", 761, 330, 375, 435, "ch2_hs_vycep", (950, 800), False, "Výčep s tácky", REZ),
            ("Automat", 1124, 288, 145, 460, "ch2_hs_automat", (1195, 800), False, "Hrací automat", ZLUTA),
            ("Hasicak", 1281, 385, 72, 185, "ch2_hs_hasicak", (1315, 800), False, "Hasičák", "#b3402c"),
            ("Lavice", 1349, 520, 286, 232, "ch2_hs_lavice", (1440, 800), False, "Lavice u okna", "#7a5a3a"),
        ],
        "kulisy": [],
    },
    "MlznaPlan": {
        # Malované pozadí (k2-mlzna-plan_v01); místa jsou podle malby
        "pozadi": "res://grafika/mistnosti/mlzna_plan.png",
        "sirka": 2218, "nebe": MLHA, "zem": TRAVA, "zem_y": 760,
        "pochozi": "-60,812 1520,812 1520,1010 -60,1010",
        "hloubka": ("-341,640 1877,640 1877,1024 -341,1024", 0.26, 0.4),
        "kresba": [],
        "mista": [
            ("Mlha", 470, 60, 1066, 550, "ch2_hs_mlha", (1230, 835), False, "MLHA", "#f2f4f0"),
            ("ZadniVrata", -40, 170, 215, 580, "ch2_hs_zadni_vrata", (140, 820), True, "Zadní vrata\nhangáru", KAMEN),
            ("Rozcestnik", 296, 295, 156, 495, "ch2_hs_rozcestnik", (405, 828), False, "Rozcestník", "#a9825a"),
            ("Kamen", 631, 625, 380, 180, "ch2_hs_kamen", (820, 842), False, "Velký kámen\n(místo na mapu)", KAMEN),
        ],
        "kulisy": [],
    },
}

# Nová aktivní místa ve stávajících místnostech (jen založení, kreslí je kulisy)
PRIDAT = {
    "Namesti": {
        "mista": [
            ("UliceHospoda", 1940, 540, 190, 230, "ch2_hs_ulice_hospoda", (2010, 800), True, None, None),
        ],
        "kulisy": [
            ("StitHospody", 1960, 430, 150, 90, "U Odhadu →", ZLUTA),
        ],
    },
}

# Nové postavy: (Nazev, klíč jména, barva textu, barva těla, šířka, výška, popisek skici)
POSTAVY = [
    ("Pepa", "postava_pepa", "#ffd27a", "#3f7d76", 150, 340, "Pepa\n„Dva dny“"),
    ("Vera", "postava_vera", "#d8e8a0", "#7a8a4a", 150, 340, "Věra\nVýztužná"),
    ("Norbert", "postava_norbert", "#c8d8ff", "#5a5a7a", 150, 340, "Norbert\nNorma"),
    ("Klara", "postava_klara", "#ffc8e0", "#b85a7a", 150, 340, "Klára\nMaketová"),
    ("Zdenda", "postava_zdenda", "#ffe0b0", "#c9743a", 150, 340, "Zdenda\nZnámý"),
    ("Krystof", "postava_krystof", "#b8f0e0", "#3a8a8a", 150, 340, "Kryštof\nKrabička"),
    ("Stamgasti", "ch2_hs_stamgasti", "#e8d0a0", "#7a5a3a", 330, 260, "Štamgasti"),
    ("Obyvatele", "ch2_hs_obyvatele", "#e0e0d0", "#6a6a8a", 300, 300, "Obyvatelé\ns kufry"),
]

# Nové předměty: (Nazev, klíč názvu, popisek ikony, barva)
PREDMETY = [
    ("Kreda", "predmet_kreda", "křída", LISTEK),
    ("Tacky", "predmet_tacky", "tácky", POLE),
    ("Odhad", "predmet_odhad", "odhad", POLE),
    ("Krabice", "predmet_krabice", "krabice", "#a9825a"),
    ("Obalka", "predmet_obalka", "obálka", LISTEK),
    ("Formular", "predmet_formular", "formulář", PAPIR),
    ("ListKalendare", "predmet_list", "Den\ndopadu", LISTEK),
    ("PlanCesty", "predmet_plan", "plán\ncesty", PETROLEJ),
    ("Buchta", "predmet_buchta", "buchta", ZLUTA),
    ("Kopie", "predmet_kopie", "kopie", PAPIR),
]


def snake(nazev):
    return re.sub(r"(?<!^)(?=[A-Z])", "_", nazev).lower()


# --- Kreslení -------------------------------------------------------------------------------
def obrazky():
    from PIL import Image, ImageDraw, ImageFont

    SKICI.mkdir(parents=True, exist_ok=True)

    def pismo(velikost):
        return ImageFont.truetype(str(PISMO), velikost)

    def svetla(barva):
        r, g, b = (int(barva[i:i + 2], 16) for i in (1, 3, 5))
        return (r * 299 + g * 587 + b * 114) / 1000 > 140

    def blok(d, x, y, s, v, text, barva, velikost=30):
        d.rounded_rectangle([x, y, x + s, y + v], radius=10, fill=barva, outline=OBRYS, width=5)
        if text:
            f = pismo(velikost)
            while velikost > 14:
                l, t, r, b = d.multiline_textbbox((0, 0), text, font=f, align="center")
                if r - l <= s - 12 and b - t <= v - 8:
                    break
                velikost -= 2
                f = pismo(velikost)
            d.multiline_text((x + s / 2, y + v / 2), text, font=f, anchor="mm", align="center",
                             fill=TMA if svetla(barva) else LISTEK)

    for nazev, m in MISTNOSTI.items():
        sirka = m["sirka"]
        ox = (sirka - 1536) // 2
        if "pozadi" not in m:
            img = Image.new("RGB", (sirka, 1024), m["nebe"])
            d = ImageDraw.Draw(img)
            d.rectangle([0, m["zem_y"], sirka, 1024], fill=m["zem"])
            d.line([0, m["zem_y"], sirka, m["zem_y"]], fill=OBRYS, width=5)
            # hranice prostředního pásu 3:2 (důležitý obsah musí být uvnitř)
            for x in (ox, ox + 1536):
                for y in range(0, 1024, 40):
                    d.line([x, y, x, y + 16], fill="#00000030", width=2)
            for (x, y, s, v, text, barva) in m["kresba"]:
                blok(d, x + ox, y, s, v, text, barva)
            for (_n, x, y, s, v, _k, _kam, _vych, text, barva) in m["mista"]:
                if barva:
                    blok(d, x + ox, y, s, v, text, barva)
            d.text((ox + 20, 12), "SKICA: %s" % nazev, font=pismo(34), fill=TMA)
            img.save(SKICI / ("%s.png" % snake(nazev)))
        for (kn, _x, _y, s, v, text, barva) in m["kulisy"]:
            if kn in MALOVANE.get(nazev, {}):
                continue
            k = Image.new("RGBA", (s, v), (0, 0, 0, 0))
            blok(ImageDraw.Draw(k), 2, 2, s - 5, v - 5, text, barva, 26)
            k.save(SKICI / ("%s_%s.png" % (snake(nazev), snake(kn))))
    for nazev, m in PRIDAT.items():
        for (kn, _x, _y, s, v, text, barva) in m["kulisy"]:
            if kn in MALOVANE.get(nazev, {}):
                continue
            k = Image.new("RGBA", (s, v), (0, 0, 0, 0))
            blok(ImageDraw.Draw(k), 2, 2, s - 5, v - 5, text, barva, 26)
            k.save(SKICI / ("%s_%s.png" % (snake(nazev), snake(kn))))

    for (nazev, _klic, _text, telo, s, v, popisek) in POSTAVY:
        if (HRA / "grafika" / "postavy" / ("%s_stoji" % snake(nazev))).exists():
            continue   # postava už má malovaný obrázek (tools/grafika/postavy_kap2.py)
        img = Image.new("RGBA", (s, v), (0, 0, 0, 0))
        d = ImageDraw.Draw(img)
        if s > 200:
            # skupina: tři hlavy vedle sebe
            for i in range(3):
                cx = s * (i + 0.5) / 3
                d.ellipse([cx - 30, 6, cx + 30, 66], fill="#e8c8a0", outline=OBRYS, width=5)
            blok(d, 4, 62, s - 8, v - 66, popisek, telo, 34)
        else:
            d.ellipse([s / 2 - 36, 4, s / 2 + 36, 76], fill="#e8c8a0", outline=OBRYS, width=5)
            blok(d, 14, 72, s - 28, v - 76, popisek, telo, 28)
        img.save(SKICI / ("postava_%s.png" % snake(nazev)))

    for (nazev, _klic, popisek, barva) in PREDMETY:
        if (HRA / "grafika" / "predmety" / ("%s.png" % snake(nazev))).exists():
            continue   # předmět už má malovanou ikonu (tools/grafika/ikony_predmetu.py)
        img = Image.new("RGBA", (128, 128), (0, 0, 0, 0))
        blok(ImageDraw.Draw(img), 10, 22, 108, 84, popisek, barva, 30)
        img.save(SKICI / ("predmet_%s.png" % snake(nazev)))

    # Podklady miniher jsou malované (tools/grafika/podklady_miniher.py), tady nic
    print("Skici uloženy do %s" % SKICI.relative_to(KOREN))


# --- Zakládání objektů ----------------------------------------------------------------------
def vytvor(*argumenty):
    vysledek = subprocess.run(["godot", "--headless", "--path", str(HRA), "--", "vytvor", *argumenty],
                              capture_output=True, text=True)
    if "Hotovo:" not in vysledek.stdout:
        print("NEPOVEDLO SE: vytvor %s\n%s" % (" ".join(argumenty), vysledek.stdout[-600:]))
        sys.exit(1)
    print("  vytvor %s" % " ".join(argumenty[:3]))


def obrys(x, y, s, v):
    return "%d,%d %d,%d %d,%d %d,%d" % (x, y, x + s, y, x + s, y + v, x, y + v)


def uprav(cesta, zmeny):
    text = cesta.read_text(encoding="utf-8")
    for vzor, nahrada in zmeny:
        novy, pocet = re.subn(vzor, nahrada, text, count=1, flags=re.M)
        if pocet == 0:
            print("POZOR: v %s nenalezeno %s" % (cesta.name, vzor))
        text = novy
    cesta.write_text(text, encoding="utf-8")


SKRIPT_MISTA = '@tool\nextends "res://game/kapitola2/misto.gd"\n# Chování je ve skriptu místnosti (funkce misto), viz game/kapitola2/misto.gd\n'


def zaloz_mista(mistnost, m, nova):
    slozka = HRA / "game" / "rooms" / snake(mistnost)
    for (nazev, x, y, s, v, klic, kam, vychod, _text, _barva) in m["mista"]:
        cil = slozka / "hotspots" / snake(nazev)
        if not cil.exists():
            vytvor("aktivni", mistnost, nazev, obrys(x, y, s, v), "%d,%d" % kam)
        zmeny = [(r'^description = ".*"$', 'description = "%s"' % klic)]
        scena = cil / ("hotspot_%s.tscn" % snake(nazev))
        if vychod and "metadata/vychod" not in scena.read_text(encoding="utf-8"):
            zmeny.append((r"^(interaction_polygon = .*)$", r"\1\nmetadata/vychod = true"))
        uprav(scena, zmeny)
        if nova:
            (cil / ("hotspot_%s.gd" % snake(nazev))).write_text(SKRIPT_MISTA, encoding="utf-8")
    for (nazev, x, y, s, v, _text, _barva) in m["kulisy"]:
        if not (slozka / "props" / snake(nazev)).exists():
            vytvor("kulisa", mistnost, nazev, "res://grafika/skici/%s_%s.png" % (snake(mistnost), snake(nazev)),
                   "%d,%d" % (x + s // 2, y + v // 2))
            # vytvor bere záporné x jako „doprostřed“, proto se poloha zapíše ještě jednou přímo
            uprav(slozka / ("room_%s.tscn" % snake(mistnost)), [
                (r'(\[node name="%s" parent="Props"[^\n]*\]\nposition = )Vector2\([^)]*\)' % nazev,
                 r"\1Vector2(%d, %d)" % (x + s // 2, y + v // 2))])


def zaloz():
    for mistnost, m in MISTNOSTI.items():
        slozka = HRA / "game" / "rooms" / snake(mistnost)
        scena = slozka / ("room_%s.tscn" % snake(mistnost))
        if not slozka.exists():
            vytvor("mistnost", mistnost)
        if m["sirka"] > 2218:
            uprav(scena, [(r"^width = \d+$", "width = %d" % m["sirka"])])
        if not (slozka / "props" / "background").exists():
            vytvor("kulisa", mistnost, "Background", "res://grafika/skici/%s.png" % snake(mistnost), "768,512")
        if not (slozka / "walkable_areas").exists():
            vytvor("pochozi", mistnost, "Podlaha", m["pochozi"])
        if not (slozka / "regions").exists():
            body, nahore, dole = m["hloubka"]
            vytvor("oblast", mistnost, "Hloubka", body, str(nahore), str(dole))
        zaloz_mista(mistnost, m, True)
    for mistnost, m in PRIDAT.items():
        zaloz_mista(mistnost, m, True)

    for (nazev, klic, barva_textu, _telo, s, v, _popisek) in POSTAVY:
        slozka = HRA / "game" / "characters" / snake(nazev)
        if not slozka.exists():
            vytvor("postava", nazev)
        scena = slozka / ("character_%s.tscn" % snake(nazev))
        text = scena.read_text(encoding="utf-8")
        if "skici/postava_" not in text:
            r, g, b = (int(barva_textu[i:i + 2], 16) / 255 for i in (1, 3, 5))
            mnohouhelnik = "PackedVector2Array(%d, %d, %d, %d, %d, 0, %d, 0)" % (-s // 2, -v, s // 2, -v, s // 2, -s // 2)
            uprav(scena, [
                (r'^(\[ext_resource type="Script".*\])$',
                 r'\1\n\n[ext_resource type="Texture2D" path="res://grafika/skici/postava_%s.png" id="2_tex"]' % snake(nazev)),
                (r'^description = ".*"$', 'description = "%s"\ntext_color = Color(%.2f, %.2f, %.2f, 1)\n'
                 'ignore_region_scaling = true\nwalk_to_point = Vector2(%d, 40)\ndialog_pos = Vector2(0, %d)'
                 % (klic, r, g, b, -s // 2 - 60, -v - 20)),
                (r"^interaction_polygon = PackedVector2Array\(\)$", "interaction_polygon = " + mnohouhelnik),
                (r'^(\[node name="Sprite2D".*\])$', r'\1\ntexture = ExtResource("2_tex")\noffset = Vector2(0, %d)' % (-v // 2)),
                (r"^polygon = PackedVector2Array\(-10, -10, 10, -10, 10, 10, -10, 10\)$", "polygon = " + mnohouhelnik),
                (r"^affect_navigation_mesh = true\ncarve_navigation_mesh = true\n", ""),
            ])
        skript = slozka / ("character_%s.gd" % snake(nazev))
        skript.write_text(
            '@tool\nextends "res://game/kapitola2/postava.gd"\n# Chování je ve společném skriptu kapitoly 2 (game/kapitola2/k2.gd, funkce postava)\n\n'
            "const Data := preload('character_%s_state.gd')\n\n"
            'var state: Data = load("res://game/characters/%s/character_%s.tres")\n' % (snake(nazev), snake(nazev), snake(nazev)),
            encoding="utf-8")

    for (nazev, klic, _popisek, _barva) in PREDMETY:
        slozka = HRA / "game" / "inventory_items" / snake(nazev)
        if not slozka.exists():
            vytvor("predmet", nazev)
        scena = slozka / ("inventory_item_%s.tscn" % snake(nazev))
        if "predmety/%s.png" % snake(nazev) in scena.read_text(encoding="utf-8"):
            continue
        if "skici/predmet_" not in scena.read_text(encoding="utf-8"):
            uprav(scena, [
                (r'^(\[ext_resource type="Script".*\])$',
                 r'\1\n\n[ext_resource type="Texture2D" path="res://grafika/skici/predmet_%s.png" id="2_ikona"]' % snake(nazev)),
                (r"^texture_filter = 1$", 'texture = ExtResource("2_ikona")\ntexture_filter = 2'),
                (r'^description = ".*"$', 'description = "%s"' % klic),
            ])
        skript = slozka / ("inventory_item_%s.gd" % snake(nazev))
        skript.write_text(
            '@tool\nextends "res://game/kapitola2/predmet.gd"\n# Chování je ve společném skriptu kapitoly 2 (game/kapitola2/k2.gd, funkce predmet)\n\n'
            "const Data := preload('inventory_item_%s_state.gd')\n\n"
            'var state: Data = load("res://game/inventory_items/%s/inventory_item_%s.tres")\n' % (snake(nazev), snake(nazev), snake(nazev)),
            encoding="utf-8")
    print("Hotovo. Teď: godot --headless --path hra --import")


def rozmisti():
    """Přepíše obrysy aktivních míst, body, kam postava dojde, pochozí plochu a pozadí existujících
    místností podle rozvržení tady (po výměně skici za malované pozadí se místa posunou)."""
    for mistnost, m in {**MISTNOSTI, **PRIDAT}.items():
        slozka = HRA / "game" / "rooms" / snake(mistnost)
        scena = slozka / ("room_%s.tscn" % snake(mistnost))
        for (nazev, x, y, s, v, _klic, kam, _vychod, _text, _barva) in m["mista"]:
            obrys = m.get("obrysy", {}).get(nazev, [(x, y), (x + s, y), (x + s, y + v), (x, y + v)])
            body = "PackedVector2Array(%s)" % ", ".join("%d, %d" % bod for bod in obrys)
            uprav(slozka / "hotspots" / snake(nazev) / ("hotspot_%s.tscn" % snake(nazev)),
                  [(r"^interaction_polygon = PackedVector2Array\(.*\)$", "interaction_polygon = " + body)])
            uprav(scena, [(r'(\[node name="%s" parent="Hotspots"[^\n]*\]\nwalk_to_point = )Vector2\([^)]*\)' % nazev,
                           r"\1Vector2(%d, %d)" % kam)])
        for (nazev, x, y, s, v, _text, _barva) in m["kulisy"]:
            stred = (x + s // 2, y + v // 2)
            if nazev in MALOVANE.get(mistnost, {}):
                stred = tuple(MALOVANE[mistnost][nazev])
                obrazek = "%s_%s.png" % (snake(mistnost), snake(nazev))
                text = scena.read_text(encoding="utf-8")
                scena.write_text(text.replace('path="res://grafika/skici/%s"' % obrazek,
                                              'path="res://grafika/mistnosti/%s"' % obrazek), encoding="utf-8")
            uprav(scena, [(r'(\[node name="%s" parent="Props"[^\n]*\]\nposition = )Vector2\([^)]*\)' % nazev,
                           r"\1Vector2(%d, %d)" % stred)])
        if "hloubka" in m:
            # Ruda se zmenšuje do hloubky; vedlejší postavy mají pevnou velikost (Bára je 80 % Rudy)
            uprav(scena, [(r"^scale_top = [\d.]+$", "scale_top = %s" % m["hloubka"][1]),
                          (r"^scale_bottom = [\d.]+$", "scale_bottom = %s" % m["hloubka"][2])])
        if "sirka_mistnosti" in m:
            uprav(scena, [(r"^width = \d+$", "width = %d" % m["sirka_mistnosti"])])
        if "pozadi" in m:
            uprav(scena, [(r'path="res://grafika/(skici|mistnosti)/%s\.png"' % snake(mistnost), 'path="%s"' % m["pozadi"])])
        if "pochozi" in m:
            vytvor("pochozi_obrys", mistnost, "Podlaha", m["pochozi"])
    print("Hotovo. Teď: godot --headless --path hra --import")


if __name__ == "__main__":
    PRIKAZY = {"obrazky": obrazky, "zaloz": zaloz, "rozmisti": rozmisti}
    if len(sys.argv) < 2 or sys.argv[1] not in PRIKAZY:
        print(__doc__)
        sys.exit(1)
    PRIKAZY[sys.argv[1]]()
