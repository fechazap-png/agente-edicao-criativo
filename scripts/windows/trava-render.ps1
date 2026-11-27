# Trava de render (Windows): um render/Whisper/mix pesado por vez na máquina inteira.
#
# uso:
#   trava-render.ps1 acquire [-PidTrava N]    trava para N (padrão: o PID deste PowerShell)
#   trava-render.ps1 release [-PidTrava N] [-Forcar]
#   trava-render.ps1 status
#
# Saídas: 0 ok · 1 trava ocupada por processo vivo · 2 uso errado
#         3 trava velha (PID morto): só avisa e pergunta; nunca apaga sozinha.
# Pasta da trava: AEC_LOCK_DIR (padrão %USERPROFILE%\.cache\aec), a mesma do trava-render.sh.
param(
    [Parameter(Position = 0)][string]$Acao = '',
    [int]$PidTrava = $PID,
    [switch]$Forcar
)
. (Join-Path $PSScriptRoot '_comum.ps1')

$Dir = Get-AecDir
$Lock = Join-Path $Dir '.render-lock'
$PidArq = Join-Path $Lock 'pid'

function Get-PidTrava { if (Test-Path -LiteralPath $PidArq) { (Get-Content -LiteralPath $PidArq -ErrorAction SilentlyContinue | Select-Object -First 1) } else { '' } }
function Test-Vivo($p) { if (-not $p) { return $false }; return [bool](Get-Process -Id ([int]$p) -ErrorAction SilentlyContinue) }
function Show-Velha {
    $p = Get-PidTrava
    $desde = (Get-Item -LiteralPath $Lock).CreationTime
    Write-Host "AVISO: existe uma trava velha em $Lock (PID $(if ($p) {$p} else {'desconhecido'}) não está mais rodando; criada em $desde)." -ForegroundColor Yellow
    Write-Host "Confira se nenhum render está ativo. Para liberar, rode: trava-render.ps1 release -Forcar" -ForegroundColor Yellow
}

switch ($Acao) {
    'acquire' {
        New-Item -ItemType Directory -Force -Path $Dir | Out-Null
        try { New-Item -ItemType Directory -Path $Lock -ErrorAction Stop | Out-Null }   # sem -Force: falha se já existe
        catch {
            $p = Get-PidTrava
            if (Test-Vivo $p) { Write-Host "ERRO: trava ocupada pelo PID $p. Espere o outro render terminar." -ForegroundColor Red; exit 1 }
            Show-Velha; exit 3
        }
        Set-Content -LiteralPath $PidArq -Value $PidTrava -Encoding ASCII
        Write-Host "Trava adquirida por PID $PidTrava ($Lock)."; exit 0
    }
    'release' {
        if (-not (Test-Path -LiteralPath $Lock)) { exit 0 }
        $p = Get-PidTrava
        if ($Forcar -or -not $p -or $p -eq "$PidTrava") {
            Remove-Item -LiteralPath $Lock -Recurse -Force
            Write-Host 'Trava liberada.'; exit 0
        }
        Write-Host "ERRO: a trava é do PID $p, não de $PidTrava. Use -Forcar se tiver certeza." -ForegroundColor Red; exit 1
    }
    'status' {
        if (-not (Test-Path -LiteralPath $Lock)) { Write-Host 'Livre.'; exit 0 }
        $p = Get-PidTrava
        if (Test-Vivo $p) { Write-Host "Ocupada pelo PID $p."; exit 1 }
        Show-Velha; exit 3
    }
    default { Write-Host 'uso: trava-render.ps1 acquire [-PidTrava N] | release [-PidTrava N] [-Forcar] | status'; exit 2 }
}
