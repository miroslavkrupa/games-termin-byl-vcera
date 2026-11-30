"""Postavy kapitoly 2 z listů na purpurovém pozadí (D100, docs/17-grafika-kapitoly-2.md).

  postavy_kap2.py rozdel     listy docs/styl/vzorky/k2-postavy-*.png a skupiny rozřeže na postavy
                             do hra/grafika/postavy/<postava>_<póza>/ (stojící 600 px vysoká,
                             sedící ve stejném měřítku jako stojící)
  postavy_kap2.py predlohy   listy tří kopií pro fáze úst (tools/grafika/usta.py) do
                             tools/vzorky/predlohy/<postava>_<póza>_3x.png; skupiny mají jednu kopii
  postavy_kap2.py usta       z upravených listů (vzorky k2-<postava>-<póza>-mluveni) složí fáze úst
                             do hra/grafika/postavy/<postava>_<póza>_mluveni/
  postavy_kap2.py sceny      zapíše obrázek, měřítko a obrys do scén postav (hra/game/characters)
  postavy_kap2.py vratny predloha | sloz   vrátný s přilbou jeřábníka (vzorek k2-vratny-jerabnik)
Spouští se z kořene repozitáře; potřebuje Pillow, numpy a scipy.
"""
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).parent))

KOREN = pathlib.Path(__file__).resolve().parents[2]
VZORKY = KOREN / "docs" / "styl" / "vzorky"
PREDLOHY = KOREN / "tools" / "vzorky" / "predlohy"
POSTAVY = KOREN / "hra" / "grafika" / "postavy"
SCENY = KOREN / "hra" / "game" / "characters"
VYSKA = 600   # výška stojícího obrázku v souboru (jako u vrátného)

# list → figury zleva doprava
LISTY = {
    "k2-postavy-a": ["pepa_stoji", "pepa_sedi", "vera_stoji", "klara_stoji"],
    "k2-postavy-b": ["norbert_stoji", "norbert_sedi", "zdenda_stoji", "krystof_stoji"],
    "k2-stamgasti": ["stamgasti_stoji"],
    "k2-obyvatele": ["obyvatele_stoji"],
}
# postava → výška stojící figury ve hře v pixelech (Ruda má vpředu scény asi 355, vrátný 300)
VE_HRE = {"pepa": 350, "vera": 330, "klara": 335, "norbert": 395, "zdenda": 335, "krystof": 345,
          "stamgasti": 300, "obyvatele": 360}
# sedící figuru model nakreslil o něco menší než stojící: dorovnání podle velikosti hlavy
KOREKCE = {"pepa_sedi": 1.1, "norbert_sedi": 1.0}
SKUPINY = ("stamgasti", "obyvatele")


def rozdel():
    import tempfile

    from PIL import Image

    from rozdel_figury import rozdel as rez
    from vyrez import zmensi
    for list_id, nazvy in LISTY.items():
        soubory = sorted(VZORKY.glob("%s_v*.png" % list_id))
        if not soubory:
            print("chybí list", list_id)
            continue
        with tempfile.TemporaryDirectory() as tmp:
            rez(soubory[-1], tmp, nazvy)
            kusy = {n: Image.open(pathlib.Path(tmp) / ("%s.png" % n)).convert("RGBA") for n in nazvy}
        for n, kus in kusy.items():
            postava, poza = n.rsplit("_", 1)
            if poza == "stoji":
                vyska = VYSKA
            else:
                vyska = round(kus.height * VYSKA / kusy[postava + "_stoji"].height * KOREKCE.get(n, 1.0))
            cil = POSTAVY / n
            cil.mkdir(parents=True, exist_ok=True)
            maly = _bez_log(n, zmensi(kus, vyska))
            maly.save(cil / ("%s.png" % n))
            print("%s: %d × %d" % (n, maly.width, maly.height))


# Značky, které model přikreslil sám od sebe a do hry nepatří (loga na botách a na notebooku):
# figura → seznam (x0, y0, x1, y1, druh) v souřadnicích uloženého obrázku
LOGA = {
    "pepa_stoji": [(142, 545, 174, 565, "svetle")],
    "pepa_sedi": [(146, 448, 168, 464, "svetle"), (238, 226, 258, 240, "svetle"), (226, 236, 256, 266, "nalepka")],
}


def _bez_log(n, im):
    """Přemaluje značky z LOGA: světlou kresbu na botě barvou plátna, logo na notebooku
    obyčejnou kulatou nálepkou."""
    if n not in LOGA:
        return im
    import numpy as np
    from PIL import Image, ImageDraw
    from scipy import ndimage
    a = np.asarray(im).astype(float)
    nahoda = np.random.default_rng(7)
    for (x0, y0, x1, y1, druh) in LOGA[n]:
        kus = a[y0:y1, x0:x1, :3]
        jas = kus.mean(-1)
        if druh == "svetle":
            maska = ndimage.binary_dilation(jas > 150, iterations=2)
            okoli = kus[~maska & (jas > 60)]
        else:
            yy, xx = np.mgrid[y0:y1, x0:x1]
            maska = np.hypot(xx - (x0 + x1) / 2, yy - (y0 + y1) / 2) < (x1 - x0) / 2
            okoli = kus[~maska & (jas > 60)]
        barva = np.median(okoli, 0)
        sum_ = ndimage.gaussian_filter(nahoda.normal(0, 14, maska.shape), 1.0)[..., None]
        kus[maska] = (barva + sum_)[maska]
        # okraj záplaty změkčit, ať není vidět hrana
        mekka = ndimage.gaussian_filter(kus, (1.2, 1.2, 0))
        lem = ndimage.binary_dilation(maska, iterations=2) & ~ndimage.binary_erosion(maska, iterations=2)
        kus[lem] = mekka[lem]
        a[y0:y1, x0:x1, :3] = kus.clip(0, 255)
    im = Image.fromarray(a.clip(0, 255).astype(np.uint8), "RGBA")
    for (x0, y0, x1, y1, druh) in LOGA[n]:
        if druh == "nalepka":
            # nálepka se kreslí ve čtyřnásobné velikosti, ať má hladký okraj
            k = 4
            s, v = (x1 - x0) * k, (y1 - y0) * k
            nal = Image.new("RGBA", (s, v), (0, 0, 0, 0))
            d = ImageDraw.Draw(nal)
            d.ellipse([3 * k, 3 * k, s - 3 * k, v - 3 * k], fill="#d9a441", outline="#3a2614", width=2 * k)
            d.ellipse([s // 2 - 4 * k, v // 2 - 4 * k, s // 2 + 4 * k, v // 2 + 4 * k], fill="#b3502c")
            im.alpha_composite(nal.resize((x1 - x0, y1 - y0), Image.LANCZOS), (x0, y0))
    return im


def predlohy():
    from PIL import Image

    import usta
    for nazvy in LISTY.values():
        for n in nazvy:
            stoji = POSTAVY / n / ("%s.png" % n)
            if not stoji.exists():
                continue
            if n.split("_")[0] in SKUPINY:
                # skupina: jedna velká kopie uprostřed listu, fáze úst jsou dvě samostatné úpravy
                im = Image.open(stoji).convert("RGBA")
                z = min(1460 / im.width, 960 / im.height)
                velky = im.resize((round(im.width * z), round(im.height * z)), Image.LANCZOS)
                c = Image.new("RGBA", usta.LIST, (255, 0, 255, 255))
                c.alpha_composite(velky, ((usta.LIST[0] - velky.width) // 2, (usta.LIST[1] - velky.height) // 2))
                c.convert("RGB").save(PREDLOHY / ("%s_1x.png" % n))
            else:
                usta.predloha(stoji, PREDLOHY / ("%s_3x.png" % n))
            print("předloha", n)


def _usta_skupiny(n, soubory):
    """Fáze úst skupiny: z každé úpravy (jedna velká kopie) se vezme jen to, co se změnilo."""
    import numpy as np
    from PIL import Image
    from scipy import ndimage

    import usta
    from vyrez import zmensi
    stoji = Image.open(POSTAVY / n / ("%s.png" % n)).convert("RGBA")
    z = min(1460 / stoji.width, 960 / stoji.height)
    velky = stoji.resize((round(stoji.width * z), round(stoji.height * z)), Image.LANCZOS)
    x0, y0 = (usta.LIST[0] - velky.width) // 2, (usta.LIST[1] - velky.height) // 2
    a = np.asarray(velky).astype(float)
    cil = POSTAVY / ("%s_mluveni" % n)
    cil.mkdir(parents=True, exist_ok=True)
    for i, soubor in enumerate(soubory):
        b_im = Image.open(soubor).convert("RGB").resize(usta.LIST, Image.LANCZOS)
        b = np.asarray(b_im.crop((x0, y0, x0 + velky.width, y0 + velky.height))).astype(float)
        d = np.abs(a[..., :3] - b).mean(-1) * (a[..., 3] > 200)
        m = ndimage.gaussian_filter(d, 4) > 18
        m = ndimage.binary_opening(m, iterations=3)
        m = ndimage.binary_dilation(m, iterations=10)
        m = ndimage.binary_fill_holes(m)
        m &= ndimage.binary_erosion(a[..., 3] > 200, iterations=4)
        purp = (np.minimum(b[..., 0], b[..., 2]) - b[..., 1]) > 40
        m &= ~ndimage.binary_dilation(purp, iterations=6)
        mm = ndimage.gaussian_filter(m.astype(float), 4)[..., None]
        out = a.copy()
        out[..., :3] = a[..., :3] * (1 - mm) + b * mm
        im = Image.fromarray(out.clip(0, 255).astype(np.uint8), "RGBA")
        zmensi(im, stoji.height).resize(stoji.size, Image.LANCZOS).save(cil / ("faze_%02d.png" % (i + 1)))
        print("%s fáze %d: změněná plocha %.1f %% obrázku" % (n, i + 1, m.mean() * 100))


def usta_faze():
    import usta
    for nazvy in LISTY.values():
        for n in nazvy:
            vzorek = "k2-%s-mluveni" % n.replace("_", "-")
            if n.split("_")[0] in SKUPINY:
                soubory = [s[-1] for s in (sorted(VZORKY.glob("%s-%d_v*.png" % (vzorek, k))) for k in (1, 2)) if s]
                if soubory:
                    _usta_skupiny(n, soubory)
                continue
            soubory = sorted(VZORKY.glob("%s_v*.png" % vzorek))
            if not soubory:
                print("chybí list úst", vzorek)
                continue
            print(n)
            usta.sloz(POSTAVY / n / ("%s.png" % n), soubory[-1], POSTAVY / ("%s_mluveni" % n))


def sceny():
    from PIL import Image
    for postava, ve_hre in VE_HRE.items():
        stoji = POSTAVY / ("%s_stoji" % postava) / ("%s_stoji.png" % postava)
        if not stoji.exists():
            continue
        s, v = Image.open(stoji).size
        m = ve_hre / v
        pul, vys = round(s * m / 2), round(ve_hre)
        obrys = "PackedVector2Array(%d, %d, %d, %d, %d, 0, %d, 0)" % (-pul, -vys, pul, -vys, pul, -pul)
        scena = SCENY / postava / ("character_%s.tscn" % postava)
        text = scena.read_text(encoding="utf-8")
        text = re.sub(r'path="res://grafika/(skici/postava_%s|postavy/%s_stoji/%s_stoji)\.png"' % (postava, postava, postava),
                      'path="res://grafika/postavy/%s_stoji/%s_stoji.png"' % (postava, postava), text)
        text = re.sub(r"PackedVector2Array\(-\d+, -\d+, \d+, -\d+, \d+, 0, -\d+, 0\)", obrys, text)
        text = re.sub(r"^dialog_pos = Vector2\([^)]*\)$", "dialog_pos = Vector2(0, %d)" % (-vys - 22), text, flags=re.M)
        text = re.sub(r"^walk_to_point = Vector2\([^)]*\)$", "walk_to_point = Vector2(%d, 40)" % (-pul - 70), text, flags=re.M)
        text = re.sub(r'(\[node name="Sprite2D"[^\n]*\]\n)(scale = [^\n]*\n)?texture = ([^\n]*)\noffset = Vector2\([^)]*\)',
                      r"\1scale = Vector2(%.4f, %.4f)\ntexture = \3\noffset = Vector2(0, %s)" % (m, m, -v / 2), text)
        scena.write_text(text, encoding="utf-8")
        print("%s: měřítko %.4f, obrys ±%d × %d" % (postava, m, pul, vys))


VRATNY_Z = 1.5   # zvětšení vrátného v předloze pro úpravu čepice
HLAVA = 0.135     # podíl výšky, kde končí pokrývka hlavy (nad očima)


def vratny(krok="predloha"):
    """Vrátný jako jeřábník (konec kapitoly 2): schválený vrátný, jen s přilbou místo čepice.
    `vratny predloha` složí předlohu 1024 × 1024, `vratny sloz` vezme z úpravy (vzorek
    k2-vratny-jerabnik) jen změněnou pokrývku hlavy a vloží ji do stojícího obrázku i do tří fází
    úst, takže tělo, obličej i mluvení zůstávají na pixel stejné."""
    import numpy as np
    from PIL import Image
    from scipy import ndimage
    stoji = Image.open(POSTAVY / "vratny_stoji" / "vratny_stoji.png").convert("RGBA")
    velky = stoji.resize((round(stoji.width * VRATNY_Z), round(stoji.height * VRATNY_Z)), Image.LANCZOS)
    x0, y0 = (1024 - velky.width) // 2, 1000 - velky.height
    if krok == "predloha":
        c = Image.new("RGBA", (1024, 1024), (255, 0, 255, 255))
        c.alpha_composite(velky, (x0, y0))
        c.convert("RGB").save(PREDLOHY / "vratny_jerabnik_1x.png")
        return
    upraveny = Image.open(sorted(VZORKY.glob("k2-vratny-jerabnik_v*.png"))[-1]).convert("RGB").resize((1024, 1024), Image.LANCZOS)
    a = np.asarray(velky).astype(float)
    b = np.asarray(upraveny.crop((x0, y0, x0 + velky.width, y0 + velky.height))).astype(float)
    purp = (np.minimum(b[..., 0], b[..., 2]) - b[..., 1]) > 60
    # změna: jiná kresba, nebo jiný obrys (přilba je jinak velká než čepice); jen nad očima,
    # obličej s ústy musí zůstat z fází mluvení
    d = np.abs(a[..., :3] - b).mean(-1)
    d[(a[..., 3] < 60) & purp] = 0
    d[int(velky.height * HLAVA):] = 0
    m = ndimage.gaussian_filter(d, 3) > 16
    m = ndimage.binary_opening(m, iterations=2)
    m = ndimage.binary_dilation(m, iterations=10)
    m = ndimage.binary_fill_holes(m)
    m[int(velky.height * HLAVA):] = False
    mm = ndimage.gaussian_filter(m.astype(float), 2)
    alfa_b = np.where(ndimage.binary_dilation(purp, iterations=1), 0.0, 255.0)
    alfa_b = ndimage.gaussian_filter(alfa_b, 0.8)
    print("vrátný jeřábník: změněná plocha %.1f %% obrázku" % (m.mean() * 100))
    zdroje = [("vratny_jerabnik_stoji", "vratny_jerabnik_stoji.png", stoji)]
    for i in (1, 2, 3):
        zdroje.append(("vratny_jerabnik_mluveni", "faze_%02d.png" % i,
                       Image.open(POSTAVY / "vratny_mluveni" / ("faze_%02d.png" % i)).convert("RGBA")))
    for slozka, soubor, zaklad in zdroje:
        z = np.asarray(zaklad.resize(velky.size, Image.LANCZOS)).astype(float)
        out = z.copy()
        out[..., :3] = z[..., :3] * (1 - mm[..., None]) + b * mm[..., None]
        out[..., 3] = z[..., 3] * (1 - mm) + alfa_b * mm
        (POSTAVY / slozka).mkdir(parents=True, exist_ok=True)
        Image.fromarray(out.clip(0, 255).astype(np.uint8), "RGBA").resize(stoji.size, Image.LANCZOS).save(POSTAVY / slozka / soubor)


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "vratny":
        vratny(sys.argv[2] if len(sys.argv) > 2 else "predloha")
        sys.exit(0)
    PRIKAZY = {"rozdel": rozdel, "predlohy": predlohy, "usta": usta_faze, "sceny": sceny}
    if len(sys.argv) < 2 or sys.argv[1] not in PRIKAZY:
        sys.exit(__doc__)
    PRIKAZY[sys.argv[1]]()
