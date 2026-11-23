# Estilos de referência e método de análise

Fontes: `agente-edicao-video/references/estilos-de-referencia.md` e `PROMPT-ESTILO-VACUO.md`. Os projetos de origem ficam no Mac do dono (`~/projects/venda-na-pratica/reel-32-orcamento-vacuo/`, `reel-10-vacuo/`, `reel-43-gero-desejo-antes-do-preco/ESTRUTURA-LEGENDA-VACUO.md`); em outra máquina, use só este arquivo.

Sumário: 1. Método de análise · 2. Tipo A: texto atrás da pessoa (Vácuo, Reel 32) · 3. Prompt pronto do Vácuo · 4. Tipo B: motion de interface (Reel 10) · 5. Receita do hook · 6. O que não repetir.

## 1. Método de análise de referência

Use só a linguagem visual e sonora. Nenhuma frase, rosto, marca, número ou imagem do vídeo de terceiros entra na peça. Para amostrar estilo de forma estruturada, a skill de terceiros `style-sampling` ajuda.
- **Cortes:** diferença média de luminância a 30 fps, limiar 12. Duração em ms pela contagem de quadros (±33 ms).
- **Folhas de quadros:** 4 q/s (24 quadros = 6 s por folha); zoom a 30 q/s nas transições.
- **Medir:** ritmo (s por cena e eventos internos por segundo), alternância claro/escuro por segundo, hierarquia tipográfica (níveis, % da altura, cor de acento), profundidade (camadas), UI mudando de estado dentro da cena, quadro final parado.
- **Áudio:** ebur128 (LUFS/LRA), astats, silencedetect, espectrograma, onsets de grave/agudo cruzados com cortes. O agente não ouve: tudo que sai só de números vai marcado como *(inferência)*.
- **Saída:** tabela cena a cena + padrões + "como aplicar ao nosso roteiro" (bloco de fala → técnica → aplicação), salva em `referencia/REFERENCIA-ANALISE.md` da pasta do vídeo.

Referências já analisadas (Reel 10): uma de **motion puro** (58,8 s, 17 cenas, ~3,5 s/cena, evento a cada 0,7–1,0 s, 7 inversões claro/escuro, flash branco = grave, 3 níveis tipográficos com 1 acento) e uma de **tipografia cinematográfica** (34,6 s, palavra serifada que "pousa" em ~270 ms, 3 camadas de profundidade, pessoa ↔ gráfico a cada ~2,6 s, voz conduz, SFX raros).

Quando o pedido é "faça como o vídeo X": o vídeo X é a referência. Localize o arquivo, extraia folhas e cortes, descreva a receita e só então monte. Se houver dois candidatos com o mesmo nome, diga qual escolheu e por quê.

## 2. Tipo A: texto atrás da pessoa (Reel 32 "Orçamento no vácuo" v3, 36,4 s a 1,3×)

**Camadas, de baixo para cima:** base (com zoom) → palavra-chave enorme → pessoa recortada (mesma base e mesmo zoom, alfa = máscara) → apoio e gráficos na frente.

**Palavra de trás.** 1 palavra por frase falada (máx. 2), Archivo Black, CAIXA ALTA, letter-spacing −1 px, 112–220 px, uma cor forte tirada da cena (no 32, `#D6E230`, a lata), sem contorno, só `drop-shadow 0 10px 26px rgba(0,0,0,.32)`. Posição fixa no "topo útil" (linha de base ~y 226–560), centralizada. Entra no quadro da fala com escala 1,08→1 (`back.out`), treme leve, sai para cima (y −40, 0,22 s, `power2.in`). Até 7 caracteres: 1 linha; 8+: 2 linhas por sílaba se ≥ 70% ficar visível. Alinhar à esquerda ou à direita foi descartado (a cabeça come o fim).

**Regra de visibilidade (medida nas máscaras):** se < 70% da palavra fica visível atrás da pessoa, ela vai NA FRENTE, numa linha, acima dos olhos.

**Apoio de leitura.** Archivo SemiBold 62 px, branco quente `#F6F1E7`, sem caixa nem contorno (só sombra), caixa `left 70, top 1320, largura 870`, palavra a palavra no tempo do Whisper, some inteira ao trocar. Escondido quando um gráfico já mostra o texto (bolha, cards, chips, selo, CTA).

**Destaque:** palavra-chave em Archivo Black 84 px na cor forte, maior que o resto. Sem caixa, sublinhado ou serifa itálica. Chips com borda na cor forte, fundo escuro e ícone SVG de traço; selo em pílula com brilho que passa.

**Gráficos de apoio:** bolha estilizada da mensagem DELE (nunca resposta de cliente inventada), cards, chips entrando na palavra exata (+ punch de câmera de 1,5%), cartão de CTA (foto + perfil + botão "Seguir" apertado). Sem PiP do rosto (disputa o topo).

**Energia:** zoom punch até ~1,13 nas frases de impacto; zoom alternando 1,00/1,06 para esconder cada emenda; flash + whip só na entrada e saída do B-roll real em P&B (cortes de ~1 s, push-in nas fotos).

**Etapas:** (1) diagnóstico + mapa de cortes em CSV (cortes nas pausas) → (2) corte bruto 1080×1920 30 fps CFR + relatório de emendas → (3) composição de texto e aceleração 1,3× no fim (compor em 1,0×; `setpts/1,3` + fps 30 CFR; voz com `atempo 1,3`, sem efeito "esquilo").

**Voz:** highpass 75 Hz → afftdn suave → EQ (−2 dB em 250 Hz, +2 dB em 3,2 kHz) → compressor 2,5:1 → limiter → loudnorm 2 passadas linear. Final ≈ −15 LUFS, pico ≈ −3,6 dBTP.

**Técnica obrigatória:**
- Recorte: Vision da Apple (`VNGenerateForegroundInstanceMaskRequest`, Swift próprio `recorte.swift` + `masks.py`). Tratamento: mediana de 3 quadros sem atravessar emendas → maior componente → erosão 2 px → feather 1 px. Objeto de mão entra por cor; folha de planta fora do núcleo do corpo (protege o bordado do boné). Só macOS: no ASUS, ver `ambientes.md`.
- **HyperFrames NÃO renderiza vídeo + máscara dentro do HTML** (o Chrome cai por memória). Renderizar só 2 camadas de texto em PNG com alfa (atrás/frente), `--workers 1`, em partes (~284 quadros por falta de disco). Um compositor Python monta base + zoom + recorte + B-roll + whip + camadas.
- Cor: HEVC HLG do iPhone → SDR com bt2020 e gama correta; conferir matiz e croma da pele contra o export da Apple (pele ≈ matiz 41–42°).

## 3. Prompt pronto do Vácuo (resumo para colar numa sessão nova)

Troque os campos e cole:

```text
Edite o vídeo [TÍTULO] (Reel [N]) com a estrutura, a referência e o acabamento do Reel 32 "Orçamento no vácuo" v3.
Original: [CAMINHO DO MP4]. Pasta: reel-[N]-[slug]/ (criada por novo-reel.sh). Nada é publicado nem enviado sem pedido. Responda em pt-BR.
Skills: hyperframes (camadas de texto, versão fixa 0.8.186), talking-head-recut (cortes de fala), embedded-captions (legenda), aec-som (SFX/música só de banco real). Whisper medium int8 para transcrição; earshot para ouvir; Vision (recorte.swift) para a pessoa.
ETAPA 1 diagnóstico + mapa de cortes (cortes só em pausas, silencedetect −42 dB; tirar preparação, "Se" solto, repetição, encerramento repetido e o gesto de desligar a câmera; meta 45–60 s antes da aceleração; listar decisões para aprovar).
ETAPA 2 corte bruto (1080×1920, 30 fps CFR, H.264 + AAC 48 kHz; zoom 1,00/1,06 nas emendas; B-roll real onde a fala descreve um trabalho; cadeia de voz da seção 2; relatório de emendas).
ETAPA 3 composição de texto (seção 2 de estilos.md), aceleração 1,3× no fim, QA e entrega (aec-qa-entrega).
Regras: references/regras-do-dono.md. CTA com nexo (perfil, cartão B3, gancho do próximo vídeo). Paleta: cor forte da cena atrás, creme/branco quente na leitura, laranja #D2552B só no destaque quando o tema for creme.
```

Som específico do Vácuo: impacto no zoom punch e na palavra de trás, whoosh no whip; licença registrada em `docs/licencas.md`; o que não tiver licença fica como MAQUETE e nunca entra em `final/`. Obs.: a fonte original sugeria um "plim" no chip, mas a regra posterior do dono (Reel 35) veta plins; use um acento grave ou nada.

## 4. Tipo B: motion de interface (Reel 10 "Você ficou no vácuo" v2, 118 s)

- **Direção:** INVENTARIO (o que existe de material real e quais alegações são verdadeiras) → TIMELINE (relógio final da voz) → BRIEF (scripts, dependências, ordem, verificação). v2 = `cp -R hf hf-v2`, scripts com sufixo v2.
- **Projeto:** `hf/shared/` (tokens.css, timing.js, phone-app.js, caption.js, headline.js, fx/*) + `scenes/sNN.js` (cada uma exporta `build(tl,T)`, tweens em tempo absoluto) + 3 blocos de render A/B/C cortados em quadro parado. Cenas só em JS (GSAP); Python só para áudio; ffmpeg para imagem e vídeo; Node para SRT.
- **Cores (Reel 10):** tinta `#111612` (grade 4%), papel `#F5F2E9`, lima `#b9d85a` (UM acento por tela), dourado `#e4ba73`, azul `#53BDEB` só nos ✓✓. Para peças novas o padrão é o tema `ml-creme` (ver `aec-motion`).
- **Tipografia, 3 vozes com função fixa:** Bebas Neue = afirmação forte · Manrope 600/700 = linha pequena, interface, legenda · Baskerville Italic = a voz do silêncio do cliente (só 3 palavras da dor).
- **Celular:** um componente único (`phone-app.js`), tela 9:19,5 (erro se h/w < 1,9), larguras 600/468/540. Movimentos: entrada + pouso (sobe 140 px, −4°→0°, 0,55 s `power3.out`), deslize em que a tela nova COBRE a anterior (0,28 s `back.out(1.1)`), rolagem in-out, saída como painel (0,26 s `power4.in`). Pilha vertical: base do celular ≤ y 1437, etiqueta @ em y 1446, legenda y 1490–1700.
- **Transições, só 4 famílias:** deslize horizontal (app), zoom-through, luz (faixa/flash de inversão), únicas (glitch RGB ≤ 450 ms, tilt reveal). Máx. 6 pousos de título.
- **Profundidade:** máx. 2 objetos do tema desfocados em primeiro plano por cena.
- **Render:** 3 blocos, `--workers 3 --no-low-memory-mode`, um por vez, dentro de `trava-render.sh` + `vigia-render.sh`. Emenda → montar SFX (assert de contagem) → mix (uma vez, timeline inteira) → mux → SRT → verificar.

## 5. Receita do hook (0–6 s)

O quadro 0 já é a capa e precisa ler parado. Palavra-âncora gigante (serifada itálica com brilho) em 3 camadas: texto-fantasma a 5% ao fundo, palavra no meio, ✓✓ gigantes desfocados à frente. A palavra "pousa": parte de y+90, rotateX 10°, rotateZ −3°, escala 1,08, blur 3 px e assenta em 270 ms (`expo.out`), push 1,00→1,03. Depois o ✓✓ passa diante da câmera e revela o celular → conversa → aproximação → campo de digitação → "digita e apaga" → silêncio. Sem música até o fim do hook (room tone baixo); impacto discreto no quadro 0 + suspensão subindo.

## 6. O que não repetir (v1 do Reel 43)

Cor suja (bt601 no HLG) · degradê verde por cima do corpo · legenda pequena (~40 px) palavra a palavra o tempo todo, destaque em serifa itálica fina ilegível sobre camisa escura · motions pequenos e iguais, sem texto grande nem camada atrás · som vazio (4 SFX, nenhuma trilha).
