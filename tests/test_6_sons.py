#!/usr/bin/env python3
"""Teste 6: todo áudio de catalog/sounds/cc0 consta no manifesto como CC0-1.0,
e nenhum .mp3/.wav/.flac existe fora de catalog/sounds/cc0."""
import json
import os
import sys

REPO = os.environ.get("AEC_REPO") or os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CC0 = os.path.join(REPO, "catalog", "sounds", "cc0")
AUDIO = (".mp3", ".wav", ".flac")
if not os.path.isdir(CC0):
    print("PULADO: catalog/sounds/cc0 ainda não existe")
    sys.exit(77)

MANIF = os.path.join(CC0, "manifesto-cc0.json")
assert os.path.isfile(MANIF), "falta catalog/sounds/cc0/manifesto-cc0.json"
d = json.load(open(MANIF, encoding="utf-8"))
if isinstance(d, dict):
    d = next((v for v in d.values() if isinstance(v, list)), [])
licenca = {it.get("arquivo"): it.get("licenca") for it in d}

erros = []
for raiz, subdirs, arquivos in os.walk(REPO):
    subdirs[:] = [s for s in subdirs if s != ".git"]
    for a in arquivos:
        if not a.lower().endswith(AUDIO):
            continue
        caminho = os.path.join(raiz, a)
        if not caminho.startswith(CC0 + os.sep):
            erros.append("áudio fora do catálogo CC0: %s" % os.path.relpath(caminho, REPO))
            continue
        rel = os.path.relpath(caminho, CC0).replace(os.sep, "/")
        if licenca.get(rel) != "CC0-1.0":
            erros.append("sem CC0-1.0 no manifesto: %s" % rel)

for e in erros[:20]:
    print("FALHA:", e)
assert not erros, "%d problema(s) nos sons" % len(erros)
print("ok: %d arquivo(s) no manifesto" % len(licenca))
