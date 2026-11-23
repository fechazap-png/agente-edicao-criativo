#!/usr/bin/env bash
# Varre arquivos de texto atrás de segredos e dados pessoais. Uso também como pré-commit.
# uso: scan-segredos.sh [pasta]     (padrão: raiz do repositório)
# Saída 0 limpo · 1 achou algo (mostra arquivo:linha e o valor mascarado).
#
# Em repositório git, varre o que o git rastreia ou rastrearia (respeita .gitignore).
# Ignora .git e catalog/sounds. Arquivos binários e maiores que 2 MB ficam de fora.
# Padrões com limite de palavra para evitar falso positivo (ex.: "desenhado" não dispara).
# Telefone: só formatos com DDD reconhecível ((11) 9..., +55 11 9..., 11 9xxxx-xxxx).
# CPF/CNPJ: só formatados (com pontos e traço). E-mail de example.com/.org é ignorado.
set -u

AQUI="$(cd "$(dirname "$0")" && pwd)"
PASTA="${1:-$(dirname "$AQUI")}"
[ -d "$PASTA" ] || { echo "ERRO: pasta $PASTA não existe." >&2; exit 2; }

exec python3 - "$PASTA" <<'PY'
import os, re, subprocess, sys

raiz = os.path.abspath(sys.argv[1])

# Literais quebrados de propósito para este arquivo não acusar a si mesmo.
PADROES = [
    ("chave sk-", re.compile(r"\bsk-[A-Za-z0-9_-]{20,}")),
    ("chave ElevenLabs", re.compile(r"\bxi" r"-api\b")),
    ("token GitHub", re.compile(r"\bghp_[A-Za-z0-9]{20,}")),
    ("chave AWS", re.compile(r"\bAKIA[0-9A-Z]{16}\b")),
    ("caminho da chave ElevenLabs", re.compile(r"\.config/" r"elevenlabs\b")),
    ("telefone", re.compile(
        r"(?:\+55\s?)?\(\d{2}\)\s?9?\d{4}[-\s]?\d{4}\b"
        r"|\+55\s?\d{2}\s?9?\d{4}[-\s]?\d{4}\b"
        r"|\b\d{2}\s9\d{4}-\d{4}\b")),
    ("e-mail", re.compile(r"\b[A-Za-z0-9._%+-]+@(?!example\.(?:com|org)\b)[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}\b")),
    ("CPF (Pix)", re.compile(r"\b\d{3}\.\d{3}\.\d{3}-\d{2}\b")),
    ("CNPJ (Pix)", re.compile(r"\b\d{2}\.\d{3}\.\d{3}/\d{4}-\d{2}\b")),
    ("chave Pix aleatória", re.compile(r"\b[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}\b", re.I)),
]

def arquivos():
    try:
        out = subprocess.run(["git", "-C", raiz, "ls-files", "-co", "--exclude-standard", "-z"],
                             capture_output=True, check=True).stdout
        for rel in out.decode("utf-8", "replace").split("\0"):
            if rel:
                yield rel
        return
    except Exception:
        pass
    for d, subdirs, nomes in os.walk(raiz):
        subdirs[:] = [s for s in subdirs if s != ".git"]
        for n in nomes:
            yield os.path.relpath(os.path.join(d, n), raiz)

def mascara(v):
    return v[:4] + "…" if len(v) > 6 else "…"

achados = 0
for rel in arquivos():
    relp = rel.replace(os.sep, "/")
    if relp.startswith(".git/") or "/.git/" in relp or relp.startswith("catalog/sounds/"):
        continue
    caminho = os.path.join(raiz, rel)
    try:
        if not os.path.isfile(caminho) or os.path.getsize(caminho) > 2 * 1024 * 1024:
            continue
        with open(caminho, "rb") as fh:
            dados = fh.read()
    except OSError:
        continue
    if b"\0" in dados[:8192]:
        continue
    texto = dados.decode("utf-8", "replace")
    for i, linha in enumerate(texto.splitlines(), 1):
        for tipo, rx in PADROES:
            for m in rx.finditer(linha):
                print("%s:%d: %s: %s" % (relp, i, tipo, mascara(m.group(0))))
                achados += 1

if achados:
    print("\nBLOQUEADO: %d ocorrência(s) suspeita(s). Remova antes de commitar." % achados, file=sys.stderr)
    sys.exit(1)
print("Nenhum segredo encontrado.")
PY
