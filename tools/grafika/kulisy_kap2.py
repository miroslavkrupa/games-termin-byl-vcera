"""Kulisy a stavy scén kapitoly 2 z úprav malovaného pozadí (D100, docs/17-grafika-kapitoly-2.md).

Kulisa, která mění kus pozadí (otevřená brána, babička v okně, Gantt na stěně), se nekreslí
zvlášť: model dostane výřez hotového pozadí 1024 × 1024 a tentýž výřez s červenými obdélníky
na místech úprav (jako dokreslení pozadí v kapitole 1, tools/grafika/dokresli_pozadi.py).
Z vráceného obrázku se bere jen to, co se uvnitř obdélníku opravdu změnilo, a uloží se jako
průhledná kulisa, kterou hra položí přesně na pozadí. Jedna úprava může nést víc kulis.

  kulisy_kap2.py predloha [id …]   výřez a výřez se značkami do tools/vzorky/predlohy/
  kulisy_kap2.py vloz <id> [verze] kulisy z docs/styl/vzorky/<id>_vNN.png do
                                   hra/grafika/mistnosti/ a jejich místa do kulisy_kap2.json
Zadání pro model jsou v tools/vzorky/zadani-kap2.json pod stejným id. Místa kulis pak do scén
zapíše `skici_kap2.py rozmisti`. Spouští se z kořene repozitáře; potřebuje Pillow, numpy a scipy.
"""
import json
import pathlib
import re
import sys

KOREN = pathlib.Path(__file__).resolve().parents[2]
PREDLOHY = KOREN / "tools" / "vzorky" / "predlohy"
VZORKY = KOREN / "docs" / "styl" / "vzorky"
MISTNOSTI = KOREN / "hra" / "grafika" / "mistnosti"
MISTA = pathlib.Path(__file__).with_name("kulisy_kap2.json")
VYREZ = 1024

# id úpravy → pozadí, místnost, levý horní roh výřezu v pozadí a kulisy s obdélníkem úpravy
# (x0, y0, x1, y1 v souřadnicích pozadí; pátý údaj "cely" vezme celý obdélník, hodí se pro
# jemnou kresbu, kterou by hledání změn nenašlo). Místnost x = pozadí x − (šířka pozadí − 1536) / 2.
UPRAVY = {
    "k2-staveniste-slon": {
        "pozadi": "staveniste.png", "mistnost": "Staveniste", "vyrez": (0, 0),
        "kulisy": {"SlonVBrane": (182, 392, 624, 842)},
    },
    "k2-staveniste-brana": {
        "pozadi": "staveniste.png", "mistnost": "Staveniste", "vyrez": (0, 0),
        "kulisy": {"BranaOtevrena": (182, 392, 624, 842)},
    },
    "k2-staveniste-lano-beton": {
        "pozadi": "staveniste.png", "mistnost": "Staveniste", "vyrez": (1300, 0),
        "kulisy": {"LanoNove": (1368, 500, 1545, 852), "Beton": (1890, 600, 2070, 878)},
    },
    "k2-staveniste-babicka": {
        "pozadi": "staveniste.png", "mistnost": "Staveniste", "vyrez": (2048, 0),
        "kulisy": {"Pradlo": (2345, 572, 2565, 720), "Buchta": (2566, 640, 2664, 728),
                   "BabickaMava": (2610, 440, 2815, 630)},
    },
    "k2-staveniste-zaclona": {
        "pozadi": "staveniste.png", "mistnost": "Staveniste", "vyrez": (2048, 0),
        "kulisy": {"Zaclona": (2662, 468, 2776, 616)},
    },
    "k2-hangar-kulisy": {
        "pozadi": "hangar.png", "mistnost": "Hangar", "vyrez": (760, 0),
        "kulisy": {"KrabiceVKokpitu": (905, 262, 992, 340), "MlznaPulka": (1300, 600, 1420, 770),
                   "GanttNaStene": (1322, 150, 1592, 352, "cely"), "CilNadTabuli": (1596, 190, 1764, 276)},
    },
    "k2-hangar-krabice": {
        "pozadi": "hangar.png", "mistnost": "Hangar", "vyrez": (760, 0),
        "kulisy": {"KrabiceNaTabuli": (1585, 268, 1775, 532)},
    },
    "k2-namesti-stit": {
        "pozadi": "namesti_den_siroke.png", "mistnost": "Namesti", "vyrez": (2400, 0),
        "kulisy": {"StitHospody": (2915, 395, 3065, 560)},
    },
}


def snake(nazev):
    return re.sub(r"(?<!^)(?=[A-Z])", "_", nazev).lower()


def predloha(idcka):
    from PIL import Image, ImageDraw
    for i in idcka or UPRAVY:
        u = UPRAVY[i]
        x0, y0 = u["vyrez"]
        vyrez = Image.open(MISTNOSTI / u["pozadi"]).convert("RGB").crop((x0, y0, x0 + VYREZ, y0 + VYREZ))
        vyrez.save(PREDLOHY / ("%s.png" % i))
        d = ImageDraw.Draw(vyrez)
        for (a, b, c, e) in (k[:4] for k in u["kulisy"].values()):
            d.rectangle([a - x0, b - y0, c - x0, e - y0], outline="#ff0000", width=6)
        vyrez.save(PREDLOHY / ("%s_znacka.png" % i))
        print("předloha", i, list(u["kulisy"]))


def _srovnej(a, b, mimo):
    """Upravený výřez b posune (o celé pixely) a přebarví tak, aby mimo místa úprav seděl na a."""
    import numpy as np
    from scipy import ndimage
    sa = ndimage.gaussian_filter(a.mean(-1), 2)[::2, ::2]
    sb = ndimage.gaussian_filter(b.mean(-1), 2)[::2, ::2]
    m = mimo[::2, ::2].copy()
    m[:8], m[-8:], m[:, :8], m[:, -8:] = False, False, False, False
    nej, posun = None, (0, 0)
    for dy in range(-5, 6):
        for dx in range(-5, 6):
            r = np.abs(sa - np.roll(sb, (dy, dx), (0, 1)))[m].mean()
            if nej is None or r < nej:
                nej, posun = r, (dy, dx)
    b = np.roll(b, (posun[0] * 2, posun[1] * 2), (0, 1))
    for k in range(3):
        x, y = b[..., k][mimo], a[..., k][mimo]
        sklon, usek = np.polyfit(x, y, 1)
        b[..., k] = b[..., k] * sklon + usek
    return b.clip(0, 255), posun


def vloz(i, verze=None):
    import numpy as np
    from PIL import Image
    from scipy import ndimage
    u = UPRAVY[i]
    x0, y0 = u["vyrez"]
    soubory = sorted(VZORKY.glob("%s_v*.png" % i))
    zdroj = VZORKY / ("%s_v%02d.png" % (i, int(verze))) if verze else soubory[-1]
    pozadi = Image.open(MISTNOSTI / u["pozadi"]).convert("RGB")
    a = np.asarray(pozadi.crop((x0, y0, x0 + VYREZ, y0 + VYREZ))).astype(float)
    b = np.asarray(Image.open(zdroj).convert("RGB").resize((VYREZ, VYREZ), Image.LANCZOS)).astype(float)
    mimo = np.ones(a.shape[:2], bool)
    for (p, q, r, s) in (k[:4] for k in u["kulisy"].values()):
        mimo[max(q - y0 - 20, 0):s - y0 + 20, max(p - x0 - 20, 0):r - x0 + 20] = False
    b, posun = _srovnej(a, b, mimo)
    rozdil = np.abs(ndimage.gaussian_filter(a, (4, 4, 0)) - ndimage.gaussian_filter(b, (4, 4, 0))).mean(-1)
    print("%s: %s, posun %s, střední rozdíl mimo úpravy %.1f" % (i, zdroj.name, posun, rozdil[mimo].mean()))
    mista = json.loads(MISTA.read_text()) if MISTA.exists() else {}
    odsazeni = (pozadi.width - 1536) // 2
    for nazev, obdelnik in u["kulisy"].items():
        p, q, r, s = obdelnik[:4]
        okno = np.zeros(a.shape[:2], bool)
        okno[q - y0:s - y0, p - x0:r - x0] = True
        m = (rozdil > 12) & okno
        m = ndimage.binary_opening(m, iterations=2)
        m = ndimage.binary_dilation(m, iterations=9) & okno
        m = ndimage.binary_fill_holes(m)
        if "cely" in obdelnik:
            m = okno
        elif m.sum() < 0.03 * okno.sum():
            print("  %s: změna se nenašla, beru celý obdélník" % nazev)
            m = okno
        # měkký okraj dovnitř masky, ať kulisa nepřesahuje obdélník úpravy
        alfa = ndimage.gaussian_filter(ndimage.binary_erosion(m, iterations=3).astype(float), 2.5)
        ys, xs = np.nonzero(alfa > 0.02)
        l, t, pr, d = xs.min(), ys.min(), xs.max() + 1, ys.max() + 1
        rgba = np.dstack([b[t:d, l:pr], alfa[t:d, l:pr] * 255]).clip(0, 255).astype(np.uint8)
        cil = MISTNOSTI / ("%s_%s.png" % (snake(u["mistnost"]), snake(nazev)))
        Image.fromarray(rgba, "RGBA").save(cil)
        stred = (int(round(x0 + (l + pr) / 2 - odsazeni)), int(round(y0 + (t + d) / 2)))
        mista.setdefault(u["mistnost"], {})[nazev] = list(stred)
        print("  %s: %d × %d, střed v místnosti %s, pokrytí obdélníku %d %%"
              % (cil.name, pr - l, d - t, stred, 100 * m.sum() / okno.sum()))
    MISTA.write_text(json.dumps(mista, ensure_ascii=False, indent=1, sort_keys=True) + "\n")


if __name__ == "__main__":
    if len(sys.argv) < 2 or sys.argv[1] not in ("predloha", "vloz"):
        sys.exit(__doc__)
    if sys.argv[1] == "predloha":
        predloha(sys.argv[2:])
    else:
        vloz(sys.argv[2], sys.argv[3] if len(sys.argv) > 3 else None)
