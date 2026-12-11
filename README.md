# evangelion-terminal

![EVA Amber in Ghostty: pinned seven-segment clock, hex field, hazard tape, Claude Code in amber](docs/screenshot.png)

An amber-on-black command-center look for macOS terminals and Claude Code,
modelled on the palette and components of the
[Evangelion UI](https://www.ff.bio/ui/evangelion) library (original theme):
ground `#060405`, ink `#f4e8dc`, amber `#f08724`, alarm `#e31c18`,
nominal `#5ee39b`, info `#4c96ff`.

## What's in here

| Folder | What it is | Goes to |
|---|---|---|
| `ghostty/config` | Ghostty config: palette, Share Tech Mono + Shippori Mincho for kanji, padding, EVA Dock icon, launches `eva-session` | `~/.config/ghostty/config` |
| `ghostty/shaders/eva.glsl` | Shader: CRT tube (curvature, scanlines, chromatic aberration, phosphor glow, rolling band, grain; knobs at the top), hex field (A.T. field monitor), hazard tape in the padding, vignette; hexes light up around the text cursor, trail on cursor jumps, ripple on focus | `~/.config/ghostty/shaders/eva.glsl` |
| `bin/eva-clock` | Live red seven-segment clock with milliseconds, slanted segments with pointed ends and gaps, round colons, smaller seconds, unlit segments visible (as in the Evangelion UI). `--gfx` draws the digits as a real image through the kitty graphics protocol (Ghostty, also inside tmux); without it, Unicode sextants. `--strip` = 4-line pinned strip, `-c` = countdown to `EVA_LIMIT` (default `18:00`). In `--gfx` mode the right side shows Evangelion-style life meters for CPU, memory, swap, disk and battery (red when in alarm; `EVA_METERS=0` hides them). `EVA_GFX=0` forces text mode, `EVA_SEG_GAP` sets the gap between segments (default `0.65`). `q` quits | `~/.local/bin/eva-clock` |
| `bin/eva-logo` | Braille NERV mark in amber that sometimes glitches and mutates into a second figure in red (`--mutate`, `--static`, `EVA_MUTATE_CHANCE`, default 0.25). Shown when each shell starts inside `eva-session` | `~/.local/bin/eva-logo` |
| `art/*.txt` | The two braille drawings used by `eva-logo` | `~/.config/eva/art/` |
| `bin/eva-session` | Starts each Ghostty window as tmux: clock pinned on top (4 lines), shell below | `~/.local/bin/eva-session` |
| `tmux/tmux.conf` | tmux config used only by `eva-session` (own socket `-L eva`); keeps the clock pane at 4 lines | `~/.config/eva/tmux.conf` |
| `zsh/themes/eva.zsh-theme` | oh-my-zsh prompt: `┏━ 作戦部 ━▶ path ⎇ branch`, `警告 <code>` on failures, `現在時刻` clock on the right | `~/.oh-my-zsh/custom/themes/` |
| `zsh/eva-banner.zsh` | Start screen: seven-segment `活動限界まで` countdown, INTERNAL/EXTERNAL readout, STOP…DANGER scale (Ghostty / Terminal.app outside tmux) | `~/.oh-my-zsh/custom/` |
| `claude-code/themes/*.json` | Claude Code CLI themes: `eva-amber` (truecolor, Ghostty) and `eva-amber-ansi` (uses the ANSI palette, for Terminal.app) | `~/.claude/themes/` |
| `claude-desktop-mod/eva-amber` | Claude desktop-app mod: EVA colors, animated hex backdrop, square amber message styles | any folder listed in `CLAUDE_CODE_PLUGIN_DIRS` |
| `terminal-app/` | Terminal.app profile (`EVA Amber.terminal`), its hex background, and the JXA scripts that generate both | double-click the `.terminal` file |

## Install

```sh
brew install --cask ghostty font-share-tech-mono font-shippori-mincho
brew install tmux

mkdir -p ~/.config/ghostty/shaders ~/.config/eva ~/.local/bin ~/.claude/themes
cp ghostty/config ~/.config/ghostty/config
cp ghostty/shaders/eva.glsl ~/.config/ghostty/shaders/
cp tmux/tmux.conf ~/.config/eva/tmux.conf
mkdir -p ~/.config/eva/art && cp art/*.txt ~/.config/eva/art/
cp bin/eva-clock bin/eva-session bin/eva-logo ~/.local/bin/ && chmod +x ~/.local/bin/eva-*
cp zsh/themes/eva.zsh-theme ~/.oh-my-zsh/custom/themes/
cp zsh/eva-banner.zsh ~/.oh-my-zsh/custom/
cp claude-code/themes/*.json ~/.claude/themes/
```

Then:

- In `~/.zshrc` set `ZSH_THEME="eva"` and make sure `~/.local/bin` is on `PATH`.
- In Claude Code run `/theme` and pick **EVA Amber** (Ghostty) or **EVA Amber (Terminal.app)**.
- Open Ghostty from the Dock (not from inside another tool's shell, or it inherits that environment).
- If Ghostty doesn't expand `~` in `command =`, use the absolute path to `eva-session`.

### Claude desktop app (Code tab)

The mod needs `make-colors.js` and `make-colors.d.ts` next to `register.tsx`.
They ship with Claude Code's `plugin-authoring` skill and are not included here;
copy them from that skill's folder into `claude-desktop-mod/eva-amber/hooks/`.
Then add to `~/.claude/settings.json`:

```json
"env": { "CLAUDE_CODE_PLUGIN_DIRS": "/path/to/claude-desktop-mod/eva-amber" }
```

### Terminal.app

Double-click `terminal-app/EVA Amber.terminal`, then set it as default in
Terminal → Settings → Profiles. The profile points at an absolute path for the
hex background; regenerate it with
`osascript -l JavaScript terminal-app/scripts/make-hex-bg.js` and
`osascript -l JavaScript terminal-app/scripts/make-terminal-profile.js`
(both write to `~/.claude/mods/eva-amber-terminal/`).

## Everyday use

- `Ctrl+b z` hides / shows the pinned clock.
- Hold `Option` while dragging to select text inside tmux.
- `export EVA_LIMIT=19:30` changes the countdown target; `export EVA_BANNER=0` hides the start screen.
- Remove the `command =` line in the Ghostty config to get a plain shell back.

## Notes

- Ghostty shaders get no mouse position or wall clock (`iMouse` / `iDate` are
  unsupported), so the hover effect follows the text cursor and the clock lives
  in `eva-clock`.
- Colors and style are inspired by the Evangelion UI library. `art/nerv.txt`
  is a fan braille rendering of the NERV mark from *Neon Genesis Evangelion*;
  the series and its marks belong to their owners.
