# Dots and Boxes

A desktop version of the classic pencil-and-paper game, drawn like a page on a craft table. Take turns joining dots, close more boxes than your opponent, and play against a friend or the computer.

![Preview of the game: starting a match against the computer, drawing lines, using a hint, closing boxes and winning](docs/preview.gif)

## Download for Windows

1. Get `DotsAndBoxes-Setup-1.5.0.exe` from the [latest release](https://github.com/edselleighton/DOTESANDBOXES1/releases/latest).
2. Run it, choose where to install the game, and keep the desktop shortcut ticked if you want one.

You don't need Python or administrator rights. The installer isn't code-signed, so Windows may show "Windows protected your PC"; choose **More info**, then **Run anyway**. If your PC has Smart App Control turned on, Windows blocks the installer completely, and you can [run the game from source](#run-from-source) instead.

To remove the game, use **Settings > Apps > Installed apps**. Your scores and settings are kept in case you install it again.

## Run from source

You need [Python 3.10 or newer](https://www.python.org/downloads/) with Tkinter, which the standard Windows installer includes.

```powershell
git clone https://github.com/edselleighton/DOTESANDBOXES1.git
cd DOTESANDBOXES1
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
python main.py
```

On Mac or Linux, activate with `source .venv/bin/activate` instead.

The game opens full screen, and F11 switches to a window. To open the original interface instead, run `python main.py --classic`.

## How to play

- Take turns drawing a line between two neighbouring dots.
- Draw the fourth side of a box to claim it, score a point and go again.
- The match ends when all 25 boxes are claimed. The most boxes wins.

Play with the mouse or the keyboard:

| Key | What it does |
| --- | --- |
| Arrows | Move between lines |
| H / V | Switch to a horizontal or vertical line |
| Enter / Space | Draw the selected line |
| Tab | Move to the match buttons |
| Esc | Pause or resume |

You can ask for a hint at any point on your turn. In two-player games you can also undo the last move, unless it closed a box.

## Computer opponents

| Difficulty | How it plays |
| --- | --- |
| Easy | Picks any open line at random |
| Medium | Closes a box when it can, otherwise plays at random |
| Hard | Scores every open line and picks the best one, looking one move ahead |

## Also in the game

- A practice exercise for closing your first box
- High scores saved on your computer
- Original music and pencil-and-paper sounds, with separate volume controls
- Reduced motion and stronger board contrast settings

## Project layout

| Folder | What is in it |
| --- | --- |
| `core` | Game rules, turns, hints and the computer player |
| `ui` | Screens, board, animations and sound |
| `utils` | Saved settings, high scores and shared constants |
| `assets` | Pictures, fonts and sounds |
| `tests` | Automated tests |
| `tools` | The scripts that generate the sounds and the icon |
| `installer` | The Windows installer setup |
| `docs` | Guides and the preview above |

Built with Python, PySide6 and NumPy. Read more in the [playing guide](docs/GUIDE.md), the [development notes](docs/DEVELOPMENT.md) and the [roadmap](ROADMAP.md).
