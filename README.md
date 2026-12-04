
# Snake Game in MIPS Assembly

A multi-level Snake game written entirely in MIPS Assembly. It runs in the MARS simulator and draws to the Keypad and LED Display Simulator tool.

## How to play

Guide the snake around the board and eat the red apples to grow. Eat enough of them and you move on to the next level.

**Controls**

| Key | Action |
| --- | --- |
| Up arrow | Move up |
| Down arrow | Move down |
| Left arrow | Move left |
| Right arrow | Move right |
| B | Open or close the orange doors on levels that have them |

The snake can't turn straight back into itself, so pressing the opposite direction does nothing.

**Rules**
- **Red apple:** eat it to grow longer. The snake also speeds up a little each time.
- **Magenta apple:** a bad apple. Eating it shrinks the snake by two segments.
- **Level goal:** eat 5 red apples to advance. There are 3 levels, and clearing the last one wins the game.
- **Walls, doors, and your own tail:** running into one makes the snake shrink by one segment. If the snake is already at length 1 when that happens, it's game over.
- **Doors:** orange doors block the snake while closed. Press B to toggle them.

## How to run it in MARS

1. Download or clone this repository and keep all the `.asm` files together in one folder.
2. Open **MARS** and choose File → Open, then select `main.asm`.
3. In the **Settings** menu, check **Assemble all files in directory**. The game is split across several files, so this step is required.
4. Open **Tools → Keypad and LED Display Simulator**.
5. In the tool's window, set the display to **64 x 64** units. Pick a unit size that fits your screen.
6. Click **Connect to MIPS** in the tool's window.
7. Back in MARS, click **Assemble** (the wrench icon), then **Run** (the green play button).
8. Click inside the LED display window so it receives your key presses, then use the arrow keys to play.

## Project layout

| File | What it does |
| --- | --- |
| `main.asm` | Starts the game and exits cleanly when it ends |
| `game.asm` | The main game loop: read input, update, draw, wait for the next frame |
| `snake.asm` | Snake movement, growth, shrinking, collisions, speed, and level progress |
| `apple.asm` | Random placement and drawing of the good and bad apples |
| `level.asm` | Level loading, wall and door checks, and drawing the level |
| `levels.asm` | The three 64 x 64 level maps |
| `keyboard.asm` | Turns key presses into simple on/off variables |
| `constants.asm` | Colors, key flags, and display settings |
| `macros.asm` | Helper macros used across the project |
| `display_2264_1103.asm` | Display and keypad driver for the LED simulator |

## What I learned

- Writing a full program in assembly, split across multiple files with shared labels
- Using memory-mapped I/O to draw to a display and read the keyboard
- Managing a game loop with frame timing, game state, and collision checks
- Debugging low-level code with the MARS simulator

## Credits

Written by Amanee Patterson for a University of Pittsburgh computer science course. The display driver (`display_2264_1103.asm`) was provided with the course materials.

