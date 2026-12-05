# Creates Desktop and Start-menu shortcuts that open each ARC Raiders map in its own
# window (Microsoft Edge or Google Chrome "app" mode), each with its own map icon.
# Run it again any time you move the "ARC Raiders Maps" folder.
$ErrorActionPreference = 'Stop'

$appDir = Split-Path -Parent $PSScriptRoot          # ...\ARC Raiders Maps\app
$icons  = Join-Path $PSScriptRoot 'icons'

$maps = @(
  @{ Name = 'ARC Raiders Maps';  Page = 'index.html';              Icon = 'menu' },
  @{ Name = 'Dam Battlegrounds'; Page = 'open-dam.html';           Icon = 'dam' },
  @{ Name = 'The Spaceport';     Page = 'open-spaceport.html';     Icon = 'spaceport' },
  @{ Name = 'Buried City';       Page = 'open-buried-city.html';   Icon = 'buried-city' },
  @{ Name = 'Blue Gate';         Page = 'open-blue-gate.html';     Icon = 'blue-gate' },
  @{ Name = 'Stella Montis';     Page = 'open-stella-montis.html'; Icon = 'stella-montis' },
  @{ Name = 'Riven Tides';       Page = 'open-riven-tides.html';   Icon = 'riven-tides' },
  @{ Name = 'Pendola Pass';      Page = 'open-pendola-pass.html';  Icon = 'pendola-pass' }
)

# Shortcuts start open-map.ps1, which picks the lightest browser each time a map opens:
# Chrome if it is already running, otherwise your default browser (Chrome, Edge or Brave), otherwise Edge.
$launcher = Join-Path $PSScriptRoot 'open-map.ps1'
$ps = Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'
Write-Host ''
Write-Host '  Maps open as an app window in Chrome if it is running, otherwise in your default browser.'

$desktop   = [Environment]::GetFolderPath('Desktop')
$startMenu = Join-Path ([Environment]::GetFolderPath('Programs')) 'ARC Raiders Maps'
New-Item -ItemType Directory -Force -Path $startMenu | Out-Null
$shell = New-Object -ComObject WScript.Shell

foreach ($m in $maps) {
  $file = Join-Path $appDir $m.Page
  if (-not (Test-Path $file)) { Write-Host "  skipped $($m.Name) (missing $($m.Page))" -ForegroundColor Yellow; continue }
  foreach ($dir in @($desktop, $startMenu)) {
    $lnk = $shell.CreateShortcut((Join-Path $dir "$($m.Name).lnk"))
    $lnk.TargetPath = $ps
    $lnk.Arguments = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$launcher`" $($m.Page)"
    $lnk.WindowStyle = 7                                 # start minimised: no console window flashing
    $lnk.WorkingDirectory = $appDir
    $lnk.IconLocation = (Join-Path $icons "$($m.Icon).ico") + ',0'
    $lnk.Description = "Open $($m.Name)"
    $lnk.Save()
  }
  Write-Host "  created: $($m.Name)"
}
Write-Host ''
Write-Host "  Shortcuts are on your Desktop and in Start menu > ARC Raiders Maps."
Write-Host "  Tip: right-click a shortcut > 'Pin to taskbar' or 'Pin to Start'."
Write-Host ''
