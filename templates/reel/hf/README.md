# Biblioteca de motion · estilo "paradoxo"
Origem: anúncio do Lucas Félix ("Paradoxo do empreendedor moderno"). Quadros de referência em `../referencias/anuncio-lucas-felix-paradoxo/`.
Esta pasta é um projeto HyperFrames: `index.html` é a demo (14,2 s). Rodar: `npx -y hyperframes@0.8.186 snapshot . --at "1,3.1,9" -o snap --no-end`.

## Usar num Reel
Copie `motion-lib.css`, `motion-lib.js` e `fonts/` para a pasta `hf/` do Reel. No `index.html`: GSAP 3.14, o CSS, o JS; `#root` com classe `ml-root ml-claro` (branco + verde) ou `ml-invicta` (verde escuro + lata). **Padrão desde 16/11: `ml-creme`** (creme 60% fundo, verde 30% texto e painéis `.ml-sec`, laranja #D2552B 10% só na palavra de destaque/marca-texto/botão). Depois `ML.install(root)` e monte cenas `.ml-scene`.

## Funções (tl = timeline pausada, t = segundos)
| Função | O que faz | Medida do anúncio |
|---|---|---|
| `ML.cap(el, "texto com *destaque*")` | monta a legenda; `*x*` vira serif itálico na cor de destaque. Uma por frase | sans bold apertada + Instrument Serif Italic |
| `ML.wordsIn(tl, words, [tempos] ou t, {step})` | palavra a palavra saindo do desfoque (blur 12→0, sobe 20 px, 0,3 s). Passe os tempos do Whisper | 0,17–0,25 s por palavra |
| `ML.wordsOut(tl, words, t)` | sai subindo e apagando, 0,03 s entre palavras | |
| `ML.smearOut(tl, scene, t, {dir:"y"\|"x", dur})` | a cena estica em faixas (blur só em um eixo + scaleY 1,28) e apaga em 0,24 s; depois ~0,1 s de branco | a troca de cena do anúncio |
| `ML.camTo(tl, world, y, t, {tone})` | cenas empilhadas; o fundo sobe e a cena seguinte desce, com leve troca de tom (pedido do dono) | |
| `ML.pill / pillPop` | pílula sólida (`g`) ou contorno (`o`), pop com mola | |
| `ML.checkGrid / checkFill` | calendário 7×4 que se preenche em sequência (0,05 s cada) | "todo santo dia" |
| `ML.hex / hexFill` | hexágono fantasma 1–4 que acende com pop | "atrair, confiar, agenda, compra" |
| `ML.counter` | contador 0→N | 0→30 visualizações |
| `ML.cta / ctaClick` | botão, cursor que chega e para, aperta 3 quadros, anel pulsa 2× | fechamento "Saiba mais" |
| `ML.bg` | halos borrados + arcos finos derivando devagar | fundo branco do anúncio |

## Pontos de atenção
- Palavras ainda não reveladas ocupam espaço (a linha não re-centra a cada palavra). Para re-centrar como o anúncio, troque `opacity` por `display` em `wordsIn`.
- `smearOut` usa filtro SVG num elemento 1080×1920: pesado. No Mac de 8 GB, renderize com `HF_SEGMENTED_CAPTURE=true … --low-memory-mode --frames-cache-dir off`.
- Gancho em 2 s, nunca cortar no meio de fala contínua (regras do dono) valem acima do estilo.
