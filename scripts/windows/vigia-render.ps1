# Vigia de memória do render (Windows).
#
# uso:
#   vigia-render.ps1 start -PidRender N [-Etapa nome]   confere limites e vigia em segundo plano
#   vigia-render.ps1 stop
#
# Antes de começar: aborta (saída 1) com disco livre < MIN_LIVRE_GB ou paginação > MAX_SWAP_GB.
# Durante: encerra o PID do render se a memória disponível cair abaixo de MIN_MEM_LIVRE_PCT %
# ou se a paginação crescer mais que MAX_SWAP_CRESCIMENTO_GB desde o início.
# Limites: scripts\windows\maquina-windows.conf (ou AEC_MAQUINA_CONF). Log: vigia.log em AEC_LOCK_DIR.
param(
    [Parameter(Position = 0)][string]$Acao = '',
    [int]$PidRender = 0,
    [string]$Etapa = 'render',
    [double]$BaseMB = 0   # uso interno (laço em segundo plano)
)
. (Join-Path $PSScriptRoot '_comum.ps1')

$ConfArq = if ($env:AEC_MAQUINA_CONF) { $env:AEC_MAQUINA_CONF } else { Join-Path $PSScriptRoot 'maquina-windows.conf' }
$C = Read-AecConf $ConfArq @{ MIN_LIVRE_GB = 5; MAX_SWAP_GB = 3; MIN_MEM_LIVRE_PCT = 20; MAX_SWAP_CRESCIMENTO_GB = 1.5; INTERVALO_S = 5 }
$Dir = Get-AecDir
$PidF = Join-Path $Dir '.vigia.pid'
$Log = Join-Path $Dir 'vigia.log'
New-Item -ItemType Directory -Force -Path $Dir | Out-Null
function Log($m) { Add-Content -LiteralPath $Log -Value ("{0} {1}" -f (Get-Date -Format 'HH:mm:ss'), $m) -Encoding UTF8 }

switch ($Acao) {
    'start' {
        if ($PidRender -le 0) { Write-Host 'uso: vigia-render.ps1 start -PidRender N [-Etapa nome]'; exit 2 }
        if (Test-Path -LiteralPath $PidF) {
            $v = Get-Content -LiteralPath $PidF | Select-Object -First 1
            if ($v -and (Get-Process -Id ([int]$v) -ErrorAction SilentlyContinue)) { Write-Host "ERRO: já existe um vigia rodando (PID $v). Rode 'stop' antes." -ForegroundColor Red; exit 1 }
        }
        $disco = Get-DiscoLivreGB (Get-Location).Path
        $base = Get-PaginacaoMB
        if ($disco -lt $C.MIN_LIVRE_GB) { Write-Host "ERRO: só $disco GB livres em disco (mínimo $($C.MIN_LIVRE_GB) GB). Libere espaço antes do render." -ForegroundColor Red; exit 1 }
        if ($base -gt $C.MAX_SWAP_GB * 1024) { Write-Host "ERRO: paginação já está em $base MB (máximo $($C.MAX_SWAP_GB) GB). Feche programas ou reinicie antes do render." -ForegroundColor Red; exit 1 }
        Log ("INÍCIO $Etapa pid=$PidRender paginacao=${base}M livre=$(Get-MemLivrePct)% disco=${disco}G")
        $exe = (Get-Process -Id $PID).Path
        $a = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`"", 'laco', '-PidRender', $PidRender, '-Etapa', $Etapa, '-BaseMB', $base.ToString([Globalization.CultureInfo]::InvariantCulture))
        $p = Start-Process -FilePath $exe -ArgumentList $a -WindowStyle Hidden -PassThru
        Set-Content -LiteralPath $PidF -Value $p.Id -Encoding ASCII
        Write-Host "Vigia ligado (PID $($p.Id)) para o render $PidRender. Log: $Log"
    }
    'laco' {
        while (Get-Process -Id $PidRender -ErrorAction SilentlyContinue) {
            $s = Get-PaginacaoMB; $f = Get-MemLivrePct; $cresc = $s - $BaseMB
            Log ("$Etapa paginacao=${s}M (+$cresc) livre=${f}%")
            if ($f -lt $C.MIN_MEM_LIVRE_PCT -or $cresc -gt $C.MAX_SWAP_CRESCIMENTO_GB * 1024) {
                Log "PARADA ${Etapa}: livre=${f}% paginacao+${cresc}M; encerrando PID $PidRender (e filhos)"
                & taskkill.exe /PID $PidRender /T /F | Out-Null   # /T: o Chrome do HyperFrames é filho do render
                exit 0
            }
            Start-Sleep -Seconds $C.INTERVALO_S
        }
    }
    'stop' {
        if (Test-Path -LiteralPath $PidF) {
            $v = Get-Content -LiteralPath $PidF | Select-Object -First 1
            if ($v) { Stop-Process -Id ([int]$v) -Force -ErrorAction SilentlyContinue }
            Remove-Item -LiteralPath $PidF -Force
        }
        Log ("FIM paginacao=$(Get-PaginacaoMB)M livre=$(Get-MemLivrePct)%")
        Write-Host 'Vigia desligado.'
    }
    default { Write-Host 'uso: vigia-render.ps1 start -PidRender N [-Etapa nome] | stop'; exit 2 }
}
