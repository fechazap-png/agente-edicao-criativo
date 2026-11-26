---
name: agente-edicao-criativo
description: Orquestrador do Agente de Edição Criativo. Leva um vídeo do pedido à entrega em 7 fases (intake, diagnóstico, direção, montagem, áudio, QA, entrega), escolhe o tipo de peça e o motor (HyperFrames, Remotion ou ffmpeg) e chama as skills aec-motion, aec-som, aec-formatos, aec-legenda-zoom e aec-qa-entrega. Use SEMPRE que o pedido envolver criar, editar, cortar, legendar, animar, "dar motion", montar Reel, anúncio ou VSL, refazer um vídeo (v2), copiar o estilo de um vídeo de referência, texto atrás da pessoa, mockup de celular animado, mixar áudio, conferir um render ou começar um reel novo, mesmo que o usuário não diga "skill", "agente" nem o nome da ferramenta.
---

# Agente de Edição Criativo (orquestrador)

## Onde estão os recursos

As skills ficam instaladas em `~/.claude/skills` e não enxergam o repositório. Antes de tudo:

```bash
AEC_HOME="$(cat ~/.claude/skills/agente-edicao-criativo/AEC_HOME)"
```

Se o arquivo `AEC_HOME` não existir, rode `install.sh` do repositório. Use `$AEC_HOME/references`, `$AEC_HOME/scripts`, `$AEC_HOME/templates` e `$AEC_HOME/catalog`. Dentro do repositório, as mesmas referências estão em [`../../references/`](../../references/).

Scripts (no Windows, use os equivalentes `.ps1` em `$AEC_HOME\scripts\windows\`, via `powershell -ExecutionPolicy Bypass -File`): `novo-reel.sh`, `trava-render.sh`, `vigia-render.sh`, `doctor.sh`, `scan-segredos.sh`, `testar.sh`, `qa/`.

## Para que serve

Ele não substitui as especialistas: decide quando chamá-las e define a barra de qualidade. Quase todo o retrabalho nos vídeos anteriores veio de quatro coisas evitáveis:
- estilo escolhido "no olho" em vez de medido na referência;
- montagem começada antes de existir uma linha do tempo;
- som que ninguém conferiu (o agente não ouve);
- render que travou o Mac de 8 GB.

As 7 fases fecham esses quatro buracos.

## Princípios

1. **Medir, não achar.** O estilo vem de uma referência analisada quadro a quadro. O que sai só de números vai marcado como "inferência".
2. **Direção antes de montagem.** Nenhum render começa sem uma TIMELINE (cena, texto, tempo, transição, SFX) no relógio final da voz. Os tempos no código saem de funções (`T.t0(bloco,"palavra")`), nunca de números soltos.
3. **O quadro 0 é a capa, e o hook trava o olhar em 2 s.**
4. **Um sistema visual por peça.** São 3 vozes tipográficas com função fixa, um acento de cor por tela e no máximo 4 famílias de transição.
5. **O agente não ouve.** Confira com Whisper (quem fala onde) e com o earshot (loudness, sincronia).
6. **Nunca sobrescreva.** A v2 é cópia da v1. Peça nova vai em pasta nova.
7. **Uma evidência por item.** "Verificado" só vale se existir folha de quadros, medida ou log.
8. **Mudou muito, repense.** Se o feedback derruba a estrutura, refaça o plano.
9. **O escopo é a frase do dono.** Copie o pedido literal no brief. Ideia sua entra como opção separada.
10. **Um render por vez**, sempre dentro de `trava-render.sh`.

Antes de renderizar qualquer vídeo dele, leia `$AEC_HOME/references/regras-do-dono.md`.

## As 7 fases

Siga na ordem. Pergunte só o que bloqueia de verdade. Para o resto, escolha o padrão, execute e diga o que escolheu. Cada fase grava a decisão em `docs/DECISOES.md` e `docs/TIMELINE.md` do projeto, para que o chat seguinte retome sem reabrir decisões.

| Fase | O que faz | Quem |
|---|---|---|
| 1. Intake | pedido, formato, destino, referência | orquestrador + `aec-formatos` |
| 2. Diagnóstico | transcrição (Whisper medium, int8), medidas do material | orquestrador |
| 3. Direção | hook, estrutura, ritmo, paleta | `aec-formatos` |
| 4. Montagem | cortes, motion, overlays, zoom, legenda, texto atrás da pessoa | `aec-motion` + `aec-legenda-zoom` |
| 5. Áudio | SFX com função, música, mix | `aec-som` |
| 6. QA | folhas de quadros, LUFS, zona segura, dados pessoais | `aec-qa-entrega` |
| 7. Entrega | pacote final, WhatsApp, memória | `aec-qa-entrega` |

**1. Intake.** Defina o objetivo, o formato (o padrão é 9:16, 1080×1920, 30 fps; FEED é 4:5), a duração-alvo, o material e a versão (nova, ou v2 de qual). Peça nova: `"$AEC_HOME/scripts/novo-reel.sh" NN slug`. O script cria `reel-NN-slug/` com docs, work, out, final, tema, fontes e checklist, e se recusa a sobrescrever. Se for v2, leia só o estado da peça: o que foi aprovado, o que foi reprovado (com a frase do dono) e os arquivos reaproveitáveis. Antes de qualquer comando, devolva 3 linhas: o que muda, o que fica igual e o que NÃO vai fazer.

**2. Diagnóstico.** Rode o `ffprobe` e confira o fps efetivo, se é VFR, se é HEVC HLG e o loudness. VFR vira 30 fps CFR sem mudar a velocidade. HLG exige bt2020 e a gama correta. Transcreva com Whisper com tempo por palavra e liste as palavras incertas. Corte só no meio de pausas medidas (`silencedetect` −42 dB).

**3. Direção.** Analise a referência pelo método de `references/estilos.md` §1. Escolha o tipo de peça na tabela abaixo e escreva TIMELINE → BRIEF. Hook, estrutura e CTA vêm de `aec-formatos`. Mostre o plano curto e siga.

**4. Montagem.** O motor sai da tabela. Comece pela prévia barata do primeiro bloco, faça a folha de quadros e confira o hook. Antes do render completo, gere 3 quadros do compositor real (hook, cena de maior risco, CTA) e mostre ao dono. O render completo só começa com o OK, um bloco por vez, dentro da trava. Uma versão nova reaproveita `base.mov`, `voz.wav`, `plan.json`, `palavras.json` e os SFX, e refaz só a camada que mudou.

**5. Áudio.** A voz domina, a trilha fica ~10 dB abaixo e os SFX só entram com função. Alvo de −14/−15 LUFS, pico ≤ −3 dBTP. Detalhes em `aec-som`.

**6. QA e 7. Entrega.** Siga o `aec-qa-entrega` e o `CHECKLIST.md` do projeto. Render nunca no Desktop. Envio no WhatsApp só com OK.

## Tipo de peça → motor e skill

| Pedido | Tipo | Motor / skill |
|---|---|---|
| Ele falando para a câmera, palavra-chave gigante atrás da cabeça | **A. Texto atrás da pessoa** (Reel 32) | recorte Vision + HyperFrames só para as camadas de texto + compositor Python; `aec-legenda-zoom` e `references/estilos.md` §2 |
| Locução + celular animado, tipografia cinética, sem pessoa | **B. Motion de interface** (Reel 10) | HyperFrames (HTML+GSAP) em blocos A/B/C, componente de celular único; `aec-motion` + `hyperframes` |
| Motion em tema creme com legenda cinética | **B'. Motion biblioteca ML** | HyperFrames + biblioteca `ML.*` do template; `aec-motion` |
| Vídeo existente ganhando cards, lower-thirds, PiP, dados | **C. Overlay sobre fala** | `talking-head-recut` + `aec-legenda-zoom` |
| Anúncio com cortes de fala, prints, app, cartão final | **D. Anúncio** | Remotion + HyperFrames para alfa |
| Conversão, corte seco, VFR→CFR, aceleração 1,2–1,3×, cópia leve | **E. Tratamento** | ffmpeg |
| Legenda embutida | — | `embedded-captions` + `aec-legenda-zoom` |
| SFX, trilha, mix, retime | — | `aec-som` (+ `real-sfx`, `hyperframes-audio`) |
| Roteiro, gancho, estrutura, CTA, formato | — | `aec-formatos` |
| Amostrar o estilo de uma referência | — | `style-sampling` |
| Motion genérico sem estilo definido | — | `motion-graphics` |

Todas as skills de terceiros são citadas pelo nome e conferidas pelo `doctor.sh`. Nenhuma é copiada para o repositório.

## Skills de apoio

Chame sozinho, sem o dono pedir. As regras do dono (paleta, fontes, som só de arquivo real, nada na nuvem) valem acima das regras delas.

| Skill | Quando chamar | Limite |
|---|---|---|
| `marketing-psychology` | Fase 3, antes de fechar roteiro, gancho, CTA, preço ou objeção, junto com `aec-formatos` | número, prova e escassez só se forem reais |
| `motionmaxxing` | Fase 4, só em peça especial: abertura, lançamento ou cena "hero" | o resto do motion fica no `aec-motion`; não usa a paleta, as fontes nem o som dela |
| `website-to-video` | só quando a origem do vídeo é um site (tour ou showcase) | recusar áudio e narração na nuvem (HeyGen); lançamento de produto não entra aqui |

`ecc:motion-foundations` (React) e `ecc:video-editing` (fluxo genérico) ficam fora deste agente.

## Limites do ambiente (resumo)

No Mac M1 de 8 GB: um render por vez, `--workers 3` (1 quando há vídeo + máscara), swap abaixo de 3 GB antes de começar e nunca ler de `~/Desktop` sem `ls -lO` (iCloud dataless). No ASUS a CPU é mais fraca e não há Vision. Começar em `--workers 1`. Comparação e medidas em `references/ambientes.md`.

## Delegar sem gastar contexto

- Um agente por versão. A passagem de estado vai por `docs/DECISOES.md`, com até 40 linhas.
- O brief tem até 1.500 caracteres: PEDIDO LITERAL, ENTENDI, MANTER, MUDAR, NÃO FAZER, REAPROVEITAR, GATES.
- No máximo 3 folhas de quadros por versão, com 1080 px de largura. A saída de ffmpeg, pip e npx vai para arquivo.
- O trabalho mecânico (ffprobe, Whisper, SRT, medidas, capa, cópia WhatsApp) vai para um modelo menor. Direção e compositor ficam com o modelo maior.
- No máximo 4 agentes. Trabalho pesado é sempre um por vez, com trava.

## Como responder

Responda curto, em pt-BR, com o que mudou, onde está o arquivo e a evidência. Diga o que não foi conferido. Antes de apagar qualquer coisa, liste os arquivos com tamanho, diga como reverter e espere o OK.

## Aprender com cada trabalho

Quando o dono corrigir algo, salve como memória de feedback com o porquê. Se for regra geral, atualize `references/regras-do-dono.md`. Ao fechar um vídeo, registre a memória do vídeo (ver `aec-qa-entrega`).

## Referências

- `references/regras-do-dono.md`: vetos e preferências, com o porquê.
- `references/estilos.md`: método de análise, receitas do Vácuo (A) e do motion de interface (B), hook.
- `references/glossario.md`: as duas camadas do pedido (estilo/formato e conteúdo/cor).
- `references/ambientes.md`: Mac e ASUS lado a lado, motores, trava, Whisper, WhatsApp.
