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
