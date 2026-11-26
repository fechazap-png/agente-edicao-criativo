# Funções comuns dos scripts do Windows (carregado com ". $PSScriptRoot\_comum.ps1").
# Medidas lidas por CIM (independem do idioma do Windows).

function Get-AecDir {
    if ($env:AEC_LOCK_DIR) { return $env:AEC_LOCK_DIR }
    return (Join-Path $env:USERPROFILE '.cache\aec')
}

# Lê CHAVE=valor (com # de comentário). Devolve hashtable.
function Read-AecConf([string]$Caminho, [hashtable]$Padrao) {
    $c = @{} + $Padrao
    if (Test-Path -LiteralPath $Caminho) {
        foreach ($l in Get-Content -LiteralPath $Caminho) {
            $x = ($l -replace '#.*$', '').Trim()
            if ($x -match '^([A-Z_]+)=([0-9.]+)$') { $c[$Matches[1]] = [double]::Parse($Matches[2], [Globalization.CultureInfo]::InvariantCulture) }
        }
    }
    return $c
}

# Memória disponível (inclui cache reaproveitável) em % do total.
function Get-MemLivrePct {
    $os = Get-CimInstance Win32_OperatingSystem
    $disp = (Get-CimInstance Win32_PerfFormattedData_PerfOS_Memory).AvailableMBytes
    $total = $os.TotalVisibleMemorySize / 1024
    return [int][math]::Floor($disp * 100 / $total)
}

# Arquivo de paginação em uso, em MB (equivalente ao swap).
function Get-PaginacaoMB {
    $u = Get-CimInstance Win32_PageFileUsage
    if (-not $u) { return 0 }
    return [double](($u | Measure-Object -Property CurrentUsage -Sum).Sum)
}

# Disco livre (GB) da unidade da pasta informada.
function Get-DiscoLivreGB([string]$Pasta) {
    $raiz = [IO.Path]::GetPathRoot((Resolve-Path -LiteralPath $Pasta).Path)
    return [math]::Floor(([IO.DriveInfo]$raiz).AvailableFreeSpace / 1GB)
}
