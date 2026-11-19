#!/usr/bin/env python3
"""Zapíše hra/texty/mluvci.json: kdo říká kterou repliku (sloupec _mluvci tabulky textů).

Kapitola 2 a další říkají repliky přes K2.rekni(klíč): mluvčího nebere ze skriptu, ale z tabulky
textů, takže scénář a hra nemůžou mluvit každý jinak. Spouští se po změně textů (dělá to i
nastroje/pruchod.sh):  python3 hra/nastroje/mluvci.py
"""
import csv
import json
import pathlib

HRA = pathlib.Path(__file__).resolve().parent.parent
mluvci = {}
with (HRA / "texty" / "texty.csv").open(encoding="utf-8") as f:
    for radek in csv.DictReader(f):
        kdo = (radek.get("_mluvci") or "").strip()
        if kdo and not radek["keys"].startswith("ch1_"):
            mluvci[radek["keys"]] = kdo
cil = HRA / "texty" / "mluvci.json"
novy = json.dumps(mluvci, ensure_ascii=False, indent=0, sort_keys=True) + "\n"
if not cil.exists() or cil.read_text(encoding="utf-8") != novy:
    cil.write_text(novy, encoding="utf-8")
    print("Zapsáno %d mluvčích do %s" % (len(mluvci), cil.name))
