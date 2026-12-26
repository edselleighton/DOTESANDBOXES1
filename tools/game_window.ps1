# Shared by test_installer.ps1 and test_msix.ps1: drives the game's window like a player.
# Save-Window writes to the caller's $Work folder.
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
function Wait-GameWindow($game) {
    foreach ($try in 1..120) {
        $game.Refresh()
        if ($game.HasExited -or $game.MainWindowHandle -ne 0) { break }
        Start-Sleep -Milliseconds 250
    }
    if ($game.HasExited -or $game.MainWindowTitle -notlike 'Dots and Boxes*') { throw 'FAILED: game window did not open' }
    Start-Sleep 1
    $game.MainWindowHandle
}
