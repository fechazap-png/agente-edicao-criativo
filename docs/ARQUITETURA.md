# Arquitetura

O desenho completo está em [`superpowers/specs/2026-11-22-agente-edicao-criativo-design.md`](superpowers/specs/2026-11-22-agente-edicao-criativo-design.md). Este arquivo resume como as peças se encaixam.

## Abordagem

**Skills + gerador de projeto**, sem CLI orquestrador. O Claude Code lê as skills, e os scripts fazem o trabalho mecânico e as guardas.

## Peças

```
agente-edicao-criativo/
├── skills/        6 skills: orquestrador + 5 especialistas (instaladas em ~/.claude/skills)
├── references/    conteúdo consolidado: regras do dono, estilos, glossário, ambientes
├── templates/reel/ projeto-modelo: docs/, work/, out/, final/, hf/ (tema ml-creme, fontes OFL), CHECKLIST.md
├── scripts/       novo-reel.sh, trava-render.sh, vigia-render.sh, doctor.sh, scan-segredos.sh, testar.sh, qa/
├── catalog/       sounds/cc0/ (uisfx + openverse, CC0) e manifesto-mixkit.json (sem áudio)
├── tests/         testes sem framework, rodados por scripts/testar.sh
└── docs/          esta arquitetura, mapa de skills, specs
```

## Como uma skill instalada acha o repositório

O `install.sh` copia `skills/*` para `~/.claude/skills` (ou para `AEC_SKILLS_DIR`) e grava `~/.claude/skills/agente-edicao-criativo/AEC_HOME` com o caminho absoluto do repositório. Cada `SKILL.md` começa lendo esse arquivo e usa `$AEC_HOME/references`, `$AEC_HOME/scripts`, `$AEC_HOME/templates` e `$AEC_HOME/catalog`. Rodar a instalação duas vezes dá o mesmo resultado. Uma skill instalada que foi alterada ganha `.bak` em vez de ser sobrescrita.

## Fluxo de um vídeo

| Fase | Skill | Grava em |
|---|---|---|
| 1. Intake | orquestrador + `aec-formatos` | `docs/DECISOES.md` |
| 2. Diagnóstico | orquestrador | `docs/DECISOES.md`, `work/` |
| 3. Direção | `aec-formatos` | `docs/TIMELINE.md` |
| 4. Montagem | `aec-motion` + `aec-legenda-zoom` | `hf/`, `work/`, `out/` |
| 5. Áudio | `aec-som` | `work/`, créditos |
| 6. QA | `aec-qa-entrega` | `CHECKLIST.md` com as evidências |
| 7. Entrega | `aec-qa-entrega` | `final/`, memória |

`scripts/novo-reel.sh NN slug` cria `reel-NN-slug/` a partir de `templates/reel/` e se recusa a sobrescrever uma pasta que já existe. O estado fica no próprio projeto, então o chat seguinte retoma sem reabrir decisões.

## Motores

Na tabela peça→motor do orquestrador:
- HyperFrames (HTML+GSAP) faz motion e camadas de texto;
- Remotion faz anúncios com cortes de fala;
- ffmpeg faz tratamento, aceleração e cópias;
- Vision (só no Mac) faz o recorte da pessoa.

As skills de terceiros são citadas pelo nome e conferidas pelo `doctor.sh`.

## Guardas

- **Um render por vez.** `trava-render.sh` cria um `mkdir` atômico, e a segunda tentativa falha. `vigia-render.sh` para tudo se a memória livre cair abaixo de 20% ou se o swap crescer mais de 1,5 GB.
- **Antes do render:** aborta com menos de 5 GB livres ou com swap acima de 3 GB. Os limites ficam por máquina.
- **Scripts falham alto,** com mensagem em português e código de saída diferente de zero.
- **Pré-commit:** `scan-segredos.sh` bloqueia chaves, tokens, telefone, e-mail e Pix.
- **`.gitignore`:** vídeos, `out/`, `work/`, modelos e voz clonada ficam fora. O repositório tem teto de 50 MB.

## Máquinas

O Mac M1 de 8 GB e o ASUS VivoBook (Ryzen 5 3500U, 8 GB, sem NVIDIA) aparecem lado a lado em [`../references/ambientes.md`](../references/ambientes.md). No ASUS não há Vision, e as medidas ficam "a medir" até a instalação.
