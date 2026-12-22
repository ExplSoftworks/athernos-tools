# Extrae Athernos Tools portable en .\AthernosTools y comprueba que el lanzador exista.
param(
    [string]$RepoRoot = $PSScriptRoot,
    [switch]$Force
)

$ErrorActionPreference = 'Stop'

$zip = Join-Path $RepoRoot 'dist\AthernosTools-win-Portable.zip'
$dest = Join-Path $RepoRoot 'AthernosTools'

if (-not (Test-Path -LiteralPath $zip)) {
    throw "No encuentro $zip"
}

if ((Test-Path -LiteralPath $dest) -and -not $Force) {
    "Athernos Tools ya existe en $dest (usa -Force para reextraer)."
} else {
    if (Test-Path -LiteralPath $dest) {
        Remove-Item -LiteralPath $dest -Recurse -Force
    }
    Expand-Archive -LiteralPath $zip -DestinationPath $dest -Force
    # Renombra solo el lanzador visible de la raiz; los binarios internos
    # (current\LuaTools.exe, Update.exe) conservan su nombre porque el
    # bootstrap de Velopack los busca por ese nombre exacto.
    $inner = Join-Path $dest 'LuaTools.exe'
    $outer = Join-Path $dest 'AthernosTools.exe'
    if ((Test-Path -LiteralPath $inner) -and -not (Test-Path -LiteralPath $outer)) {
        Rename-Item -LiteralPath $inner -NewName 'AthernosTools.exe'
    }
    "Extraido Athernos Tools en $dest"
}

$exe = Join-Path $dest 'AthernosTools.exe'
if (-not (Test-Path -LiteralPath $exe)) {
    throw "Extraccion incompleta: falta $exe"
}

$dotnet = Get-Command dotnet -ErrorAction SilentlyContinue
if ($dotnet) {
    $runtimes = & dotnet --list-runtimes 2>$null
    if (-not ($runtimes -match 'Microsoft\.WindowsDesktop\.App 8\.')) {
        "Aviso: falta .NET 8 Desktop Runtime (x64). Instalalo antes de abrir Athernos Tools."
    }
} else {
    "Aviso: no se encontro 'dotnet'; asegurate de tener .NET 8 Desktop Runtime (x64)."
}

"Listo. Lanza con: powershell -ExecutionPolicy Bypass -File .\Launch-AthernosTools.ps1"
