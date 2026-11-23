---
name: aec-motion
description: Motion graphics do Agente de Edição Criativo em HyperFrames (HTML + GSAP) com a biblioteca ML.* (cap, wordsIn/wordsOut, smearOut, camTo, pill, checkGrid, hex, counter, cta, bg), temas ml-creme, ml-claro e ml-invicta e a paleta 60/30/10 (creme no fundo, verde no texto e nos painéis, laranja #D2552B só no destaque). Use SEMPRE que o pedido envolver motion, animação, tipografia cinética, "dar motion", cena animada, mockup de celular animado, contador, calendário que se preenche, botão de CTA animado, troca de cena, mundo vertical com câmera descendo, tema creme ou render de HyperFrames no Mac de 8 GB ou no ASUS, mesmo que o usuário não cite a biblioteca nem a ferramenta.
---

# aec-motion: motion graphics

## Onde estão os recursos

```bash
AEC_HOME="$(cat ~/.claude/skills/agente-edicao-criativo/AEC_HOME)"
```

Se o arquivo `AEC_HOME` não existir, rode `install.sh` do repositório. Use `$AEC_HOME/templates/reel/hf/`, que traz `motion-lib.css`, `motion-lib.js`, `fonts/` e `index.html`, e também `$AEC_HOME/references` e `$AEC_HOME/scripts` (`trava-render.sh`, `vigia-render.sh`, `doctor.sh`). No repositório, as referências estão em [`../../references/`](../../references/).

Antes de começar, leia `references/regras-do-dono.md` (Visual) e `references/estilos.md` §4–5 (motion de interface e hook).

## Montar um Reel com a biblioteca

1. Use o projeto criado por `novo-reel.sh`. A pasta `hf/` já tem a biblioteca e as fontes. Sem ele, copie `motion-lib.css`, `motion-lib.js` e `fonts/` para `hf/`.
2. No `index.html`, carregue o GSAP 3.14, o CSS e o JS.
3. Coloque `#root` com a classe `ml-root` e o tema. O padrão é `ml-creme`.
4. Chame `ML.install(root)` e monte as cenas `.ml-scene` numa timeline pausada.
5. Os tempos vêm do Whisper (palavras), nunca de números soltos.

A demo da biblioteca tem 14,2 s. Para conferir quadros sem render completo:
`npx -y hyperframes@0.8.186 snapshot . --at "1,3.1,9" -o snap --no-end`.

## Funções `ML.*`

`tl` é a timeline pausada e `t` é o tempo em segundos.

| Função | O que faz | Medida do anúncio de referência |
|---|---|---|
| `ML.cap(el, "texto com *destaque*")` | monta a legenda; `*x*` vira serif itálico na cor de destaque. Uma por frase | sans bold apertada + Instrument Serif Italic |
| `ML.wordsIn(tl, words, [tempos] ou t, {step})` | palavra a palavra saindo do desfoque (blur 12→0, sobe 20 px, 0,3 s); passe os tempos do Whisper | 0,17–0,25 s por palavra |
| `ML.wordsOut(tl, words, t)` | sai subindo e apagando, com 0,03 s entre palavras | |
| `ML.smearOut(tl, scene, t, {dir:"y"\|"x", dur})` | a cena estica em faixas (blur só em um eixo + scaleY 1,28) e apaga em 0,24 s, seguida de ~0,1 s de branco | troca de cena |
| `ML.camTo(tl, world, y, t, {tone})` | cenas empilhadas: o fundo sobe, a cena seguinte desce e o tom muda de leve | pedido do dono (Reel 34) |
| `ML.pill` / `pillPop` | pílula sólida (`g`) ou de contorno (`o`), com pop de mola | |
| `ML.checkGrid` / `checkFill` | calendário 7×4 que se preenche em sequência (0,05 s cada) | "todo santo dia" |
| `ML.hex` / `hexFill` | hexágono fantasma de 1 a 4 que acende com pop | "atrair, confiar, agenda, compra" |
| `ML.counter` | contador de 0 a N | 0→30 visualizações |
| `ML.cta` / `ctaClick` | botão; o cursor chega e para, aperta por 3 quadros e o anel pulsa 2× | fechamento |
| `ML.bg` | halos borrados + arcos finos derivando devagar | fundo |

Pontos de atenção:
- Palavras ainda não reveladas ocupam espaço, então a linha não se re-centra a cada palavra. Para re-centrar, troque `opacity` por `display` em `wordsIn`.
- `smearOut` usa filtro SVG num elemento de 1080×1920 e é pesado. Veja "Render" abaixo.
- O gancho em 2 s e a regra de nunca cortar no meio de fala contínua valem mais que o estilo.

## Temas e paleta

| Tema | Uso |
|---|---|
| **`ml-creme`** ★ (padrão desde 16/11/2026) | creme `#EFE8DA` 60% no fundo, verde `#06271F` 30% no texto e nos painéis `.ml-sec`, laranja `#D2552B` 10% só no destaque |
| `ml-claro` | branco + verde |
| `ml-invicta` | verde escuro + lata (padrão antigo, substituído pelo creme) |

Regra 60/30/10:
- O laranja entra **só** na palavra em serif itálico, no marca-texto e no detalhe do CTA. Grade ou bloco laranja estoura: o primeiro teste da demo estourou.
- O verde precisa aparecer em painéis, e não só no texto.
- Prints reais não mudam de cor.
- Um acento de cor por tela, 3 vozes tipográficas com função fixa e no máximo 4 famílias de transição (ver `references/estilos.md` §4).

## Linguagens que já funcionaram

- **Mundo vertical** (Reel 34): cenas empilhadas, a câmera desce nas trocas (`camTo`), o tom do verde muda por cena e as bolhas reais são recortadas dos prints, sem nome nem foto da cliente. Ficou para melhorar: meia tela vazia na abertura de algumas cenas e números que ficam pouco tempo na tela.
- **Motion de interface** (Reel 10): celular único 9:19,5, deslize que cobre a tela anterior, blocos A/B/C. Receita em `references/estilos.md` §4.
- **Hook**: a palavra-âncora "pousa" em 270 ms. Receita em `references/estilos.md` §5.

## Celular

Sempre vertical (~9:19,5). Lance erro se `h/w < 1,9`. Use um componente único por peça. O app aparece como celular alto, com a tela rolando e deslize horizontal para a próxima tela.

## Render (Mac de 8 GB e ASUS)

- Todo render roda dentro de `"$AEC_HOME/scripts/trava-render.sh"` e com `vigia-render.sh start|stop`. O vigia para se a memória livre cair abaixo de 20% ou se o swap crescer mais de 1,5 GB. Um render por vez.
- Antes do render: swap abaixo de 3 GB (`sysctl vm.swapusage` no Mac) e pelo menos 5 GB livres.
- Blocos no Mac: `--workers 3 --no-low-memory-mode`. Com vídeo + máscara: `--workers 1`.
- Com `smearOut` ou render longo: `HF_SEGMENTED_CAPTURE=true … --low-memory-mode --frames-cache-dir off`.
- No ASUS, comece em `--workers 1` (no máximo 2) e use blocos curtos. Tempos ainda a medir (`references/ambientes.md`).
- `npx hyperframes check` em cada bloco. Use a versão fixada do projeto (0.8.186 nos estilos Vácuo e na biblioteca).
- Para 1,2× ou 1,3× exato: renderize a `30/velocidade` fps e reproduza a 30 (ver `aec-som`, retime).
- O HyperFrames não renderiza vídeo + máscara dentro do HTML. Para texto atrás da pessoa, veja `aec-legenda-zoom`.
- Render nunca no Desktop nem em pasta sincronizada.

## Skills de terceiros

`hyperframes`, `hyperframes-core`, `hyperframes-animation` (GSAP, easing), `hyperframes-cli` (render, snapshot, check), `motion-graphics`. Chame pelo nome quando precisar do detalhe da ferramenta. Nada delas é copiado aqui.
