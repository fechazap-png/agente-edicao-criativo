# Mede o ASUS e imprime a tabela do ambientes.md. Só leitura; não instala nem baixa nada.
# Whisper e HyperFrames só são testados se você pedir (-Audio, -TestarHyperFrames).
#
# uso:
#   powershell -ExecutionPolicy Bypass -File scripts\windows\medir-asus.ps1
#   ... -Audio C:\caminho\audio-10s.wav       mede o Whisper medium int8 (local_files_only: não baixa modelo)
#   ... -TestarHyperFrames                    roda 'npx -y hyperframes@0.8.186 --version' (npx pode baixar o pacote)
param([string]$Audio = '', [switch]$TestarHyperFrames)
. (Join-Path $PSScriptRoot '_comum.ps1')

function Ver($cmd, $args_) { if (Get-Command $cmd -ErrorAction SilentlyContinue) { (& $cmd @args_ 2>&1 | Select-Object -First 1) } else { 'não encontrado' } }

$os = Get-CimInstance Win32_OperatingSystem
$cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
$gpu = (Get-CimInstance Win32_VideoController | ForEach-Object { $_.Name }) -join ' + '
$disp = (Get-CimInstance Win32_PerfFormattedData_PerfOS_Memory).AvailableMBytes
$drive = [IO.DriveInfo]([IO.Path]::GetPathRoot((Get-Location).Path))
$nvidia = if (Get-Command nvidia-smi -ErrorAction SilentlyContinue) { 'presente' } else { 'sem nvidia-smi' }

$linhas = [ordered]@{
    'Sistema'                = "$($os.Caption) $($os.Version)"
    'CPU'                    = "$($cpu.Name.Trim()) ($($cpu.NumberOfCores) núcleos / $($cpu.NumberOfLogicalProcessors) threads)"
    'RAM total / disponível' = ('{0:N1} GB / {1:N1} GB' -f ($os.TotalVisibleMemorySize / 1MB), ($disp / 1024))
    'Paginação em uso'       = "$(Get-PaginacaoMB) MB"
    "Disco livre ($($drive.Name))" = ('{0:N0} GB de {1:N0} GB' -f ($drive.AvailableFreeSpace / 1GB), ($drive.TotalSize / 1GB))
    'GPU'                    = "$gpu ($nvidia)"
    'node'                   = Ver node @('-v')
    'npm'                    = Ver npm @('-v')
    'python'                 = if (Get-Command py -ErrorAction SilentlyContinue) { Ver py @('-3', '--version') } else { Ver python @('--version') }
    'ffmpeg'                 = (Ver ffmpeg @('-version')) -replace '^ffmpeg version (\S+).*', '$1'
    'git'                    = Ver git @('--version')
    'Pasta de skills'        = (Join-Path $env:USERPROFILE '.claude\skills')
}
$chrome = @("$env:ProgramFiles\Google\Chrome\Application\chrome.exe", "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe", "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
$linhas['Google Chrome'] = if ($chrome) { $chrome } else { 'não encontrado' }
$linhas['Pasta do modelo Whisper'] = (Join-Path $env:USERPROFILE '.cache\huggingface\hub')

"| Item | Medido |"; "|---|---|"
foreach ($k in $linhas.Keys) { "| $k | $($linhas[$k]) |" }

if ($Audio) {
    Write-Host ''; Write-Host "Whisper medium int8 em CPU: $Audio"
    $py = @'
import sys, time
from faster_whisper import WhisperModel
t0 = time.time()
m = WhisperModel("medium", device="cpu", compute_type="int8", cpu_threads=4, local_files_only=True)
t1 = time.time()
seg, _ = m.transcribe(sys.argv[1], word_timestamps=True, language="pt")
n = sum(len(s.words or []) for s in seg)
print("carga_modelo_s=%.1f transcricao_s=%.1f palavras=%d" % (t1 - t0, time.time() - t1, n))
'@
    $tmp = Join-Path $env:TEMP 'aec-whisper-teste.py'
    Set-Content -LiteralPath $tmp -Value $py -Encoding UTF8
    $antes = (Get-CimInstance Win32_PerfFormattedData_PerfOS_Memory).AvailableMBytes
    if (Get-Command py -ErrorAction SilentlyContinue) { & py -3 $tmp $Audio } else { & python $tmp $Audio }
    if ($LASTEXITCODE -ne 0) { Write-Host 'Whisper falhou (faster-whisper ou modelo medium ausente; este teste não baixa nada).' -ForegroundColor Yellow }
    Write-Host ("memória disponível antes/depois: {0} MB / {1} MB" -f $antes, (Get-CimInstance Win32_PerfFormattedData_PerfOS_Memory).AvailableMBytes)
    Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
}

if ($TestarHyperFrames) {
    Write-Host ''; Write-Host 'HyperFrames:'
    $t = Measure-Command { $o = & npx -y hyperframes@0.8.186 --version 2>&1 }
    Write-Host ("saída: {0}  (tempo {1:N1} s, código {2})" -f ($o | Select-Object -First 1), $t.TotalSeconds, $LASTEXITCODE)
    Write-Host 'Para medir o render de 5 s: rode o exemplo do pacote dentro de trava-render.ps1 + vigia-render.ps1 e anote tempo e memória livre antes/depois.'
}
