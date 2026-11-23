# Regras deste repositório

Escreva em português do Brasil, com acentos.

## O que nunca entra
- Vídeos e renders (`*.mp4`, `*.mov`, `*.wav`, `out/`, `work/`).
- Segredos: chaves, tokens, caminhos de chaves, telefone, e-mail, Pix.
- Voz clonada, prints, zips de WhatsApp e nomes de clientes.
- Áudios do Mixkit, porque entram só pelo manifesto.
- Modelos (Whisper, BiRefNet).
- Cópias de skills de terceiros, que são citadas só pelo nome.

A única exceção de áudio é `catalog/sounds/cc0/`, e cada arquivo dela precisa estar em `manifesto-cc0.json`. O teto do repositório é 50 MB.

## Antes de cada commit
1. `scripts/testar.sh` passa por inteiro.
2. `scripts/scan-segredos.sh` passa (também roda como hook de pré-commit).

## Push
- O desenvolvimento é em git local. **Push só com OK do dono.**
- Antes de pedir o OK, mostre a lista de arquivos, o tamanho do repositório e o resultado do `scan-segredos.sh`.
- O repositório é privado na conta da organização. O token entra só no comando, sem trocar o login ativo do `gh`.

## Ao editar as skills
- Em cada SKILL.md, o `name` do frontmatter é igual ao nome da pasta e a `description` não fica vazia.
- Cada SKILL.md começa pela seção "Onde estão os recursos", que lê `AEC_HOME`.
- O corpo tem menos de 400 linhas. O conteúdo longo vai para `references/`.
- Regra nova do dono vai para `references/regras-do-dono.md`, com o porquê.
- Fato novo sobre a máquina vai para `references/ambientes.md`. No ASUS, só com medida real; o que não foi medido fica "a medir".
- Não invente fatos. Tudo vem de fonte, medida ou decisão do dono.
