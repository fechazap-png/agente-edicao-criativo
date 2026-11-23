---
name: aec-legenda-zoom
description: Legendas, zoom, punch-in, overlays e texto atrás da pessoa no Agente de Edição Criativo. Cobre legendas dinâmicas a partir dos tempos por palavra do Whisper (ML.cap, pílula, apoio de leitura), SRT, zoom 1,00/1,06 para esconder emendas, punch até ~1,13, cards, chips, bolhas, lower-thirds, mockup de celular vertical, texto atrás da pessoa com a regra dos 70% de visibilidade (máscara por Vision no Mac, alternativa em CPU no ASUS) e aceleração de 1,3× no fim. Use SEMPRE que o pedido envolver legenda, legendar, karaokê, palavra a palavra, zoom, punch, emenda, overlay, card, print com foco, celular na tela, recorte da pessoa, palavra gigante atrás da cabeça ou "estilo Vácuo", mesmo sem citar a ferramenta.
---

# aec-legenda-zoom: legenda, zoom, overlays, texto atrás da pessoa

## Onde estão os recursos

```bash
AEC_HOME="$(cat ~/.claude/skills/agente-edicao-criativo/AEC_HOME)"
```

Se o arquivo `AEC_HOME` não existir, rode `install.sh`. Os recursos ficam em:

- `$AEC_HOME/references/estilos.md` §2–3, com a receita completa do Vácuo;
- `$AEC_HOME/references/ambientes.md` §5, sobre o recorte no Mac e no ASUS;
- `$AEC_HOME/templates/reel/hf/`, com a biblioteca `ML.*`;
- `$AEC_HOME/scripts/` (`trava-render.sh`, `vigia-render.sh`, `qa/`).

No repositório, as referências estão em [`../../references/estilos.md`](../../references/estilos.md).

## 1. Legenda por palavra

- **Fonte dos tempos:** Whisper (faster_whisper medium, cpu/int8) com tempo por palavra. Corrija e liste as palavras incertas ("pra/para", "dois/2").
- **Motion creme (padrão):** `ML.cap` + `ML.wordsIn` com os tempos do Whisper. A frase entra palavra a palavra, com uma palavra em serif itálico laranja `#D2552B`.
- **Receita Vácuo (pessoa falando):** o apoio de leitura usa Archivo SemiBold 62 px, branco quente `#F6F1E7`, só com sombra, na caixa `left 70, top 1320, largura 870`. A frase some inteira ao trocar. O destaque vai em Archivo Black 84 px na cor forte.
- **Glossário:** PÍLULA ★ (até 4 palavras, a palavra ativa colorida) · KARAOKÊ · SEM.
- **Regras:**
  - A legenda segue a fala só quando a pessoa aparece. Nas cenas gráficas, o texto mostra o conceito.
  - Esconda a legenda quando um gráfico já mostra o texto.
  - Frase que não existe na gravação vira cartão editorial, nunca legenda.
  - Nunca use legenda branca com contorno nem legenda pequena (~40 px) o tempo todo.
  - Palavra nunca quebrada no meio.
- **SRT:** gere a partir das palavras (Node ou Python) e confira contra uma NOVA transcrição do vídeo final.
- A skill de terceiros `embedded-captions` cuida da legenda embutida. Chame pelo nome.

## 2. Zoom e punch-in

- Alterne o zoom entre **1,00 e 1,06** a cada emenda, para esconder o corte.
- **Punch até ~1,13** nas frases de impacto. O chip que entra na palavra exata leva um punch de câmera de 1,5%.
- Fotos levam push-in lento. B-roll real em P&B, com cortes de ~1 s, e flash + whip só na entrada e na saída dele.
- Zoom em recorte vai até 1,25×, com a cabeça inteira no quadro.
- Evite motions pequenos e todos iguais.

## 3. Overlays

- **Cards, chips, selo:** chips com borda na cor forte, fundo escuro e ícone SVG de traço; selo em pílula com brilho que passa.
- **Bolha** da mensagem DELE, estilizada. Nunca invente resposta de cliente.
- **PRINT-FOCO:** print real com foco e o resto escurecido. Dados da cliente borrados no próprio PNG. Nunca altere o texto do print.
- **Lower-thirds, PiP, dados sobre fala:** use a skill de terceiros `talking-head-recut`. Na receita Vácuo não há PiP do rosto, porque ele disputa o topo.
- **Zona segura:** topo 220, base 420, direita 120 px. O texto fica fora do trilho direito e da base de UI do Instagram, e fora de olhos e boca.

## 4. Celular vertical

Sempre retângulo vertical (~9:19,5); erro se `h/w < 1,9`. Um componente único por peça (larguras 600/468/540). O app aparece com a tela rolando e deslize horizontal. Detalhe dos movimentos em `references/estilos.md` §4.

## 5. Texto atrás da pessoa

**Camadas, de baixo para cima:** base (com zoom) → palavra-chave enorme → pessoa recortada (mesma base e mesmo zoom, alfa = máscara) → apoio e gráficos na frente.

- **Palavra de trás:** 1 por frase falada (no máximo 2), Archivo Black, CAIXA ALTA, 112–220 px, numa cor forte tirada da cena. Fica fixa no topo útil (linha de base ~y 226–560), centralizada. Entra com escala 1,08→1 e sai para cima.
- **Regra dos 70%:** meça nas máscaras. Se menos de 70% da palavra fica visível atrás da pessoa, ela vai NA FRENTE, numa linha, acima dos olhos. Com 8+ caracteres, use 2 linhas por sílaba se ≥ 70% ficar visível.
- **Recorte no Mac:** Vision da Apple (`VNGenerateForegroundInstanceMaskRequest`, `recorte.swift`), ~91 s para 1221 quadros. Tratamento: mediana de 3 quadros sem atravessar emendas → maior componente → erosão 2 px → feather 1 px.
- **Recorte no ASUS:** não há Vision. Use uma alternativa em CPU (rembg, MediaPipe ou RVM, a decidir) e **meça o tempo por 1000 quadros antes de prometer o estilo**. Medida ainda não feita.
- **Pessoa sobre fundo claro (Mac):** BiRefNet_lite em MPS, só nas cenas pedidas. O recorte só entra se a borda passar a 200% sobre branco. Senão, use vídeo em card arredondado.
- **Render:** o HyperFrames NÃO renderiza vídeo + máscara no HTML, porque o Chrome cai. Renderize só as 2 camadas de texto em PNG com alfa (atrás e frente), com `--workers 1`, em partes, dentro de `trava-render.sh`. Um compositor Python monta base + zoom + recorte + B-roll + camadas.
- **Cor:** HLG→SDR com bt2020. Pele em matiz ≈ 41–42°.
- Nunca recorte o vídeo todo nem troque o fundo real (regra do dono).

## 6. Aceleração de 1,3× no fim (quando pedida)

Componha tudo em 1,0×. No fim, aplique `setpts/1,3` + fps 30 CFR no vídeo e `atempo 1,3` na voz, sem efeito "esquilo". Os tempos de legenda e SRT são recalculados depois da aceleração e conferidos contra a nova transcrição.

## 7. Conferir

Faça uma folha do hook e da cena de maior risco, e uma folha a 200% das bordas do recorte (boné, cabelo, barba, mão, objeto). Borda suja reprova a cena, não o vídeo: troque essa cena por card. O resto da checagem fica com `aec-qa-entrega`.
