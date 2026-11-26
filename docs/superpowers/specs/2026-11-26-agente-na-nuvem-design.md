# Agente de Edição na nuvem e no Mac: desenho (spec)

Data: 26/11/2026. Estado: estrutura aprovada pelo dono em conversa; este documento aguarda a revisão dele. Complementa o desenho de 22/11 (`2026-11-22-agente-edicao-criativo-design.md`).

## 1. Objetivo

Uma sessão nova do Claude Code, aberta pelo celular ou no computador, produz um vídeo com as regras, o método e o gosto do dono usando só o que está escrito no repositório.

**Quem usa:** o próprio dono, em duas formas:
- **A:** Claude Code no Mac (e no ASUS).
- **C:** aba Code do app no celular, em sessão na nuvem.

**Não é objetivo:** outras pessoas ou outras empresas usarem o agente; front-end ou app. Um agente não precisa de tela para ler a estrutura.

**Limite:** um agente novo não herda conversas. Ele sabe só o que estiver em arquivo.

## 2. Situação medida em 26/11

- Clone limpo instala 6 skills por `install.sh`; os testes passam; o repositório tem 15 MB.
- Das 14 notas de correção do dono, 13 têm menção no repositório (busca por palavras, sem conferir o conteúdo inteiro).
- Abrir a pasta não ativa as skills: elas estão em `skills/`, e o Claude Code carrega as do projeto em `.claude/skills/`.
- Fora do repositório: a skill de copy `fecha-zap-conteudo`, as notas de memória sobre os vídeos, as receitas do anúncio de 26/11, 13 skills de terceiros e os arquivos pesados.
- `doctor.sh` informa "nada crítico" mesmo com as 13 skills de terceiros ausentes.

## 3. Estrutura

```
agente-edicao-criativo/
├── CLAUDE.md                  muda: "comece aqui"
├── .claude/
│   ├── settings.json          novo: gancho de início de sessão (só na nuvem)
│   └── skills/                muda: antes em skills/
│       ├── agente-edicao-criativo/    orquestrador
│       ├── aec-motion/  aec-som/  aec-formatos/
│       ├── aec-legenda-zoom/  aec-qa-entrega/
│       └── fecha-zap-conteudo/        novo
├── references/                + aprendizados.md, anuncios.md
├── exemplos/                  novo: roteiros aprovados, anonimizados
├── scripts/
│   ├── receitas/              novo: limpar-ruido, borrar-dados, layout-noticia
│   ├── nuvem-setup.sh         novo
│   └── instalar-terceiros.sh  novo
├── templates/                 reel/ + anuncio-noticia/
├── catalog/                   sons CC0, manifesto Mixkit, manifesto do Drive
├── docs/                      + CONTRIBUIR.md (regras do repositório, hoje no CLAUDE.md)
└── tests/                     + aceitacao.md
```

### CLAUDE.md "comece aqui"

Curto (menos de 60 linhas). Diz: pedido de vídeo vai para o orquestrador; pedido de roteiro vai para `fecha-zap-conteudo`; regras que nunca mudam (nada de segredo ou dado de cliente no git; push só com OK; nada é publicado). As regras de manutenção vão para `docs/CONTRIBUIR.md`, citado no `CLAUDE.md`.

## 4. Como as skills carregam

| Onde | Como |
|---|---|
| Sessão na nuvem | Automático, de `.claude/skills/` do repositório clonado |
| Mac, dentro do repositório | Automático |
| Mac, em outra pasta | `install.sh` cria **atalhos** em `~/.claude/skills/` apontando para o repositório |
| Windows (ASUS) | `install.ps1` continua copiando |

Atalho no lugar de cópia evita que uma versão antiga em `~/.claude/skills/` prevaleça sobre a do repositório. Se já existir uma cópia, o `install.sh` a guarda como backup, como hoje.

Cada `SKILL.md` passa a achar os recursos assim: primeiro a raiz do repositório atual; se a sessão estiver fora dele, o arquivo `AEC_HOME`.

Muda junto: `install.sh`, `install.ps1`, `tests/test_2_install.sh`, `tests/test_5_lint_skills.py`, `README.md` e `docs/`.

## 5. Onde cada coisa fica

| Lugar | Conteúdo |
|---|---|
| GitHub (privado) | Skills, regras, receitas, exemplos, manifestos |
| Drive (privado) | Vídeos brutos e finais, banco de sons, músicas, fotos já borradas |
| Ambiente da nuvem | Chave da ElevenLabs como segredo de rede; identificador da voz como variável |
| Só no Mac | Prints sem borrão, dados de clientes, lista de nomes a bloquear, memória local |

**Regra:** print ou gravação com dado de cliente é borrado no Mac **antes** de ir para o Drive ou para a nuvem.

## 6. Conteúdo que entra

### 6.1 Copy (`fecha-zap-conteudo`)
Entra anonimizada: "cliente A", "cliente B", sem nome, telefone ou foto. Ficam os fatos, valores e falas já usados nos vídeos. Os erros conhecidos (o que não afirmar) continuam listados. A cópia local fora do repositório passa a ser um atalho para a do repositório.

### 6.2 Aprendizados (`references/aprendizados.md`)
Destilado das notas de memória: o que o dono aprovou, o que rejeitou e por quê, por formato. Não é cópia das notas: sem nomes, sem pendências antigas, sem caminhos da máquina.

### 6.3 Anúncios (`references/anuncios.md`)
Regras de anúncio pago (diferentes das do Reel orgânico): botão "Saiba Mais", preço "a partir de", garantia conforme a página de venda, prova só com número que o print mostra, layout de notícia sem imitar veículo real.

### 6.4 Receitas (`scripts/receitas/`)
| Receita | Origem | Ajuste para a nuvem |
|---|---|---|
| `limpar-ruido` | gravação de celular, filtro de Wiener + EQ | cortes passam a ser parâmetro; usa numpy e scipy |
| `borrar-dados` | OCR do macOS em todos os quadros | no Mac continua com Vision; a lista de termos vem de arquivo local, **nunca do código** |
| `layout-noticia` | compositor do anúncio de retomada | manchete, tarja e CTA viram parâmetros; fontes livres |

O borrão fica **só no Mac** nesta versão, porque o material sem borrão não sai dele.

Cada receita tem uma checagem própria que roda com dados sintéticos.

## 7. Skills de terceiros (as 13)

| Prioridade | Skills | Fonte |
|---|---|---|
| Essenciais | `hyperframes`, `hyperframes-core`, `hyperframes-animation`, `hyperframes-audio`, `hyperframes-cli` | `heygen-com/hyperframes` (Apache 2.0) |
| Muito úteis | `talking-head-recut`, `embedded-captions` | idem |
| Muito úteis | `marketing-psychology` | `coreyhaines31/marketingskills` (MIT); a cópia instalada é idêntica ao commit `e4283c6616` |
| Muito úteis | `real-sfx` | `Clipwing/skills`, pasta `skills/real-sfx`; 996 de 997 arquivos idênticos ao commit `edbefcbc34` (só o `config.json` local difere). O repositório não declara licença na raiz; o README da skill diz scripts MIT |
| Ocasionais | `motion-graphics`, `style-sampling`, `website-to-video` | `heygen-com/hyperframes` |
| Ocasionais | `motionmaxxing` (47 MB) | `Tejashmakwana/motionmaxxing` (tem licença) |

- Nenhuma é copiada para o git. `instalar-terceiros.sh` instala da fonte, em versão fixada, e confere se as 13 estão presentes.
- Na nuvem, quem chama o script é o gancho de início de sessão em `.claude/settings.json` (sai na hora fora da nuvem). Se o passo 0 mostrar que o script de preparação do ambiente funciona melhor, a chamada passa para ele.
- `real-sfx`: instalar da fonte para uso próprio, sem redistribuir.
- Se a instalação na nuvem não fizer a skill aparecer para o agente (a testar no passo 0), o caminho é ativar pela conta.
- `real-sfx` depende de biblioteca de sons; na nuvem usa o banco do Drive.
- `doctor.sh` passa a **falhar** quando faltar uma essencial e a avisar pelas demais.

## 8. Ambiente da nuvem

Máquina Linux (Ubuntu 24.04, 4 vCPUs, 16 GB de RAM, 30 GB de disco), com Python, Node e Chrome.

- `nuvem-setup.sh`: instala ffmpeg e as bibliotecas Python; precisa terminar em cerca de 5 minutos para o ambiente ficar em cache.
- Rede: o padrão é limitado. Liberar a API da ElevenLabs, o site do Mixkit, a origem do modelo Whisper e os domínios de download do Drive (`drive.google.com`, `drive.usercontent.google.com`).
- Chave: cadastrada como segredo de rede do ambiente. O agente não a vê, e ela nunca entra em arquivo.
- Trava de render e vigia: adaptar o que hoje é só de macOS. `maquina.conf` ganha o perfil `nuvem`.
- Acesso: a sessão precisa de permissão no repositório privado da conta `fechazap-png` (app do Claude no GitHub).

## 9. Fluxo de um vídeo pelo celular

1. O dono pede o vídeo e entrega o material.
2. A sessão clona o repositório; o `CLAUDE.md` aponta o orquestrador.
3. Roteiro (aprovação do dono) → montagem → render → QA.
4. Entrega: arquivo na conversa e cópia no Drive. Envio por WhatsApp continua sendo feito no Mac.

**O material entra por link do Drive** (decisão do dono em 26/11). A sessão baixa o arquivo direto do link para o disco dela; o conector do Drive não serve para vídeo grande, porque o conteúdo passaria pela conversa.

- O link precisa estar como "qualquer pessoa com o link". Quem tiver o endereço vê o arquivo, então: só gravação do próprio dono ou material já borrado, e o compartilhamento é desligado depois da entrega.
- O passo 0 testa com um arquivo de pelo menos 100 MB. Se falhar, vídeo com gravação grande fica no Mac (Remote Control) e a nuvem faz motion, roteiro e peças sem bruto.
- **A volta ainda está em aberto:** o link só serve para baixar. A cópia leve vai na conversa; como devolver o arquivo cheio ao Drive se testa no passo 0.

## 10. Quando algo falta

| Falta | O agente faz |
|---|---|
| Skill essencial | Para e diz qual e como instalar |
| Skill não essencial | Segue sem ela e avisa no fim |
| Chave ou voz | Diz que não há narração; não troca de voz |
| Domínio bloqueado | Informa o domínio a liberar |
| Dado de cliente sem borrão | Para e pede o material borrado |
| Material que não chegou | Pede; não inventa cena, número ou prova |

## 11. Testes

- `scripts/testar.sh` continua obrigatório antes de cada commit.
- `scan-segredos.sh` passa a ler também uma lista local de nomes bloqueados, que não vai para o git. Sem a lista, avisa.
- Cada receita: checagem com dados sintéticos.
- `doctor.sh`: confere ffmpeg, Python, Node, Chrome e as 13 skills.
- **Aceitação (`tests/aceitacao.md`):** uma sessão nova na nuvem, aberta pelo celular, sem contexto, recebe o pedido-padrão (um Reel de 30 s a partir de um roteiro e dois materiais de teste) e entrega o vídeo. Passa se: formato 9:16; paleta e legenda conforme as regras; roteiro nos 5 blocos; nenhum fato inventado; QA verde; nenhum dado de cliente. O que ela errar vira texto no repositório e o teste se repete.

## 12. Fases

Cada fase termina com algo verificável.

0. **Teste curto na nuvem:** material entra, renderiza e volta; uma skill de terceiro instalada na sessão aparece.
1. **Carregamento:** mover as skills, `CLAUDE.md` novo, `install.sh` com atalhos, testes ajustados.
2. **Conteúdo:** copy anonimizada, aprendizados, anúncios, exemplos.
3. **Receitas e ambiente:** três receitas, `nuvem-setup.sh`, `instalar-terceiros.sh`, `doctor.sh`.
4. **Drive:** organizar sons e materiais; manifesto.
5. **Aceitação** pelo celular.

## 13. O que depende do dono

- Autorizar o app do Claude no repositório.
- Cadastrar a chave da ElevenLabs e liberar os domínios no ambiente.
- Subir ou autorizar a subida do banco de sons para o Drive.
- Dar OK a cada push.

## 14. A verificar (não afirmado)

- Download de vídeo grande por link do Drive na sessão, e a devolução do arquivo cheio.
- Skill instalada pelo script aparece para o agente.
- Render do HyperFrames na máquina da nuvem, e quanto tempo leva.
- Comando que instala só uma skill de um repositório com várias, em versão fixada.
