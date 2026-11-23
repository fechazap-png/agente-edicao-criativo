# Agente de Edição Criativo: desenho (spec)

Data: 22/11/2026. Estado: desenho aprovado pelo dono em 3 partes (estrutura, fluxo, testes e segurança). Próximo passo: plano de implementação.

## 1. Objetivo

Um repositório que transforma o agente de edição de vídeo, construído ao longo de várias sessões, em algo replicável: qualquer máquina (Mac M1 de 8 GB, ASUS VivoBook) instala com um comando e passa a ter o mesmo agente para criar, editar e finalizar vídeos, Reels e motion graphics.

Abordagem escolhida: **B, skills + gerador de projeto**. Não há CLI orquestrador (abordagem C fica fora de escopo).

## 2. Escopo

**Dentro:**
- Skills do Claude Code: orquestrador e cinco especialistas (motion, som, formatos, legenda/zoom/overlays, QA/entrega).
- Referências consolidadas: regras do dono, estilos de referência, glossário de edição, ambientes (Mac e ASUS).
- Templates de projeto de Reel, com tema creme, fontes de licença livre e trava de render.
- Scripts: gerador de projeto, trava e vigia de render, `doctor.sh`, QA (freeze, black, LUFS, zona segura), `scan-segredos.sh`, `testar.sh`.
- Sons CC0 (954 arquivos, ~8 MB) e manifesto do banco Mixkit (sem os áudios do Mixkit).

**Fora:** vídeos e renders; chaves e tokens; voz clonada; prints, zips de WhatsApp e nomes de clientes; o áudio do Mixkit; modelos (Whisper, BiRefNet); CLI orquestrador; as skills de terceiros (HyperFrames e similares), que são referenciadas e não copiadas.

## 3. Estrutura do repositório

Repositório privado `fechazap-png/agente-edicao-criativo`.

```
agente-edicao-criativo/
├── README.md, CLAUDE.md, install.sh, install.ps1
├── skills/
│   ├── agente-edicao-criativo/   orquestrador (7 fases)
│   ├── aec-motion/               motion graphics
│   ├── aec-som/                  efeitos sonoros e música
│   ├── aec-formatos/             formatos, hook, estrutura, ritmo
│   ├── aec-legenda-zoom/         legendas, zoom, overlays, texto atrás da pessoa
│   └── aec-qa-entrega/           checklist, verificação, pacote de entrega
├── references/                   regras-do-dono, estilos, glossário, ambientes
├── templates/reel/               projeto-modelo
├── scripts/                      novo-reel.sh, trava-render.sh, vigia-render.sh,
│                                 doctor.sh, scan-segredos.sh, testar.sh, qa/
├── catalog/
│   ├── sounds/cc0/               uisfx (936) + openverse-cc0 (18), com licenças
│   └── manifesto-mixkit.json     nome, link e licença; sem áudio
├── tests/
└── docs/                         ARQUITETURA.md, MAPA-DE-SKILLS.md, superpowers/
```

## 4. Origem de cada peça (onde vive hoje, para onde vai)

| Destino | Origem hoje | Observação |
|---|---|---|
| `skills/agente-edicao-criativo/` | `~/.claude/skills/agente-edicao-video/` | evolui a skill atual. A `agente-edicao-video` já instalada não é tocada; o `doctor.sh` avisa que ela duplica os gatilhos e sugere removê-la à mão |
| `references/estilos.md` | `agente-edicao-video/references/estilos-de-referencia.md` + `~/Agente de Edicao de VIDEO/PROMPT-ESTILO-VACUO.md` | receita do Reel 32 (Vácuo) e variante do Reel 10 |
| `references/regras-do-dono.md` | `agente-edicao-video/references/regras-do-dono.md` | sem telefones nem dados de cliente |
| `references/glossario.md` | `~/Agente de Edicao de VIDEO/GLOSSARIO.md` | estilo/formato e conteúdo/cor |
| `references/ambientes.md` | `ambiente-e-ferramentas.md` + `pacote-asus/.../ambiente-asus.md` | Mac M1 e ASUS lado a lado |
| `skills/aec-qa-entrega/` | `agente-edicao-video/references/qa-e-entrega.md` | vira skill própria com scripts |
| `skills/aec-som/` | `~/.claude/skills/reels-som/` + regras de SFX do dono | referencia `real-sfx` para a mixagem |
| `catalog/sounds/cc0/` | `real-sfx/vendor/node_modules/uisfx/sounds` + `_sfx-banco-real/openverse-cc0` | com `LICENSE-AUDIO` e créditos |
| `templates/reel/` | `~/projects/venda-na-pratica/_biblioteca-motion/` (`motion-lib.js/css`, `fonts/`) | tema `ml-creme` |
| `scripts/trava-render.sh`, `vigia-render.sh` | `reel-10-vacuo/trava10.sh`, `vigia10.sh` | generalizados |
| `skills/aec-legenda-zoom/` (recorte) | `reel-32-orcamento-vacuo/projeto/fonte_legendas/recorte.swift` | só macOS; no ASUS usa alternativa em CPU |

Skills de terceiros que o repositório **referencia por nome e verifica no `doctor.sh`**, sem copiar: `hyperframes`, `hyperframes-core`, `hyperframes-animation`, `hyperframes-audio`, `hyperframes-cli`, `real-sfx` (scripts), `embedded-captions`, `talking-head-recut`, `motion-graphics`, `style-sampling`.

## 5. Componentes

**`agente-edicao-criativo` (orquestrador).** Recebe o pedido, decide o tipo de peça e o motor (HyperFrames, Remotion ou ffmpeg) pela tabela de peça→motor, e conduz as fases. Nunca roda dois renders ao mesmo tempo.

**`aec-motion`.** Motion graphics: biblioteca `ML.*` (cap, wordsIn/Out, smearOut, camTo, pill, checkGrid, hex, counter, cta, bg), temas (`ml-creme`, `ml-claro`, `ml-invicta`), regra de paleta 60/30/10 (creme fundo, verde texto/painéis, laranja `#D2552B` só no destaque), cuidados de render no Mac de 8 GB.

**`aec-som`.** Regras: poucos efeitos, cada um com função, sem golpe no hook, densidade até ~0,7/s, fontes só de bancos reais, mix em −14/−15 LUFS com pico ≤ −3 dBTP, voz do clone verificada por Whisper no início e no fim. Catálogo CC0 incluído; Mixkit só por manifesto e script de download.

**`aec-formatos`.** Formatos (REELS, FEED, POSTER, DEMONSTRAÇÃO, CRU), hook forte em 2 s, estrutura de cinco movimentos com desejo por último, ritmo, CTA padrão e fechamento orgânico (corta só o CTA de anúncio).

**`aec-legenda-zoom`.** Legendas dinâmicas a partir de tempos por palavra do Whisper, zoom e punch-in, overlays, mockup de celular vertical, texto atrás da pessoa (regra dos 70% de visibilidade, máscara por Vision no Mac), 1,3× no fim quando pedido.

**`aec-qa-entrega`.** Checklist com uma evidência por item, scripts de verificação, pacote de entrega (final 1080×1920 H.264+AAC 48 kHz a 30 fps CFR, cópia WhatsApp < 10 MB, SRT, contact sheet, créditos de som), relato curto ao dono, registro em memória.

## 6. Fluxo

| Fase | O que faz | Quem |
|---|---|---|
| 1. Intake | pedido, formato, destino, referência | orquestrador + `aec-formatos` |
| 2. Diagnóstico | transcrição (Whisper medium, int8), medidas do material | orquestrador |
| 3. Direção | hook, estrutura, ritmo, paleta | `aec-formatos` |
| 4. Montagem | cortes, motion, overlays, zoom, legenda, texto atrás da pessoa | `aec-motion` + `aec-legenda-zoom` |
| 5. Áudio | SFX com função, música, mix | `aec-som` |
| 6. QA | folhas de quadros, LUFS, zona segura, dados pessoais | `aec-qa-entrega` |
| 7. Entrega | pacote final, WhatsApp, memória | `aec-qa-entrega` |

**Estado do projeto.** `scripts/novo-reel.sh NN slug` cria `reel-NN-slug/` com `docs/DECISOES.md`, `docs/TIMELINE.md`, `work/`, `out/`, `final/`, uma cópia do tema e das fontes e o checklist. Cada fase grava ali o que decidiu, para o chat seguinte retomar sem reabrir decisões.

**Regras do dono** (em `references/regras-do-dono.md`, carregadas por todas as skills): sem "exemplo ilustrativo", celular vertical, hook forte em 2 s, poucos SFX com função, nada de dado pessoal na tela, depoimento público real sem máscara, números dele na tela.

## 7. Fontes de licença livre

`templates/reel/fonts/`: Inter Tight (700, 800) e Instrument Serif (400 itálico), ambas OFL, já na biblioteca de motion. Archivo Black e Archivo SemiBold (OFL), usadas na receita do Vácuo: copiadas do projeto do Reel 32 se existirem; senão baixadas do Google Fonts por `scripts/baixar-fontes.sh`, sem enviar dado nenhum.

## 8. Sons e licenças

- `uisfx` (936 mp3, 12 estilos × 78) e `openverse-cc0` (18 faixas, com `creditos.json` por faixa): licença CC0, copiáveis; vão com `LICENSE-AUDIO` e créditos. Total: 954 sons, ~8 MB.
- Mixkit (83 arquivos, 45 MB): licença própria que não permite redistribuir os arquivos soltos. Entra só `manifesto-mixkit.json` e `scripts/baixar-mixkit.sh`; cada máquina baixa o seu.
- `testar.sh` falha se um áudio fora do manifesto CC0 aparecer no repositório.

## 9. Instalação

- `install.sh` (Mac/Linux) e `install.ps1` (Windows) copiam `skills/*` para `~/.claude/skills`. Rodar duas vezes dá o mesmo resultado. Se uma skill instalada foi alterada, guarda `.bak` em vez de sobrescrever.
- A variável `AEC_SKILLS_DIR` troca o destino, usada nos testes.
- As skills instaladas não enxergam o repositório. Por isso o `install.sh` grava o caminho absoluto dele em `<destino>/agente-edicao-criativo/AEC_HOME`, e cada `SKILL.md` começa mandando ler esse arquivo e usar `AEC_HOME/references`, `AEC_HOME/scripts`, `AEC_HOME/templates` e `AEC_HOME/catalog`. O repositório precisa continuar clonado na máquina.
- Depois da instalação, `scripts/doctor.sh` confere ffmpeg, node, python, Chrome, o modelo do Whisper e as skills de terceiros, e diz o que falta. Não instala nada sozinho.

## 10. Testes

Poucos, sem framework (bash e python com `assert`), todos por `scripts/testar.sh`:

1. `novo-reel.sh` cria a árvore esperada e recusa sobrescrever pasta existente.
2. `install.sh` roda duas vezes em pasta temporária com resultado idêntico e cria `.bak` quando há alteração.
3. QA: dois vídeos de 2 s gerados com ffmpeg (bom e ruim); os scripts aprovam o bom e reprovam o ruim em freeze, black, LUFS e zona segura.
4. Trava de render: a segunda tentativa de travar falha.
5. Lint das skills: nome igual à pasta, descrição presente, links de `references/` resolvem.
6. Sons: todo arquivo de `catalog/sounds/cc0/` consta no manifesto como CC0; nenhum áudio do Mixkit presente.
7. `scan-segredos.sh`: arquivo de teste com chave falsa é bloqueado; o texto "desenhado" não gera falso positivo.

## 11. Erros e guardas

- Scripts falham alto: mensagem em português e código de saída diferente de zero.
- Antes de render: aborta com menos de 5 GB livres ou swap acima de 3 GB; limites em arquivo de config por máquina (Mac e ASUS).
- Trava de render com mais de algumas horas e processo morto: avisa e pergunta; não apaga sozinha.

## 12. Segurança e publicação

- `scan-segredos.sh` como hook de pré-commit: bloqueia chaves e tokens de API (prefixos conhecidos), telefone, e-mail, Pix e o caminho da pasta de chaves da ElevenLabs, com palavras inteiras.
- `.gitignore`: `*.mp4`, `*.mov`, `*.wav`, `out/`, `work/`, modelos e voz clonada; exceção única `catalog/sounds/cc0/*.mp3`. Teto de 50 MB para o repositório.
- Repositório criado **privado** na conta `fechazap-png`. O push usa o token dessa conta só no comando (`GH_TOKEN` obtido com `gh auth token --user fechazap-png`), sem trocar o login ativo do `gh`.
- **Antes de qualquer push**: mostrar ao dono a lista de arquivos, o tamanho e o resultado do `scan-segredos.sh`, e esperar o OK. O desenvolvimento acontece em git local; nada sai da máquina sem esse OK.

## 12.1 Riscos conhecidos

- O recorte de pessoa usa o framework Vision da Apple (só macOS). No ASUS entra alternativa em CPU, a medir antes de prometer o estilo "texto atrás da pessoa".
- Skills de terceiros podem mudar de versão: o `doctor.sh` registra as versões e o `ambientes.md` fixa HyperFrames em 0.8.186 para os estilos Vácuo.
- A skill `agente-edicao-video` já instalada pode ter sido editada por outra sessão: a implementação parte da cópia do disco no dia da execução, não deste texto.

## 13. Critérios de sucesso

- Numa pasta temporária, `install.sh` instala as seis skills e `doctor.sh` roda sem erro no Mac.
- `scripts/testar.sh` passa por inteiro.
- `novo-reel.sh 99 teste` gera um projeto que abre e tem checklist, tema, fontes e trava.
- `scan-segredos.sh` passa no repositório inteiro.
- O repositório tem menos de 50 MB e nenhum vídeo.
- O dono revisa a lista de arquivos e aprova antes do push.
