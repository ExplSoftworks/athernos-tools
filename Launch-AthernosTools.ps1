# Lanza Athernos Tools portable (motor LuaTools v1.3.4) sin las variables de proxy
# heredadas del entorno (HTTP_PROXY/HTTPS_PROXY/ALL_PROXY apuntan a un proxy local
# que devuelve 502).
# El bootstrap de Velopack se relanza solo desde current\LuaTools.exe y el lanzador
# sale; el proceso real es "LuaTools" (pid hijo). El titulo de la ventana se
# renombra a "Athernos Tools" en cuanto aparece.
param(
    [string]$AthernosDir = (Join-Path $PSScriptRoot 'AthernosTools')
)

$ErrorActionPreference = 'Stop'
$exe = Join-Path $AthernosDir 'AthernosTools.exe'
if (-not (Test-Path -LiteralPath $exe)) {
    $legacy = Join-Path $AthernosDir 'LuaTools.exe'
    if (Test-Path -LiteralPath $legacy) { $exe = $legacy } else {
        throw "No encuentro $exe. Ejecuta primero .\install.ps1"
    }
}

if (-not ('AthernosNative.Win' -as [type])) {
    Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
namespace AthernosNative {
    public static class Win {
        [DllImport("user32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
        public static extern bool SetWindowText(IntPtr hWnd, string lpString);
    }
}
"@
}

$psi = New-Object System.Diagnostics.ProcessStartInfo
$psi.FileName = $exe
$psi.WorkingDirectory = $AthernosDir
$psi.UseShellExecute = $false
foreach ($n in 'HTTP_PROXY', 'HTTPS_PROXY', 'ALL_PROXY', 'http_proxy', 'https_proxy', 'all_proxy') {
    if ($psi.EnvironmentVariables.ContainsKey($n)) { $psi.EnvironmentVariables.Remove($n) }
}
[System.Diagnostics.Process]::Start($psi) | Out-Null

for ($i = 0; $i -lt 20; $i++) {
    Start-Sleep -Milliseconds 500
    foreach ($p in Get-Process -Name LuaTools, AthernosTools -ErrorAction SilentlyContinue) {
        try {
            if ($p.MainWindowHandle -ne [IntPtr]::Zero -and $p.MainWindowTitle -and $p.MainWindowTitle -notlike 'Athernos*') {
                [AthernosNative.Win]::SetWindowText($p.MainWindowHandle, 'Athernos Tools') | Out-Null
            }
        } catch { }
    }
}
Get-Process -Name LuaTools, AthernosTools -ErrorAction SilentlyContinue |
    Select-Object Id, ProcessName, MainWindowTitle | Format-Table -AutoSize
