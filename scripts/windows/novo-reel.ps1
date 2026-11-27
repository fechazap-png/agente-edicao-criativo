# Cria um projeto de reel a partir de templates\reel (Windows).
# uso: novo-reel.ps1 NN slug      (ex.: novo-reel.ps1 43 preco-primeiro)
# Destino: $env:AEC_PROJETOS\reel-NN-slug (padrão: pasta atual). Recusa sobrescrever (saída 2).
param([Parameter(Position = 0)][string]$NN = '', [Parameter(Position = 1)][string]$Slug = '')

$Aqui = $PSScriptRoot
$Repo = Split-Path (Split-Path $Aqui -Parent) -Parent
$Modelo = Join-Path $Repo 'templates\reel'

if (-not $NN -or -not $Slug) { Write-Host 'uso: novo-reel.ps1 NN slug   (ex.: novo-reel.ps1 43 preco-primeiro)'; exit 1 }
if ($NN -notmatch '^[0-9]+$') { Write-Host "ERRO: NN precisa ser só números (recebi '$NN')." -ForegroundColor Red; exit 1 }
if ($Slug -notmatch '^[a-z0-9-]+$') { Write-Host "ERRO: slug só com letras minúsculas, números e hífen (recebi '$Slug')." -ForegroundColor Red; exit 1 }
if (-not (Test-Path -LiteralPath $Modelo)) { Write-Host "ERRO: modelo não encontrado em $Modelo." -ForegroundColor Red; exit 1 }

$Base = if ($env:AEC_PROJETOS) { $env:AEC_PROJETOS } else { (Get-Location).Path }
$Destino = Join-Path $Base "reel-$NN-$Slug"
if (Test-Path -LiteralPath $Destino) { Write-Host "ERRO: a pasta $Destino já existe. Não vou sobrescrever." -ForegroundColor Red; exit 2 }

New-Item -ItemType Directory -Force -Path $Base | Out-Null
Copy-Item -LiteralPath $Modelo -Destination $Destino -Recurse
Copy-Item -LiteralPath (Join-Path $Aqui 'trava-render.ps1'), (Join-Path $Aqui 'vigia-render.ps1'), (Join-Path $Aqui '_comum.ps1'), (Join-Path $Aqui 'maquina-windows.conf') -Destination $Destino

$Data = Get-Date -Format 'yyyy-MM-dd'
Get-ChildItem -LiteralPath $Destino -Recurse -File -Filter '*.md' | ForEach-Object {
    $t = [IO.File]::ReadAllText($_.FullName, [Text.Encoding]::UTF8)
    $t = $t.Replace('{{NN}}', $NN).Replace('{{SLUG}}', $Slug).Replace('{{DATA}}', $Data)
    [IO.File]::WriteAllText($_.FullName, $t, (New-Object Text.UTF8Encoding($false)))
}
Write-Host "Projeto criado em $Destino"
