---
name: aec-formatos
description: Formatos, hook, estrutura, ritmo, CTA e fechamento dos vídeos do Agente de Edição Criativo. Formatos REELS, FEED, POSTER, DEMONSTRAÇÃO e CRU (glossário de duas camadas), gancho forte em 2 s com impacto no quadro 0, arquitetura de 5 blocos (capa, gancho, história, quebra de crença, CTA), estrutura de cinco movimentos com o desejo por último, ritmo de 2–3 s, CTA de uma palavra e fechamento orgânico (cortar só o CTA de anúncio). Use SEMPRE que o pedido envolver formato, tamanho, 9:16 ou 4:5, gancho, hook, roteiro, estrutura, duração, ritmo, capa, CTA, fechamento, "como pedir" um vídeo pelo glossário ou planejar a direção de um Reel, mesmo que o usuário não diga "formato".
---

# aec-formatos: formato, hook, estrutura, CTA

## Onde estão os recursos

```bash
AEC_HOME="$(cat ~/.claude/skills/agente-edicao-criativo/AEC_HOME)"
```

Se o arquivo `AEC_HOME` não existir, rode `install.sh`. As referências ficam em `$AEC_HOME/references/` (`glossario.md`, `regras-do-dono.md`, `estilos.md`). O projeto nasce com `$AEC_HOME/scripts/novo-reel.sh NN slug`, a partir de `$AEC_HOME/templates/reel/`. No repositório: [`../../references/glossario.md`](../../references/glossario.md).

Para copy, ângulos, ganchos detalhados e métricas do perfil, a skill `fecha-zap-conteudo` (se instalada) é a fonte. Esta skill guarda só o que a edição precisa.

## 1. Ler o pedido (glossário)

Todo pedido combina duas camadas. O que não for dito usa o padrão (★). Tabelas completas estão em `references/glossario.md`.

- **Estilo:** DEMONSTRAÇÃO ★ (card + prints com foco + celular, legenda em pílula, transição cromática) · POSTER (foto parada com máscara, frase grande, cortes secos) · CRU (talking head puro, só legenda, a construir).
- **Formato:** REELS ★ 1080×1920 (9:16) · FEED 1080×1350 (4:5) · AMBOS · QUADRADO e YOUTUBE a construir.
- **Conteúdo:** CORTE (PROVA ★, DOR+APP, PIX+VENDER, DEMO) · TEMA · FECHO · RITMO (NATURAL ★ / SECO) · TRILHA.
- **Nome do arquivo:** `fnz_<CORTE>_<ESTILO>_<TEMA>_<FECHO>_<RITMO>_<TRILHA>_<FORMATO>_v<N>.mp4`.

No FEED, recomponha as camadas para 4:5. Não recorte o 9:16 às cegas: confira a zona segura de novo.

## 2. Hook em 2 s

- **O quadro 0 é a capa** e precisa ler parado: número + faixa do nicho, no tema da peça. **A fala já começa nele.** Ficar 1,5 s parado e mudo fere a regra.
- O impacto está no quadro 0, com a linguagem da referência e as cores e a ideia do nosso vídeo. A receita visual está em `references/estilos.md` §5.
- O gancho falado (0–3 s) entra no meio da história, sem "fala galera". Há 4 tipos: **número quebrado**, **dor**, **frase do cliente** e **contraste**. Número redondo parece inventado.
- Não funcionam: "Bom dia, tudo bem?", "3 dicas pra vender mais", "Você sabe por que não vende?". São genéricos e sem nicho.
- O som do hook é quase mudo: sem golpe, no máximo um whoosh (`aec-som`).
- Para testar ganchos, mude uma variação por vez.

## 3. Estrutura

### Arquitetura padrão: 5 blocos (fonte: `fecha-zap-conteudo`)

Total de ~28–32 s a 1,2×, com **75–90 palavras** de fala. Medida real: 84 palavras deram 29,2 s.

| Tempo | Bloco | Função |
|---|---|---|
| quadro 0 | **Capa** | quem clicou reconhece o que clicou |
| 0–3 s | **Gancho falado** | segurar os 3 primeiros segundos |
| 3–20 s | **História + print real + mecanismo** | fazer acreditar (cliente, problema, o que ele fez) |
| 20–28 s | **Quebra de crença + autoridade** | "Te ensinaram X. Pra sob medida, Y." + "Blusinha da Shopee fecha no impulso. Móvel fecha na confiança." |
| 28–30 s | **CTA de uma palavra** | gerar o lead; **um pedido só** |

O que se perde quando falta cada bloco:
- sem capa, ninguém clica;
- sem gancho, o skip mata;
- sem print real, ninguém acredita;
- sem quebra de crença, ele vira mais um;
- sem CTA, ganha like e não lead.

### Variante: cinco movimentos com o desejo por último (fonte: série "Venda aberta", roteiro V2 do Reel 34)

O dono reescreveu o roteiro em V2 com 5 movimentos: **desejo, confiança, autoridade, mecanismo de segurança, fechamento**. Na peça final, o 1º movimento, **DESEJO, vai por último**, com CTA "comenta MOVIMENTO". Resultado: 41,4 s, a versão completa. Use quando o roteiro dele vier nessa forma. Não funda com os 5 blocos: os blocos são a arquitetura da peça, os movimentos são o conteúdo dessa série.

### Duração

O ponto doce é 15–35 s. Faça a curta de 25–30 s (traz audiência) e, quando fizer sentido, a completa de ~40 s.

## 4. Ritmo

- Corte, zoom ou texto **a cada 2–3 s**. Nada de tela parada.
- Imagem de 1,5–3 s em cima da palavra que dá para visualizar (mesa, foto, contrato, áudio, print).
- Respiro só com motivo, de 0,6 a 1,5 s, antes do ponto alto.
- Nunca corte no meio de fala contínua. Corte só em pausa medida. Se duas cenas são a mesma frase, é uma cena só.
- RITMO NATURAL mantém as pausas gravadas. SECO corta as pausas em takes, vídeo e áudio juntos.
- Reels a 1,2× (1,3× em alguns), com a voz no mesmo tom.

## 5. CTA e fechamento

- **CTA falado de uma palavra**, com nexo com a história: "Comenta PALAVRA que eu te mando a mensagem no DM". Um pedido só por vídeo.
- Há 3 níveis: leve ("comenta…"), médio ("salva pra quando ele sumir") e forte ("comenta APP").
- **Cartão visual padrão = CTA B3** (Reel 03): fundo escuro com luz quente, foto de perfil inteira em círculo grande, "ME SEGUE PRA MAIS" e o selo do perfil. O cartão é a **assinatura visual**; o pedido falado continua sendo a palavra. Avatar pequeno com pílula por cima da cena foi reprovado.
- **Fechamento orgânico:** se o vídeo dele tem CTA de anúncio ("Clique em Saiba mais"), corte **só esse final**, edite o vídeo **inteiro** e troque o fechamento por um orgânico (seguir, salvar, comentar), sem botão de anúncio. Mantenha todas as outras frases dele.
- Som do CTA: nada de moedas de jogo. O acento é grave e real, ou nenhum.

## 6. Entregar a direção

Grave em `docs/DECISOES.md`: o pedido literal, o formato, o gancho escolhido, a estrutura (blocos ou movimentos), a duração-alvo, o CTA e a palavra. Grave em `docs/TIMELINE.md` a tabela cena → texto → tempo → transição → SFX no relógio final da voz. Entregue a fala pronta, sem checklist nem pendência para o dono (`references/regras-do-dono.md`, "Como trabalhar com ele").
