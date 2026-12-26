# Development

Tests, how the computer player works, and the Windows build. To run the game, see the [README](../README.md).

## Development checks

```powershell
python -m unittest discover -s tests -v
```

The suite covers game rules, AI turn sequencing, invalid clicks, undo, full-match
completion, Tkinter screen wiring, Qt mouse/keyboard input, pause/navigation,
responsive layouts, fullscreen persistence, animation interruption, reduced
motion, consecutive computer captures, audio routing, mute/volume persistence,
missing sound/device recovery, the practice exercise, and score recording,
including duplicate protection and abandoned matches. Qt checks run offscreen
with silent test sound sinks; the audio milestone also includes a separate
native-backend playback check.
Tkinter checks construct withdrawn windows. Both GUI runtimes must be installed. Preference checks use isolated temporary files.

## AI strategy

The current AI changes its selection rule with the chosen difficulty. Each rule operates on the edges that are still available on the 5-by-5 box board.

### Easy: random selection

Easy builds a list of every unoccupied horizontal and vertical edge, then selects one at random. It does not inspect whether the move completes a box, creates a risk, or improves a later position.

### Medium: immediate-box tactic

Medium scans the boxes in row-and-column order. If a box already has three occupied sides, it selects the missing fourth edge and scores that box. When no box can be completed immediately, Medium falls back to the same random selection used by Easy.

This is a one-step tactical rule. It prioritizes an available score, but it does not compare all legal moves, predict the opponent's reply, or avoid setting up a box for the opponent.

### Hard: heuristic best-move evaluation

Hard evaluates every available edge and selects the edge with the highest numerical score. For each candidate, the hint engine temporarily places the edge, evaluates the resulting board, and then removes the edge so the live game state is unchanged.

The heuristic score uses these exact weights:

```text
+100  if the candidate completes an unclaimed box
 -50  if the resulting board contains an unclaimed three-sided box
 +20  for each unclaimed box with exactly two occupied sides
  +2  when the candidate touches zero occupied sides in adjacent boxes
  +5  when the candidate touches one occupied side in adjacent boxes
  +3  when the candidate touches two occupied sides in adjacent boxes
```

Completing a box receives the strongest single reward. A three-sided box is penalized because its remaining edge may become an easy score. Two-sided boxes and the number of occupied sides around the candidate are lower-weight positional factors used to rank otherwise similar moves.

In this project, **best move** means the legal edge with the highest heuristic score for the board produced by that one move. If multiple edges have the same score, the first one encountered during the board scan is selected. This is not a guarantee of mathematically optimal play.

### Minimax distinction

Minimax would recursively simulate future AI and opponent moves, assume that both players choose their strongest continuation, and work backward from those outcomes. The current implementation does **not** perform that recursive search. Medium uses an immediate completion rule, while Hard uses a one-move heuristic evaluation without simulating an opponent response. Describing the current AI as minimax would therefore be inaccurate.

## Build the Windows executable

Install the build dependency:

```powershell
pip install -r requirements-dev.txt
```

Build with the tracked PyInstaller specification:

```powershell
pyinstaller DotsAndBoxes.spec
```

The game is generated in `dist/DotsAndBoxes/`, with `DotsAndBoxes.exe` inside. The
`build/` and `dist/` directories are intentionally excluded from version control.

## Build the Windows installer

Install [Inno Setup 6](https://jrsoftware.org/isinfo.php), build the executable as
above, then run this from the repository root:

```powershell
& "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe" installer\DotsAndBoxes.iss
```

If Inno Setup was installed for all users, `ISCC.exe` is in
`C:\Program Files (x86)\Inno Setup 6` instead. The installer is written to
`dist/DotsAndBoxes-Setup-<version>.exe`.

The [Windows installer workflow](../.github/workflows/windows-installer.yml) does the
same on every pull request. It then installs the game on a clean Windows machine,
completes the practice exercise, starts a match and uninstalls it, using
`tools/test_installer.ps1`. The installer is attached to each run as
`DotsAndBoxes-Setup`. Publish that tested file rather than a local build.

For a new release, change the version in both `installer/DotsAndBoxes.iss` and
`installer/version_info.txt`; a test checks that they match. Keep the `AppId`
unchanged so that a new version upgrades the installed one.

Settings and scores are stored in `%LOCALAPPDATA%\DotsAndBoxes`, outside the install
folder, so they survive upgrades and uninstalling.

## Build the Microsoft Store package

The Store version is an MSIX package of the same PyInstaller build. The workflow above
builds a test package on every run, installs it, plays it twice, checks that scores and
settings are kept, and repeats that for someone who already used the ordinary installer.
It also attaches the package to upload, built with the values in `store/identity.json`, as
 `DotsAndBoxes-Store`. See [Publishing to the Microsoft Store](../store/SUBMISSION.md).

To build it yourself, install the Windows SDK, build the executable, then run:

```powershell
.\tools\build_msix.ps1
```

Windows keeps the Store version's settings and scores in a private folder for the app, under
`%LOCALAPPDATA%\Packages`, and removes them when it is uninstalled. Files already saved by another version stay in
`%LOCALAPPDATA%\DotsAndBoxes`. The package version comes
from `installer/version_info.txt`. The icons are drawn during the build; run
`python tools/generate_store_images.py listing store/listing` to redraw the listing artwork.
