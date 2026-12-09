# Changelog

All notable changes to this project will be documented in this file.

## [1.5.2] - 2026-12-09

### Changed
- Picks up game-common 1.26.0: countdowns and timers measure fractions of a
  second (a round ends on time), and in the board zoom several short drags
  add up.

## [1.5.1] - 2026-12-09

### Changed
- Picks up game-common 1.25.0: thick lines from the Display setting reach
  more boards, the board zoom keeps clue bands on every side, and board
  refreshes go through the screen.

## [1.5.0] - 2026-12-09

### Added
- "Suggest a move" in the menu, against the computer once you have
  rolled: the computer's own turn search plays the rest of your turn on a
  copy and the board numbers its moves (a ring on each checker to move, a
  hollow numbered checker where it lands) without playing them. The next
  move, roll, double or new game clears it.

### Changed
- Picks up game-common 1.24.0: the shared Display setting (larger text,
  thicker grid lines, landscape controls on the left), Records and Daily
  Challenge solves, board zoom where cells are small.


## [1.4.11] - 2026-12-09

### Changed
- Picks up game-common 1.23.0: timers and play time stop while the reader
  sleeps, and a saved game that can no longer be read offers to start a new
  one instead of keeping the game from opening.

## [1.4.10] - 2026-12-09

### Changed
- Picks up game-common 1.22.1: the category table knows the games released
  on 2026-11-30. No change to this game.

## [1.4.9] - 2026-11-30

### Changed
- Picks up game-common 1.22.0: grid topology and hexagon drawing for the new
  board variants, and the Daily Challenge's board of the day. No change to
  this game.

## [1.4.8] - 2026-11-24

### Fixed
- The computer resumes its turn when a saved game reopens on it, and plays
  first when the opening roll hands it the move.
- Picks up game-common 1.20.0: a deferred action (timer tick, computer's
  move, card flip) no longer runs once the game is closed or a new game has
  started, and the game is saved a few seconds after a move instead of after
  every one, and at once on close, suspend or power-off.

## [1.4.7] - 2026-11-24

### Changed
- Picks up game-common 1.19.0: with the Dashboard installed, the title bar's
  close icon becomes a house that goes back to it.

## [1.4.6] - 2026-11-24

### Changed
- Picks up game-common 1.18.0: a status line cut off with "…" opens in full
  when tapped, so a long hint can be read.

## [1.4.5] - 2026-11-18

### Changed
- Picks up game-common 1.17.0 (a board redraw fix used by chess, binairo and
  tatami; no change in this game).

## [1.4.4] - 2026-11-18

### Fixed
- Tapping a checker shows the selection at once.

## [1.4.3] - 2026-11-12

### Changed
- Picks up game-common 1.16.0: games for two readers (new Two readers
  category) and the shared Start / Join dialog.

## [1.4.2] - 2026-11-04

### Fixed
- A game no longer crashes when an outdated plugin is installed alongside:
  shared modules left behind by an older plugin are replaced by this
  plugin's own copy instead of being used as they are.

## [1.4.1] - 2026-11-04

### Changed
- Uses less memory: the game loads when you open it, not when KOReader
  starts, so it no longer takes memory or startup time while unplayed.

## [1.4.0] - 2026-11-04

### Changed
- The computer's turn is worked out about 90 times faster: a double on a
  busy board took up to 0.65 s on a desktop (around 15 s on a Kobo); it now
  takes under 0.01 s (a fraction of a second on a Kobo). It plays exactly
  the same moves as before (checked on 4,700 positions).
- Your own moves with a double are also instant again: finding the legal
  moves could take most of a second on a desktop (20 s on a Kobo).
- "AI is thinking..." is shown while the computer plans its turn, like in
  the other games; the turn is planned once and then played move by move.

## [1.3.3] - 2026-11-03

### Changed
- Picks up game-common 1.11.0: the shared on-screen keyboard (where used)
  gives every key the same letter size, and the no-repeat history helper.

## [1.3.2] - 2026-11-02

### Changed
- Picks up game-common 1.10.0: the shared Tools → Games menu also lists
  the games' new "· multiplayer" entries under Party & quiz.

## [1.3.1] - 2026-11-02

### Changed
- Listed under **Tools → Games**, grouped by category, instead of its own
  entry in the Tools menu (game-common 1.9.1).

## [1.3.0] - 2026-10-30

### Changed
- Redesigned play screen. The board takes all the room the controls leave; in
  landscape the status and the Roll dice / Double bar go beside it, or under
  it whenever that gives the wide board more room. One edge around the board
  instead of two.
- The status line reads "White to play · Dice: 3,5 · Stake: 1" and wraps in
  landscape instead of being cut off.
- Once a game is over (all checkers borne off, or a double declined), the
  action bar shows "New game" in place of Roll dice / Double.
- The off-tray is split in two halves, black on top and white below, each
  stacking one thin bar per borne-off checker with its count, instead of a
  single "0/0" label.
- When more than one checker of a colour waits on the bar, the count is drawn
  on it.

### Fixed
- The count on a stack of more than five checkers was drawn on the bare point
  beyond the stack, white on white for a black stack, so it was invisible; it
  now sits on the outermost checker in its contrasting colour, fitted to it.

## [1.2.2] - 2026-10-02

### Fixed
- `Black` and `White` became `Black side` and `White side`. `package.loaded`
  is keyed by module name alone, so every `require("i18n")` on the device
  resolves to one module and the first plugin loaded wins it. Every plugin's
  `i18n_fr.lua` merges into that one shared table, where plugins silently
  overwrite each other's translations. This plugin wants the French singular
  ("Noir", "Blanc") while chess, chesscourse, gomoku and othello want the
  plural ("Noirs", "Blancs"), and the chess form was winning -- so the side
  label here read "Noirs" in French. Distinct keys let both be right.

## [1.2.1] - 2026-10-01

### Fixed
- Picks up game-common v1.5.0. Play statistics were recorded under a key no
  tool could match: `ReaderUI`/`FileManager:registerModule()` rewrite a plugin
  instance's `name` to `reader<id>` / `filemanager<id>` right after it is
  built, so this game's sessions were split across two rows and neither
  carried its plugin id. Rows written under the old keys are merged back on
  first read. The same release brings the `stopPlugin()` /
  `deletePluginSettings()` hooks KOReader 2026.07 calls when a plugin is
  deleted from the device (PR #15240).

  No change to this plugin's own code -- it inherits all of it from the
  shared library.

## [1.2.0] - 2026-09-30

### Added
- **Doubling cube**, the last thing the README admitted was missing. Offered
  before rolling by whoever owns the cube (either player while it sits in the
  middle); accepting doubles the stake and hands the cube to the accepter, who
  alone may redouble; declining ends the game at the stake *before* the refused
  double, which is the whole point of the cube -- it lets a player bank a win
  rather than play it out. Capped at 64.
- Games are now scored rather than just won: the stake doubles for a gammon
  (the loser bore nothing off) and triples for a backgammon (and still had a
  checker on the bar or in the winner's home board).
- Against the computer there is nobody to hand the offer to, so it answers
  itself: it takes unless it is more than a quarter behind on the pip count.
  Simple, roughly right, and never absurd.

### Note
- The computer never offers a double of its own. Declining to double is never
  a blunder that loses a game, whereas offering badly is, and a sound doubling
  policy needs equity estimates this engine does not have.

## [1.2.0] - 2026-09-30

### Added
- **Computer opponent.** A turn in backgammon is a whole sequence of moves,
  not one move, so the engine enumerates every legal sequence the dice allow
  and scores the position each leaves behind — race position, made points and
  primes, blots weighted by how easily they can be hit, checkers on the bar
  and borne off. It beat a random-legal-move player 20-0 over 20 games, at
  0.02s per turn and 0.84s at worst (doubles, four dice to place). Toggle it
  from the options menu; the computer plays Black.
- **Opening roll.** Each side rolls one die and the higher starts, playing
  that pair as its first move — rather than White simply always going first.
  Kept out of `reset()` so that setting up a position stays deterministic.

### Fixed
- A turn must now use as many dice as it legally can, and when only one of the
  two can be played it must be the higher one. Neither rule was enforced, so a
  player could quietly skip the awkward half of an awkward roll.

### Known gap
- Still no doubling cube.
