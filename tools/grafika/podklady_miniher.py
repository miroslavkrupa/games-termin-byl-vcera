"""Malované podklady miniher (D104): každá minihra má místo společného papíru vlastní předmět.

Model je kreslí na purpurovém pozadí (tools/vzorky/zadani-minihry.json, vzorky podklad-<název>).
Tenhle skript je vyřízne, zmenší na šířku okna minihry a uloží do hra/grafika/minihry/<název>.png.
Hra je používá jako devítidílnou texturu: ozdoby při okrajích zůstávají v původní velikosti
a roztahuje se jen prostý střed (okraje a vnitřní odsazení jsou v hra/game/obrazovky/styl.gd,
slovník PODKLADY).

  podklady_miniher.py [název …]     bez názvu zpracuje všechny, které už mají vzorek
  podklady_miniher.py prvky         lístky miniher z listu prvky-miniher do hra/grafika/gui/
                                    (kartotéční lístek, útržek, složka kartotéky) a spočítá tečkovanou
                                    linku, křídový rámeček a čáru a barevný lepicí lístek
Spouští se z kořene repozitáře; potřebuje Pillow, numpy a scipy (viz vyrez.py).
"""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).parent))
from PIL import Image

from vyrez import vyrez, zmensi

KOREN = pathlib.Path(__file__).resolve().parents[2]
VZORKY = KOREN / "docs" / "styl" / "vzorky"
CIL = KOREN / "hra" / "grafika" / "minihry"


# název → (šířka ve hře, svislé stlačení). Slon a mapa mají vysoké ozdobné pásy a hodně obsahu,
# proto se asi o sedminu stlačí na výšku (na kresbě to není poznat).
PODKLADY = {
    "papir": (1300, 1.0),
    "razeni": (1000, 1.0),
    "souboj": (1160, 1.0),
    "kdo_veli": (1120, 1.0),
    "slon": (1440, 1.0),
    "tabule": (1440, 1.0),
    "krabice": (1300, 1.0),
    "mapa": (1460, 0.86),
}


def zpracuj(nazev):
    soubory = sorted(VZORKY.glob("podklad-%s_v*.png" % nazev))
    if not soubory:
        return
    sirka, stlaceni = PODKLADY[nazev]
    im = vyrez(Image.open(soubory[-1]))
    im = im.crop(im.getbbox())
    im = zmensi(im, round(im.height * sirka / im.width))
    if stlaceni != 1.0:
        im = im.resize((im.width, round(im.height * stlaceni)), Image.LANCZOS)
    CIL.mkdir(parents=True, exist_ok=True)
    im.save(CIL / ("%s.png" % nazev))
    print("%s: %s → %d × %d" % (nazev, soubory[-1].name, im.width, im.height))


# lístek → výřez v listu prvky-miniher; ve hře jsou to devítidílné textury (Styl.LISTKY_SAD)
PRVKY = {
    "listek_karta": (80, 85, 740, 495),
    "listek_utrzek": (805, 80, 1465, 490),
}
MERITKO_PRVKU = 0.25


def kreslene():
    """Prvky, které se nemalují, ale počítají: tečkovaná linka formuláře (dlaždice, hra ji klade
    vedle sebe) a rámeček nakreslený křídou pro pole na černé tabuli (devítidílná textura)."""
    import numpy as np
    from scipy import ndimage
    gui = KOREN / "hra" / "grafika" / "gui"
    linka = np.zeros((6, 12, 4), np.uint8)
    linka[2:5, 1:6] = (74, 46, 20, 215)
    linka[2, 1], linka[2, 5], linka[4, 1], linka[4, 5] = [(74, 46, 20, 90)] * 4
    Image.fromarray(linka, "RGBA").save(gui / "linka.png")
    n, okraj, polomer = 128, 9.0, 14.0
    yy, xx = np.mgrid[0:n, 0:n].astype(float)
    # vzdálenost od obrysu zaobleného obdélníku
    dx = np.maximum(np.abs(xx - (n - 1) / 2) - ((n - 1) / 2 - okraj - polomer), 0)
    dy = np.maximum(np.abs(yy - (n - 1) / 2) - ((n - 1) / 2 - okraj - polomer), 0)
    vzdalenost = np.abs(np.hypot(dx, dy) - polomer)
    nahoda = np.random.default_rng(3)
    zrno = ndimage.gaussian_filter(nahoda.random((n, n)), 0.7)
    zrno = (zrno - zrno.min()) / (zrno.max() - zrno.min())
    tah = np.clip(1.0 - vzdalenost / 3.2, 0, 1) * np.clip(0.35 + 1.5 * zrno, 0, 1)
    krida = np.zeros((n, n, 4), np.uint8)
    krida[..., :3] = (244, 241, 230)
    krida[..., 3] = (tah * 235).astype(np.uint8)
    Image.fromarray(krida, "RGBA").save(gui / "pole_krida.png")
    # tah křídou (dlaždice, hra ji klade za sebe): kříž mezi kvadranty na černé tabuli
    s, v = 256, 12
    zrno = ndimage.gaussian_filter(nahoda.random((v, s)), (0.6, 1.4))
    zrno = (zrno - zrno.min()) / (zrno.max() - zrno.min())
    profil = np.clip(1.0 - np.abs(np.arange(v) - (v - 1) / 2) / 4.2, 0, 1)[:, None]
    cara = np.zeros((v, s, 4), np.uint8)
    cara[..., :3] = (244, 241, 230)
    cara[..., 3] = (np.clip(profil * (0.3 + 1.5 * zrno), 0, 1) * 235).astype(np.uint8)
    Image.fromarray(cara, "RGBA").save(gui / "cara_krida.png")
    # lepicí lístek (barvu dává hra odstínem): světlý čtverec s tmavším lepicím proužkem nahoře,
    # tenkým obrysem a ohnutým rohem vpravo dole
    n = 72
    listek = np.zeros((n, n, 4), np.uint8)
    listek[..., :3] = (255, 252, 240)
    listek[:14, :, :3] = (242, 238, 222)
    listek[..., 3] = 255
    yy, xx = np.mgrid[0:n, 0:n]
    roh = (xx + yy) > (2 * n - 16)
    listek[roh, :3] = (226, 220, 200)
    listek[(xx + yy) > (2 * n - 6), 3] = 0
    okraj_l = (xx < 2) | (yy < 2) | (xx >= n - 2) | (yy >= n - 2) | (np.abs(xx + yy - (2 * n - 16)) < 2) & (xx + yy <= 2 * n - 6)
    listek[okraj_l & (listek[..., 3] > 0), :3] = (120, 96, 60)
    Image.fromarray(listek, "RGBA").save(gui / "listek_stitek.png")
    print("linka.png, pole_krida.png, cara_krida.png, listek_stitek.png")


def prvky():
    import numpy as np
    kreslene()
    cele = vyrez(Image.open(sorted(VZORKY.glob("prvky-miniher_v*.png"))[-1]))
    # Složka kartotéky (list prvky-kartoteka v02: závěsná složka ze dvou listů s háčky): záložka
    # se štítkem a tělo zvlášť. Hra kreslí tělo v perspektivě šuplíku (vzadu užší), záložky střídá
    # vlevo, uprostřed a vpravo a barvu dává odstínem. Pod vyříznutou záložkou se horní hrana
    # zadního listu doplní kusem téže hrany odjinud.
    slozka = vyrez(Image.open(sorted(VZORKY.glob("prvky-kartoteka_v*.png"))[-1]))
    # záložka i s kouskem zadního listu pod ní: štítek na ni zasahuje pod horní hranu listu
    zalozka = slozka.crop((332, 134, 748, 244))
    zmensi(zalozka, 60).save(CIL / "slozka_zalozka.png")
    telo = slozka.crop((36, 198, 1494, 866))
    hrana = telo.crop((800 - 36, 0, 1210 - 36, 22))
    telo.paste(hrana, (338 - 36, 0))
    telo = zmensi(telo, round(telo.height * 0.64))
    telo.save(CIL / "slozka_telo.png")
    print("slozka_zalozka.png", zmensi(zalozka, 60).size, "slozka_telo.png", telo.size)
    # Šuplík (podklad-razeni v03): přední deska zvlášť, hra ji kreslí přes složky, aby v šuplíku
    # stály. Vypíše i koleje pro zavěšení složek v bodech zmenšeného obrázku.
    suplik_zdroj = vyrez(Image.open(sorted(VZORKY.glob("podklad-razeni_v*.png"))[-1]))
    x0, y0, x1, y1 = suplik_zdroj.getbbox()
    m = PODKLADY["razeni"][0] / (x1 - x0)
    suplik = Image.open(CIL / "razeni.png")
    predek_y = round((566 - y0) * m)
    suplik.crop((0, predek_y, suplik.width, suplik.height)).save(CIL / "suplik_predek.png")
    koleje = {k: (round((x - x0) * m), round((y - y0) * m)) for k, (x, y) in
              {"leva_zad": (252, 48), "leva_pred": (72, 572), "prava_zad": (1270, 48), "prava_pred": (1462, 572)}.items()}
    print("suplik_predek.png od y", predek_y, "šuplík", suplik.size, "koleje", koleje)
    for nazev, box in PRVKY.items():
        im = cele.crop(box)
        im = im.crop(im.getbbox())
        if nazev == "listek_karta":
            # dírka u dolního okraje by se při roztažení lístku do šířky zdeformovala: zalepit
            a = np.asarray(im).copy()
            h, w = a.shape[:2]
            dole = a[int(h * 0.82):int(h * 0.97), int(w * 0.4):int(w * 0.6)]
            vzor = a[int(h * 0.6):int(h * 0.75), int(w * 0.4):int(w * 0.6)]
            dole[...] = vzor[:dole.shape[0], :dole.shape[1]]
            im = Image.fromarray(a, "RGBA")
        im = zmensi(im, round(im.height * MERITKO_PRVKU))
        im.save(KOREN / "hra" / "grafika" / "gui" / ("%s.png" % nazev))
        print(nazev, im.size)


if __name__ == "__main__":
    if sys.argv[1:] == ["prvky"]:
        prvky()
        sys.exit(0)
    for n in sys.argv[1:] or PODKLADY:
        zpracuj(n)
