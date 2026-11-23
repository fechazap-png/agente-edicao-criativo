#!/usr/bin/env python3
"""Confere o pacote de entrega em final/.

- final/*_1080x1920.mp4: H.264, 1080x1920, AAC 48 kHz, 30 fps CFR (r_frame_rate == avg_frame_rate == 30).
- Cópia WhatsApp: toda outra .mp4 em final/ (ex.: <nome>_whatsapp.mp4); precisa existir e ter < 10 MB.

uso: verifica_pacote.py pasta-do-reel-ou-final
Saída 0 aprovado · 1 reprovado · 2 erro.
"""
import glob
import json
import os
import subprocess
import sys

LIMITE_WA = 10 * 1024 * 1024


def sondar(caminho):
    r = subprocess.run(["ffprobe", "-v", "error", "-show_streams", "-of", "json", caminho],
                       capture_output=True, text=True)
    if r.returncode != 0:
        raise RuntimeError(r.stderr.strip())
    return json.loads(r.stdout)["streams"]


def conferir_master(caminho):
    falhas = []
    ss = sondar(caminho)
    v = next((s for s in ss if s.get("codec_type") == "video"), None)
    au = next((s for s in ss if s.get("codec_type") == "audio"), None)
    if not v:
        return ["sem faixa de vídeo"]
    if v.get("codec_name") != "h264":
        falhas.append("vídeo %s (precisa h264)" % v.get("codec_name"))
    if (v.get("width"), v.get("height")) != (1080, 1920):
        falhas.append("tamanho %sx%s (precisa 1080x1920)" % (v.get("width"), v.get("height")))
    if v.get("r_frame_rate") != "30/1" or v.get("avg_frame_rate") != "30/1":
        falhas.append("fps %s/%s (precisa 30 CFR)" % (v.get("r_frame_rate"), v.get("avg_frame_rate")))
    if not au:
        falhas.append("sem faixa de áudio")
    else:
        if au.get("codec_name") != "aac":
            falhas.append("áudio %s (precisa aac)" % au.get("codec_name"))
        if au.get("sample_rate") != "48000":
            falhas.append("áudio a %s Hz (precisa 48000)" % au.get("sample_rate"))
    return falhas


def main():
    if len(sys.argv) != 2:
        print(__doc__, file=sys.stderr)
        return 2
    pasta = sys.argv[1]
    if os.path.isdir(os.path.join(pasta, "final")):
        pasta = os.path.join(pasta, "final")
    mp4s = sorted(glob.glob(os.path.join(pasta, "*.mp4")))
    masters = [m for m in mp4s if m.endswith("_1080x1920.mp4")]
    copias = [m for m in mp4s if m not in masters]

    ok = True
    if not masters:
        print("REPROVADO: nenhum *_1080x1920.mp4 em %s" % pasta)
        ok = False
    for m in masters:
        try:
            falhas = conferir_master(m)
        except RuntimeError as e:
            print("ERRO: ffprobe falhou em %s: %s" % (m, e), file=sys.stderr)
            return 2
        nome = os.path.basename(m)
        if falhas:
            print("REPROVADO: %s: %s" % (nome, "; ".join(falhas)))
            ok = False
        else:
            print("OK: %s" % nome)
    if not copias:
        print("REPROVADO: falta a cópia WhatsApp (outra .mp4 em final/, ex.: <nome>_whatsapp.mp4)")
        ok = False
    for c in copias:
        mb = os.path.getsize(c) / 1048576.0
        if os.path.getsize(c) >= LIMITE_WA:
            print("REPROVADO: %s tem %.1f MB (WhatsApp precisa < 10 MB)" % (os.path.basename(c), mb))
            ok = False
        else:
            print("OK: %s (%.1f MB)" % (os.path.basename(c), mb))
    print("APROVADO: pacote completo." if ok else "Pacote REPROVADO.")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
