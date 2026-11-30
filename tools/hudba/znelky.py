#!/usr/bin/env python3
"""Znělka „správně“ pro minihry a souboj (hra/zvuk/efekty/spravne.ogg).

Použití: znelky.py [--vystup hra/zvuk/efekty]

Původní znělka z balíčku Kenney stoupala po celotónové stupnici a na konci klesla, takže
zněla nerozhodně až jako neúspěch. Tahle je složená stejnou syntézou jako hudba (sloz.py):
rychlý durový rozklad F dur nahoru (F A C F) a nahoře zazvoní celý akord. Tónina i nástroje
(marimba, pizzicato, vibrafon) jsou stejné jako v tématu hry.

Znělka „špatně“ zůstává z balíčku Kenney (klesá, hraje ji pizzicato).
Potřebuje numpy, scipy a soundfile."""
import argparse
import pathlib
import sys

import numpy as np

sys.path.insert(0, str(pathlib.Path(__file__).parent))
from sloz import SR, marimba, nota, pizzicato, uloz, vibrafon

KROK = 0.105                # rozestup tónů rozkladu ve vteřinách
DELKA = 1.25                # délka celé znělky
CIL_RMS_DB = -13.0          # o něco tišší než znělka „špatně“ (−12 dB): vibrafon zní déle
STROP = 0.9                 # nejvyšší dovolená špička


def spravne():
    y = np.zeros(int(DELKA * SR))

    def pridej(zvuk, kdy, hlasitost):
        i = int(kdy * SR)
        kus = zvuk[:len(y) - i]
        y[i:i + len(kus)] += kus * hlasitost

    rozklad = ["F5", "A5", "C6"]
    for k, ton in enumerate(rozklad):
        pridej(marimba(nota(ton), 0.2), k * KROK, 0.8)
        pridej(pizzicato(nota(ton) - 12, 0.2), k * KROK, 0.45)
    vrchol = len(rozklad) * KROK
    for ton, hlasitost in (("F6", 0.9), ("C6", 0.5), ("A5", 0.5), ("F5", 0.4)):
        pridej(vibrafon(nota(ton), 0.5, utlum=2.6, tremolo=6.0), vrchol, hlasitost)
    pridej(marimba(nota("F6"), 0.3), vrchol, 0.7)
    pridej(pizzicato(nota("F4"), 0.4), vrchol, 0.5)
    konec = int(0.12 * SR)
    y[-konec:] *= np.linspace(1.0, 0.0, konec)
    y *= 10 ** (CIL_RMS_DB / 20) / np.sqrt((y ** 2).mean())
    y *= min(1.0, STROP / np.abs(y).max())
    return np.column_stack([y, y])


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--vystup", default=str(pathlib.Path(__file__).resolve().parents[2] / "hra/zvuk/efekty"))
    arg = ap.parse_args()
    y = spravne()
    cesta = pathlib.Path(arg.vystup) / "spravne.ogg"
    uloz(cesta, y)
    print("%s: %.2f s, RMS %.1f dB, špička %.2f"
          % (cesta.name, len(y) / SR, 20 * np.log10(np.sqrt((y ** 2).mean())), np.abs(y).max()))
