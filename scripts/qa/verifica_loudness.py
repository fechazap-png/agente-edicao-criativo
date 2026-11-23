#!/usr/bin/env python3
"""Confere loudness para Reels (ffmpeg loudnorm, medição EBU R128).

Reprova se o integrado estiver fora de -16..-13 LUFS ou o pico verdadeiro passar de -3 dBTP.
uso: verifica_loudness.py arquivo [--min -16] [--max -13] [--pico -3]
Saída 0 aprovado · 1 reprovado · 2 erro.
"""
import argparse
import json
import re
import subprocess
import sys


def medir(caminho):
    r = subprocess.run(["ffmpeg", "-hide_banner", "-nostats", "-i", caminho, "-vn",
                        "-af", "loudnorm=print_format=json", "-f", "null", "-"],
                       capture_output=True, text=True)
    m = re.search(r"\{[^{}]*\"input_i\"[^{}]*\}", r.stderr)
    if r.returncode != 0 or not m:
        raise RuntimeError(r.stderr[-800:])
    d = json.loads(m.group(0))
    return float(d["input_i"]), float(d["input_tp"])


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("arquivo")
    ap.add_argument("--min", type=float, default=-16.0)
    ap.add_argument("--max", type=float, default=-13.0)
    ap.add_argument("--pico", type=float, default=-3.0)
    a = ap.parse_args()
    try:
        lufs, tp = medir(a.arquivo)
    except (RuntimeError, ValueError) as e:
        print("ERRO: não consegui medir %s\n%s" % (a.arquivo, e), file=sys.stderr)
        return 2

    ok = True
    if not (a.min <= lufs <= a.max):
        print("REPROVADO: integrado %.1f LUFS (alvo %.0f a %.0f)" % (lufs, a.min, a.max))
        ok = False
    if tp > a.pico:
        print("REPROVADO: pico %.1f dBTP (máximo %.0f)" % (tp, a.pico))
        ok = False
    if ok:
        print("APROVADO: %.1f LUFS, pico %.1f dBTP" % (lufs, tp))
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
