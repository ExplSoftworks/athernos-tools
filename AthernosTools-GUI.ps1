# Athernos Tools - interfaz grafica (WinForms)
# Lanzador con marca Athernos que instala/extrae el motor portable y lo abre
# sin las variables de proxy heredadas. Tambien renombra el titulo de la
# ventana del motor a "Athernos Tools" mientras esta abierto.
param(
    [string]$RepoRoot = $PSScriptRoot,
    [switch]$SelfTest
)

$ErrorActionPreference = 'Stop'

function Get-AthernosState {
    param([string]$Root)
    $dir = Join-Path $Root 'AthernosTools'
    $exe = Join-Path $dir 'AthernosTools.exe'
    if (-not (Test-Path -LiteralPath $exe)) {
        $legacy = Join-Path $dir 'LuaTools.exe'
        if (Test-Path -LiteralPath $legacy) { $exe = $legacy }
    }
    $zip = Join-Path $Root 'dist\AthernosTools-win-Portable.zip'
    $dotnetOk = $false
    $dotnet = Get-Command dotnet -ErrorAction SilentlyContinue
    if ($dotnet) {
        $rt = & dotnet --list-runtimes 2>$null
        if ($rt -match 'Microsoft\.WindowsDesktop\.App 8\.') { $dotnetOk = $true }
    }
    [pscustomobject]@{
        Dir       = $dir
        Exe       = $exe
        Installed = (Test-Path -LiteralPath $exe)
        Zip       = $zip
        ZipExists = (Test-Path -LiteralPath $zip)
        DotnetOk  = $dotnetOk
        Installer = (Join-Path $Root 'install.ps1')
    }
}

function Start-EngineProcess {
    param([string]$Root)
    $state = Get-AthernosState -Root $Root
    if (-not $state.Installed) {
        throw 'Athernos Tools no esta instalado. Usa Instalar / Reparar.'
    }
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $state.Exe
    $psi.WorkingDirectory = $state.Dir
    $psi.UseShellExecute = $false
    foreach ($n in 'HTTP_PROXY', 'HTTPS_PROXY', 'ALL_PROXY', 'http_proxy', 'https_proxy', 'all_proxy') {
        if ($psi.EnvironmentVariables.ContainsKey($n)) { $psi.EnvironmentVariables.Remove($n) }
    }
    [System.Diagnostics.Process]::Start($psi) | Out-Null
}

function Initialize-Native {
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
}

function Set-AthernosWindowTitle {
    param([string]$Title = 'Athernos Tools')
    $procs = Get-Process -Name LuaTools, AthernosTools -ErrorAction SilentlyContinue
    foreach ($p in $procs) {
        try {
            if ($p.MainWindowHandle -ne [IntPtr]::Zero -and $p.MainWindowTitle -and $p.MainWindowTitle -notlike 'Athernos*') {
                [AthernosNative.Win]::SetWindowText($p.MainWindowHandle, $Title) | Out-Null
            }
        } catch { }
    }
}

if ($SelfTest) {
    $st = Get-AthernosState -Root $RepoRoot
    if (-not $st.ZipExists) { throw "SelfTest: falta $($st.Zip)" }
    if (-not (Test-Path -LiteralPath $st.Installer)) { throw "SelfTest: falta $($st.Installer)" }
    Initialize-Native
    "SelfTest OK | instalado=$($st.Installed) | dotnet8=$($st.DotnetOk) | zip=$($st.ZipExists)"
    return
}

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Initialize-Native
[System.Windows.Forms.Application]::EnableVisualStyles()

$script:AthernosRoot = (Resolve-Path -LiteralPath $RepoRoot).Path
$script:Bg = [System.Drawing.Color]::FromArgb(11, 14, 20)
$script:PanelBg = [System.Drawing.Color]::FromArgb(20, 25, 36)
$script:Accent = [System.Drawing.Color]::FromArgb(124, 92, 255)
$script:AccentHover = [System.Drawing.Color]::FromArgb(148, 120, 255)
$script:Cyan = [System.Drawing.Color]::FromArgb(34, 211, 238)
$script:TextMain = [System.Drawing.Color]::FromArgb(236, 240, 248)
$script:TextMuted = [System.Drawing.Color]::FromArgb(138, 148, 170)
$script:Ok = [System.Drawing.Color]::FromArgb(52, 211, 153)
$script:Warn = [System.Drawing.Color]::FromArgb(251, 191, 36)

$form = New-Object System.Windows.Forms.Form
$form.Text = 'Athernos Tools'
$form.ClientSize = New-Object System.Drawing.Size(480, 372)
$form.StartPosition = 'CenterScreen'
$form.FormBorderStyle = 'FixedSingle'
$form.MaximizeBox = $false
$form.BackColor = $script:Bg
$form.ForeColor = $script:TextMain
$form.Font = New-Object System.Drawing.Font('Segoe UI', 9.5)

$bar = New-Object System.Windows.Forms.Panel
$bar.Location = New-Object System.Drawing.Point(0, 0)
$bar.Size = New-Object System.Drawing.Size(480, 4)
$bar.BackColor = $script:Accent

$title = New-Object System.Windows.Forms.Label
$title.Text = 'ATHERNOS TOOLS'
$title.Font = New-Object System.Drawing.Font('Segoe UI Semibold', 22, [System.Drawing.FontStyle]::Bold)
$title.ForeColor = $script:TextMain
$title.AutoSize = $true
$title.Location = New-Object System.Drawing.Point(24, 24)

$version = New-Object System.Windows.Forms.Label
$version.Text = 'v1.3.4  -  portable'
$version.ForeColor = $script:Cyan
$version.AutoSize = $true
$version.Location = New-Object System.Drawing.Point(28, 70)

$subtitle = New-Object System.Windows.Forms.Label
$subtitle.Text = 'Gestor de scripts Lua para Steam'
$subtitle.ForeColor = $script:TextMuted
$subtitle.AutoSize = $true
$subtitle.Location = New-Object System.Drawing.Point(26, 94)

$card = New-Object System.Windows.Forms.Panel
$card.Location = New-Object System.Drawing.Point(24, 134)
$card.Size = New-Object System.Drawing.Size(432, 84)
$card.BackColor = $script:PanelBg

$lblEngine = New-Object System.Windows.Forms.Label
$lblEngine.AutoSize = $true
$lblEngine.Location = New-Object System.Drawing.Point(16, 14)
$lblEngine.ForeColor = $script:TextMain

$lblDotnet = New-Object System.Windows.Forms.Label
$lblDotnet.AutoSize = $true
$lblDotnet.Location = New-Object System.Drawing.Point(16, 38)
$lblDotnet.ForeColor = $script:TextMain

$lblHint = New-Object System.Windows.Forms.Label
$lblHint.AutoSize = $true
$lblHint.Location = New-Object System.Drawing.Point(16, 60)
$lblHint.ForeColor = $script:TextMuted
$lblHint.Font = New-Object System.Drawing.Font('Segoe UI', 8.5)

function Update-AthernosStatus {
    $st = Get-AthernosState -Root $script:AthernosRoot
    if ($st.Installed) {
        $lblEngine.Text = "[OK]  Motor listo"
        $lblEngine.ForeColor = $script:Ok
    } else {
        $lblEngine.Text = "[--]  Motor no instalado"
        $lblEngine.ForeColor = $script:Warn
    }
    if ($st.DotnetOk) {
        $lblDotnet.Text = "[OK]  .NET 8 Desktop Runtime"
        $lblDotnet.ForeColor = $script:Ok
    } else {
        $lblDotnet.Text = "[!]  Falta .NET 8 Desktop Runtime (x64)"
        $lblDotnet.ForeColor = $script:Warn
    }
    if ($st.Installed -and $st.DotnetOk) {
        $lblHint.Text = 'Listo para abrir.'
    } elseif (-not $st.Installed) {
        $lblHint.Text = 'Pulsa Instalar / Reparar para extraer el motor.'
    } else {
        $lblHint.Text = 'Instala .NET 8 Desktop Runtime x64 y reintenta.'
    }
}

function New-AthernosButton {
    param(
        [string]$Text,
        [int]$X,
        [int]$Y,
        [int]$W,
        [int]$H,
        [System.Drawing.Color]$Back,
        [scriptblock]$OnClick
    )
    $b = New-Object System.Windows.Forms.Button
    $b.Text = $Text
    $b.Location = New-Object System.Drawing.Point($X, $Y)
    $b.Size = New-Object System.Drawing.Size($W, $H)
    $b.FlatStyle = 'Flat'
    $b.FlatAppearance.BorderSize = 0
    $b.BackColor = $Back
    $b.ForeColor = [System.Drawing.Color]::White
    $b.Font = New-Object System.Drawing.Font('Segoe UI Semibold', 10)
    $b.Cursor = [System.Windows.Forms.Cursors]::Hand
    $b.Add_Click($OnClick)
    return $b
}

$btnLaunch = New-AthernosButton -Text 'Abrir Athernos Tools' -X 24 -Y 238 -W 432 -H 46 -Back $script:Accent -OnClick {
    try {
        Start-EngineProcess -Root $script:AthernosRoot
        $lblHint.Text = 'Motor lanzado. Esperando ventana...'
    } catch {
        [System.Windows.Forms.MessageBox]::Show($_.Exception.Message, 'Athernos Tools') | Out-Null
    }
}
$btnLaunch.FlatAppearance.MouseOverBackColor = $script:AccentHover

$btnInstall = New-AthernosButton -Text 'Instalar / Reparar' -X 24 -Y 296 -W 210 -H 40 -Back $script:PanelBg -OnClick {
    try {
        $st = Get-AthernosState -Root $script:AthernosRoot
        $args = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ('"' + $st.Installer + '"'), '-Force')
        Start-Process -FilePath 'powershell.exe' -ArgumentList $args -WindowStyle Hidden -Wait
        Update-AthernosStatus
        $lblHint.Text = 'Instalacion completada.'
    } catch {
        [System.Windows.Forms.MessageBox]::Show($_.Exception.Message, 'Athernos Tools') | Out-Null
    }
}

$btnFolder = New-AthernosButton -Text 'Abrir carpeta' -X 246 -Y 296 -W 210 -H 40 -Back $script:PanelBg -OnClick {
    $st = Get-AthernosState -Root $script:AthernosRoot
    $target = if (Test-Path -LiteralPath $st.Dir) { $st.Dir } else { $script:AthernosRoot }
    Start-Process -FilePath 'explorer.exe' -ArgumentList ('"' + $target + '"') | Out-Null
}

$btnClose = New-AthernosButton -Text 'Cerrar' -X 24 -Y 344 -W 432 -H 22 -Back $script:Bg -OnClick { $form.Close() }
$btnClose.Font = New-Object System.Drawing.Font('Segoe UI', 9)
$btnClose.ForeColor = $script:TextMuted

$card.Controls.AddRange(@($lblEngine, $lblDotnet, $lblHint))
$form.Controls.AddRange(@($bar, $title, $version, $subtitle, $card, $btnLaunch, $btnInstall, $btnFolder, $btnClose))

$timer = New-Object System.Windows.Forms.Timer
$timer.Interval = 900
$timer.Add_Tick({ Set-AthernosWindowTitle -Title 'Athernos Tools' })
$timer.Start()

Update-AthernosStatus
[void]$form.ShowDialog()
$timer.Stop()
$timer.Dispose()
