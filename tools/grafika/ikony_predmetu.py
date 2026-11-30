"""Ikony předmětů z listů 3 × 3 na purpurovém pozadí (D104).

Listy jsou v tools/vzorky/zadani-ikony.json (vzorky ikony-a, -b, -c; pole "predmety" říká,
který předmět je ve které buňce, zleva doprava a shora dolů). Skript list vyřízne z purpurové,
každou kresbu přiřadí buňce podle těžiště, ořízne ji, vystředí do čtverce a uloží jako
hra/grafika/predmety/<předmět>.png (128 × 128 jako dosavadní ikony).

  ikony_predmetu.py [id listu …]    bez id zpracuje všechny listy, které už mají vzorek
Spouští se z kořene repozitáře; potřebuje Pillow, numpy a scipy (viz vyrez.py).
"""
import json
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).parent))
import numpy as np
from PIL import Image
from scipy import ndimage

from vyrez import vyrez, zmensi

KOREN = pathlib.Path(__file__).resolve().parents[2]
VZORKY = KOREN / "docs" / "styl" / "vzorky"
CIL = KOREN / "hra" / "grafika" / "predmety"
SPEC = KOREN / "tools" / "vzorky" / "zadani-ikony.json"
VELIKOST = 128
OKRAJ = 4


def zpracuj(polozka):
    soubory = sorted(VZORKY.glob("%s_v*.png" % polozka["id"]))
    if not soubory:
        return
    cele = vyrez(Image.open(soubory[-1]))
    a = np.asarray(cele).copy()
    # zbytky purpurového pozadí ve stínech a v prachu kolem kresby (křída): žádná ikona fialovou nemá
    r, g, b = (a[..., k].astype(int) for k in range(3))
    a[(r - g > 28) & (b - g > 28), 3] = 0
    alfa = a[..., 3] > 40
    # části jedné kresby, které se nedotýkají (kapky, pára), se spojí rozšířením masky
    lab, n = ndimage.label(ndimage.binary_dilation(alfa, iterations=10))
    bunka = (cele.width / 3, cele.height / 3)
    tezi = ndimage.center_of_mass(alfa, lab, range(1, n + 1))
    plochy = ndimage.sum(alfa, lab, range(1, n + 1))
    for i, nazev in enumerate(polozka["predmety"]):
        sl, ra = i % 3, i // 3
        maska = np.zeros(alfa.shape, bool)
        for k, (y, x) in enumerate(tezi):
            if plochy[k] > 60 and int(x // bunka[0]) == sl and int(y // bunka[1]) == ra:
                maska |= lab == k + 1
        maska &= alfa
        if not maska.any():
            print("POZOR: v buňce %d není nic (%s)" % (i + 1, nazev))
            continue
        ys, xs = np.nonzero(maska)
        kus = a[ys.min():ys.max() + 1, xs.min():xs.max() + 1].copy()
        kus[~maska[ys.min():ys.max() + 1, xs.min():xs.max() + 1]] = 0
        im = Image.fromarray(kus, "RGBA")
        m = (VELIKOST - 2 * OKRAJ) / max(im.size)
        im = zmensi(im, max(1, round(im.height * m)))
        ctverec = Image.new("RGBA", (VELIKOST, VELIKOST), (0, 0, 0, 0))
        ctverec.alpha_composite(im, ((VELIKOST - im.width) // 2, (VELIKOST - im.height) // 2))
        ctverec.save(CIL / ("%s.png" % nazev))
        print("%s: %s buňka %d → %d × %d" % (nazev, soubory[-1].name, i + 1, im.width, im.height))


if __name__ == "__main__":
    spec = json.loads(SPEC.read_text())
    for polozka in spec["vzorky"]:
        if not sys.argv[1:] or polozka["id"] in sys.argv[1:]:
            zpracuj(polozka)
