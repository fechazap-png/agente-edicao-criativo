#!/usr/bin/env python3
"""Confere se o texto de um quadro respeita a zona segura do Reels (1080x1920).

Margens proibidas: topo 220 px, base 420 px, direita 120 px (escaladas se o PNG tiver outro tamanho).

Heurística simples (sem OCR): dentro do retângulo informado (padrão: quadro inteiro), a cor de
fundo é o tom de cinza mais frequente; "pixel de texto" é todo pixel que difere desse fundo em mais
de --limiar níveis (0-255). Reprova se a caixa que envolve esses pixels invade alguma margem.
Funciona bem para texto/painel sobre fundo liso; com vídeo de fundo, passe um --retangulo justo
em volta do texto ou um quadro só com a camada de texto.

uso: verifica_zona_segura.py quadro.png [--retangulo x,y,l,a] [--limiar 60]
Saída 0 aprovado · 1 reprovado · 2 erro.
"""
import argparse
import json
import subprocess
import sys

REF_L, REF_A = 1080, 1920
TOPO, BASE, DIREITA = 220, 420, 120


def ler_cinza(png):
    p = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries",
                        "stream=width,height", "-of", "json", png], capture_output=True, text=True)
    s = json.loads(p.stdout)["streams"][0]
    l, a = int(s["width"]), int(s["height"])
    r = subprocess.run(["ffmpeg", "-v", "error", "-i", png, "-frames:v", "1", "-f", "rawvideo",
                        "-pix_fmt", "gray", "-"], capture_output=True)
    if r.returncode != 0 or len(r.stdout) != l * a:
        raise RuntimeError(r.stderr.decode("utf-8", "replace")[-500:])
    return l, a, r.stdout


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("png")
    ap.add_argument("--retangulo", help="x,y,largura,altura da área a analisar")
    ap.add_argument("--limiar", type=int, default=60)
    a = ap.parse_args()
    try:
        l, h, px = ler_cinza(a.png)
    except (RuntimeError, KeyError, IndexError, ValueError) as e:
        print("ERRO: não consegui ler %s: %s" % (a.png, e), file=sys.stderr)
        return 2

    x0, y0, rl, ra = 0, 0, l, h
    if a.retangulo:
        x0, y0, rl, ra = [int(v) for v in a.retangulo.split(",")]
    x1, y1 = min(l, x0 + rl), min(h, y0 + ra)

    hist = [0] * 256
    for y in range(y0, y1):
        for v in px[y * l + x0:y * l + x1]:
            hist[v] += 1
    fundo = hist.index(max(hist))

    # caixa dos pixels de texto
    bx0, by0, bx1, by1 = l, h, -1, -1
    for y in range(y0, y1):
        linha = px[y * l + x0:y * l + x1]
        xs = [i for i, v in enumerate(linha) if abs(v - fundo) > a.limiar]
        if xs:
            by0 = min(by0, y); by1 = max(by1, y)
            bx0 = min(bx0, x0 + xs[0]); bx1 = max(bx1, x0 + xs[-1])
    if by1 < 0:
        print("APROVADO: nenhum pixel de texto na área analisada.")
        return 0

    ex, ey = l / float(REF_L), h / float(REF_A)
    topo, base, direita = TOPO * ey, h - BASE * ey, l - DIREITA * ex
    falhas = []
    if by0 < topo:
        falhas.append("topo (texto em y=%d, limite %d)" % (by0, topo))
    if by1 >= base:
        falhas.append("base (texto até y=%d, limite %d)" % (by1, base))
    if bx1 >= direita:
        falhas.append("direita (texto até x=%d, limite %d)" % (bx1, direita))
    caixa = "caixa do texto x=%d..%d y=%d..%d" % (bx0, bx1, by0, by1)
    if falhas:
        print("REPROVADO: texto invade a zona proibida: %s; %s" % (", ".join(falhas), caixa))
        return 1
    print("APROVADO: %s" % caixa)
    return 0


if __name__ == "__main__":
    sys.exit(main())
