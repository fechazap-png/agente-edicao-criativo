# Ambientes: Mac M1 e ASUS VivoBook

Fontes: `agente-edicao-video/references/ambiente-e-ferramentas.md` (última verificação no Mac: 21/11/2026) e `pacote-asus/.../ambiente-asus.md`. Versões e caminhos mudam: confira antes de depender deles (`scripts/doctor.sh` registra as versões). No ASUS, nada foi medido ainda: tudo marcado "a medir" se preenche na instalação, com medida real.

Sumário: 1. Máquinas lado a lado · 2. Memória, disco e trava de render · 3. Transcrição · 4. Motores · 5. Recorte de pessoa · 6. Áudio e voz · 7. Pastas e entrega · 8. WhatsApp Web · 9. Hooks do Claude Code.

## 1. Máquinas lado a lado

| Item | Mac M1 | ASUS VivoBook X509DA |
|---|---|---|
| CPU / GPU | Apple M1 | AMD Ryzen 5 3500U (4 núcleos / 8 threads, 2,1 GHz base), Radeon Vega integrada; sem NVIDIA, sem CUDA |
| RAM | 8 GB | 8 GB |
| Disco | ~228 GB | a medir |
| Sistema | macOS | Windows (decisão do dono; versão a medir) |
| Pasta de skills | `~/.claude/skills` | a medir (`~/.claude/skills`; no Windows `%USERPROFILE%\.claude\skills`) |
| Instalação | `install.sh` | `install.ps1` (Windows); scripts nativos em `scripts/windows/` (ainda não executados no ASUS) |
| Memória antes de render | `sysctl vm.swapusage`, parar se swap > 3 GB | `scripts/windows/vigia-render.ps1`: memória disponível (CIM `Win32_PerfFormattedData_PerfOS_Memory`) e arquivo de paginação (`Win32_PageFileUsage`). Parar se disponível < 20%. Limites copiados do Mac, a medir |
| Workers do HyperFrames | 3 (1 com vídeo + máscara) | começar em 1, no máximo 2 |
| Recorte de pessoa | Vision da Apple (`recorte.swift`) | não existe; alternativa em CPU, a medir |
| Whisper medium int8, 10 s de áudio | não registrado | a medir |
| HyperFrames, 5 s de composição simples | não registrado | a medir (tempo e memória livre antes/depois) |
| Sincronização a evitar | `~/Desktop` no iCloud (arquivos "dataless") | OneDrive, Drive ou outra pasta sincronizada |

Expectativa para o ASUS (sem medida): 8 GB e CPU de 2019 = mais apertado que o M1. Um render por vez, blocos curtos, nada pesado em paralelo, navegador e apps fechados durante o render. O recorte e o render longo podem continuar no Mac; o ASUS pode ficar com transcrição, cortes, legendas e motion leve.

## 2. Memória, disco e trava de render
- **Pesado** = render, ffmpeg que codifica, Whisper, recorte, compositor, earshot com modelo. Todo pesado roda dentro da trava; sem trava não roda. No "vou pensar" nenhum build usou a trava e o swap chegou a 4,5 GB.
- **Um render por vez.** HyperFrames abre 1 Chrome por worker. Blocos: `--workers 3 --no-low-memory-mode` (Mac); vídeo + máscara ou disco apertado: `--workers 1` e partes menores; render longo ou `smearOut`: `HF_SEGMENTED_CAPTURE=true` + `--low-memory-mode --frames-cache-dir off`.
- **Trava e vigia:** `scripts/trava-render.sh` (mkdir atômico de `.render-lock`, remove no fim) e `scripts/vigia-render.sh start|stop` (para tudo se a memória livre cai abaixo de 20% ou o swap cresce mais de 1,5 GB na etapa). Generalizados de `trava10.sh`/`vigia10.sh` do Reel 10. A segunda tentativa de travar falha; trava velha com processo morto: avisar e perguntar, nunca apagar sozinho.
- **Guarda antes de render:** abortar com menos de 5 GB livres ou swap acima de 3 GB (limites em arquivo de config por máquina).
- **Remotion:** uma chamada `npx remotion render|still` por comando (encadear várias gera quadros corrompidos).
- Modelos locais grandes não cabem no Mac: lip-sync local (MuseTalk) estourou o swap.
- Ocupam disco: renders antigos (manter só versões aprovadas), `~/.cache/huggingface` (Whisper, ~1,4 GB, NÃO apagar), `~/.cache/hyperframes`, `~/.cache/puppeteer`, `node_modules`.

## 3. Transcrição
- Whisper: `faster_whisper`, modelo **medium**, `device="cpu", compute_type="int8", cpu_threads=4, local_files_only=True`; modelo em `~/.cache/huggingface` (não vem no repositório). Sempre tempo por palavra.
- Falsos positivos comuns: "pra/para", "dois/2". Duas transcrições independentes antes de afirmar o que ele diz.
- No ASUS é igual, só mais lento: anotar o tempo medido aqui.

## 4. Motores
- **HyperFrames** (HTML + GSAP → MP4), usa o Chrome do sistema. Versão fixada por projeto: `npx -y hyperframes@0.8.186` nos estilos Vácuo (Reels 10/32) e na biblioteca de motion; instalada no Mac em 21/11/2026: 0.9.72. `npx hyperframes check` em cada bloco. Skills de terceiros: `hyperframes`, `hyperframes-core`, `hyperframes-animation`, `hyperframes-audio`, `hyperframes-cli`.
- **Remotion 4:** edição com cortes de fala, câmera, prints, celular, legendas; HyperFrames só para cartão final e títulos com alfa (WebM VP9).
- **ffmpeg/ffprobe:** conversões, VFR→CFR, `silencedetect`, `loudnorm` 2 passadas, `setpts/atempo` para 1,2–1,3×, `freezedetect/blackdetect`.
- **earshot (MCP):** `measure` (LUFS/dBTP), `timeline`, `describe`, `critique`, `ab`. É como o agente "ouve".

## 5. Recorte de pessoa
- **Mac:** Vision da Apple, `recorte.swift` (origem: `reel-32-orcamento-vacuo/projeto/fonte_legendas/`), ~91 s para 1221 quadros. Serve para texto atrás da pessoa em fundo escuro.
- **Pessoa sobre fundo claro (Mac):** BiRefNet_lite-matting em PyTorch/MPS fp16, 1,6 a 3 s por quadro, ~0,6 GB, só nas cenas pedidas. Já medido em 21/11/2026 e descartado: rembg/ONNX do BiRefNet travou em swap; RVM deixa dedo fantasma; MODNet perde objeto na mão; Real-ESRGAN deixa rosto de plástico. Não repetir a comparação. Modelos não vêm no repositório.
- **ASUS:** sem Vision. Alternativa em CPU a decidir (rembg, MediaPipe, RVM). Medir o tempo por 1000 quadros antes de prometer o estilo "texto atrás da pessoa". Tempo: a medir.

## 6. Áudio e voz
- SFX e música: skill `aec-som`; catálogo CC0 em `catalog/sounds/cc0/`; Mixkit por manifesto.
- Voz clonada: serviço de TTS na nuvem (chave fora do repositório, nunca impressa) ou alternativa local. A voz clonada e as chaves não entram no repositório.

## 7. Pastas e entrega
- Um projeto por vídeo: `reel-NN-slug/`, criado por `scripts/novo-reel.sh NN slug`. No Mac, a raiz usada é `~/projects/venda-na-pratica/`; no ASUS, a medir (mesma estrutura).
- **Render nunca em pasta sincronizada.** No Mac, `~/Desktop` está no iCloud com "Otimizar armazenamento": arquivos viram dataless e a leitura trava. Antes de ler de lá: `ls -lO`. Renderizar em `~/projects/...` e só COPIAR o final para a pasta de entregas (`~/Desktop/FECHA-NO-ZAP-VIDEO/90-entregas/<reel>/` no Mac; no ASUS, a medir).
- Drive: o MCP do Drive só lê e busca (não sobe GB). Mover arquivo pesado só depois de lista com tamanhos + OK, e só apagar do disco local o que estiver conferido lá (nome, tamanho, hash).

## 8. WhatsApp Web (enviar vídeo)
Chat pessoal do dono → "+" → "Fotos e vídeos" → `find` lista os `input[type=file]` → subir no input NOVO (maior ref; accept com video/mp4). "Prévia indisponível" = input errado. Arquivo < 10 MB (2 passos, ~540–620 kbps + AAC 64k). Via extensão do Chrome (`file_upload` só aceita pastas da sessão; copiar para o scratchpad). Confirmar prévia com player e duração antes de enviar, e só enviar com OK. No ASUS, possível se a extensão estiver instalada; senão o envio é manual.

## 9. Hooks do Claude Code (Mac)
- GateGuard: antes de Bash destrutivo, de `Write` de arquivo novo e do primeiro Bash, apresentar os fatos pedidos (pedido em uma frase, o que o comando faz, arquivos afetados, rollback, citação literal do pedido) e repetir a operação.
- context-mode: saída grande vai por `ctx_batch_execute`/`ctx_execute_file`, não por Bash/Read crus.
