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

The executable is generated at `dist/DotsAndBoxes.exe`. The `build/` and `dist/`
directories are intentionally excluded from version control. Final verification
of the Qt executable and its bundled assets is planned for the packaging milestone;
the current UI milestone is verified from Python source.
