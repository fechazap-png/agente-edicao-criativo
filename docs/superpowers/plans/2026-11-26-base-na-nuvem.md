# Base na nuvem (plano 1 de 2): plano de implementação

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Uma sessão nova do Claude Code, na nuvem ou no Mac, abre o repositório, encontra as skills próprias e as 13 de terceiros e sabe por onde começar.

**Architecture:** As skills próprias passam para `.claude/skills/`. As de terceiros são instaladas por `git`, em versão fixada, a partir de uma lista em texto; nada delas é versionado. Um gancho de início de sessão faz essa instalação só na nuvem. Um teste curto pelo celular (Tarefa 4) mede o que a documentação não garante.

**Tech Stack:** bash (macOS e Ubuntu), Python 3 só com biblioteca padrão, git, curl.

**Spec:** `docs/superpowers/specs/2026-11-26-agente-na-nuvem-design.md`

## Global Constraints

- Texto em português do Brasil, com acentos.
- Branch de trabalho: `agente-na-nuvem`. **Push só com OK do dono.**
- Antes de cada commit: `bash scripts/testar.sh` e `bash scripts/scan-segredos.sh` passam.
- Nunca entram no git: segredos, e-mail, telefone, Pix, nomes de clientes, prints, vídeo, áudio, cópias de skills de terceiros. Não escreva endereço de e-mail em arquivo versionado (a varredura acusa).
- Teto do repositório: 50 MB.
- Scripts `.sh` sem recursos exclusivos de GNU (rodam no macOS).
- Nunca use `rm -rf` fora de pasta criada por `mktemp -d`.
- Testes: `tests/test_N_nome.sh|py`; saída 0 passou, 77 pulado. Recebem `AEC_REPO`.
- Todos os comandos rodam na raiz do repositório.
- **Por que versão fixada:** em 26/11, 7 das 10 skills do HyperFrames já não existiam na versão atual do repositório de origem. Instalar "a mais nova" quebra o fluxo.

## Arquivos

| Arquivo | Responsabilidade |
|---|---|
| `scripts/terceiros.txt` | Lista das 13: nome, origem, commit, caminho, prioridade |
| `scripts/instalar-terceiros.sh` | Instala o que falta, na versão fixada |
| `scripts/baixar-drive.sh` | Baixa um arquivo de link público do Drive |
| `scripts/nuvem-setup.sh` | Texto do script de preparação do ambiente na nuvem |
| `scripts/nuvem-inicio.sh` | Gancho de início de sessão (só age na nuvem) |
| `.claude/settings.json` | Registra o gancho |
| `docs/nuvem-passo-0.md` | Roteiro e resultados do teste pelo celular |
| `.claude/skills/` | As 6 skills próprias (antes `skills/`) |
| `install.sh`, `install.ps1` | Ligam as skills a `~/.claude/skills` |
| `CLAUDE.md`, `docs/CONTRIBUIR.md` | "Comece aqui" e regras de manutenção |
| `scripts/doctor.sh` | Falha quando falta skill essencial |

## Fica para o plano 2 (escrito depois da Tarefa 4)

`fecha-zap-conteudo` anonimizada, `references/aprendizados.md` e `anuncios.md`, `exemplos/`, as três receitas, `templates/anuncio-noticia/`, lista local de nomes bloqueados na varredura, chave da ElevenLabs como segredo e os domínios de narração, Mixkit e Whisper, manifesto do Drive, perfil `nuvem` da trava e do vigia, `tests/aceitacao.md`.

---

### Task 1: Instalar as 13 skills de terceiros na versão fixada

**Files:**
- Create: `scripts/terceiros.txt`, `scripts/instalar-terceiros.sh`
- Test: `tests/test_8_terceiros.sh`

**Interfaces:**
- Produces: `scripts/terceiros.txt` com linhas `nome|url|commit|caminho|prioridade` (prioridade: `essencial`, `util`, `ocasional`; `#` comenta).
- Produces: `instalar-terceiros.sh` lê `AEC_TERCEIROS` (lista), `AEC_SKILLS_DIR` (destino) e `AEC_CACHE` (clones). Sai 1 se alguma falhar.

- [ ] **Step 1: Escrever o teste que falha** (`tests/test_8_terceiros.sh`)

```bash
#!/usr/bin/env bash
# Teste 8: instalar-terceiros.sh instala o commit fixado, não repete e acusa commit errado.
set -u
REPO="${AEC_REPO:-$(cd "$(dirname "$0")/.." && pwd)}"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
falha() { echo "FALHA: $*"; exit 1; }
g() { git -C "$T/origem" -c user.name=t -c user.email=t@example.com "$@"; }

mkdir -p "$T/origem/skills/demo"
git init -q "$T/origem" || falha "git init"
printf -- '---\nname: demo\ndescription: v1\n---\n' > "$T/origem/skills/demo/SKILL.md"
g add . && g commit -qm v1 || falha "commit v1"
V1="$(g rev-parse HEAD)"
printf -- '---\nname: demo\ndescription: v2\n---\n' > "$T/origem/skills/demo/SKILL.md"
g commit -qam v2 || falha "commit v2"
printf '# comentário\ndemo|%s|%s|skills/demo|essencial\n' "$T/origem" "$V1" > "$T/lista.txt"

roda() { AEC_TERCEIROS="$1" AEC_SKILLS_DIR="$T/dest" AEC_CACHE="$T/cache" bash "$REPO/scripts/instalar-terceiros.sh" 2>&1; }

roda "$T/lista.txt" >/dev/null || falha "1ª instalação falhou"
grep -q 'description: v1' "$T/dest/demo/SKILL.md" || falha "não instalou o commit fixado"
roda "$T/lista.txt" | grep -q 'já existe' || falha "2ª execução deveria pular"

printf 'outra|%s|%040d|skills/demo|util\n' "$T/origem" 0 > "$T/ruim.txt"
roda "$T/ruim.txt" >/dev/null && falha "commit inexistente deveria sair com erro"
[ -f "$T/dest/outra/SKILL.md" ] && falha "instalou apesar do commit errado"

n="$(grep -cvE '^[[:space:]]*(#|$)' "$REPO/scripts/terceiros.txt")"
[ "$n" -eq 13 ] || falha "terceiros.txt tem $n linhas, esperado 13"
awk -F'|' '!/^[[:space:]]*(#|$)/ && (NF!=5 || length($3)!=40)' "$REPO/scripts/terceiros.txt" | grep -q . && falha "linha mal formada"
echo "ok"
```

- [ ] **Step 2: Rodar e ver falhar**

Run: `bash tests/test_8_terceiros.sh`
Expected: `FALHA: 1ª instalação falhou`

- [ ] **Step 3: Criar `scripts/terceiros.txt`** (commits conferidos em 26/11 contra as cópias instaladas no Mac)

```
# nome|url|commit|caminho|prioridade
hyperframes|https://github.com/heygen-com/hyperframes.git|bf966b0cf35e24c0b1f8c14aad34e326b7834f6f|skills/hyperframes|essencial
hyperframes-cli|https://github.com/heygen-com/hyperframes.git|bf966b0cf35e24c0b1f8c14aad34e326b7834f6f|skills/hyperframes-cli|essencial
hyperframes-core|https://github.com/heygen-com/hyperframes.git|9ad12da18a15a3a980163fb0fd05e37a9a42f1db|skills/hyperframes-core|essencial
hyperframes-animation|https://github.com/heygen-com/hyperframes.git|9ad12da18a15a3a980163fb0fd05e37a9a42f1db|skills/hyperframes-animation|essencial
hyperframes-audio|https://github.com/heygen-com/hyperframes.git|9ad12da18a15a3a980163fb0fd05e37a9a42f1db|skills/hyperframes-audio|essencial
talking-head-recut|https://github.com/heygen-com/hyperframes.git|9ad12da18a15a3a980163fb0fd05e37a9a42f1db|skills/talking-head-recut|util
embedded-captions|https://github.com/heygen-com/hyperframes.git|9ad12da18a15a3a980163fb0fd05e37a9a42f1db|skills/embedded-captions|util
marketing-psychology|https://github.com/coreyhaines31/marketingskills.git|e4283c6616bdb3bfcbbb3bb605289c03c9635130|skills/marketing-psychology|util
real-sfx|https://github.com/Clipwing/skills.git|edbefcbc3474869e6cc1e8a7ca583b0efd0dab7e|skills/real-sfx|util
motion-graphics|https://github.com/heygen-com/hyperframes.git|9ad12da18a15a3a980163fb0fd05e37a9a42f1db|skills/motion-graphics|ocasional
style-sampling|https://github.com/heygen-com/hyperframes.git|bf966b0cf35e24c0b1f8c14aad34e326b7834f6f|skills/style-sampling|ocasional
website-to-video|https://github.com/heygen-com/hyperframes.git|b2dc353725049a0ccecc45db4db8dc8629dc5f5c|skills/website-to-video|ocasional
motionmaxxing|https://github.com/Tejashmakwana/motionmaxxing.git|8c8ec0f2a6f6c9a0da15cd24f7b1298ab298368c|.|ocasional
```

- [ ] **Step 4: Criar `scripts/instalar-terceiros.sh`**

```bash
#!/usr/bin/env bash
# Instala as skills de terceiros nas versões fixadas em terceiros.txt. Nada vai para o git.
# Destino: ${AEC_SKILLS_DIR:-~/.claude/skills}. Skill que já existe não é tocada.
set -u -o pipefail

AQUI="$(cd "$(dirname "$0")" && pwd)"
LISTA="${AEC_TERCEIROS:-$AQUI/terceiros.txt}"
DEST="${AEC_SKILLS_DIR:-$HOME/.claude/skills}"
CACHE="${AEC_CACHE:-$HOME/.cache/aec/terceiros}"
mkdir -p "$DEST" "$CACHE" || exit 1
FALHAS=0

instala() { # nome url commit caminho
  local alvo="$DEST/$1" clone padrao
  clone="$CACHE/$(printf '%s' "$2" | cksum | cut -d' ' -f1)"
  [ -d "$clone/.git" ] || git clone -q --filter=blob:none --no-checkout "$2" "$clone" </dev/null 2>/dev/null || return 1
  padrao="/$4/"; [ "$4" = "." ] && padrao='/*'
  git -C "$clone" sparse-checkout set --no-cone "$padrao" </dev/null 2>/dev/null || return 1
  git -C "$clone" checkout -q -f "$3" </dev/null 2>/dev/null || return 1
  [ -f "$clone/$4/SKILL.md" ] || return 1
  mkdir -p "$alvo" && (cd "$clone/$4" && tar --exclude=.git -cf - .) | (cd "$alvo" && tar -xf -)
}

while IFS='|' read -r nome url commit caminho prio; do
  case "$nome" in ''|\#*) continue ;; esac
  if [ -f "$DEST/$nome/SKILL.md" ]; then echo "já existe  $nome"; continue; fi
  if instala "$nome" "$url" "$commit" "$caminho"; then echo "instalada  $nome"
  else echo "FALHA      $nome ($prio): $url @ ${commit:0:10}"; FALHAS=$((FALHAS + 1)); fi
done < "$LISTA"

[ "$FALHAS" -eq 0 ] || { echo "$FALHAS skill(s) não instaladas."; exit 1; }
```

- [ ] **Step 5: Rodar o teste**

Run: `chmod +x scripts/instalar-terceiros.sh && bash tests/test_8_terceiros.sh`
Expected: `ok`

- [ ] **Step 6: Conferir contra as origens reais, em pasta temporária**

Run: `D="$(mktemp -d)"; time AEC_SKILLS_DIR="$D/s" AEC_CACHE="$D/c" bash scripts/instalar-terceiros.sh; ls "$D/s" | wc -l; du -sh "$D"`
Expected: 13 linhas `instalada`, contagem `13`. Guarde o tempo e o tamanho para o `docs/nuvem-passo-0.md` (Tarefa 4).
Depois: `diff -rq "$D/s/hyperframes-core" ~/.claude/skills/hyperframes-core` sem saída.

Medido no ensaio de 26/11, no Mac: 21 s, 43 MB de skills e 100 MB de cache de clones. Diferenças conhecidas para as cópias já instaladas, todas esperadas: `website-to-video` traz 19 sons que a cópia do Mac não tem; `real-sfx` (índice gerado) e `marketing-psychology` (`evals/`) têm arquivos só no Mac; `motionmaxxing` tem no Mac um remendo local em `scripts/look.py` para ffmpeg sem `drawtext` (a nuvem usa o ffmpeg do apt; conferir o filtro no passo 0 se o script falhar).

- [ ] **Step 7: Commit**

```bash
bash scripts/testar.sh && bash scripts/scan-segredos.sh && \
git add scripts/terceiros.txt scripts/instalar-terceiros.sh tests/test_8_terceiros.sh && \
git commit -m "feat: instala as 13 skills de terceiros em versão fixada"
```

---

### Task 2: Baixar vídeo por link do Drive

**Files:**
- Create: `scripts/baixar-drive.sh`
- Test: `tests/test_9_drive.sh`

**Interfaces:**
- Produces: `baixar-drive.sh <link> <saida>` e `baixar-drive.sh --id <link>` (só imprime o identificador).

- [ ] **Step 1: Escrever o teste que falha** (sem rede)

```bash
#!/usr/bin/env bash
# Teste 9: extrai o identificador dos formatos de link do Drive e recusa link inválido.
set -u
REPO="${AEC_REPO:-$(cd "$(dirname "$0")/.." && pwd)}"
S="$REPO/scripts/baixar-drive.sh"
falha() { echo "FALHA: $*"; exit 1; }
confere() { r="$(bash "$S" --id "$1")"; [ "$r" = "$2" ] || falha "$1 -> '$r' (esperado $2)"; }

confere "https://drive.google.com/file/d/1AbC_d-9xyz/view?usp=sharing" "1AbC_d-9xyz"
confere "https://drive.google.com/open?id=ZZ12_ab-3" "ZZ12_ab-3"
confere "https://drive.google.com/uc?export=download&id=QQ77" "QQ77"
bash "$S" --id "https://example.com/video.mp4" >/dev/null 2>&1 && falha "aceitou link que não é do Drive"
echo "ok"
```

- [ ] **Step 2: Rodar e ver falhar**

Run: `bash tests/test_9_drive.sh`
Expected: `FALHA: ... -> ''`

- [ ] **Step 3: Criar `scripts/baixar-drive.sh`**

```bash
#!/usr/bin/env bash
# Baixa um arquivo do Drive compartilhado como "qualquer pessoa com o link".
# uso: baixar-drive.sh <link> <saida>   |   baixar-drive.sh --id <link>
# Só gravação do dono ou material já borrado. Desligue o compartilhamento depois.
set -u

extrai_id() {
  case "$1" in https://drive.google.com/*|https://drive.usercontent.google.com/*) ;; *) return 1 ;; esac
  printf '%s\n' "$1" | sed -nE -e 's#.*/file/d/([A-Za-z0-9_-]+).*#\1#p' -e 't' -e 's#.*[?&]id=([A-Za-z0-9_-]+).*#\1#p'
}

SO_ID=0; [ "${1:-}" = "--id" ] && { SO_ID=1; shift; }
ID="$(extrai_id "${1:-}")" && [ -n "$ID" ] || { echo "ERRO: não é um link de arquivo do Drive." >&2; exit 2; }
[ "$SO_ID" -eq 1 ] && { echo "$ID"; exit 0; }
SAIDA="${2:?uso: baixar-drive.sh <link> <saida>}"

curl -fL --retry 3 -o "$SAIDA" "https://drive.usercontent.google.com/download?id=$ID&export=download&confirm=t" \
  || { echo "ERRO: download falhou (domínio liberado no ambiente?)." >&2; exit 1; }
if head -c 300 "$SAIDA" | grep -qiE '<!doctype html|<html'; then
  echo "ERRO: veio uma página, não o arquivo. Compartilhe como 'qualquer pessoa com o link'." >&2
  exit 1
fi
ls -l "$SAIDA"
```

- [ ] **Step 4: Rodar o teste**

Run: `chmod +x scripts/baixar-drive.sh && bash tests/test_9_drive.sh`
Expected: `ok`

- [ ] **Step 5: Commit**

```bash
bash scripts/testar.sh && bash scripts/scan-segredos.sh && \
git add scripts/baixar-drive.sh tests/test_9_drive.sh && git commit -m "feat: baixa vídeo por link do Drive"
```

---

### Task 3: Preparar a sessão na nuvem

**Files:**
- Create: `scripts/nuvem-setup.sh`, `scripts/nuvem-inicio.sh`, `.claude/settings.json`
- Modify: `.gitignore` (acrescentar ao fim)
- Test: `tests/test_10_nuvem.sh`

**Interfaces:**
- Consumes: `scripts/instalar-terceiros.sh` e `AEC_TERCEIROS`, `AEC_SKILLS_DIR`, `AEC_CACHE` (Tarefa 1).

- [ ] **Step 1: Escrever o teste que falha**

```bash
#!/usr/bin/env bash
# Teste 10: o gancho não faz nada fora da nuvem, instala dentro dela e nunca derruba a sessão.
set -u
REPO="${AEC_REPO:-$(cd "$(dirname "$0")/.." && pwd)}"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
falha() { echo "FALHA: $*"; exit 1; }
printf 'x|%s/nao-existe|%040d|.|essencial\n' "$T" 0 > "$T/lista.txt"
roda() { AEC_TERCEIROS="$T/lista.txt" AEC_SKILLS_DIR="$T/dest" AEC_CACHE="$T/cache" bash "$REPO/scripts/nuvem-inicio.sh" 2>&1; }

s="$(CLAUDE_CODE_REMOTE= roda)" || falha "fora da nuvem saiu com erro"
[ -z "$s" ] && [ ! -d "$T/dest" ] || falha "fora da nuvem deveria não fazer nada"
s="$(CLAUDE_CODE_REMOTE=true roda)" || falha "na nuvem não pode derrubar a sessão"
echo "$s" | grep -q FALHA || falha "na nuvem deveria relatar a falha de instalação"
python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); assert "nuvem-inicio.sh" in d["hooks"]["SessionStart"][0]["hooks"][0]["command"]' "$REPO/.claude/settings.json" || falha "settings.json sem o gancho"
bash -n "$REPO/scripts/nuvem-setup.sh" || falha "nuvem-setup.sh com erro de sintaxe"
echo "ok"
```

- [ ] **Step 2: Rodar e ver falhar**

Run: `bash tests/test_10_nuvem.sh`
Expected: `FALHA: fora da nuvem saiu com erro`

- [ ] **Step 3: Criar os três arquivos**

`scripts/nuvem-inicio.sh`:

```bash
#!/usr/bin/env bash
# Gancho de início de sessão. Só age na nuvem; nunca impede a sessão de abrir.
[ "${CLAUDE_CODE_REMOTE:-}" = "true" ] || exit 0
AQUI="$(cd "$(dirname "$0")" && pwd)"
bash "$AQUI/instalar-terceiros.sh" 2>&1 | tail -20
exit 0
```

`scripts/nuvem-setup.sh`:

```bash
#!/usr/bin/env bash
# Cole este conteúdo no campo "setup script" do ambiente em claude.ai/code.
# Precisa terminar em ~5 min para o ambiente ficar em cache. Nunca falha a sessão.
apt-get update -qq || true
apt-get install -y -qq ffmpeg || true
pip install -q numpy scipy soundfile faster-whisper \
  || pip install -q --break-system-packages numpy scipy soundfile faster-whisper || true
```

`.claude/settings.json`:

```json
{
  "hooks": {
    "SessionStart": [
      { "hooks": [ { "type": "command", "command": "bash \"$CLAUDE_PROJECT_DIR/scripts/nuvem-inicio.sh\"" } ] }
    ]
  }
}
```

Acrescentar ao fim de `.gitignore`:

```
# Ajustes locais do Claude Code e lixo do Finder
.claude/settings.local.json
.DS_Store
```

- [ ] **Step 4: Rodar o teste**

Run: `chmod +x scripts/nuvem-*.sh && bash tests/test_10_nuvem.sh`
Expected: `ok`

- [ ] **Step 5: Commit**

```bash
bash scripts/testar.sh && bash scripts/scan-segredos.sh && \
git add .claude/settings.json .gitignore scripts/nuvem-setup.sh scripts/nuvem-inicio.sh tests/test_10_nuvem.sh && \
git commit -m "feat: prepara a sessão na nuvem"
```

---

### Task 4: Teste curto pelo celular (passo 0), com o dono

**Files:**
- Create: `docs/nuvem-passo-0.md`

- [ ] **Step 1: Criar `docs/nuvem-passo-0.md`**

````markdown
# Passo 0: teste na nuvem

## Antes (uma vez, em claude.ai/code)
1. Instalar o app do Claude no GitHub e liberar o repositório `agente-edicao-criativo`.
2. Editar o ambiente: rede **Limited**, com "package managers" marcado, mais os domínios `drive.google.com` e `drive.usercontent.google.com`.
3. No campo "setup script", colar o conteúdo de `scripts/nuvem-setup.sh`.

## No celular
Aba Code → repositório → branch `agente-na-nuvem` → ambiente configurado. Enviar o texto abaixo, trocando LINK pelo link de uma gravação sua com 100 MB ou mais, sem dado de cliente:

> Faça um teste e responda com uma tabela "item | funcionou | medida".
> 1. Versão do ffmpeg.
> 2. Sem olhar pastas, quais skills da sua lista começam com "hyperframes"?
> 3. Rode `bash scripts/instalar-terceiros.sh`, cole a saída exata do script e repita a pergunta 2.
> 4. Baixe LINK com `scripts/baixar-drive.sh` e informe tamanho, duração, resolução e quanto tempo levou.
> 5. Corte os primeiros 5 s em 1080x1920 e me entregue o arquivo na conversa.
> 6. Crie um projeto com `scripts/novo-reel.sh 99 teste`, renderize o modelo com a skill hyperframes-cli e informe o tempo.
> 7. Tente salvar no meu Drive, pelo conector, o vídeo cheio. Diga o que aconteceu.
> Não faça push nem altere o repositório.

Depois, desligar o compartilhamento do link.

## Resultados

| Item | Funcionou | Medida | Data |
|---|---|---|---|
| ffmpeg | | | |
| skills ao abrir a sessão | | | |
| skills depois de rodar o script | | | |
| download pelo Drive | | | |
| entrega na conversa | | | |
| render HyperFrames | | | |
| volta ao Drive | | | |

Como ler o item 3: linhas `já existe` mostram que o gancho instalou ao abrir a sessão; linhas `instalada` mostram que o gancho não rodou ou falhou.

## Decisões que saem daqui
- Gancho não rodou: passar a chamada do script para o setup script do ambiente.
- Skill instalada não aparece: o dono ativa as 13 na conta do claude.ai (ou a instalação passa para o setup script).
- Download falha: vídeo com bruto grande fica no Mac (Remote Control).
- Volta ao Drive falha: a entrega é a cópia leve na conversa; o arquivo cheio é gerado no Mac.
````

- [ ] **Step 2: Commit**

```bash
bash scripts/testar.sh && bash scripts/scan-segredos.sh && \
git add docs/nuvem-passo-0.md && git commit -m "docs: roteiro do teste na nuvem"
```

- [ ] **Step 3: Pedir OK para o push**, mostrando `git diff --stat main...HEAD`, `du -sh .` e o resultado da varredura. Só com o "ok" do dono:

```bash
GH_TOKEN="$(gh auth token --user fechazap-png)" git -c http.postBuffer=524288000 -c http.version=HTTP/1.1 -c credential.helper='!gh auth git-credential' push -u origin agente-na-nuvem
```

- [ ] **Step 4: O dono faz o teste.** Parar aqui até os resultados. Preencher a tabela, ajustar este plano se alguma decisão mudar e commitar.

---

### Task 5: Mover as skills para `.claude/skills/`

**Files:**
- Move: `skills/` → `.claude/skills/`
- Modify: `install.sh` (inteiro), `install.ps1`, os 6 `SKILL.md`, `README.md`, `docs/ARQUITETURA.md`, `docs/MAPA-DE-SKILLS.md`, `references/ambientes.md`
- Test: `tests/test_2_install.sh` (inteiro), `tests/test_5_lint_skills.py`

**Interfaces:**
- Produces: `install.sh` cria atalhos em `$DEST`, grava `$DEST/.aec_home` e guarda o que existia em `<pai de DEST>/skills.bak/<nome>.<data>`.

- [ ] **Step 1: Atualizar o lint** em `tests/test_5_lint_skills.py`

Trocar `SKILLS = os.path.join(REPO, "skills")` por:

```python
SKILLS = os.path.join(REPO, ".claude", "skills")
```

Trocar as duas linhas dentro de `if not pastas:` por:

```python
    print("FALHA: .claude/skills vazio")
    sys.exit(1)
```

Dentro do laço, logo depois de `texto = open(caminho, encoding="utf-8").read()`, acrescentar:

```python
            for link in re.findall(r"\]\((\.\.?/[^)#\s]+)", texto):
                if not os.path.exists(os.path.normpath(os.path.join(raiz, link))):
                    erros.append("%s: link quebrado %s" % (os.path.relpath(caminho, REPO), link))
```

- [ ] **Step 2: Reescrever `tests/test_2_install.sh`**

```bash
#!/usr/bin/env bash
# Teste 2: install.sh cria atalhos, é idempotente e guarda fora de skills/ o que existia.
set -u
REPO="${AEC_REPO:-$(cd "$(dirname "$0")/.." && pwd)}"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
falha() { echo "FALHA: $*"; exit 1; }

F="$T/repo falso"; D="$T/destino/skills"
mkdir -p "$F/.claude/skills/demo" "$D/demo"
cp "$REPO/install.sh" "$F/"
printf -- '---\nname: demo\ndescription: nova\n---\n' > "$F/.claude/skills/demo/SKILL.md"
echo "versão antiga" > "$D/demo/SKILL.md"

AEC_SKILLS_DIR="$D" bash "$F/install.sh" >/dev/null || falha "1ª instalação falhou"
[ -L "$D/demo" ] || falha "não criou atalho"
grep -q nova "$D/demo/SKILL.md" || falha "atalho aponta para o lugar errado"
grep -q antiga "$T"/destino/skills.bak/demo.*/SKILL.md || falha "não guardou a cópia antiga"
[ "$(ls "$D" | grep -c bak)" -eq 0 ] || falha "backup ficou dentro de skills/"
[ "$(cat "$D/.aec_home")" = "$F" ] || falha ".aec_home errado"

AEC_SKILLS_DIR="$D" bash "$F/install.sh" | grep -q '^igual' || falha "2ª execução deveria ser igual"
[ "$(ls "$T/destino/skills.bak" | wc -l | tr -d ' ')" = "1" ] || falha "criou backup sem necessidade"
echo "ok"
```

- [ ] **Step 3: Rodar e ver falhar**

Run: `bash tests/test_2_install.sh; python3 tests/test_5_lint_skills.py`
Expected: `FALHA: não criou atalho` (ou falha na 1ª instalação) e `FALHA: .claude/skills vazio`

- [ ] **Step 4: Mover as skills e corrigir links e a seção de recursos**

```bash
mkdir -p .claude && git mv skills .claude/skills
python3 - <<'PY'
import glob
NOVO = ('AEC_HOME="$(r="$(git rev-parse --show-toplevel 2>/dev/null)"; '
        'if [ -d "$r/.claude/skills/agente-edicao-criativo" ]; then echo "$r"; '
        'else cat ~/.claude/skills/.aec_home; fi)"')
VELHO = 'AEC_HOME="$(cat ~/.claude/skills/agente-edicao-criativo/AEC_HOME)"'
for f in glob.glob(".claude/skills/**/*.md", recursive=True):
    t = open(f, encoding="utf-8").read()
    t = t.replace(VELHO, NOVO)
    t = t.replace("](../../", "](../../../")
    t = t.replace("Se o arquivo `AEC_HOME` não existir", "Se `AEC_HOME` sair vazio")
    t = t.replace("As skills ficam instaladas em `~/.claude/skills` e não enxergam o repositório. Antes de tudo:",
                  "Dentro do repositório os recursos estão na raiz; fora dele, `install.sh` registra o caminho. Antes de tudo:")
    open(f, "w", encoding="utf-8").write(t)
PY
! grep -rn "agente-edicao-criativo/AEC_HOME" .claude/skills
```

Expected: sem saída e código 0 (o `!` faz o "nada encontrado" contar como sucesso).

- [ ] **Step 5: Reescrever `install.sh`**

```bash
#!/usr/bin/env bash
# Liga as skills deste repositório a ${AEC_SKILLS_DIR:-~/.claude/skills} por atalhos (Mac/Linux),
# para usá-las fora da pasta do repositório. Dentro dele elas já carregam de .claude/skills.
# O que existia no destino vai para ../skills.bak/ (fora de skills/, para não carregar em dobro).
set -u

REPO="$(cd "$(dirname "$0")" && pwd)"
DEST="${AEC_SKILLS_DIR:-$HOME/.claude/skills}"
BAK="$(dirname "$DEST")/skills.bak"
mkdir -p "$DEST" || { echo "ERRO: não consegui criar $DEST" >&2; exit 1; }

QUANDO="$(date +%Y%m%d-%H%M%S)"
N=0
for origem in "$REPO"/.claude/skills/*/; do
  [ -d "$origem" ] || continue
  origem="${origem%/}"
  nome="$(basename "$origem")"
  alvo="$DEST/$nome"
  if [ -L "$alvo" ] && [ "$(readlink "$alvo")" = "$origem" ]; then
    echo "igual      $nome"; N=$((N + 1)); continue
  fi
  if [ -e "$alvo" ] || [ -L "$alvo" ]; then
    mkdir -p "$BAK" && mv "$alvo" "$BAK/$nome.$QUANDO" || { echo "ERRO: não consegui guardar $alvo" >&2; exit 1; }
    echo "backup     $nome -> $BAK/$nome.$QUANDO"
  fi
  ln -s "$origem" "$alvo" || { echo "ERRO: falha ao ligar $nome" >&2; exit 1; }
  echo "ligada     $nome"
  N=$((N + 1))
done

[ "$N" -gt 0 ] || echo "AVISO: nenhuma skill em $REPO/.claude/skills." >&2
printf '%s\n' "$REPO" > "$DEST/.aec_home"
echo "AEC_HOME = $REPO"
echo "Pronto: $N skill(s). Rode scripts/instalar-terceiros.sh e depois scripts/doctor.sh."
```

- [ ] **Step 6: Ajustar `install.ps1`** (no Windows continua copiando)

Na linha que define `$Origens`, trocar as duas ocorrências de `(Join-Path $Repo 'skills')` por `(Join-Path $Repo '.claude\skills')`; no aviso, trocar `$Repo\skills` por `$Repo\.claude\skills`; e substituir as três linhas que definem `$home_aec`, criam a pasta e gravam `AEC_HOME` por:

```powershell
Set-Content -LiteralPath (Join-Path $Dest '.aec_home') -Value $Repo -Encoding UTF8
```

Não há PowerShell no Mac: registrar em `references/ambientes.md`, na parte do ASUS, "install.ps1 alterado em 26/11: a conferir".

- [ ] **Step 7: Ajustar a documentação**

```bash
python3 - <<'PY'
def linha(f, comeco, nova):  # troca a única linha que começa com `comeco`
    t = open(f, encoding="utf-8").read().split("\n")
    i = [n for n, l in enumerate(t) if l.startswith(comeco)]
    assert len(i) == 1, (f, comeco, len(i))
    t[i[0]] = nova
    open(f, "w", encoding="utf-8").write("\n".join(t))

linha("README.md", "O `install.sh` copia",
      "As skills carregam sozinhas dentro do repositório (`.claude/skills/`). Para usá-las em outras pastas, o `install.sh` cria atalhos em `~/.claude/skills` e grava o caminho em `~/.claude/skills/.aec_home`. Rodar duas vezes dá o mesmo resultado. O que existia no destino vai para `~/.claude/skills.bak/`. Para instalar em outra pasta, use `AEC_SKILLS_DIR=/outra/pasta ./install.sh`. As 13 skills de terceiros entram por `scripts/instalar-terceiros.sh`.")
linha("docs/ARQUITETURA.md", "O `install.sh` copia",
      "Dentro do repositório as skills carregam de `.claude/skills/`. Para usá-las em outras pastas, o `install.sh` cria atalhos em `~/.claude/skills` (ou em `AEC_SKILLS_DIR`) e grava `~/.claude/skills/.aec_home` com o caminho do repositório. Cada `SKILL.md` começa descobrindo esse caminho e usa `$AEC_HOME/references`, `$AEC_HOME/scripts`, `$AEC_HOME/templates` e `$AEC_HOME/catalog`. Rodar a instalação duas vezes dá o mesmo resultado. O que existia no destino vai para `skills.bak/`, ao lado de `skills/`.")
linha("docs/MAPA-DE-SKILLS.md", "Este mapa diz",
      "Este mapa diz qual skill dispara em cada caso, o que ela lê e quais scripts usa. Todas as skills localizam o repositório pela raiz do próprio projeto ou, fora dele, pelo arquivo `~/.claude/skills/.aec_home`, que o `install.sh` grava.")
linha("docs/ARQUITETURA.md", "├── skills/",
      "├── .claude/skills/  6 skills: orquestrador + 5 especialistas (carregam dentro do repositório)")
t = open("README.md", encoding="utf-8").read().replace("| `skills/` |", "| `.claude/skills/` |")
open("README.md", "w", encoding="utf-8").write(t)
PY
! grep -rn "agente-edicao-criativo/AEC_HOME" README.md docs/ARQUITETURA.md docs/MAPA-DE-SKILLS.md install.sh
```

Expected: sem saída e código 0.

- [ ] **Step 8: Rodar tudo** — `bash scripts/testar.sh` → todos `PASSOU`

- [ ] **Step 9: Instalar neste Mac e conferir** (mexe em `~/.claude/skills`: avisar o dono antes)

Run: `./install.sh && ls -l ~/.claude/skills | grep -E 'aec-|agente-edicao'`
Expected: 6 atalhos para o repositório; cópias antigas em `~/.claude/skills.bak/`.

Antes de rodar, confira se algo fora do repositório ainda lê o caminho antigo:

```bash
grep -rln "agente-edicao-criativo/AEC_HOME" --include='*.md' --include='*.sh' --include='*.py' ~/.claude/skills ~/projects ~/VIDEOS-FECHA-ZAP
```

Em 26/11 só as 6 cópias instaladas das próprias skills apareciam (serão substituídas). Qualquer outro resultado: mostrar ao dono antes de continuar.

Depois, abrir uma sessão nova dentro do repositório e conferir que cada uma das 6 aparece uma vez (a documentação diz que atalhos para a mesma pasta carregam uma vez só; a skill pessoal tem prioridade sobre a do projeto).

- [ ] **Step 10: Commit**

```bash
bash scripts/scan-segredos.sh && git add -A .claude install.sh install.ps1 README.md docs references tests && \
git status --short && git commit -m "refactor: skills em .claude/skills, instalação por atalhos"
```

---

### Task 6: `CLAUDE.md` "comece aqui"

**Files:**
- Create: `docs/CONTRIBUIR.md`
- Modify: `CLAUDE.md` (inteiro)
- Test: `tests/test_11_comece_aqui.sh`

- [ ] **Step 1: Escrever o teste que falha**

```bash
#!/usr/bin/env bash
# Teste 11: CLAUDE.md curto, aponta o orquestrador e as regras de manutenção.
set -u
REPO="${AEC_REPO:-$(cd "$(dirname "$0")/.." && pwd)}"
falha() { echo "FALHA: $*"; exit 1; }
n="$(wc -l < "$REPO/CLAUDE.md" | tr -d ' ')"
[ "$n" -lt 60 ] || falha "CLAUDE.md com $n linhas (máximo 59)"
for t in "agente-edicao-criativo" "docs/CONTRIBUIR.md" "Push só com OK"; do
  grep -q "$t" "$REPO/CLAUDE.md" || falha "CLAUDE.md sem '$t'"
done
grep -q "O que nunca entra" "$REPO/docs/CONTRIBUIR.md" || falha "CONTRIBUIR.md sem as regras"
echo "ok"
```

- [ ] **Step 2: Rodar e ver falhar** — `bash tests/test_11_comece_aqui.sh` → `FALHA: CLAUDE.md sem 'agente-edicao-criativo'`

- [ ] **Step 3: Mover as regras**

```bash
git mv CLAUDE.md docs/CONTRIBUIR.md
python3 - <<'PY'
f = "docs/CONTRIBUIR.md"
t = open(f, encoding="utf-8").read()
t = t.replace("# Regras deste repositório", "# Como manter este repositório")
t = t.replace("que lê `AEC_HOME`", "que acha a raiz do repositório")
open(f, "w", encoding="utf-8").write(t)
PY
```

- [ ] **Step 4: Criar o novo `CLAUDE.md`**

```markdown
# Agente de Edição Criativo: comece aqui

Escreva em português do Brasil, com acentos.

## O que fazer com cada pedido

| Pedido | Use |
|---|---|
| Criar, editar ou finalizar vídeo, Reel, anúncio ou motion | skill `agente-edicao-criativo` (orquestrador) |
| Conferir um render antes de entregar | skill `aec-qa-entrega` |
| Mudar o próprio repositório | leia `docs/CONTRIBUIR.md` antes |

Antes de propor qualquer coisa visual ou de texto, leia `references/regras-do-dono.md`.

## Sempre

- Roteiro aprovado pelo dono antes de renderizar.
- Não invente número, prova, cena ou fala de cliente.
- Nada de segredo, dado de cliente, vídeo ou áudio no git.
- Nada é publicado em rede social. Push só com OK do dono.
- Se faltar skill essencial, chave ou material, diga o que falta; não troque por outra coisa em silêncio.

## Na nuvem

- Rode `bash scripts/doctor.sh` antes de começar.
- Vídeo bruto chega por link do Drive: `scripts/baixar-drive.sh <link> <saida>`.
- Resultados do teste da nuvem e limites conhecidos: `docs/nuvem-passo-0.md`.
```

- [ ] **Step 5: Rodar** — `bash scripts/testar.sh` → todos `PASSOU`

- [ ] **Step 6: Commit**

```bash
bash scripts/scan-segredos.sh && git add CLAUDE.md docs/CONTRIBUIR.md tests/test_11_comece_aqui.sh && \
git commit -m "docs: CLAUDE.md comece aqui; regras em docs/CONTRIBUIR.md"
```

---

### Task 7: `doctor.sh` falha quando falta skill essencial

**Files:**
- Modify: `scripts/doctor.sh` (bloco "Skills de terceiros", teste do Chrome e resumo final)
- Test: `tests/test_12_doctor.sh`

**Interfaces:**
- Consumes: `scripts/terceiros.txt` (Tarefa 1).

- [ ] **Step 1: Escrever o teste que falha**

```bash
#!/usr/bin/env bash
# Teste 12: doctor sai 1 sem as essenciais e 0 com elas (mesmo sem as opcionais).
set -u
REPO="${AEC_REPO:-$(cd "$(dirname "$0")/.." && pwd)}"
for b in ffmpeg ffprobe node python3; do command -v "$b" >/dev/null 2>&1 || { echo "PULADO: sem $b"; exit 77; }; done
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
falha() { echo "FALHA: $*"; exit 1; }

AEC_SKILLS_DIR="$T/vazio" bash "$REPO/scripts/doctor.sh" > "$T/a.txt" && falha "sem skills deveria sair 1"
grep -q "essencial" "$T/a.txt" || falha "não disse que falta essencial"
for s in $(awk -F'|' '$5=="essencial"{print $1}' "$REPO/scripts/terceiros.txt"); do
  mkdir -p "$T/ok/$s" && echo x > "$T/ok/$s/SKILL.md"
done
AEC_SKILLS_DIR="$T/ok" bash "$REPO/scripts/doctor.sh" > "$T/b.txt" || falha "com as essenciais deveria sair 0"
grep -q "FALTA.*motionmaxxing" "$T/b.txt" || falha "não avisou a opcional ausente"
echo "ok"
```

- [ ] **Step 2: Rodar e ver falhar** — `bash tests/test_12_doctor.sh` → `FALHA: sem skills deveria sair 1`

- [ ] **Step 3: Editar `scripts/doctor.sh`**

Trocar o trecho que começa em `echo "Skills de terceiros em $SKILLS:"` e termina no `done` do laço `for s in hyperframes:...` por:

```bash
echo "Skills de terceiros em $SKILLS:"
LISTA="$(cd "$(dirname "$0")" && pwd)/terceiros.txt"
ESSENCIAL=0
while IFS='|' read -r nome url commit caminho prio; do
  case "$nome" in ''|\#*) continue ;; esac
  if [ -f "$SKILLS/$nome/SKILL.md" ]; then linha OK "$nome" "-" "$prio"
  else
    linha FALTA "$nome" "-" "$prio"
    [ "$prio" = "essencial" ] && ESSENCIAL=$((ESSENCIAL + 1))
  fi
done < "$LISTA"
```

Trocar a linha `if` do Google Chrome por:

```bash
if [ -x "${CHROME_PATH:-/nao-existe}" ] || [ -d "/Applications/Google Chrome.app" ] || command -v google-chrome >/dev/null 2>&1 || command -v google-chrome-stable >/dev/null 2>&1; then
```

Trocar as três últimas linhas (do `if [ "$CRITICO" -ne 0 ]` ao `exit 0`) por:

```bash
if [ "$CRITICO" -ne 0 ]; then echo "Falta item crítico (ffmpeg, node ou python3)."; exit 1; fi
if [ "$ESSENCIAL" -ne 0 ]; then echo "Falta $ESSENCIAL skill essencial. Rode scripts/instalar-terceiros.sh."; exit 1; fi
echo "Nada crítico faltando."
exit 0
```

- [ ] **Step 4: Rodar** — `bash scripts/testar.sh && bash scripts/doctor.sh` → testes `PASSOU`; neste Mac, `Nada crítico faltando.`

- [ ] **Step 5: Commit**

```bash
bash scripts/scan-segredos.sh && git add scripts/doctor.sh tests/test_12_doctor.sh && \
git commit -m "fix: doctor falha quando falta skill essencial"
```

---

### Task 8: Fechamento

- [ ] **Step 1: Clone limpo**

```bash
D="$(mktemp -d)" && git clone -q -b agente-na-nuvem . "$D/r" && \
bash "$D/r/scripts/testar.sh" && ls "$D/r/.claude/skills" && du -sh "$D/r"
```

Expected: todos `PASSOU`, 6 skills, menos de 50 MB.

- [ ] **Step 2: Pedir OK e fazer push** (mesmo comando da Tarefa 4, Step 3), mostrando antes a lista de arquivos, o tamanho e a varredura.

- [ ] **Step 3: Sessão nova pelo celular** na branch, perguntando: "Quais skills deste repositório você enxerga e qual usaria para fazer um Reel?" Expected: as 6 próprias, e o orquestrador. Anotar em `docs/nuvem-passo-0.md`.

- [ ] **Step 4: Merge em `main`** só depois do OK do dono; em seguida, escrever o plano 2.
