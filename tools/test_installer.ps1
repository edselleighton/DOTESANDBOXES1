<#
Install the game the way a player would, use it, then uninstall it.

Checks the chosen folder, shortcuts, launch, a practice run, a match and saved data,
and that uninstalling removes the game but keeps saved data. Scores and settings go to an
isolated folder. Stops if the game is already installed.
#>
param([Parameter(Mandatory)] [string] $Setup, [Parameter(Mandatory)] [string] $Work)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes, System.Drawing
Add-Type @'
using System; using System.Runtime.InteropServices;
public class GameWindow {
  [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h, uint m, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr dc, uint f);
}
'@
$Element = [System.Windows.Automation.AutomationElement]
$Below = [System.Windows.Automation.TreeScope]::Descendants

function Assert-That($condition, $message) {
    if (-not $condition) { throw "FAILED: $message" }
    Write-Output "ok: $message"
}
function Invoke-Button($root, $name) {
    # Every screen exists from the start, so skip buttons on the hidden ones.
    $match = New-Object System.Windows.Automation.AndCondition(
        (New-Object System.Windows.Automation.PropertyCondition($Element::NameProperty, $name)),
        (New-Object System.Windows.Automation.PropertyCondition($Element::IsOffscreenProperty, $false)))
    foreach ($try in 1..40) {
        $found = $root.FindFirst($Below, $match)
        if ($found) { break }
        Start-Sleep -Milliseconds 250
    }
    if (-not $found) { throw "FAILED: no '$name' button" }
    $found.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke()
    Start-Sleep -Milliseconds 900
}
function Send-Enter($handle) {
    [void][GameWindow]::PostMessage($handle, 0x100, [IntPtr]13, [IntPtr]0x1C0001)
    Start-Sleep 1
}
function Save-Window($handle, $name) {
    $bitmap = New-Object System.Drawing.Bitmap 1200, 830
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $context = $graphics.GetHdc()
    [void][GameWindow]::PrintWindow($handle, $context, 2)
    $graphics.ReleaseHdc($context)
    $bitmap.Save("$Work\$name.png")
    $graphics.Dispose(); $bitmap.Dispose()
}

$desktop = Join-Path ([Environment]::GetFolderPath('Desktop')) 'Dots and Boxes.lnk'
$menu = Join-Path ([Environment]::GetFolderPath('Programs')) 'Dots and Boxes.lnk'
$entry = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\{6E0B4E0C-5C57-4B0E-9A53-2D1B7C0F8A15}_is1'
foreach ($path in $desktop, $menu, $entry) {
    if (Test-Path $path) { throw "The game is already installed: $path" }
}
New-Item -ItemType Directory -Force $Work | Out-Null
$folder = Join-Path $Work 'Chosen Folder'
$quiet = '/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART'

$run = Start-Process $Setup -PassThru -Wait -ArgumentList ($quiet + "/DIR=`"$folder`"" + '/TASKS=desktopicon')
Assert-That ($run.ExitCode -eq 0) 'installer finished'
$exe = Join-Path $folder 'DotsAndBoxes.exe'
Assert-That (Test-Path $exe) 'game is in the chosen folder'
$shell = New-Object -ComObject WScript.Shell
foreach ($path in $desktop, $menu) {
    Assert-That ((Test-Path $path) -and $shell.CreateShortcut($path).TargetPath -eq $exe) "shortcut opens the game: $path"
}
Assert-That (Test-Path (Join-Path $folder 'licenses\LGPL-3.0.txt')) 'license texts are included'
$python = Get-Content (Join-Path $folder '_internal\licenses\python\LICENSE.txt') -Raw
Assert-That ($python -match 'Apache License' -and $python -match 'libffi' -and $python -match 'Tcl') 'Python license covers its bundled libraries'
Assert-That (-not (Get-ChildItem $folder -Recurse -Filter '*virtualkeyboard*')) 'no GPL-only Qt parts'
Assert-That ((Get-ItemProperty $entry).DisplayName -eq 'Dots and Boxes') 'listed in installed apps'
[System.Drawing.Icon]::ExtractAssociatedIcon($exe).ToBitmap().Save("$Work\exe-icon.png")

$data = Join-Path $Work 'data'
$settings = Join-Path $data 'DotsAndBoxes\settings.json'
New-Item -ItemType Directory -Force (Split-Path $settings) | Out-Null
[IO.File]::WriteAllText($settings, '{"version":1,"window":{"fullscreen":false,"maximized":false,"width":1180,"height":780}}')
$written = (Get-Item $settings).LastWriteTimeUtc
$original = $env:LOCALAPPDATA
$env:LOCALAPPDATA = $data
$game = Start-Process $exe -PassThru -WorkingDirectory $env:SystemRoot
$env:LOCALAPPDATA = $original
try {
    foreach ($try in 1..120) {
        $game.Refresh()
        if ($game.HasExited -or $game.MainWindowHandle -ne 0) { break }
        Start-Sleep -Milliseconds 250
    }
    Assert-That (-not $game.HasExited -and $game.MainWindowTitle -like 'Dots and Boxes*') 'game window opened'
    $window = $game.MainWindowHandle
    $root = $Element::FromHandle($window)
    Start-Sleep 1
    Save-Window $window 'home'
    # In the exercise, Enter draws the missing side, which saves a practice score.
    Invoke-Button $root 'High scores'
    Invoke-Button $root 'Practice closing a box'
    Send-Enter $window
    Save-Window $window 'practice'
    $scores = Join-Path $data 'DotsAndBoxes\scores.json'
    Assert-That ((Test-Path $scores) -and @((Get-Content $scores -Raw | ConvertFrom-Json).practice).Count -eq 1) 'a move was drawn and the practice score was saved'
    Invoke-Button $root 'Done'
    Save-Window $window 'scores'
    Invoke-Button $root 'Done'
    Invoke-Button $root 'Play'
    Save-Window $window 'setup'
    Invoke-Button $root 'Start match'
    Save-Window $window 'match'
    Send-Enter $window
    Save-Window $window 'first-move'
} finally {
    [void]$game.CloseMainWindow()
    if (-not $game.WaitForExit(10000)) { $game.Kill(); throw 'FAILED: game did not close' }
}
Assert-That ($game.ExitCode -eq 0) 'game closed normally'
$saved = Get-Content $settings -Raw | ConvertFrom-Json
Assert-That ((Get-Item $settings).LastWriteTimeUtc -gt $written -and $saved.setup) 'match choices were saved'

$run = Start-Process (Join-Path $folder 'unins000.exe') -PassThru -Wait -ArgumentList $quiet
foreach ($try in 1..40) { if (-not (Test-Path $exe)) { break }; Start-Sleep -Milliseconds 250 }
foreach ($path in $exe, $desktop, $menu, $entry) { Assert-That (-not (Test-Path $path)) "removed: $path" }
Assert-That ((Test-Path $settings) -and (Test-Path $scores)) 'saved settings and scores kept'

$wizard = Start-Process $Setup -PassThru
try {
    foreach ($try in 1..60) {
        $page = Get-Process | Where-Object { $_.MainWindowTitle -like 'Setup*Dots and Boxes*' } | Select-Object -First 1
        if ($page) { break }
        Start-Sleep -Milliseconds 250
    }
    Assert-That $page 'installer window opened'
    Start-Sleep 1
    Save-Window $page.MainWindowHandle 'wizard'
} finally {
    if ($page) { Stop-Process -Id $page.Id -Force -ErrorAction SilentlyContinue }
    Stop-Process -Id $wizard.Id -Force -ErrorAction SilentlyContinue
}
Write-Output 'All installer checks passed.'
