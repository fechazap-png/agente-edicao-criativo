#!/usr/bin/env python3
"""Reprova vídeo com quadros pretos ou congelados (ffmpeg blackdetect + freezedetect).

uso: verifica_freeze_black.py video.mp4 [--freeze-seg 0.5] [--preto-seg 0.1]
Saída 0 aprovado · 1 reprovado · 2 erro.
"""
import argparse
import re
import subprocess
import sys


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("video")
    ap.add_argument("--freeze-seg", type=float, default=0.5, help="duração mínima de congelamento (s)")
    ap.add_argument("--preto-seg", type=float, default=0.1, help="duração mínima de tela preta (s)")
    a = ap.parse_args()

    filtro = "freezedetect=n=-60dB:d=%s,blackdetect=d=%s:pix_th=0.10" % (a.freeze_seg, a.preto_seg)
    r = subprocess.run(["ffmpeg", "-hide_banner", "-nostats", "-i", a.video, "-vf", filtro,
                        "-an", "-f", "null", "-"], capture_output=True, text=True)
    if r.returncode != 0:
        print("ERRO: ffmpeg falhou ao ler %s\n%s" % (a.video, r.stderr[-800:]), file=sys.stderr)
        return 2

    pretos = re.findall(r"black_start:([\d.]+) black_end:([\d.]+)", r.stderr)
    congelados = re.findall(r"freeze_start: ([\d.]+)", r.stderr)
    for ini, fim in pretos:
        print("REPROVADO: tela preta de %ss a %ss" % (ini, fim))
    for ini in congelados:
        print("REPROVADO: quadro congelado a partir de %ss" % ini)
    if pretos or congelados:
        return 1
    print("APROVADO: sem tela preta nem quadro congelado.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
