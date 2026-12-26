# Playing guide

Controls, settings, practice and high scores in detail. For a quick start, see the [README](../README.md).

## Controls and settings

```powershell
python main.py --paper-club
```

`--paper-club` is an alias for the default interface. Setup and window choices
are remembered atomically in `%LOCALAPPDATA%/DotsAndBoxes/settings.json`.
Missing or damaged preferences do not prevent play.

The game opens in true fullscreen on first launch. **F11** toggles fullscreen;
closing the game remembers windowed/fullscreen mode, maximization, and window size.
**Start match** plays in the same window. Wide windows show an aligned player
sidebar; compact windows use a score strip above the board.

- **Arrows** select an edge; **H / V** changes its orientation.
- **Enter / Space** draws the selected edge. **Tab** moves to match controls.
- **Hint** marks a suggested edge without playing it.
- **Undo** reverses the last non-scoring move in two-player games.
- **Pause / Escape** suspends a match and opens Resume, Settings, New game, and
  Home. Minimizing also pauses; restore and resume when ready. Computer moves
  cannot run while paused or after leaving a match.
- **Pause > Home / New game** asks before discarding an unfinished match.
- **Settings > Audio & Display > Reduced motion** switches to immediate feedback and remembers
  your choice. Until you choose, Windows animation preferences set the default.
- **Settings > Audio & Display > Fullscreen** changes window mode; **F11** does the same.
- **Settings > Audio & Display > Stronger board contrast** darkens open edges and
  makes player lines bolder. Ownership initials remain visible in captured boxes.
- **How to play** on the welcome screen opens the illustrated Instructions tab.
- **High scores** on the welcome screen lists completed matches and your best
  practice run.

Settings opened during a match preserves the board and cancels pending computer
moves. **Done** returns to the pause panel; choose **Resume** to continue.

Music starts at **15%** and sound effects at **50%**. Each has its own volume and
mute control; muting retains the volume for later. **Play sample** plays a capture
sound using the current effects settings. Slider arrow keys change volume by one
percent; Page Up/Down changes it by ten. Short windows scroll the settings content
while Done remains visible. Audio and contrast choices are saved atomically with
other preferences. An unavailable output device or missing sound file does not
prevent play. Minimizing stops all audio; restoring resumes enabled music while
the match stays paused and old effects are discarded.

Captured boxes show player initials (or 1/2 for matching initials), and gold
rings mark the most recent edge. Completed matches retain the final board and
scores together with **Rematch**, **New game**, and **Home**. Rematch starts a clean
board with the same opponent, difficulty, and names. Scores update immediately
while new lines draw and captured boxes fill.
Move input, Hint, and Undo wait briefly for that feedback; Pause stays available.
Computer moves are paced individually, including consecutive captures. Pausing,
leaving a match, or minimizing settles active effects without replaying moves.

## Practice and high scores

**Settings > Instructions > Practice closing a box** opens a one-box exercise on
the real board. Three sides of the middle box are already drawn; draw the
missing fourth side to claim it. Only that edge is applied, so the position
stays the lesson it was set up to be, and any other edge is counted as an
attempt with a short explanation. **Show the missing side** marks the edge
without drawing it, and **Start over** sets the exercise up again as a new run.
The exercise is unavailable while a match is paused behind Settings; resume or
leave the match first.

**High scores** keeps the ten best completed matches and the ten best practice
runs in `%LOCALAPPDATA%/DotsAndBoxes/scores.json`, written atomically and apart
from your preferences. A match is recorded once all 25 boxes are claimed, under
the name of whoever claimed the most, together with the opponent, the mode and
difficulty, and the date. A match you leave early is not recorded, and neither a
Rematch nor a repeated completion can enter the same match twice. Practice runs
are ranked by fewest attempts and never appear among completed matches. A
missing or damaged score file does not prevent play; a record that no longer
satisfies the rules is skipped rather than discarding the rest.

Personal-best feedback and the results celebration are still in progress.
See [the implementation roadmap](../ROADMAP.md) for completed and upcoming work.

## Classic interface

`python main.py --classic` opens the original Tkinter interface. **HINT** highlights
a suggested move, **UNDO** reverts the previous non-scoring move in two-player
games, and **BACK** returns to mode selection.
