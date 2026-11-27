# Confere o que o agente precisa na máquina (Windows). Não instala nada.
# Saída 0 se nada crítico falta (ffmpeg, ffprobe, node, python); 1 caso contrário.
$Skills = if ($env:AEC_SKILLS_DIR) { $env:AEC_SKILLS_DIR } else { Join-Path $env:USERPROFILE '.claude\skills' }
$Critico = $false

function Linha($estado, $item, $detalhe, $uso) { '{0,-6}  {1,-24}  {2,-22}  {3}' -f $estado, $item, $detalhe, $uso }
function Versao-Ok([string]$v, [int]$maj, [int]$min) {
    $p = $v.Split('.'); return ([int]$p[0] -gt $maj) -or ([int]$p[0] -eq $maj -and [int]$p[1] -ge $min)
}

Linha 'ESTADO' 'ITEM' 'DETALHE' 'PARA QUE SERVE'
Linha '------' ('-' * 24) ('-' * 22) ('-' * 30)

foreach ($b in 'ffmpeg', 'ffprobe') {
    if (Get-Command $b -ErrorAction SilentlyContinue) {
        $v = ((& $b -version 2>$null | Select-Object -First 1) -split ' ')[2]
        Linha 'OK' $b $v 'corte, mix, render final e QA'
    } else { Linha 'FALTA' $b '-' 'corte, mix, render final e QA'; $Critico = $true }
}

if (Get-Command node -ErrorAction SilentlyContinue) {
    $v = (node -v).TrimStart('v')
    if (Versao-Ok $v 20 0) { Linha 'OK' 'node' $v 'HyperFrames (motion e render)' } else { Linha 'VELHO' 'node' "$v (precisa >=20)" 'HyperFrames (motion e render)' }
} else { Linha 'FALTA' 'node' '-' 'HyperFrames (motion e render)'; $Critico = $true }

# Python: o "python.exe" da Microsoft Store (stub) não conta; prefira o launcher "py".
$py = $null
foreach ($cand in 'py -3', 'python', 'python3') {
    $partes = $cand.Split(' ')
    if (Get-Command $partes[0] -ErrorAction SilentlyContinue) {
        $resto = @(); if ($partes.Length -gt 1) { $resto = $partes[1..($partes.Length - 1)] }
        $out = & $partes[0] @resto -c 'import sys; print("%d.%d.%d" % sys.version_info[:3])' 2>$null
        if ($LASTEXITCODE -eq 0 -and $out) { $py = $cand; $pv = "$out".Trim(); break }
    }
}
if ($py) {
    if (Versao-Ok $pv 3 11) { Linha 'OK' $py $pv 'Whisper, scripts de QA' } else { Linha 'VELHO' $py "$pv (precisa >=3.11)" 'Whisper, scripts de QA' }
} else { Linha 'FALTA' 'python' '-' 'Whisper, scripts de QA'; $Critico = $true }

$chrome = @("$env:ProgramFiles\Google\Chrome\Application\chrome.exe", "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe", "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
if ($chrome) { Linha 'OK' 'Google Chrome' '-' 'captura de quadros do HyperFrames' } else { Linha 'FALTA' 'Google Chrome' '-' 'captura de quadros do HyperFrames' }

$w = Get-ChildItem (Join-Path $env:USERPROFILE '.cache\huggingface\hub') -Directory -Filter '*whisper*' -ErrorAction SilentlyContinue | Select-Object -First 1
if ($w) { Linha 'OK' 'modelo Whisper' ($w.Name -replace '^models--', '') 'transcrição e legendas' } else { Linha 'FALTA' 'modelo Whisper' '~\.cache\huggingface' 'transcrição e legendas' }

Write-Host ''
Write-Host "Skills de terceiros em ${Skills}:"
$terceiros = [ordered]@{
    'hyperframes' = 'compor e renderizar motion'; 'hyperframes-core' = 'núcleo do HyperFrames'; 'hyperframes-animation' = 'animações'
    'hyperframes-audio' = 'áudio no HyperFrames'; 'hyperframes-cli' = 'render pela linha de comando'; 'real-sfx' = 'efeitos sonoros reais'
    'embedded-captions' = 'legendas embutidas'; 'talking-head-recut' = 'recorte de fala para câmera'; 'motion-graphics' = 'motion graphics'
    'style-sampling' = 'amostrar estilos de referência'
}
foreach ($n in $terceiros.Keys) {
    if (Test-Path (Join-Path $Skills "$n\SKILL.md")) { Linha 'OK' $n '-' $terceiros[$n] } else { Linha 'FALTA' $n '-' $terceiros[$n] }
}

if (Test-Path (Join-Path $Skills 'agente-edicao-video')) {
    Write-Host ''
    Write-Host "AVISO: $Skills\agente-edicao-video existe e duplica os gatilhos do agente-edicao-criativo."
    Write-Host "       Considere desativá-la (mover para fora de $Skills) depois de conferir."
}

Write-Host ''
if ($Critico) { Write-Host 'Falta item crítico (ffmpeg, node ou python).'; exit 1 }
Write-Host 'Nada crítico faltando.'
exit 0
