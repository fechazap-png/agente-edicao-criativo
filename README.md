# Agente de Edição Criativo

Skills do Claude Code, referências, templates e scripts para criar, editar e finalizar vídeos, Reels e motion graphics. O agente é o mesmo em qualquer máquina: Mac M1 de 8 GB ou ASUS VivoBook. Ele junta o que funcionou ao longo de dezenas de Reels: um fluxo de 7 fases, as regras do dono, receitas de estilo medidas, guardas de render e QA com evidência.

## Instalar

```bash
git clone <url-do-repositório> agente-edicao-criativo
cd agente-edicao-criativo
./install.sh          # no Windows: ./install.ps1
scripts/doctor.sh     # confere ffmpeg, node, python, Chrome, Whisper e as skills de terceiros
```

### Windows (ASUS)

```powershell
git clone <url-do-repositório> agente-edicao-criativo
cd agente-edicao-criativo
powershell -ExecutionPolicy Bypass -File .\install.ps1
powershell -ExecutionPolicy Bypass -File .\scripts\windows\doctor.ps1
powershell -ExecutionPolicy Bypass -File .\scripts\windows\medir-asus.ps1
```

Os scripts em `scripts/windows/` (`doctor`, `medir-asus`, `novo-reel`, `trava-render`, `vigia-render`) são o equivalente nativo dos `.sh`, sem precisar de WSL. **Ainda não foram executados no ASUS**: foram escritos a partir dos `.sh` e dependem do primeiro teste real. Os limites de `maquina-windows.conf` são os do Mac e estão marcados "a medir". `scan-segredos.sh` e `testar.sh` continuam em bash (Git Bash ou WSL); eles são de desenvolvimento, não de uso diário.

O `install.sh` copia `skills/*` para `~/.claude/skills` e grava o caminho do repositório em `~/.claude/skills/agente-edicao-criativo/AEC_HOME`. Rodar duas vezes dá o mesmo resultado. Uma skill instalada que você alterou ganha `.bak` em vez de ser sobrescrita. Para instalar em outra pasta, use `AEC_SKILLS_DIR=/outra/pasta ./install.sh`.

O `doctor.sh` só diz o que falta, sem instalar nada sozinho. Ele também avisa se a skill antiga `agente-edicao-video` ainda está instalada, porque ela duplica os gatilhos.

## Usar

```bash
scripts/novo-reel.sh 44 meu-slug     # cria reel-44-meu-slug/ com docs, work, out, final, tema, fontes e checklist
```

Depois é só pedir no Claude Code: "edite este vídeo…", "faça um Reel como o Vácuo…", "confira o render…". O orquestrador `agente-edicao-criativo` conduz as fases e chama as especialistas. O mapa completo está em [`docs/MAPA-DE-SKILLS.md`](docs/MAPA-DE-SKILLS.md).

Para baixar os sons do Mixkit (opcional): `scripts/baixar-mixkit.sh`.

## Estrutura

| Pasta | O que tem |
|---|---|
| `skills/` | `agente-edicao-criativo` (orquestrador), `aec-motion`, `aec-som`, `aec-formatos`, `aec-legenda-zoom`, `aec-qa-entrega` |
| `references/` | `regras-do-dono.md`, `estilos.md`, `glossario.md`, `ambientes.md` |
| `templates/reel/` | projeto-modelo com tema `ml-creme`, fontes e `CHECKLIST.md` |
| `scripts/` | `novo-reel.sh`, `trava-render.sh`, `vigia-render.sh`, `doctor.sh`, `scan-segredos.sh`, `testar.sh`, `qa/` |
| `catalog/` | `sounds/cc0/` (uisfx + openverse) e `manifesto-mixkit.json` |
| `tests/` | testes rodados por `scripts/testar.sh` |
| `docs/` | [`ARQUITETURA.md`](docs/ARQUITETURA.md), [`MAPA-DE-SKILLS.md`](docs/MAPA-DE-SKILLS.md), specs |

Ficam de fora: vídeos e renders, chaves e tokens, voz clonada, prints e dados de clientes, os áudios do Mixkit, modelos (Whisper, BiRefNet) e as skills de terceiros. As skills de terceiros (HyperFrames e similares, `real-sfx`, `embedded-captions`, `talking-head-recut`, `motion-graphics`, `style-sampling`) são citadas pelo nome e conferidas pelo `doctor.sh`.

## Licenças

- **Sons CC0 incluídos** em `catalog/sounds/cc0/`: `uisfx` e `openverse`, com `LICENSE-AUDIO` e créditos. Cada arquivo consta em `manifesto-cc0.json`.
- **Mixkit por manifesto:** a licença do Mixkit não permite redistribuir os arquivos soltos, então o repositório traz só nome, link e licença (`manifesto-mixkit.json`) e cada máquina baixa o seu.
- **Fontes:** Inter Tight, Instrument Serif, Archivo Black e Archivo SemiBold, todas sob licença OFL.
