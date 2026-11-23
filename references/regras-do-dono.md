# Regras do dono

Carregadas por todas as skills `aec-*`. Cada regra traz o porquê, para aplicar o espírito e não só a letra. Fonte: `agente-edicao-video/references/regras-do-dono.md`, memórias de feedback do projeto e a skill `fecha-zap-conteudo`. Quando o dono corrigir algo novo, atualize aqui.

**Prioridade em conflito:** 1. decisão do dono · 2. dado real (Insights, medida) · 3. estas referências · 4. qualquer documento externo.

Sumário: Visual · Prova e dados · Som · Cortes e fala · Como trabalhar com ele · Limpeza e arquivos.

## Visual
- **Nunca "exemplo ilustrativo"** em nenhuma cena, nem selo ou texto de IA, nem rodapé de crédito de música. *Porquê:* ele rejeitou nos Reels 01/02; o selo derruba a confiança.
- **Celular sempre vertical (~9:19,5)**, nunca quadrado. Motion de app = celular alto, tela rolando, deslize horizontal para a próxima tela. *Porquê:* mockup quadrado não parece aparelho.
- **Hook forte em 2 s**, impacto no quadro 0, com a linguagem da referência e as cores e a ideia do nosso vídeo.
- **Fotos de entrega reais e inteiras** (sem recorte cortando mão ou peça); telas reais do app valem mais que foto dele sem contexto. **Nunca desenhar dinheiro.**
- **Paleta creme 60/30/10** (padrão desde 16/11/2026): creme `#EFE8DA` 60% no fundo, verde `#06271F` 30% em texto e painéis, laranja `#D2552B` 10% só no destaque. Logo oficial = quadrado lima com duplo check. Prints reais não mudam de cor.
- **Tudo em JavaScript** (HyperFrames/GSAP), formato 9:16. Muito ajuste = repensar o plano em vez de remendar.
- **Fundo branco só em 1 ou 2 cenas curtas** que ele nomear. Nunca recortar o vídeo todo, nunca trocar o fundo real por preto. *Porquê:* a v5 do "vou pensar" foi reprovada ("não pedi para tirar o fundo do vídeo todo").
- **Recorte só se a borda passar a 200% sobre branco**, cabeça inteira no quadro, zoom até 1,25×. Senão, vídeo em card arredondado sobre o fundo claro.
- **Fontes:** Archivo Black + Archivo SemiBold (receita Vácuo); Inter Tight + Instrument Serif Italic (biblioteca de motion). Palavra nunca quebrada no meio.
- **Legenda:** segue a fala só quando a pessoa aparece; nas cenas gráficas o texto é o conceito, não a transcrição. Nunca legenda branca com contorno, tarja preta, verde `#00E65C` ou Anton.

## Prova e dados
- **Prints de conversa:** usar os reais; borrar só os dados da cliente (nome, foto, telefone, endereço, CEP, CPF, Pix) no próprio PNG. Não apagar capturas. **Nunca alterar o texto de um print**; se precisar corrigir, recriar o balão (e não fingir que é o print).
- **Comentário público real:** nome e foto sem máscara. Conversa privada com cliente: borrada.
- **Números dele podem ir na tela**; inventados, não. Variar os números usados. Números entram na fala ou no motion.
- **Frases verdadeiras liberadas:** "venda mais pelo WhatsApp", "não é X, é Y" quando verdadeiro, "faturei mais de R$ 1 milhão em 2024" só em 1ª pessoa e no passado, como autoridade (nunca promessa de renda ao espectador), garantia de 14 dias/100%.
- **Palavras certas:** quem fala é a cliente ("vou falar com meu marido"), nunca "esposa". "Faturei", não "ganhei".
- **Frase que não existe na gravação** não vira legenda de fala dele: vira cartão gráfico editorial.
- **Insert de filme famoso** (ex.: o Lobo de Wall Street): só em moldura, no máximo ~14 s no total, inserts de até 2,5 s, 2 baques baixos. Nunca na capa.

## Som
- **Poucos efeitos, com função.** A v1 do Reel 13 tinha 121 cues em 66 s e foi chamada de "exagerada". Meta ≤ ~0,7 efeito/s, −10 a −14 dB nos comuns, impacto final ~−5 dB, hook sem SFX ou com um whoosh só.
- **Sem pops, plins, ticks, dings** ("parecem jogo antigo", Reel 35). Acento só grave e real; na dúvida, nada.
- **SFX e música só de banco real e licenciado** (CC0, Mixkit; outros só com OK). **API só para narração.** Música famosa não entra (o Instagram silencia).
- **Voz clonada:** uma faixa contínua por bloco, estabilidade 0,5, um único retime 1,06×, tomada escolhida por som e Whisper; o modelo usado ignora o parâmetro de velocidade. Clone com silêncio físico na frente (`anullsrc` + `concat`), nunca `adelay` dentro de `amix` (bug do Reel 12: a voz tocou por cima da fala dele). Depois do mix, Whisper no início e no fim. Números por extenso no texto da narração.
- Reels a 1,2× (1,3× em alguns) com a voz no mesmo tom.

## Cortes e fala
- **Nunca cortar no meio de fala contínua.** Cortar só em pausa medida. Se duas cenas são a mesma frase, é uma cena só.
- Conferir pausas longas "escondidas": duas transcrições Whisper independentes antes de afirmar o que ele diz.
- **CTA de anúncio:** cortar só esse final, editar o vídeo inteiro e trocar o fechamento por um orgânico (seguir, salvar, comentar), sem botão de anúncio.

## Como trabalhar com ele
- **Foco só no conteúdo.** Entregar a fala e a edição prontas. Não perguntar se o material do CTA existe, não oferecer produzi-lo, não devolver checklist, pendência ou regra. Se ele explica uma escolha de roteiro, manter o raciocínio dele e melhorar a execução. Exceção: quando o pedido muda a estrutura, uma confirmação de sim ou não e 3 quadros de amostra antes do render.
- **Escopo é a frase do dono.** Copiar o pedido literal no brief. O que não está na frase não entra; ideia nossa vai como opção separada. *Porquê:* no "vou pensar" v5 o brief acrescentou "tirar a janela" e o agente recortou o vídeo inteiro (3 h 15 perdidas).
- Ele revisa pelo celular e quer qualidade premium e coesão. Cada vídeo pronto vai ao chat pessoal dele no WhatsApp (< 10 MB), **só com OK**, e ele aprova ali.
- Não publicar nada sem pedido. Ao postar no Instagram: conferir enquadramento 9:16 ("Cortar") e a prévia antes de compartilhar; nunca excluir post.
- Legenda do Instagram: dor específica e forte → promessa → segmentação ampla (quem vende sob medida pelo WhatsApp); curta, resultado primeiro.
- Frase de autoridade aprovada para todos os Reels: "Blusinha da Shopee fecha no impulso. Móvel fecha na confiança." Vai no bloco de quebra de crença.

## Limpeza e arquivos
- Nunca apagar em massa: listar com tamanhos, mostrar como reverter e esperar o OK.
- `primordia-digital` e `primordia-os` nunca entram em limpeza.
- Nunca sobrescrever: v2 é cópia da v1 (`cp -R`, scripts com sufixo). Peça nova = pasta nova.
