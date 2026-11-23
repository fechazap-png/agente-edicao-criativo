---
name: aec-som
description: Sound design do Agente de Edição Criativo: efeitos sonoros (SFX), trilha, ducking, mixagem com a voz (inclusive clonada), loudness −14/−15 LUFS com pico ≤ −3 dBTP e retime de 1,2–1,3×. Som vem só de arquivos reais: catálogo CC0 incluído no repositório e Mixkit baixado por manifesto; nunca de API de geração. Use SEMPRE que a tarefa envolver SFX, whoosh, impacto, riser, fundo musical, trilha, "som ruim/exagerado/vazio", acelerar a fala, refazer o áudio, conferir quem fala onde ou medir loudness, mesmo que o pedido não diga "sound design".
---

# aec-som: efeitos sonoros e música

## Onde estão os recursos

```bash
AEC_HOME="$(cat ~/.claude/skills/agente-edicao-criativo/AEC_HOME)"
```

Se o arquivo `AEC_HOME` não existir, rode `install.sh`. Os sons ficam em `$AEC_HOME/catalog/sounds/cc0/`:
- `uisfx/` tem 4 estilos × 78 sons.
- `openverse/` tem os sons CC0 do Openverse.
- `manifesto-cc0.json` registra arquivo, licença, origem, bytes e sha256.
- `LICENSE-AUDIO` e `LICENSE` acompanham os arquivos.

O Mixkit vem só por `$AEC_HOME/catalog/manifesto-mixkit.json` (nome, link, licença) e `$AEC_HOME/scripts/baixar-mixkit.sh`. As regras de som estão em `$AEC_HOME/references/regras-do-dono.md` §Som. No repositório: [`../../references/regras-do-dono.md`](../../references/regras-do-dono.md).

## Regras duras (do dono)

1. **API só para narração.** SFX e música são arquivos reais de bancos livres. Já se gastaram créditos gerando SFX por API antes desta regra: não repetir. Sons sintetizados por código (por exemplo, o banco do earshot) só entram com OK explícito.
2. **Poucos efeitos, cada um com função visual.** Densidade de até ~0,7/s (a skill antiga dizia 0,6/s; vale a regra do dono, ~0,7). Comuns entre −10 e −14 dB, impacto final em ~−5 dB. **Hook sem golpe**: no máximo um whoosh. Nada de golpe de trilha no quadro 0. Excesso já foi reprovado: no Reel 13 foram 121 cues em 66 s, chamados de "exagerado".
3. **Nada agudo de "jogo antigo"** (Reel 35). Aprovados: whoosh de transição e som de texto saindo. Reprovados: pops de bolha, plins, ticks, dings, glock, moedas de jogo, qualquer som brilhante ou sintético. Se um acento for mesmo necessário, use um som grave e real (baque surdo em madeira, papel, ar) e ouça antes no earshot (`describe`/`realness`). Na dúvida, sem som.
4. **Música famosa não entra**, porque o Instagram silencia.
5. **Voz clonada:** confira por Whisper o início e o fim do arquivo mixado (bug do Reel 12: a voz tocou duplicada, por cima da fala dele).
6. **Licença registrada** em `docs/licencas.md` ou `CREDITOS-*.md`. O que não tem licença é MAQUETE e nunca vai para `final/`.

## Fontes

| Fonte | Licença | Uso |
|---|---|---|
| `catalog/sounds/cc0/` (uisfx + openverse) | CC0 | incluída no repositório, uso livre |
| Mixkit | SFX/Music Free License: comercial, sem atribuição, **não redistribuir o arquivo puro** | só por manifesto, cada máquina baixa o seu com `baixar-mixkit.sh` |
| Openverse / Freesound | só CC0 ou domínio público | baixar para `work/sfx-openverse/` do projeto, com créditos |
| Sonniss GDC | royalty-free; proíbe redistribuir e treinar IA | 7,47 GB, só com OK do dono |
| Pixabay | Pixabay Content License | complemento |

`scripts/testar.sh` falha se aparecer no repositório um áudio fora do manifesto CC0.

## Vocabulário de transição ↔ som

- O whoosh dura o tamanho do movimento.
- O riser termina ANTES do corte.
- O impacto cai exatamente no corte; camadas secundárias ficam alguns quadros depois.
- Glitch é curto (< 0,2 s).
- Transição lenta ou fluida não leva som: deixe a trilha respirar.
- Som esparso e sincronizado, com a trilha abaixada sob a voz (ducking).

## Receita de mixagem

- **Voz primeiro.** Cadeia de voz gravada: highpass 75 Hz → afftdn suave → EQ (−2 dB em 250 Hz, +2 dB em 3,2 kHz) → compressor 2,5:1 → limiter → loudnorm em 2 passadas.
- **Stems na posição certa.** Cada stem vira WAV já no tempo final e só é somado no fim. **Não use `adelay` nem `loudnorm` por stem dentro do filtergraph com `amix`**: isso joga o mono para t=0. O clone ganha silêncio físico na frente (`anullsrc` + `concat`).
- **Linha do tempo.** Escreva os cues em tempo ABSOLUTO do projeto e mapeie: `mapa(t) = (t se t ≤ cutA senão t − cutB + cutA) / velocidade`.
- **Trilha.** Estime o BPM (librosa) e ajuste o andamento (`atempo` ≈ 1,0) para a grade cair nos cortes principais. Use o trecho de graves mais estáveis, com fade-out de 1,4 s. A trilha fica ~10 dB abaixo da voz.
- **Ducking.** `sidechaincompress` da trilha pela voz (threshold 0,03, ratio 6, attack 12, release 350), trilha em −8 dB com leve corte em 1,5 kHz.
- **Master.** `alimiter` + `loudnorm` com alvo de **−14/−15 LUFS integrado, pico ≤ −3 dBTP**. A receita antiga do Reel 15 usava TP −1,2; a meta do repositório é −3 dBTP. Meça com earshot `measure`.

## Retime de 1,2–1,3×

- **Voz:** `atempo=1.3` (ou 1,2), no mesmo tom e sem efeito "esquilo".
- **Vídeo exato:** renderize a `30/velocidade` fps (1,3× = `300/13` fps; 1,2× = 25 fps), emende por número de quadro e reproduza a 30 fps (`setpts=N/30/TB`). Assim não sobra quadro repetido nem perdido.
- **Pessoa gravada:** componha em 1,0× e acelere no fim (`setpts/1,3` + fps 30 CFR).

## Conferir (o agente não ouve)

1. earshot `measure`: LUFS e dBTP.
2. earshot `timeline`: SFX × cortes.
3. Whisper no início e no fim: a fala começa certo e termina completa.
4. Contagem e densidade de SFX dentro da regra.

## Skills de terceiros

`real-sfx` (encaixa SFX reais no quadro exato, gera WAV separado e um relatório de dobra e mascaramento; aponte as bibliotecas para `catalog/sounds/cc0/` e para o Mixkit baixado), `hyperframes-audio`. Cite pelo nome, sem copiar.
