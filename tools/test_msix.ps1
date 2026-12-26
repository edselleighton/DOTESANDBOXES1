<#
Install the test package the way Windows does, play, and check that saved data is kept.

Checks a first install, a second launch, and a player who already used the ordinary
installer. Run it as administrator on a test machine: Windows needs that for an unsigned
package. It uses the real save folder, so it stops if that folder already exists.
#>
param([Parameter(Mandatory)] [string] $Package, [Parameter(Mandatory)] [string] $Work)

$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\game_window.ps1"

$name = 'DotsAndBoxes.PackageTest'
$real = Join-Path $env:LOCALAPPDATA 'DotsAndBoxes'
if (Test-Path $real) { throw "Saved games already exist, so this test will not run: $real" }
if (Get-AppxPackage -Name $name) { throw 'The test package is already installed.' }
New-Item -ItemType Directory -Force $Work | Out-Null

function Install-Game {
    Add-AppxPackage -Path $Package -AllowUnsigned
    $script:app = Get-AppxPackage -Name $name
    $script:private = Join-Path $env:LOCALAPPDATA "Packages\$($app.PackageFamilyName)\LocalCache\Local\DotsAndBoxes"
}
function Read-Save($file) {
    # Windows gives the game its own copy first, then the ordinary folder.
    foreach ($folder in $private, $real) {
        $path = Join-Path $folder $file
        if (Test-Path $path) { return Get-Content $path -Raw -Encoding UTF8 | ConvertFrom-Json }
    }
    throw "FAILED: $file was not saved"
}
function Invoke-Session($label) {
    # Close a practice box, which saves a score, then start a match, which saves the choices.
    Start-Process "shell:AppsFolder\$($app.PackageFamilyName)!Game"
    foreach ($try in 1..120) {
        $game = Get-Process DotsAndBoxes -ErrorAction SilentlyContinue |
            Where-Object { $_.Path -like "$($app.InstallLocation)\*" } | Select-Object -First 1
        if ($game) { break }
        Start-Sleep -Milliseconds 250
    }
    if (-not $game) { throw 'FAILED: the packaged game did not start' }
    [void] $game.Handle
    try {
        $window = Wait-GameWindow $game
        $root = $Element::FromHandle($window)
        Save-Window $window "$label-home"
        Invoke-Button $root 'High scores'
        Save-Window $window "$label-scores-before"
        Invoke-Button $root 'Practice closing a box'
        Send-Enter $window
        Invoke-Button $root 'Done'
        Save-Window $window "$label-scores-after"
        Invoke-Button $root 'Done'
        Invoke-Button $root 'Play'
        Save-Window $window "$label-setup"
        Invoke-Button $root 'Start match'
        Send-Enter $window
        Save-Window $window "$label-match"
    } finally {
        [void] $game.CloseMainWindow()
        if (-not $game.WaitForExit(10000)) { $game.Kill(); throw 'FAILED: game did not close' }
    }
    Assert-That ($game.ExitCode -eq 0) "${label}: game played and closed normally"
}
function Assert-Practice($count, $message) {
    Assert-That (@((Read-Save 'scores.json').practice).Count -eq $count) $message
}

try {
    Install-Game
    Assert-That ($app.Version -like '*.0') "installed version $($app.Version)"
    Invoke-Session 'first'
    Assert-Practice 1 'first launch saved a score'
    Assert-That (Test-Path "$private\scores.json") 'saved data is in the package folder'
    Assert-That (-not (Test-Path "$real\scores.json")) 'nothing was written to the ordinary folder'

    # The game only writes this name back if it read the file on the next launch.
    $file = Join-Path $private 'settings.json'
    $settings = Get-Content $file -Raw -Encoding UTF8 | ConvertFrom-Json
    $settings.setup.player_one = 'Robin'
    [IO.File]::WriteAllText($file, ($settings | ConvertTo-Json -Depth 5))
    Invoke-Session 'second'
    Assert-Practice 2 'second launch kept the earlier score'
    Assert-That ((Read-Save 'settings.json').setup.player_one -eq 'Robin') 'second launch kept the match choices'

    Get-AppxPackage -Name $name | Remove-AppxPackage
    Assert-That (-not (Test-Path $private)) 'uninstalling removed the saved data'

    # Someone moving from the ordinary installer already has files in the real folder.
    New-Item -ItemType Directory $real | Out-Null
    [IO.File]::WriteAllText("$real\settings.json", '{"version":1,"setup":{"mode":"AI","difficulty":"hard","player_one":"Robin","player_two":"Player 2"},"window":{"fullscreen":false,"maximized":false,"width":1180,"height":780}}')
    [IO.File]::WriteAllText("$real\scores.json", '{"version":1,"ranked":[],"practice":[{"match_id":"earlier","attempts":1,"completed_on":"2026-01-01"}]}')
    Install-Game
    Invoke-Session 'moved'
    Assert-Practice 2 'scores from the ordinary installer were kept'
    $setup = (Read-Save 'settings.json').setup
    Assert-That ($setup.player_one -eq 'Robin' -and $setup.difficulty -eq 'hard') 'choices from the ordinary installer were kept'
    Invoke-Session 'moved-again'
    Assert-Practice 3 'the next launch kept them too'
    # Uninstalling only removes the private copy, so record which one the game used.
    Write-Output "scores in the package folder: $(Test-Path "$private\scores.json")"
} finally {
    Get-AppxPackage -Name $name | Remove-AppxPackage
    if (Test-Path $real) { Remove-Item $real -Recurse -Force }
}
Write-Output 'All package checks passed.'
