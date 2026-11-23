# Reel {{NN}}: {{SLUG}} — checklist de QA e entrega

## Checklist de QA (um item = uma evidência)

**Imagem**
- [ ] Quadro 0 legível parado (é a capa); folha do hook 0–6 s.
- [ ] 0 quadros pretos ou congelados (`ffmpeg freezedetect/blackdetect`).
- [ ] Contagem de quadros bate com o plano (ex.: 118,00 s = 3540 quadros a 30 fps).
- [ ] Cor: pele sem tom verde/amarelo (matiz ≈ 41–42°, croma ≈ 20 num export Apple de referência); sem degradê sujando o rosto.
- [ ] Texto dentro da área livre do Instagram (fora do trilho direito, da base de UI), fora de olhos e boca.
- [ ] Nenhum dado pessoal legível (telefone, e-mail, nome, endereço, Pix) em prints: checar na folha, ampliando.
- [ ] Sem "exemplo ilustrativo", selo de IA ou logo errado; celular vertical; paleta e tipografia do sistema da peça.
- [ ] Cena com recorte: folha a 200% sobre branco (boné, cabelo, barba, mão, objeto). Borda suja reprova a cena, não o vídeo: troque por card.
- [ ] Texto dentro da zona segura: topo 220, base 420, direita 120 px (validar com print do app).
- [ ] Emendas escondidas (troca de zoom) sem pulo visível; transições só das famílias previstas.

**Áudio**
- [ ] Voz × vídeo dentro de ±5 ms; loudness integrado ≈ −14/−15 LUFS, pico ≤ −3 dBTP (earshot `measure`).
- [ ] Whisper no início e no fim do arquivo final: quem fala onde (clone não toca por cima dele).
- [ ] SFX: contagem e densidade dentro da regra (≤ ~0,7/s), hook sem golpe; nada sobre fala em janela protegida.
- [ ] Música/SFX com licença registrada; o que não tem licença é MAQUETE e não vai no final.

**Texto e legenda**
- [ ] Legenda conferida contra uma NOVA transcrição do vídeo final (palavras e tempos).
- [ ] Palavras do texto grande são palavras que ele fala (ou cartão gráfico claramente editorial).
- [ ] SRT gerado e conferido.

**Verificação por script:** quando houver `verifica*.py`, rode e mostre as linhas. Itens que o script não cobre, cubra com folha.

## Pacote de entrega
- [ ] `final/<nome>_1080x1920.mp4` (H.264 + AAC 48 kHz, 30 fps CFR).
- [ ] Cópia WhatsApp <10 MB (2 passos, ~540–620 kbps + AAC 64k).
- [ ] SRT, contact sheet, `CREDITOS-*.md` (som/licenças), `docs/` com decisões e emendas.
- [ ] Cópia para `~/Desktop/FECHA-NO-ZAP-VIDEO/90-entregas/<reel>/` (só cópia; render nunca no Desktop).
- [ ] Relato curto ao dono: duração, o que mudou, onde está, o que não foi conferido.
- [ ] Envio no WhatsApp só com OK dele; conferir enquadramento 9:16 se for postar.
