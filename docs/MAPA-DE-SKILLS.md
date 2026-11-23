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

## Sobreposição com a skill antiga

`agente-edicao-video` (instalada antes) dispara com os mesmos gatilhos do orquestrador. O `doctor.sh` avisa e sugere removê-la à mão. O repositório não a altera.
