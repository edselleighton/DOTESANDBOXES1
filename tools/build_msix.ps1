<#
Package the built game as an MSIX for the Microsoft Store.

Build the game with PyInstaller first. The Store package needs the values from Partner
Center in store/identity.json and is left unsigned, because the Store signs it. -Test
builds the same package under a test identity that Windows 11 can install for testing.
Needs MakeAppx and MakePri from the Windows SDK.
#>
param([switch] $Test, [string] $Python = 'python')

$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot
$game = Join-Path $repo 'dist\DotsAndBoxes'
if (-not (Test-Path "$game\DotsAndBoxes.exe")) { throw 'Build the game first: pyinstaller --noconfirm DotsAndBoxes.spec' }

function Invoke-Tool($path) {
    & $path @args
    if ($LASTEXITCODE) { throw "$(Split-Path $path -Leaf) failed with exit code $LASTEXITCODE" }
}

$identity = Get-Content "$repo\store\identity.json" -Raw -Encoding UTF8 | ConvertFrom-Json
if ($Test) {
    $identity.name = 'DotsAndBoxes.PackageTest'
    # Windows only installs an unsigned package whose publisher contains this exact marker.
    $identity.publisher = 'CN=DotsAndBoxesTest, OID.2.25.311729368913984317654407730594956997722=1'
    $identity.publisherDisplayName = 'Package test'
}
foreach ($field in 'displayName', 'name', 'publisher', 'publisherDisplayName') {
    if (-not $identity.$field) { throw "Fill in '$field' in store\identity.json. store\SUBMISSION.md says where to find it." }
}
$info = Get-Content "$repo\installer\version_info.txt" -Raw
if ($info -notmatch "'ProductVersion', '(\d+\.\d+\.\d+)'") { throw 'No version in installer\version_info.txt' }
# The Store reserves the fourth number, so it stays 0.
$version = "$($Matches[1]).0"

$sdk = Get-ChildItem "${env:ProgramFiles(x86)}\Windows Kits\10\bin\10.*\x64\makeappx.exe" -ErrorAction SilentlyContinue |
    Sort-Object { [version] $_.Directory.Parent.Name } | Select-Object -Last 1
if (-not $sdk) { throw 'MakeAppx was not found. Install the Windows SDK, or use the GitHub workflow.' }
$makepri = Join-Path $sdk.DirectoryName 'makepri.exe'

$work = Join-Path $repo 'build\msix'
if (Test-Path $work) { Remove-Item $work -Recurse -Force }
$layout = Join-Path $work 'layout'
New-Item -ItemType Directory $layout | Out-Null

$manifest = New-Object System.Xml.XmlDocument
$manifest.PreserveWhitespace = $true
$manifest.Load("$repo\store\AppxManifest.xml")
$package = $manifest.DocumentElement
$package.Identity.SetAttribute('Name', $identity.name)
$package.Identity.SetAttribute('Publisher', $identity.publisher)
$package.Identity.SetAttribute('Version', $version)
$package.Properties.DisplayName = $identity.displayName
$package.Properties.PublisherDisplayName = $identity.publisherDisplayName
$package.Applications.Application.VisualElements.SetAttribute('DisplayName', $identity.displayName)
$manifest.Save("$layout\AppxManifest.xml")

Invoke-Tool $Python "$repo\tools\generate_store_images.py" package "$layout\Images"

# Index the icons before the game is copied in, so its files are not treated as resources.
$config = Join-Path $work 'priconfig.xml'
Invoke-Tool $makepri createconfig /cf $config /dq en-US /o
$settings = New-Object System.Xml.XmlDocument
$settings.Load($config)
# This section would move the larger icons into separate files that only bundles can use.
$packaging = $settings.DocumentElement.SelectSingleNode('packaging')
if ($packaging) { [void] $packaging.ParentNode.RemoveChild($packaging) }
$settings.Save($config)
Invoke-Tool $makepri new /pr $layout /cf $config /mn "$layout\AppxManifest.xml" /of "$layout\resources.pri" /o

Copy-Item "$game\*" $layout -Recurse
Copy-Item "$repo\installer\THIRD-PARTY-NOTICES.txt" $layout
Copy-Item "$repo\installer\licenses" "$layout\licenses" -Recurse

$kind = if ($Test) { 'Test' } else { 'Store' }
$output = Join-Path $repo "dist\DotsAndBoxes-$kind-$version-x64.msix"
Invoke-Tool $sdk.FullName pack /d $layout /p $output /o
Write-Output "Created $output"
