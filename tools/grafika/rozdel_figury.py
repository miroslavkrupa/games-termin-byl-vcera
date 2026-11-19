"""Rozdělí list s několika figurami na purpurovém pozadí na samostatné průhledné obrázky.

Použití: rozdel_figury.py <list.png> <cílová složka> <název1,název2,…> [stejné]
Figury se berou zleva doprava (největší souvislé plochy; drobné smítko se zahodí). S volbou
„stejné“ dostanou všechny obrázky stejně velké plátno a figury se v něm zarovnají na levý horní
roh svého obrysu: hodí se pro snímky jedné věci, která se mezi snímky nemá hýbat (mluvící kniha).
Bez ní se každá figura ořízne těsně. Potřebuje Pillow, numpy a scipy (viz vyrez.py)."""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).parent))
import numpy as np
from PIL import Image
from scipy import ndimage

from vyrez import vyrez


def rozdel(list_png, cil, nazvy, stejne=False):
    cil = pathlib.Path(cil)
    cil.mkdir(parents=True, exist_ok=True)
    im = vyrez(Image.open(list_png))
    alfa = np.asarray(im)[..., 3] > 40
    # spojit části, které k figuře patří, ale nedotýkají se jí (odlétlá kravata)
    spojene = ndimage.binary_dilation(alfa, iterations=3)
    lab, n = ndimage.label(spojene)
    plochy = ndimage.sum(alfa, lab, range(1, n + 1))
    poradi = sorted(np.argsort(plochy)[::-1][:len(nazvy)] + 1,
                    key=lambda i: ndimage.center_of_mass(lab == i)[1])
    vyrezy = []
    for i in poradi:
        maska = (lab == i) & alfa
        ys, xs = np.where(maska)
        x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
        kus = np.asarray(im).copy()
        kus[~(lab == i)] = 0
        vyrezy.append(Image.fromarray(kus[y0:y1, x0:x1], "RGBA"))
    if stejne:
        w, h = max(v.width for v in vyrezy), max(v.height for v in vyrezy)
        platna = []
        for v in vyrezy:
            p = Image.new("RGBA", (w, h), (0, 0, 0, 0))
            p.alpha_composite(v, (0, 0))
            platna.append(p)
        vyrezy = platna
    for nazev, v in zip(nazvy, vyrezy):
        v.save(cil / f"{nazev}.png")
        print(f"{cil / nazev}.png: {v.width}×{v.height}")


if __name__ == "__main__":
    if len(sys.argv) < 4:
        sys.exit(__doc__)
    rozdel(sys.argv[1], sys.argv[2], sys.argv[3].split(","), len(sys.argv) > 4)
