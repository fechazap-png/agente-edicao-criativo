# Glossário de edição

Fonte: `~/Agente de Edicao de VIDEO/GLOSSARIO.md`. Todo pedido é uma combinação de duas camadas. O que não for dito usa o padrão (★).

Sumário: Camada 1 (estilo, blocos, legenda, transição, SFX, formato) · Camada 2 (corte, tema, fecho, ritmo, trilha) · Como pedir · Nome dos arquivos.

---

## Camada 1: estilo e formato (como o vídeo é montado)

### Estilo de edição (a linguagem do vídeo inteiro)
| nome | descrição | estado |
|---|---|---|
| **DEMONSTRAÇÃO** ★ | o dono em card + prints com foco + celular com o app; legenda em pílula palavra a palavra; frases subindo em sincronia com a fala; transições cromática/pixel; efeitos sonoros | pronto (todos os vídeos recentes) |
| **POSTER** | foto dele parada com máscara, uma frase grande dominando a tela, quase sem legenda, cortes secos | pronto só como bloco (cena da nota de voz); pode virar vídeo inteiro |
| **CRU** | ele em tela cheia, só legenda, sem gráficos, cortes secos (talking head puro) | a construir |

### Blocos (moldes de cena que compõem um estilo)
| nome | o que mostra |
|---|---|
| **CARD** | câmera em card + linhas cinéticas embaixo |
| **PRINT-FOCO** | print de conversa com foco e escurecimento do resto + bolha da câmera |
| **CELULAR** | mockup do app com toques animados + título "Encontre. Adapte. Responda." |
| **FOTO** | fotos reais da operação com zoom lento + frase |
| **POSTER** | foto parada com máscara + frase grande |
| **CARTÃO** | cartão final: "Aprenda a transmitir confiança pelo WhatsApp" + Saiba mais + R$47 |

### Legenda
| nome | descrição |
|---|---|
| **PÍLULA** ★ | pílula escura, palavra ativa colorida, até 4 palavras por vez |
| **KARAOKÊ** | palavras grandes no centro da tela, estilo TikTok |
| **SEM** | sem legenda |

Obs.: nos motions em tema `ml-creme`, a legenda padrão passou a ser `ML.cap` palavra por palavra com uma palavra em serif itálico laranja (ver `aec-legenda-zoom`).

### Transição (entre blocos)
| nome | descrição |
|---|---|
| **CROMÁTICA** ★ | separação RGB + flash curto |
| **PIXEL** | buraco de pixels (usado na entrada do cartão) |
| **FLASH** | só o flash |
| **SECA** | corte direto, sem efeito |

### Efeitos sonoros
**SFX-ON** ★ (whoosh nas entradas, impacto nas palavras-chave) · **SFX-OFF**.
Obs.: o glossário original também listava "notificação nos prints, clique nos toques"; a regra posterior do dono (Reel 35) veta pops, plins, ticks e dings. Use só o que `aec-som` permite.

### Formato
| nome | tamanho | uso | estado |
|---|---|---|---|
| **REELS** ★ | 1080×1920 (9:16) | Reels, Stories, TikTok | pronto |
| **FEED** | 1080×1350 (4:5) | feed | pronto |
| **QUADRADO** | 1080×1080 (1:1) | | a construir |
| **YOUTUBE** | 1920×1080 (16:9) | | a construir |
| **AMBOS** | REELS + FEED | | |

---

## Camada 2: conteúdo e cor (o que o vídeo diz e como se veste)

### Corte (roteiro, quais falas)
| nome | conteúdo | duração típica |
|---|---|---|
| **PROVA** ★ | gancho "confiança… vou pensar → pode fazer" + prints de Pix e pedidos | 21–28 s |
| **DOR+APP** | "trabalha certo… perde a venda pro picareta" + demo do app | 26–32 s |
| **PIX+VENDER** | prints de Pix + "atender de verdade… gostar de atender" + fecho | 36–38 s |
| **DEMO** | o longo: gancho → dor → provas → quem entrega → app → fecho | 52 s |

### Tema (paleta)
| nome | descrição |
|---|---|
| **VERDE** ★ | paleta da LP: verde escuro, creme, lima |
| **VINHO** | referência do poster: preto, vinho, creme, rosa |

Obs.: para motion novo, o padrão desde 16/11/2026 é `ml-creme` 60/30/10 (ver `aec-motion`).

### Fecho (última fala antes do cartão)
| nome | o que é |
|---|---|
| **SEM-FECHO** ★ | termina no último bloco do corte |
| **RISCO-REAL** | fala real da gravação: "tirando o risco do cliente, assumindo todo o risco…" (câmera, lábios sincronizados) |
| **RISCO-NOTA** | nota de voz dele: "Você tira todo o risco do cliente e com certeza você assume esse risco" (bloco POSTER) |

### Ritmo
**NATURAL** ★ (pausas da fala como gravadas) · **SECO** (pausas cortadas em takes, vídeo e áudio juntos).

### Trilha
**HIPHOP** ★ (`hip hop back groud.MP3`) · **0908** (`0908.MP3`, mais quente) · **SEM-TRILHA**. Os arquivos ficam no material do dono, não no repositório.

---

## Como pedir
Escreva os eixos que importam; o resto fica no padrão.
- `PROVA · VINHO · REELS`
- `DOR+APP · legenda KARAOKÊ · transição SECA · FEED`
- `PIX+VENDER · POSTER · RISCO-NOTA · 0908 · AMBOS`

## Nome dos arquivos entregues
`fnz_<CORTE>_<ESTILO>_<TEMA>_<FECHO>_<RITMO>_<TRILHA>_<FORMATO>_v<N>.mp4`
ex.: `fnz_prova_demonstracao_vinho_semfecho_seco_0908_reels_v1.mp4`

## Tradução das entregas antigas
| arquivo antigo | camada 1 | camada 2 |
|---|---|---|
| prova-v3 | DEMONSTRAÇÃO · PÍLULA · CROMÁTICA · REELS+FEED | PROVA · VERDE · SEM-FECHO · SECO · HIPHOP |
| prova-v2 | DEMONSTRAÇÃO · PÍLULA · CROMÁTICA · REELS+FEED | PROVA · VERDE · SEM-FECHO · NATURAL · HIPHOP |
| dor-app-v2 | DEMONSTRAÇÃO · PÍLULA · CROMÁTICA · REELS+FEED | DOR+APP · VERDE · SEM-FECHO · NATURAL · HIPHOP |
| dor-app-v3-dark | DEMONSTRAÇÃO (fecho em POSTER) · REELS+FEED | DOR+APP · VINHO · RISCO-NOTA · NATURAL · 0908 |
| pix-saber-vender-v3 | DEMONSTRAÇÃO · PÍLULA · CROMÁTICA · REELS+FEED | PIX+VENDER · VERDE · RISCO-REAL · NATURAL · HIPHOP |
| pix-saber-vender-v4-dark | DEMONSTRAÇÃO (fecho em POSTER) · REELS+FEED | PIX+VENDER · VINHO · RISCO-NOTA · NATURAL · 0908 |
