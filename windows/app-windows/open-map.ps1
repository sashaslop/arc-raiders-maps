# Opens one ARC Raiders map page as an app window (no tabs, no address bar) in the lightest browser:
#   1. browser.txt in this folder (full path to a browser), if present
#   2. Google Chrome, if it is already running (so a second browser does not start)
#   3. the default browser, if it is Chrome, Edge or Brave
#   4. Microsoft Edge (built into Windows), then Chrome
#   5. otherwise the page opens in the default browser as a normal tab
# Usage: open-map.ps1 [page]     e.g.  open-map.ps1 open-dam.html
param([string]$Page = 'index.html')
$ErrorActionPreference = 'SilentlyContinue'

$appDir = Split-Path -Parent $PSScriptRoot
$file = Join-Path $appDir $Page
if (-not (Test-Path -LiteralPath $file)) {
  Add-Type -AssemblyName PresentationFramework
  [System.Windows.MessageBox]::Show("Could not find:`n$file`n`nKeep the launchers inside the 'ARC Raiders Maps' folder, next to the 'app' folder, and extract the zip first.", 'ARC Raiders Maps') | Out-Null
  exit 1
}
$url = ([System.Uri]$file).AbsoluteUri

function First-Existing([string[]]$paths) { $paths | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -First 1 }
$chrome = First-Existing @("$env:ProgramFiles\Google\Chrome\Application\chrome.exe", "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe", "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe")
$edge   = First-Existing @("${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe", "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe", "$env:LOCALAPPDATA\Microsoft\Edge\Application\msedge.exe")
$brave  = First-Existing @("$env:ProgramFiles\BraveSoftware\Brave-Browser\Application\brave.exe", "$env:LOCALAPPDATA\BraveSoftware\Brave-Browser\Application\brave.exe")

$browser = $null
$custom = Join-Path $PSScriptRoot 'browser.txt'
if (Test-Path -LiteralPath $custom) {
  $p = ((Get-Content -LiteralPath $custom -TotalCount 1) -as [string]).Trim().Trim('"')
  if ($p -and (Test-Path -LiteralPath $p)) { $browser = $p }
}
if (-not $browser -and $chrome -and (Get-Process -Name chrome)) { $browser = $chrome }
if (-not $browser) {
  $prog = (Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\Shell\Associations\UrlAssociations\https\UserChoice').ProgId
  if     ($prog -like 'ChromeHTML*' -and $chrome) { $browser = $chrome }
  elseif ($prog -like 'MSEdgeHTM*'  -and $edge)   { $browser = $edge }
  elseif ($prog -like 'BraveHTML*'  -and $brave)  { $browser = $brave }
}
if (-not $browser) { $browser = if ($edge) { $edge } else { $chrome } }

if ($browser) {
  Start-Process -FilePath $browser -ArgumentList @("--app=`"$url`"", '--window-size=1400,900')
} else {
  Start-Process -FilePath $file
}
