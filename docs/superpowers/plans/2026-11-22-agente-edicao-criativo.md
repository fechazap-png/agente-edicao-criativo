# Agente de Edição Criativo: plano de implementação

> **Para agentes:** execute tarefa por tarefa; passos com checkbox `- [ ]`. Marque `- [x]` só depois de rodar o comando de verificação e ver a saída esperada.

**Goal:** transformar o agente de edição de vídeo atual num repositório privado que instala com um comando (Mac M1 8 GB e ASUS VivoBook) e entrega o mesmo agente de criação, edição e finalização de Reels e motion graphics.

**Architecture:** seis skills do Claude Code (um orquestrador de 7 fases e cinco especialistas) leem referências, scripts, templates e catálogo que ficam no repositório clonado. O `install.sh` copia as skills para `~/.claude/skills` e grava ali o caminho do repositório (`AEC_HOME`). Scripts em bash e python sem framework cuidam de gerar projeto, travar render, QA, segredos e testes.

**Tech Stack:** bash, python 3 (stdlib + `assert`), ffmpeg/ffprobe, Node (HyperFrames 0.8.186, referenciado e não copiado), PowerShell (`install.ps1`), git e `gh`.

Spec de origem: `docs/superpowers/specs/2026-11-22-agente-edicao-criativo-design.md`.

Em todos os comandos abaixo:

```bash
REPO="/Users/guilhermehenrique/Agente de Edicao de VIDEO/agente-edicao-criativo"
```

O caminho tem espaços: use sempre `"$REPO"` entre aspas.

---

## Ajuste ao spec (decisão nova, vale para F2, F3 e F6)

Skills instaladas em `~/.claude/skills` não enxergam o repositório. Por isso:

1. O `install.sh` grava o caminho absoluto do repositório (uma linha, sem barra final) em `${AEC_SKILLS_DIR:-$HOME/.claude/skills}/agente-edicao-criativo/AEC_HOME`. O `install.ps1` faz o mesmo em `$env:AEC_SKILLS_DIR` ou `$HOME\.claude\skills\agente-edicao-criativo\AEC_HOME`.
2. O arquivo `AEC_HOME` é escrito pelo instalador, não vem de `skills/`. Rodar o instalador de novo gera o mesmo conteúdo e **nunca** cria `.bak` de `AEC_HOME` (o `.bak` vale só para SKILL.md e arquivos de skill alterados à mão).
3. Cada SKILL.md começa com o passo: "Leia `~/.claude/skills/agente-edicao-criativo/AEC_HOME`; use `AEC_HOME/references`, `AEC_HOME/scripts`, `AEC_HOME/templates` e `AEC_HOME/catalog`." As cinco especialistas leem o arquivo da pasta do orquestrador.
4. O lint das skills (teste 5) resolve links `AEC_HOME/references/...` contra a raiz do repositório.
5. O repositório precisa continuar clonado na máquina. O `doctor.sh` avisa se `AEC_HOME` não existe ou aponta para pasta sem `references/`.

F2 e F3 começaram antes deste ajuste: o orquestrador repassa esta seção às duas frentes antes da integração (F6).

## Ajuste ao spec: exceção do `.gitignore`

O spec diz `catalog/sounds/cc0/*.mp3`, mas os sons estão em subpastas (`uisfx/<estilo>/`, `openverse/`). A exceção precisa ser `!catalog/sounds/cc0/**` (depois das regras de `*.mp3`/`*.wav`), senão os arquivos existem no disco e nunca entram no commit. Toda conferência de som e tamanho em F6 mede **arquivos rastreados pelo git**, não a pasta.

---

## Mapa de arquivos

| Frente | Modelo | Arquivos (só esta frente escreve neles) |
|---|---|---|
| F1 | Opus | `docs/superpowers/plans/2026-11-22-agente-edicao-criativo.md` |
| F2 | Opus | `skills/agente-edicao-criativo/SKILL.md`, `skills/aec-motion/SKILL.md`, `skills/aec-som/SKILL.md`, `skills/aec-formatos/SKILL.md`, `skills/aec-legenda-zoom/SKILL.md`, `skills/aec-qa-entrega/SKILL.md`, `references/estilos.md`, `references/regras-do-dono.md`, `references/glossario.md`, `references/ambientes.md`, `README.md`, `CLAUDE.md`, `docs/ARQUITETURA.md`, `docs/MAPA-DE-SKILLS.md` |
| F3 | Opus | `scripts/novo-reel.sh`, `scripts/trava-render.sh`, `scripts/vigia-render.sh`, `scripts/doctor.sh`, `scripts/scan-segredos.sh`, `scripts/testar.sh`, `scripts/baixar-fontes.sh`, `scripts/baixar-mixkit.sh`, `scripts/qa/*.py`, `install.sh`, `install.ps1`, `tests/*`, `.gitignore` |
| F4 | Haiku | `catalog/sounds/cc0/uisfx/**` (mp3 + `LICENSE`, `LICENSE-AUDIO`), `catalog/sounds/cc0/openverse/**` (áudio + créditos), `catalog/sounds/cc0/manifesto-cc0.json`, `catalog/manifesto-mixkit.json` |
| F5 | Haiku | `templates/reel/hf/index.html`, `templates/reel/hf/motion-lib.js`, `templates/reel/hf/motion-lib.css`, `templates/reel/hf/README.md`, `templates/reel/hf/fonts/*` (woff2 + `LICENCAS.md` + OFL), `templates/reel/docs/DECISOES.md`, `templates/reel/docs/TIMELINE.md`, `templates/reel/CHECKLIST.md`, `templates/reel/work/.gitkeep`, `templates/reel/out/.gitkeep`, `templates/reel/final/.gitkeep` |
| F6 | orquestrador | nenhum arquivo novo; só roda verificações, corrige o que falhar na frente dona do arquivo e faz o commit local |

Regra de paralelo: nenhuma frente edita arquivo de outra. Se F3 precisa de um caminho de F5 (ex.: `novo-reel.sh` copia `templates/reel/`), usa os caminhos desta tabela.

---

## F1: plano (Opus)

### Tarefa 1.1: escrever este plano

- [x] Ler o spec.
- [x] Conferir o que já existe no disco (`templates/reel/hf/`, `catalog/sounds/cc0/uisfx`, `catalog/sounds/cc0/openverse`).
- [x] Escrever `docs/superpowers/plans/2026-11-22-agente-edicao-criativo.md`.

Verificação:

```bash
test -f "$REPO/docs/superpowers/plans/2026-11-22-agente-edicao-criativo.md" && echo ok
grep -cE '\b(T[B]D|T[O]DO)\b' "$REPO/docs/superpowers/plans/2026-11-22-agente-edicao-criativo.md"
```

Saída esperada: `ok` e `0`.

---

## F2: skills, referências e documentação (Opus)

Fonte: a cópia em disco de `~/.claude/skills/agente-edicao-video/` no dia da execução (risco 12.1 do spec), `~/.claude/skills/reels-som/`, `~/Agente de Edicao de VIDEO/GLOSSARIO.md`, `~/Agente de Edicao de VIDEO/PROMPT-ESTILO-VACUO.md` e o `ambiente-asus.md` do pacote ASUS. A skill `agente-edicao-video` instalada não é alterada.

### Tarefa 2.1: referências

- [ ] `references/regras-do-dono.md`: regras do item 6 do spec (sem "exemplo ilustrativo", celular vertical, hook em 2 s, poucos SFX com função, sem dado pessoal, depoimento público sem máscara, números dele na tela), CTA padrão, paleta 60/30/10. Sem telefone, e-mail, Pix nem nome de cliente.
- [ ] `references/estilos.md`: receita do Reel 32 (Vácuo) e variante do Reel 10.
- [ ] `references/glossario.md`: as duas camadas (estilo/formato e conteúdo/cor).
- [ ] `references/ambientes.md`: Mac M1 e ASUS lado a lado; HyperFrames fixo em 0.8.186; limites de disco (5 GB) e swap (3 GB).

Verificação:

```bash
ls "$REPO/references" | sort
grep -lE '\+?55 ?\(?[0-9]{2}\)? ?9?[0-9]{4}-?[0-9]{4}|@[a-z0-9.-]+\.(com|br)' "$REPO"/references/*.md; echo "achados=$?"
```

Saída esperada: `ambientes.md estilos.md glossario.md regras-do-dono.md` (uma por linha) e `achados=1` (nenhum arquivo com telefone ou e-mail).

### Tarefa 2.2: orquestrador

- [ ] `skills/agente-edicao-criativo/SKILL.md` com frontmatter `name: agente-edicao-criativo` e `description:` com os gatilhos (Reel, motion, editar vídeo).
- [ ] Primeiro passo do corpo: ler `AEC_HOME` (Ajuste ao spec).
- [ ] As 7 fases do item 6 do spec, a tabela peça→motor (HyperFrames, Remotion, ffmpeg), a regra "nunca dois renders ao mesmo tempo" com `AEC_HOME/scripts/trava-render.sh`, e o registro em `docs/DECISOES.md` do projeto a cada fase.
- [ ] Links para as cinco especialistas e para `AEC_HOME/references/regras-do-dono.md`.

### Tarefa 2.3: cinco especialistas

- [ ] `skills/aec-motion/SKILL.md`: biblioteca `ML.*`, temas `ml-creme`, `ml-claro`, `ml-invicta`, paleta 60/30/10 (laranja `#D2552B` só no destaque), render no Mac de 8 GB; aponta para `AEC_HOME/templates/reel/hf/`.
- [ ] `skills/aec-som/SKILL.md`: densidade até ~0,7/s, sem golpe no hook, só bancos reais, −14/−15 LUFS e pico ≤ −3 dBTP, Whisper no início e no fim da voz; catálogo em `AEC_HOME/catalog/sounds/cc0/`, Mixkit via `AEC_HOME/scripts/baixar-mixkit.sh`; referencia `real-sfx`.
- [ ] `skills/aec-formatos/SKILL.md`: REELS, FEED, POSTER, DEMONSTRAÇÃO, CRU; hook em 2 s; cinco movimentos com desejo por último; CTA padrão; fechamento orgânico.
- [ ] `skills/aec-legenda-zoom/SKILL.md`: legenda por palavra (Whisper), zoom e punch-in, overlays, mockup vertical, texto atrás da pessoa (70% de visibilidade, Vision no Mac, alternativa em CPU no ASUS), 1,3× no fim quando pedido.
- [ ] `skills/aec-qa-entrega/SKILL.md`: checklist com uma evidência por item, `AEC_HOME/scripts/qa/*.py`, pacote final (1080×1920 H.264+AAC 48 kHz 30 fps CFR, cópia WhatsApp < 10 MB, SRT, contact sheet, créditos de som), relato curto, memória.

Verificação (tarefas 2.2 e 2.3):

```bash
find "$REPO/skills" -name SKILL.md | wc -l
for d in "$REPO"/skills/*/; do n=$(basename "$d"); grep -q "^name: $n$" "$d/SKILL.md" && grep -q '^description: .\+' "$d/SKILL.md" || echo "FALHA $n"; done; echo fim
grep -L 'AEC_HOME' "$REPO"/skills/*/SKILL.md; echo "sem_aec_home=$?"
```

Saída esperada: `6`; só `fim` (nenhuma linha `FALHA`); `sem_aec_home=1` (todas citam `AEC_HOME`).

### Tarefa 2.4: README, CLAUDE.md e docs

- [ ] `README.md`: o que é, `git clone`, `./install.sh`, `scripts/doctor.sh`, `scripts/novo-reel.sh NN slug`, aviso de que o repositório precisa ficar clonado.
- [ ] `CLAUDE.md`: regras para quem edita o repositório (sem vídeo, sem segredo, `scripts/testar.sh` antes de commit, push só com OK do dono).
- [ ] `docs/ARQUITETURA.md`: skills → `AEC_HOME` → references/scripts/templates/catalog; fluxo das 7 fases.
- [ ] `docs/MAPA-DE-SKILLS.md`: tabela fase → skill → scripts; skills de terceiros verificadas pelo `doctor.sh`.

Verificação:

```bash
for f in README.md CLAUDE.md docs/ARQUITETURA.md docs/MAPA-DE-SKILLS.md; do test -s "$REPO/$f" && echo "ok $f"; done
```

Saída esperada: quatro linhas `ok`.

---

## F3: scripts, instalação e testes (Opus)

Os scripts falham alto: mensagem em português e saída diferente de zero. Origem da trava e da vigia: `reel-10-vacuo/trava10.sh` e `vigia10.sh`, generalizados.

### Tarefa 3.1: `.gitignore`

- [ ] Ignorar `*.mp4`, `*.mov`, `*.wav`, `*.mp3`, `out/`, `work/`, modelos (`*.bin`, `*.pt`, `*.onnx`, `*.safetensors`), voz clonada, `.env`, `reel-*/`.
- [ ] Exceção única no fim: `!catalog/sounds/cc0/**` (Ajuste ao spec). Os `.gitkeep` de `templates/reel/work/` e `templates/reel/out/` entram com `!templates/reel/work/.gitkeep` e `!templates/reel/out/.gitkeep`.

Verificação:

```bash
cd "$REPO" && git check-ignore -q x.mp4 && echo ignora_mp4
cd "$REPO" && f=$(find catalog/sounds/cc0 -name '*.mp3' | head -1); git check-ignore -q "$f"; echo "cc0_ignorado=$?"
cd "$REPO" && git check-ignore -q templates/reel/work/.gitkeep; echo "gitkeep_ignorado=$?"
```

Saída esperada: `ignora_mp4`, `cc0_ignorado=1`, `gitkeep_ignorado=1`.

### Tarefa 3.2: `novo-reel.sh`

- [ ] `scripts/novo-reel.sh NN slug` cria `./reel-NN-slug/` no diretório atual copiando `"$AEC_HOME/templates/reel/"` (o próprio repositório quando rodado dele): `docs/DECISOES.md`, `docs/TIMELINE.md`, `CHECKLIST.md`, `hf/` (tema e fontes), `work/`, `out/`, `final/`.
- [ ] Recusa pasta existente (saída ≠ 0, mensagem em português). Valida `NN` numérico e `slug` em `[a-z0-9-]`.

Verificação (sempre fora do repositório):

```bash
T=$(mktemp -d); cd "$T" && "$REPO/scripts/novo-reel.sh" 99 teste; echo "saida=$?"
ls "$T/reel-99-teste" | sort | tr '\n' ' '; echo
cd "$T" && "$REPO/scripts/novo-reel.sh" 99 teste; echo "saida=$?"
```

Saída esperada: `saida=0`; `CHECKLIST.md docs final hf out work`; `saida=` com valor diferente de 0.

### Tarefa 3.3: trava e vigia de render

- [ ] `scripts/trava-render.sh travar|soltar|estado`: trava única por máquina (`${AEC_LOCK:-$HOME/.aec-render.lock}` com PID e hora). Antes de travar, aborta com menos de 5 GB livres ou swap acima de 3 GB; limites lidos de `scripts/limites-<maquina>` ou das variáveis `AEC_MIN_DISCO_GB` e `AEC_MAX_SWAP_GB`.
- [ ] Trava com mais de algumas horas e processo morto: avisa e pergunta; não apaga sozinha.
- [ ] `scripts/vigia-render.sh PID`: acompanha o processo, mostra progresso e solta a trava ao terminar.

Verificação:

```bash
export AEC_LOCK="$(mktemp -d)/t.lock" AEC_MIN_DISCO_GB=0 AEC_MAX_SWAP_GB=999
"$REPO/scripts/trava-render.sh" travar; echo "1a=$?"
"$REPO/scripts/trava-render.sh" travar; echo "2a=$?"
"$REPO/scripts/trava-render.sh" soltar; echo "soltar=$?"
```

Saída esperada: `1a=0`, `2a=` diferente de 0, `soltar=0`.

### Tarefa 3.4: QA

- [ ] `scripts/qa/freeze.py`, `scripts/qa/black.py`, `scripts/qa/lufs.py`, `scripts/qa/zona_segura.py`: cada um recebe o vídeo, usa ffmpeg/ffprobe e sai 0 (aprovado) ou 1 (reprovado) com motivo em português. LUFS: −14/−15 com tolerância ±1 e pico ≤ −3 dBTP.

Verificação: coberta pelo teste 3 de `testar.sh` (tarefa 3.7).

### Tarefa 3.5: `scan-segredos.sh`

- [ ] Varre os arquivos rastreados (ou os caminhos passados) atrás de chaves e tokens de API (prefixos conhecidos), telefone, e-mail, chave Pix e o caminho da pasta de chaves da ElevenLabs, com palavras inteiras (o texto "desenhado" não casa). Ignora `catalog/sounds/cc0/` e binários.
- [ ] `--instalar-hook` grava `.git/hooks/pre-commit` chamando o próprio script.

Verificação:

```bash
T=$(mktemp -d); printf 'chave=sk-%s\n' abcdefghijklmnopqrstuv > "$T/ruim.txt"; printf 'o motion foi desenhado a mao\n' > "$T/bom.txt"
"$REPO/scripts/scan-segredos.sh" "$T/ruim.txt"; echo "ruim=$?"
"$REPO/scripts/scan-segredos.sh" "$T/bom.txt"; echo "bom=$?"
```

Saída esperada: `ruim=` diferente de 0, `bom=0`.

### Tarefa 3.6: instalação, doctor e downloads

- [ ] `install.sh`: copia `skills/*` para `${AEC_SKILLS_DIR:-$HOME/.claude/skills}`; idempotente; se a skill instalada difere e foi alterada à mão, guarda `.bak` antes; grava `AEC_HOME` (Ajuste ao spec).
- [ ] `install.ps1`: o mesmo no Windows.
- [ ] `scripts/doctor.sh`: confere ffmpeg, node, python3, Chrome, modelo Whisper medium, as skills de terceiros do item 4 do spec (com versões), `AEC_HOME` válido e a `agente-edicao-video` duplicando gatilhos (só avisa). Não instala nada.
- [ ] `scripts/baixar-fontes.sh`: Archivo Black e Archivo SemiBold do Google Fonts quando faltarem em `templates/reel/hf/fonts/`.
- [ ] `scripts/baixar-mixkit.sh`: baixa os itens de `catalog/manifesto-mixkit.json` para `${AEC_MIXKIT_DIR:-$HOME/.aec/mixkit}`, fora do repositório.

Verificação:

```bash
D=$(mktemp -d); AEC_SKILLS_DIR="$D" "$REPO/install.sh" >/dev/null; echo "1a=$?"
cat "$D/agente-edicao-criativo/AEC_HOME"
A=$(mktemp); B=$(mktemp)
(cd "$D" && find . -type f -print0 | sort -z | xargs -0 shasum) > "$A"
AEC_SKILLS_DIR="$D" "$REPO/install.sh" >/dev/null; (cd "$D" && find . -type f -print0 | sort -z | xargs -0 shasum) > "$B"
diff -q "$A" "$B" && echo identico
find "$D" -name '*.bak' | wc -l
"$REPO/scripts/doctor.sh"; echo "doctor=$?"
```

Saída esperada: `1a=0`; o caminho de `$REPO`; `identico`; `0`; `doctor=0` no Mac com tudo instalado (se faltar algo, lista o que falta e sai ≠ 0).

### Tarefa 3.7: `tests/` e `testar.sh`

- [ ] `tests/` com os sete testes do item 10 do spec (bash e python com `assert`): 1 novo-reel, 2 install duas vezes e `.bak`, 3 QA com dois vídeos de 2 s gerados por ffmpeg em pasta temporária (bom e ruim em freeze, black, LUFS, zona segura), 4 trava, 5 lint das skills (nome = pasta, descrição, links `AEC_HOME/references/...` resolvidos contra a raiz), 6 sons (todo arquivo de áudio em `catalog/sounds/cc0/` consta em `manifesto-cc0.json` como CC0; nenhum arquivo do Mixkit), 7 scan de segredos.
- [ ] `scripts/testar.sh` roda todos, imprime `OK <teste>` ou `FALHA <teste>` por linha e sai ≠ 0 se algum falhar. Os vídeos de teste nascem em `mktemp -d`, nunca no repositório.

Verificação:

```bash
"$REPO/scripts/testar.sh"; echo "testar=$?"
cd "$REPO" && git status --porcelain | grep -Ei '\.(mp4|mov|wav)$' | wc -l
```

Saída esperada: `testar=0` (só depois de F2, F4 e F5 prontas) e `0` vídeos deixados no repositório.

---

## F4: catálogo de sons (Haiku)

Origem: `real-sfx/vendor/node_modules/uisfx/sounds` e `_sfx-banco-real/openverse-cc0`. Só copiar; nunca apagar a origem.

### Tarefa 4.1: copiar os sons CC0

- [ ] `catalog/sounds/cc0/uisfx/<estilo>/*.mp3` com `LICENSE` e `LICENSE-AUDIO` do pacote.
- [ ] `catalog/sounds/cc0/openverse/` com os 22 arquivos e o crédito de cada um (autor, link, licença CC0).

Verificação:

```bash
cd "$REPO/catalog/sounds/cc0" && find uisfx -name '*.mp3' | wc -l
cd "$REPO/catalog/sounds/cc0" && find openverse -type f \( -name '*.mp3' -o -name '*.ogg' -o -name '*.wav' -o -name '*.flac' \) | wc -l
du -sm "$REPO/catalog/sounds/cc0" | cut -f1
```

Saída esperada: `936`, `22` e um número até `12` (MB).

### Tarefa 4.2: `manifesto-cc0.json`

- [ ] `catalog/sounds/cc0/manifesto-cc0.json`: lista com `arquivo` (caminho relativo a `catalog/sounds/cc0/`), `origem`, `licenca: "CC0"` e `credito` para os 958 áudios.

Verificação:

```bash
cd "$REPO/catalog/sounds/cc0" && python3 -I -c '
import json,os
m=json.load(open("manifesto-cc0.json"))
itens=m if isinstance(m,list) else m["arquivos"]
nomes={i["arquivo"] for i in itens}
assert all(i["licenca"]=="CC0" for i in itens)
disco={os.path.relpath(os.path.join(r,f)) for r,_,fs in os.walk(".") for f in fs if f.rsplit(".",1)[-1] in ("mp3","ogg","wav","flac")}
print(len(nomes), disco==nomes)'
```

Saída esperada: `958 True`.

### Tarefa 4.3: `manifesto-mixkit.json`

- [ ] `catalog/manifesto-mixkit.json`: os 83 itens com `nome`, `link`, `licenca: "Mixkit"`; nenhum áudio do Mixkit no repositório.

Verificação:

```bash
python3 -I -c 'import json,sys; m=json.load(open(sys.argv[1])); itens=m if isinstance(m,list) else m["itens"]; print(len(itens))' "$REPO/catalog/manifesto-mixkit.json"
grep -ril mixkit "$REPO/catalog/sounds" --include='*.mp3' | wc -l
```

Saída esperada: `83` e `0`.

---

## F5: template de projeto de Reel (Haiku)

Origem: `~/projects/venda-na-pratica/_biblioteca-motion/` (`motion-lib.js`, `motion-lib.css`, `fonts/`), tema `ml-creme`. Archivo Black e Archivo SemiBold vêm do projeto do Reel 32 quando existirem.

### Tarefa 5.1: motion e fontes

- [ ] `templates/reel/hf/motion-lib.js` e `motion-lib.css` com `ML.*` e os temas `ml-creme`, `ml-claro`, `ml-invicta`.
- [ ] `templates/reel/hf/fonts/`: Inter Tight 700 e 800, Instrument Serif 400 itálico, Archivo Black, Archivo 600, com `LICENCAS.md` e os textos OFL.
- [ ] `templates/reel/hf/index.html`: demo 1080×1920 em `ml-creme` que usa só fontes locais; `templates/reel/hf/README.md` diz como abrir e renderizar.

Verificação:

```bash
ls "$REPO/templates/reel/hf/fonts" | grep -c '\.woff2$'
grep -c 'ml-creme' "$REPO/templates/reel/hf/motion-lib.css"
grep -Eo 'https?://[^"'\'' )]+' "$REPO/templates/reel/hf/index.html" "$REPO/templates/reel/hf/motion-lib.css" | grep -v 'w3.org' | wc -l
```

Saída esperada: `5`; um número maior que `0`; `0` (nenhum recurso externo).

### Tarefa 5.2: documentos e pastas do projeto-modelo

- [ ] `templates/reel/docs/DECISOES.md`: seções por fase (Intake, Diagnóstico, Direção, Montagem, Áudio, QA, Entrega).
- [ ] `templates/reel/docs/TIMELINE.md`: tabela tempo → fala → visual → som.
- [ ] `templates/reel/CHECKLIST.md`: itens do QA com campo de evidência por item.
- [ ] `templates/reel/work/.gitkeep`, `templates/reel/out/.gitkeep`, `templates/reel/final/.gitkeep`.

Verificação:

```bash
cd "$REPO/templates/reel" && for f in docs/DECISOES.md docs/TIMELINE.md CHECKLIST.md work/.gitkeep out/.gitkeep final/.gitkeep; do test -e "$f" && echo "ok $f"; done
grep -c '^## ' "$REPO/templates/reel/docs/DECISOES.md"
```

Saída esperada: seis linhas `ok` e `7`.

---

## F6: integração (orquestrador, depois de F2 a F5)

Antes de começar: repassar a F2 e F3 as duas seções "Ajuste ao spec" e confirmar que foram aplicadas (tarefa 2.3 e 3.6 verificam `AEC_HOME`; tarefa 3.1 verifica a exceção do `.gitignore`). Falha em qualquer passo volta para a frente dona do arquivo; F6 não edita arquivo de outra frente.

### Tarefa 6.1: testes inteiros

- [ ] Rodar a suíte.

```bash
"$REPO/scripts/testar.sh"; echo "testar=$?"
```

Saída esperada: sete linhas `OK` e `testar=0`.

### Tarefa 6.2: segredos no repositório inteiro

- [ ] Rodar o scan em todos os arquivos que vão para o commit e instalar o hook de pré-commit.

```bash
cd "$REPO" && git add -A && "$REPO/scripts/scan-segredos.sh"; echo "scan=$?"
cd "$REPO" && "$REPO/scripts/scan-segredos.sh" --instalar-hook && test -x .git/hooks/pre-commit && echo hook_ok
```

Saída esperada: `scan=0` e `hook_ok`.

### Tarefa 6.3: instalação em pasta temporária

- [ ] Instalar duas vezes, conferir as seis skills e o `AEC_HOME`, rodar o doctor.

```bash
D=$(mktemp -d); AEC_SKILLS_DIR="$D" "$REPO/install.sh" >/dev/null && AEC_SKILLS_DIR="$D" "$REPO/install.sh" >/dev/null; echo "install=$?"
ls "$D" | sort | tr '\n' ' '; echo
test "$(cat "$D/agente-edicao-criativo/AEC_HOME")" = "$REPO" && echo aec_home_ok
find "$D" -name '*.bak' | wc -l
"$REPO/scripts/doctor.sh"; echo "doctor=$?"
```

Saída esperada: `install=0`; `aec-formatos aec-legenda-zoom aec-motion aec-qa-entrega aec-som agente-edicao-criativo`; `aec_home_ok`; `0`; `doctor=0`.

### Tarefa 6.4: projeto de teste

- [ ] Gerar `reel-99-teste` fora do repositório e conferir checklist, tema, fontes e trava.

```bash
T=$(mktemp -d); cd "$T" && "$REPO/scripts/novo-reel.sh" 99 teste; echo "novo=$?"
cd "$T/reel-99-teste" && test -f CHECKLIST.md && test -f hf/motion-lib.css && ls hf/fonts/*.woff2 | wc -l
export AEC_LOCK="$T/t.lock" AEC_MIN_DISCO_GB=0 AEC_MAX_SWAP_GB=999; "$REPO/scripts/trava-render.sh" travar && "$REPO/scripts/trava-render.sh" soltar; echo "trava=$?"
test ! -e "$REPO/reel-99-teste" && echo repo_limpo
```

Saída esperada: `novo=0`; `5`; `trava=0`; `repo_limpo`.

### Tarefa 6.5: tamanho e ausência de vídeo (arquivos rastreados)

- [ ] Preparar o índice e medir só o que vai para o commit.

```bash
cd "$REPO" && git add -A
cd "$REPO" && git ls-files | grep -Ei '\.(mp4|mov|wav|m4v|webm)$' | wc -l
cd "$REPO" && git ls-files -z | xargs -0 stat -f %z | awk '{s+=$1} END {printf "%.1f MB\n", s/1048576}'
cd "$REPO" && git ls-files catalog/sounds/cc0 | grep -Ei '\.(mp3|ogg|wav|flac)$' | wc -l
cd "$REPO" && git ls-files | grep -Ei 'mixkit.*\.(mp3|wav)$' | wc -l
```

Saída esperada: `0`; um valor abaixo de `50.0 MB`; `958` (igual ao manifesto CC0); `0`.

### Tarefa 6.6: commit local

- [ ] Commit no git local, com o hook de pré-commit ativo.

```bash
cd "$REPO" && git commit -m "feat: agente de edição criativo (skills, scripts, templates, sons CC0)

(linha de coautoria do Claude)"; echo "commit=$?"
cd "$REPO" && git status --porcelain | wc -l
```

Saída esperada: `commit=0` e `0`.

### Tarefa 6.7: mostrar ao dono e esperar o OK

- [ ] Apresentar ao dono: a lista de arquivos (`git ls-files`, agrupada por pasta com contagem), o tamanho da tarefa 6.5 e a saída do `scan-segredos.sh` da tarefa 6.2.
- [ ] Esperar o OK explícito do dono no chat. Sem OK, o trabalho termina aqui.

```bash
cd "$REPO" && git ls-files | awk -F/ '{print $1}' | sort | uniq -c
```

### Tarefa 6.8: push (só depois do OK do dono)

- [ ] Criar o repositório privado na conta `fechazap-png` e enviar, com o token só no comando, sem trocar o login ativo do `gh`.

```bash
GH_TOKEN="$(gh auth token --user fechazap-png)" gh repo create fechazap-png/agente-edicao-criativo --private
cd "$REPO" && git remote add origin https://github.com/fechazap-png/agente-edicao-criativo.git
cd "$REPO" && git push "https://x-access-token:$(gh auth token --user fechazap-png)@github.com/fechazap-png/agente-edicao-criativo.git" HEAD:main
GH_TOKEN="$(gh auth token --user fechazap-png)" gh repo view fechazap-png/agente-edicao-criativo --json visibility -q .visibility
```

Saída esperada: o push termina sem erro e a última linha mostra `PRIVATE`.

---

## Critérios de pronto (item 13 do spec)

| Critério | Tarefa que prova |
|---|---|
| `install.sh` instala as seis skills numa pasta temporária e `doctor.sh` roda sem erro no Mac | 6.3 |
| `scripts/testar.sh` passa por inteiro | 6.1 |
| `novo-reel.sh 99 teste` gera projeto com checklist, tema, fontes e trava | 6.4 |
| `scan-segredos.sh` passa no repositório inteiro | 6.2 |
| Menos de 50 MB e nenhum vídeo | 6.5 |
| Dono revisa a lista e aprova antes do push | 6.7 e 6.8 |
