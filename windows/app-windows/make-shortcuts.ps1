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

# Browser: browser.txt overrides, otherwise Edge, otherwise Chrome
$browser = $null
$custom = Join-Path $PSScriptRoot 'browser.txt'
if (Test-Path $custom) { $browser = ((Get-Content $custom -TotalCount 1) -as [string]).Trim().Trim('"') }
if (-not $browser -or -not (Test-Path $browser)) {
  $browser = @(
    "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
    "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe",
    "$env:LOCALAPPDATA\Microsoft\Edge\Application\msedge.exe",
    "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
    "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
    "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe"
  ) | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
}

Write-Host ''
if ($browser) { Write-Host "  Using browser: $browser" }
else { Write-Host '  Edge/Chrome not found - shortcuts will open in your default browser (with tabs).' -ForegroundColor Yellow }

$desktop   = [Environment]::GetFolderPath('Desktop')
$startMenu = Join-Path ([Environment]::GetFolderPath('Programs')) 'ARC Raiders Maps'
New-Item -ItemType Directory -Force -Path $startMenu | Out-Null
$shell = New-Object -ComObject WScript.Shell

foreach ($m in $maps) {
  $file = Join-Path $appDir $m.Page
  if (-not (Test-Path $file)) { Write-Host "  skipped $($m.Name) (missing $($m.Page))" -ForegroundColor Yellow; continue }
  $url = ([System.Uri]::new($file)).AbsoluteUri
  foreach ($dir in @($desktop, $startMenu)) {
    $lnk = $shell.CreateShortcut((Join-Path $dir "$($m.Name).lnk"))
    if ($browser) { $lnk.TargetPath = $browser; $lnk.Arguments = "--app=`"$url`" --window-size=1400,900" }
    else          { $lnk.TargetPath = $file;    $lnk.Arguments = '' }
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
