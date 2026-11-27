# Mapa de skills

Este mapa diz qual skill dispara em cada caso, o que ela lê e quais scripts usa. Todas as skills localizam o repositório pelo arquivo `~/.claude/skills/agente-edicao-criativo/AEC_HOME`, que o `install.sh` grava.

| Skill | Gatilhos (quando usar) | Fases | Lê em `references/` | Scripts | Skills de terceiros que chama |
|---|---|---|---|---|---|
| `agente-edicao-criativo` | criar, editar, cortar, legendar, animar, Reel, anúncio, VSL, v2, "faça como o vídeo X", começar reel novo | 1–7 (conduz todas) | todas | `novo-reel.sh`, `trava-render.sh`, `doctor.sh` | todas abaixo, pelo nome |
| `aec-formatos` | formato, 9:16/4:5, gancho, hook, roteiro, estrutura, ritmo, capa, CTA, fechamento, glossário | 1, 3 | `glossario.md`, `regras-do-dono.md`, `estilos.md` §5 | `novo-reel.sh` | (`fecha-zap-conteudo`, se instalada) |
| `aec-motion` | motion, animação, tipografia cinética, celular animado, `ML.*`, tema creme, render HyperFrames | 4 | `estilos.md` §4–5, `regras-do-dono.md`, `ambientes.md` §2 | `trava-render.sh`, `vigia-render.sh` | `hyperframes`, `hyperframes-core`, `hyperframes-animation`, `hyperframes-cli`, `motion-graphics` |
| `aec-legenda-zoom` | legenda, palavra a palavra, SRT, zoom, punch, overlay, card, print com foco, recorte, texto atrás da pessoa, "estilo Vácuo", 1,3× | 4 | `estilos.md` §2–3, `ambientes.md` §5 | `trava-render.sh`, `qa/` | `embedded-captions`, `talking-head-recut`, `hyperframes` |
| `aec-som` | SFX, whoosh, impacto, trilha, mix, ducking, LUFS, retime, "som exagerado" | 5 | `regras-do-dono.md` §Som | `baixar-mixkit.sh`, `trava-render.sh` | `real-sfx`, `hyperframes-audio` |
| `aec-qa-entrega` | conferir, verificar, "está pronto?", cópia leve, entregar, WhatsApp, postar, fechar vídeo | 6, 7 | `regras-do-dono.md`, `ambientes.md` §7–8 | `qa/`, `scan-segredos.sh`, `testar.sh` | — |

Outras skills de terceiros citadas por nome: `style-sampling` (amostrar o estilo de uma referência). O `doctor.sh` confere se cada uma está instalada. Nenhuma é copiada para o repositório.

Do plugin `obra/superpowers` (v7.0.2, lido em 26/11/2026) o `doctor.sh` confere cinco skills, citadas só pelo nome: `verification-before-completion` (mesmo princípio do `aec-qa-entrega`), `writing-skills` (manter estas skills), `brainstorming` e `writing-plans` (origem da pasta `docs/superpowers/`) e `systematic-debugging` (só para os scripts, não para edição). As outras nove não têm uso no fluxo de vídeo. Nenhuma foi testada junto com o agente. Instalada como plugin, a skill aparece como `plugin` no `doctor.sh`; fora da pasta de skills ou de `~/.claude/plugins`, aparece como FALTA.

## Skills de apoio: o que roda junto

Decisão do dono em 25/11/2026. A análise leu descrição, seções e trechos de cada skill; nenhuma foi testada junto com o agente num vídeo real.

| Skill | Veredito | Quando | Cuidado |
|---|---|---|---|
| `marketing-psychology` | junto | fase 3: gancho, CTA, preço, objeção | só conhecimento, sem dependências; número e escassez só se forem reais |
| `motionmaxxing` | junto, em peça especial | fase 4: abertura, lançamento, cena "hero" | sobrepõe o `aec-motion`; tem biblioteca e gates próprios; paleta, fontes e som seguem as regras do dono |
| `website-to-video` | só com origem em site | tour ou showcase de uma página | pode puxar áudio e narração do HeyGen, o que contraria "som sem API" |
| `ecc:motion-foundations` | não juntar | app React/Next.js | é para `motion/react`; os vídeos usam HyperFrames (HTML + GSAP) |
| `ecc:video-editing` | não juntar | referência avulsa de cortes em ffmpeg | repete o orquestrador e leva a fal.ai, Descript e CapCut |

## Sobreposição com a skill antiga

`agente-edicao-video` (instalada antes) dispara com os mesmos gatilhos do orquestrador. O `doctor.sh` avisa se ela estiver instalada. No Mac do dono ela foi movida em 25/11/2026 para `~/.claude/skills-desativadas/` (para voltar, mova a pasta de volta para `~/.claude/skills/`). O repositório não a altera.
