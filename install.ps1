# Instala as skills deste repositório em $env:AEC_SKILLS_DIR ou %USERPROFILE%\.claude\skills (Windows).
# Idempotente: skill igual fica como está; skill instalada que foi alterada vai para
# <nome>.bak.<data-hora> antes da cópia nova. Grava o caminho do repositório em
# <destino>\agente-edicao-criativo\AEC_HOME.
$ErrorActionPreference = 'Stop'

$Repo = $PSScriptRoot
$Dest = if ($env:AEC_SKILLS_DIR) { $env:AEC_SKILLS_DIR } else { Join-Path $env:USERPROFILE '.claude\skills' }
New-Item -ItemType Directory -Force -Path $Dest | Out-Null

function Get-Impressao([string]$Pasta) {
    # Lista "caminho-relativo:hash" de todos os arquivos, sem AEC_HOME.
    Get-ChildItem -LiteralPath $Pasta -Recurse -File |
        Where-Object { $_.Name -ne 'AEC_HOME' } |
        ForEach-Object {
            $rel = $_.FullName.Substring($Pasta.TrimEnd('\').Length).TrimStart('\')
            "${rel}:" +(Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash
        } | Sort-Object
}

$Quando = Get-Date -Format 'yyyyMMdd-HHmmss'
$N = 0
$Origens = @()
if (Test-Path (Join-Path $Repo 'skills')) { $Origens = Get-ChildItem -LiteralPath (Join-Path $Repo 'skills') -Directory }
foreach ($o in $Origens) {
    $alvo = Join-Path $Dest $o.Name
    if (Test-Path -LiteralPath $alvo) {
        $a = (Get-Impressao $o.FullName) -join "`n"
        $b = (Get-Impressao $alvo) -join "`n"
        if ($a -eq $b) { Write-Host "igual      $($o.Name)"; $N++; continue }
        Move-Item -LiteralPath $alvo -Destination "$alvo.bak.$Quando"
        Write-Host "backup     $($o.Name) -> $($o.Name).bak.$Quando"
    }
    Copy-Item -LiteralPath $o.FullName -Destination $alvo -Recurse
    Write-Host "instalada  $($o.Name)"
    $N++
}

if ($N -eq 0) { Write-Warning "nenhuma skill em $Repo\skills." }

$home_aec = Join-Path $Dest 'agente-edicao-criativo'
New-Item -ItemType Directory -Force -Path $home_aec | Out-Null
Set-Content -LiteralPath (Join-Path $home_aec 'AEC_HOME') -Value $Repo -Encoding UTF8
Write-Host "AEC_HOME = $Repo"
Write-Host "Pronto: $N skill(s) em $Dest."
