"""Zástupná grafika a založení objektů kapitoly 2 (D87, plán docs/16-plan-kapitoly-2.md).

Jeden zdroj rozvržení pro čtyři nové místnosti (Staveniště, Hangár, Hospoda, Mlžná pláň), nová
aktivní místa na náměstí, nové postavy a předměty:
  - `obrazky`: nakreslí zástupná pozadí, kulisy, postavy a ikony do hra/grafika/skici/
    (ploché tvary v paletě stylové bible s popisky, ať je ve scéně poznat, co je co),
  - `zaloz`: založí objekty Popochiu nástrojem `godot --headless --path hra -- vytvor …`
    (jen ty, které ještě nejsou) a doplní jim popisek, východ, obrázek a společný skript.

Spuštění z kořene repozitáře (potřebuje Pillow: python3 -m venv venv && venv/bin/pip install pillow):
  venv/bin/python tools/grafika/skici_kap2.py obrazky
  venv/bin/python tools/grafika/skici_kap2.py zaloz
Po obou krocích: godot --headless --path hra --import

Souřadnice jsou souřadnice místnosti: prostřední pás 3:2 je x 0–1536, pozadí na jednu obrazovku
(2218 px) sahá od -341 do 1877, posuvné staveniště (3434 px) od -949 do 2485. Finální grafika
nahradí obrázky 1:1 (stejná velikost a umístění), rozvržení tady pak slouží jako zadání.
"""
import pathlib
import re
import subprocess
import sys

KOREN = pathlib.Path(__file__).resolve().parents[2]
HRA = KOREN / "hra"
SKICI = HRA / "grafika" / "skici"
PISMO = HRA / "grafika" / "pisma" / "PatrickHand-Regular.ttf"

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
        "sirka": 3434, "nebe": NEBE, "zem": "#c8b48a", "zem_y": 780,
        "pochozi": "-900,820 2470,820 2470,1010 -900,1010",
        "hloubka": ("-949,640 2485,640 2485,1024 -949,1024", 0.3, 0.56),
        "kresba": [
            # hangár vlevo, rampa nad staveništěm, babiččin dvorek vpravo
            (-949, 140, 700, 640, "Hangár", KAMEN),
            (1640, 360, 620, 300, "Babiččin dvorek (chaloupka mimo obraz)", TRAVA),
            (1980, 400, 150, 150, "Okno", LISTEK),
        ],
        "mista": [
            ("Rampa", 60, 50, 1300, 200, "ch2_hs_rampa", (700, 860), False, "Rampa z roku 1994 (končí ve vzduchu)", KAMEN),
            ("Brana", -820, 300, 420, 480, "ch2_hs_brana", (-600, 850), False, "Brána hangáru\n„Archa. Nevstupovat.“", "#7f8a8c"),
            ("Slon", -740, 400, 270, 380, "ch2_hs_slon", (-470, 860), False, None, None),
            ("Jerab", 520, 270, 240, 510, "ch2_hs_jerab", (640, 860), False, "Jeřáb\n„Obsluha jen s průkazem“", ZLUTA),
            ("Lano", 790, 540, 140, 240, "ch2_hs_lano", (860, 860), False, "Naviják\n„Lano měněno: 1994“", REZ),
            ("Domichavac", 1020, 560, 260, 220, "ch2_hs_domichavac", (1150, 860), False, "Domíchávač", PETROLEJ),
            ("DvereSkladu", 1390, 440, 150, 340, "ch2_hs_dvere_skladu", (1465, 850), False, "Dveře skladu", "#7a5a3a"),
            ("Plot", 1700, 580, 520, 200, "ch2_hs_plot", (1950, 870), False, "Babiččin plot", "#a9825a"),
            ("Ulicka", 2320, 360, 165, 440, "ch2_hs_ulicka_namesti", (2400, 900), True, "Ulička\nna náměstí", TMA),
        ],
        "kulisy": [
            ("SlonVBrane", -740, 400, 270, 380, "SLON\n(rozdělaná práce)", "#b9b2a4"),
            ("BranaOtevrena", -800, 320, 380, 460, "Otevřená brána", TMA),
            ("Buchta", 1900, 540, 90, 50, "Buchta", ZLUTA),
            ("BabickaMava", 1990, 410, 130, 130, "Babička mává", REZ),
            ("Zaclona", 1990, 410, 130, 130, "Zatažená záclona", POLE),
            ("Pradlo", 1720, 520, 300, 70, "Prádlo", LISTEK),
            ("LanoNove", 800, 550, 120, 110, "Nové lano", PETROLEJ),
            ("Beton", 900, 250, 360, 60, "První beton", KAMEN),
        ],
    },
    "Hangar": {
        "sirka": 2218, "nebe": "#8f9a98", "zem": "#8d8676", "zem_y": 730,
        "pochozi": "20,750 1516,750 1516,1010 20,1010",
        "hloubka": ("-341,640 1877,640 1877,1024 -341,1024", 0.3, 0.56),
        "kresba": [],
        "mista": [
            ("Archa", 420, 170, 600, 480, "ch2_hs_archa", (720, 790), False, "ARCHA (vrak)", REZ),
            ("Kokpit", 440, 200, 150, 140, "ch2_hs_kokpit", (500, 780), False, "Kokpit", PETROLEJ),
            ("Zebrik", 800, 380, 70, 290, "ch2_hs_zebrik", (835, 780), False, "Žebřík", ZLUTA),
            ("Kabely", 520, 655, 260, 70, "ch2_hs_kabely", (650, 790), False, "Okousané kabely", TMA),
            ("Dilna", 0, 640, 100, 300, "ch2_hs_dilna", (130, 900), False, "Boční\ndveře", "#7a5a3a"),
            ("ZadniVrata", 110, 290, 190, 350, "ch2_hs_zadni_vrata", (205, 770), True, "Zadní vrata\n(mlha)", MLHA),
            ("Vykresy", 310, 140, 100, 260, "ch2_hs_vykresy", (360, 770), False, "Výkresy\n1994", LISTEK),
            ("Gantt", 1050, 60, 200, 230, "ch2_hs_gantt", (1150, 780), False, None, None),
            ("Kalendar", 1060, 320, 90, 130, "ch2_hs_kalendar", (1105, 780), False, "Kalendář", LISTEK),
            ("Stul", 1050, 610, 220, 120, "ch2_hs_stul", (1160, 800), False, "Stůl", "#7a5a3a"),
            ("Tabule", 1270, 150, 240, 290, "ch2_hs_tabule", (1340, 780), False, "Tabule s magnety", PETROLEJ),
            ("Cil", 1270, 70, 240, 70, "ch2_hs_cil", (1340, 780), False, None, None),
            ("Brana", 1440, 480, 96, 440, "ch2_hs_brana_ven", (1410, 880), True, "Brána\nven", TMA),
        ],
        "kulisy": [
            ("GanttNaStene", 1050, 60, 200, 230, "Rudův Gantt\n(214 řádků)", LISTEK),
            ("CilNadTabuli", 1270, 70, 240, 70, "Odvézt všechny obyvatele", LISTEK),
            ("MlznaPulka", 880, 520, 150, 200, "Zbytek\nmlžné půlky", MLHA),
            ("KrabiceVKokpitu", 480, 280, 70, 50, "Krabice", "#a9825a"),
            ("KrabiceNaTabuli", 1270, 150, 240, 290, "Frameworkova krabice\nna všechno", "#a9825a"),
        ],
    },
    "Hospoda": {
        "sirka": 2218, "nebe": "#c9a97a", "zem": "#8a6a44", "zem_y": 710,
        "pochozi": "60,730 1500,730 1500,1010 60,1010",
        "hloubka": ("-341,640 1877,640 1877,1024 -341,1024", 0.3, 0.56),
        "kresba": [
            (300, 600, 300, 110, "Stůl štamgastů", "#7a5a3a"),
            (860, 250, 240, 90, "„Obsluha: fáze 2“", LISTEK),
        ],
        "mista": [
            ("Dvere", 0, 300, 120, 420, "ch2_hs_dvere_hospody", (140, 800), True, "Dveře\nna náměstí", TMA),
            ("TabuleOdhad", 160, 170, 210, 230, "ch2_hs_tabule_odhad", (265, 770), False, "Odhad dne:\ndva dny\n(křída)", PETROLEJ),
            ("Sazky", 400, 150, 260, 240, "ch2_hs_sazky", (530, 770), False, "Sázková tabule\n(samé „dva dny“)", PETROLEJ),
            ("Inzerat", 690, 230, 90, 110, "ch2_hs_inzerat", (735, 770), False, "Inzerát", LISTEK),
            ("ViklavyStul", 640, 590, 170, 120, "ch2_hs_viklavy_stul", (725, 790), False, "Viklavý stůl", "#7a5a3a"),
            ("Vycep", 830, 380, 300, 320, "ch2_hs_vycep", (980, 770), False, "Výčep s tácky", REZ),
            ("Automat", 1150, 300, 110, 400, "ch2_hs_automat", (1205, 770), False, "Hrací\nautomat", ZLUTA),
            ("Hasicak", 1280, 380, 60, 150, "ch2_hs_hasicak", (1310, 770), False, "Hasičák", "#b3402c"),
            ("Lavice", 1350, 500, 186, 200, "ch2_hs_lavice", (1440, 790), False, "Lavice u okna", "#7a5a3a"),
        ],
        "kulisy": [],
    },
    "MlznaPlan": {
        "sirka": 2218, "nebe": MLHA, "zem": TRAVA, "zem_y": 760,
        "pochozi": "60,800 1500,800 1500,1010 60,1010",
        "hloubka": ("-341,640 1877,640 1877,1024 -341,1024", 0.3, 0.56),
        "kresba": [],
        "mista": [
            ("Mlha", 480, 60, 1056, 480, "ch2_hs_mlha", (900, 820), False, "MLHA", "#f2f4f0"),
            ("ZadniVrata", 0, 330, 170, 470, "ch2_hs_zadni_vrata", (190, 860), True, "Zadní vrata\nhangáru", KAMEN),
            ("Rozcestnik", 300, 360, 110, 420, "ch2_hs_rozcestnik", (355, 850), False, "Rozcestník\n„Sem“", "#a9825a"),
            ("Kamen", 640, 630, 280, 170, "ch2_hs_kamen", (780, 870), False, "Velký kámen\n(místo na mapu)", KAMEN),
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
            k = Image.new("RGBA", (s, v), (0, 0, 0, 0))
            blok(ImageDraw.Draw(k), 2, 2, s - 5, v - 5, text, barva, 26)
            k.save(SKICI / ("%s_%s.png" % (snake(nazev), snake(kn))))
    for nazev, m in PRIDAT.items():
        for (kn, _x, _y, s, v, text, barva) in m["kulisy"]:
            k = Image.new("RGBA", (s, v), (0, 0, 0, 0))
            blok(ImageDraw.Draw(k), 2, 2, s - 5, v - 5, text, barva, 26)
            k.save(SKICI / ("%s_%s.png" % (snake(nazev), snake(kn))))

    for (nazev, _klic, _text, telo, s, v, popisek) in POSTAVY:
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
        img = Image.new("RGBA", (128, 128), (0, 0, 0, 0))
        blok(ImageDraw.Draw(img), 10, 22, 108, 84, popisek, barva, 30)
        img.save(SKICI / ("predmet_%s.png" % snake(nazev)))

    # Podklady miniher kreslí hra kódem (game/minihry/…), tady nic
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


if __name__ == "__main__":
    if len(sys.argv) < 2 or sys.argv[1] not in ("obrazky", "zaloz"):
        print(__doc__)
        sys.exit(1)
    obrazky() if sys.argv[1] == "obrazky" else zaloz()
