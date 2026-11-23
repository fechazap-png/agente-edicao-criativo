#!/usr/bin/env python3
"""Teste 5: lint das skills. name == pasta, description presente, caminhos references/... existem.

Um caminho references/... vale se existir a partir da pasta da skill ou da raiz do repositório.
"""
import os
import re
import sys

REPO = os.environ.get("AEC_REPO") or os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SKILLS = os.path.join(REPO, "skills")
pastas = sorted(d for d in os.listdir(SKILLS) if os.path.isdir(os.path.join(SKILLS, d))) if os.path.isdir(SKILLS) else []
if not pastas:
    print("PULADO: skills/ ainda vazio")
    sys.exit(77)

REF = re.compile(r"references/[\w./-]*")
erros = []
for nome in pastas:
    base = os.path.join(SKILLS, nome)
    for raiz, _, arquivos in os.walk(base):
        for arq in arquivos:
            if not arq.endswith(".md"):
                continue
            caminho = os.path.join(raiz, arq)
            texto = open(caminho, encoding="utf-8").read()
            if arq == "SKILL.md" and raiz == base:
                m = re.match(r"^---\n(.*?)\n---", texto, re.S)
                fm = m.group(1) if m else ""
                n = re.search(r"^name:\s*(.+)$", fm, re.M)
                d = re.search(r"^description:\s*(.*)$", fm, re.M)
                if not n or n.group(1).strip().strip("'\"") != nome:
                    erros.append("%s: name diferente da pasta" % nome)
                if not d or not (d.group(1).strip() or re.search(r"^description:\s*[|>]", fm, re.M)):
                    erros.append("%s: description ausente" % nome)
            for ref in set(REF.findall(texto)):
                ref = ref.rstrip(".,")
                if not any(os.path.exists(os.path.join(b, ref)) for b in (base, REPO)):
                    erros.append("%s: caminho inexistente %s" % (os.path.relpath(caminho, REPO), ref))
    if not os.path.isfile(os.path.join(base, "SKILL.md")):
        erros.append("%s: sem SKILL.md" % nome)

for e in erros:
    print("FALHA:", e)
assert not erros, "%d problema(s) no lint das skills" % len(erros)
print("ok: %d skill(s)" % len(pastas))
