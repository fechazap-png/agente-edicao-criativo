---
name: aec-qa-entrega
description: QA, verificação e entrega do Agente de Edição Criativo. Checklist com uma evidência por item (quadros pretos ou congelados, contagem de quadros, cor da pele, zona segura, dados pessoais, LUFS e dBTP, Whisper no início e no fim, legenda contra nova transcrição), scripts de verificação em qa/, pacote de entrega (final 1080×1920 H.264+AAC 48 kHz 30 fps CFR, cópia WhatsApp < 10 MB, SRT, contact sheet, créditos de som), relato curto ao dono e memória do vídeo. Use SEMPRE que for conferir, verificar, revisar um render, "está pronto?", medir loudness, gerar cópia leve, entregar, enviar no WhatsApp, postar ou fechar um vídeo, mesmo que o usuário não diga "QA".
---

# aec-qa-entrega: checklist, verificação, entrega

## Onde estão os recursos

```bash
AEC_HOME="$(cat ~/.claude/skills/agente-edicao-criativo/AEC_HOME)"
```

Se o arquivo `AEC_HOME` não existir, rode `install.sh`. Os scripts de verificação ficam em `$AEC_HOME/scripts/qa/`: freeze, black, LUFS e zona segura. O segredo fica em `$AEC_HOME/scripts/scan-segredos.sh`. O checklist de cada projeto é `CHECKLIST.md`, copiado de `$AEC_HOME/templates/reel/CHECKLIST.md` por `novo-reel.sh`. As regras estão em `$AEC_HOME/references/regras-do-dono.md`. No repositório: [`../../references/regras-do-dono.md`](../../references/regras-do-dono.md).

## Regra de ouro

"Verificado" só vale com evidência: folha de quadros, medida ou log. O que não foi conferido, diga. Marque cada item do `CHECKLIST.md` do projeto e anote ao lado a evidência (arquivo, número ou linha de log).

## Checklist (um item = uma evidência)

**Imagem**
- Quadro 0 legível parado, porque é a capa. Evidência: folha do hook 0–6 s.
- 0 quadros pretos ou congelados. Evidência: `ffmpeg freezedetect/blackdetect` ou `scripts/qa/`.
- Contagem de quadros bate com o plano (ex.: 118,00 s = 3540 quadros a 30 fps). Evidência: `ffprobe`.
- Pele sem tom verde ou amarelo (matiz ≈ 41–42°, croma ≈ 20 num export Apple de referência) e sem degradê sujando o rosto.
- Texto dentro da zona segura (topo 220, base 420, direita 120 px), fora do trilho direito e da base de UI, fora de olhos e boca.
- Nenhum dado pessoal legível (telefone, e-mail, nome, endereço, Pix) em prints. Evidência: folha ampliada.
- Sem "exemplo ilustrativo", selo de IA ou logo errado. Celular vertical. Paleta e tipografia do sistema da peça.
- Cena com recorte: folha a 200% sobre branco. Borda suja reprova a cena, não o vídeo.
- Emendas escondidas, sem pulo visível. Transições só das famílias previstas.

**Áudio**
- Voz × vídeo dentro de ±5 ms. Loudness integrado ≈ −14/−15 LUFS, pico ≤ −3 dBTP. Evidência: earshot `measure`.
- Whisper no início e no fim do arquivo final, para saber quem fala onde (o clone não toca por cima dele).
- SFX com contagem e densidade ≤ ~0,7/s, hook sem golpe, nada sobre fala em janela protegida.
- Música e SFX com licença registrada. O que não tem licença é MAQUETE e não vai no final.

**Texto e legenda**
- Legenda conferida contra uma NOVA transcrição do vídeo final (palavras e tempos).
- As palavras do texto grande são palavras que ele fala, ou o cartão é claramente editorial.
- SRT gerado e conferido.

**Por script:** rode `scripts/qa/` (ou o `verifica*.py` do projeto) e mostre as linhas. O que o script não cobre, cubra com folha. Nos testes do repositório, os scripts aprovam um vídeo bom e reprovam um ruim em freeze, black, LUFS e zona segura.

## Pacote de entrega

1. `final/<nome>_1080x1920.mp4`: H.264 + AAC 48 kHz, 30 fps CFR. Nome pelo glossário quando houver eixos (`fnz_…_v<N>.mp4`).
2. Cópia WhatsApp < 10 MB: 2 passos, ~540–620 kbps + AAC 64k (720×1280 se precisar).
3. SRT, contact sheet, `CREDITOS-*.md` (som e licenças) e `docs/` com decisões e emendas.
4. Cópia para a pasta de entregas. No Mac é `~/Desktop/FECHA-NO-ZAP-VIDEO/90-entregas/<reel>/`; no ASUS, ver `references/ambientes.md`. É só cópia: render nunca no Desktop nem em pasta sincronizada.
5. Relato curto ao dono: duração, o que mudou, onde está e o que não foi conferido.
6. Envio ao chat pessoal dele no WhatsApp **só com OK** (passo a passo em `references/ambientes.md` §8). Para postar, confira o enquadramento 9:16 ("Cortar") e a prévia, e nunca exclua post.

## Relato ao dono

Curto, em pt-BR, com o resultado primeiro, sem checklist nem pendência devolvida a ele (regra "foco só no conteúdo"). Exemplo de forma: "v[N] pronta, [duração] s, [LUFS]. Mudou: [o quê]. Está em `final/…`. Não conferido: [item]."

## Memória do vídeo (ao fechar)

Salve uma memória do projeto com pasta, versão, duração, decisões do dono (com a frase dele), pendências e o que foi enviado ou aprovado. Acrescente uma linha no índice de memórias (`MEMORY.md`). Grave também em `docs/DECISOES.md` do projeto. Correção do dono que vale para todos os vídeos vira memória de feedback e atualização em `references/regras-do-dono.md`. Isso é o que faz o próximo chat começar do ponto certo.

## Antes de commit no repositório

Nunca entre vídeo, voz clonada, print ou chave. Rode `scripts/testar.sh` e `scripts/scan-segredos.sh`. Push só com OK do dono (ver `CLAUDE.md` do repositório).
