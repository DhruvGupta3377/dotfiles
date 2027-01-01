# macOS Dotfiles — AeroSpace & SketchyBar

Personal macOS tiling window manager and status bar setup built around [AeroSpace](https://github.com/nikitabobko/AeroSpace), [SketchyBar](https://github.com/FelixKratz/SketchyBar), and [JankyBorders](https://github.com/FelixKratz/JankyBorders).

## What's Included

```text
.
├── aerospace/
│   └── .aerospace.toml              # AeroSpace v2 tiling config + JankyBorders & SketchyBar hooks
├── sketchybar/
│   ├── sketchybarrc                 # Bar layout and item definitions
│   ├── colors.sh                    # Catppuccin-inspired palette
│   ├── bin/
│   │   └── fn_timer_hotkey.swift    # Lightweight CGEvent tap daemon for Fn+T timer prompt
│   └── plugins/
│       ├── spaces.sh                # Dynamic AeroSpace workspace strip with app icons
│       ├── front_app.sh             # Focused application title
│       ├── bluetooth.sh             # Bluetooth state & connected device names
│       ├── clock.sh                 # Date & 12-hour clock
│       ├── battery.sh               # Color-coded battery & charging indicator
│       ├── timer.sh                 # Countdown timer widget
│       └── icon_map.sh              # App-to-glyph map for sketchybar-app-font
├── local/
│   └── bin/
│       └── timer                    # CLI + macOS dialog controller for the SketchyBar timer
├── launchagents/
│   └── com.sketchybar.timer-hotkey.plist.template
└── install.sh                       # Copy or symlink installer + Swift helper build
```

## Dependencies

Install via Homebrew (Apple Silicon paths `/opt/homebrew/bin` are used in the configs):

```bash
brew install --cask nikitabobko/tap/aerospace
brew tap FelixKratz/formulae
brew install sketchybar borders jq

# Fonts
brew install --cask font-hack-nerd-font font-sf-mono
brew install --cask font-sketchybar-app-font
```

Start the background services:

```bash
brew services start sketchybar
brew services start borders
```

## Installation

Copy the configs into place and build the `Fn+T` timer hotkey helper:

```bash
git clone https://github.com/DhruvGupta3377/dotfiles.git
cd dotfiles
./install.sh
```

Or install using symlinks so edits stay synced with your clone:

```bash
./install.sh --symlink
```

Make sure `$HOME/.local/bin` is on your `PATH` if you want to invoke `timer` from the terminal.

> **Accessibility permission:** The optional `Fn+T` hotkey helper (`fn-timer-hotkey`) listens for global key events using a macOS `CGEvent` tap. On first launch it prompts for Accessibility access in **System Settings → Privacy & Security → Accessibility**.

## AeroSpace Highlights

- **Navigation:** `alt + h/j/k/l` to focus, `alt + shift + h/j/k/l` to move windows
- **Layouts:** `alt + /` (tiles), `alt + ,` (accordion), `alt + esc` (toggle floating/tiling)
- **Resize:** `alt + -` / `alt + =` (`resize smart ±50`)
- **Workspaces:** `alt + 1–9` / `A–Z` to switch, `alt + shift + <key>` to move window, `alt + tab` back-and-forth, `alt + shift + tab` move workspace to next monitor
- **Service mode:** `alt + shift + ;` (`r` flatten tree, `f` toggle floating, `backspace` close other windows, `alt+shift+h/j/k/l` join containers, `esc` reload config)
- **Multi-monitor gaps:** `6px` top gap on built-in display (notch), `38px` top gap on external displays to clear SketchyBar
- **Window borders:** JankyBorders rounded active border (`width=5.0`, `active_color=0xff8aadf4`)

## SketchyBar & Timer CLI

- **Left:** Active/occupied AeroSpace workspaces with `sketchybar-app-font` app icons (clickable to switch workspace) + focused app name
- **Right:** Countdown timer (hidden when idle), battery percentage & charging icon, clock, and Bluetooth status/connected devices

Timer commands (`~/.local/bin/timer`):

```bash
timer 25m "Deep work"   # Start a 25-minute countdown with an optional label
timer 1h30m             # Supports h/m/s, MM:SS, HH:MM:SS, or bare minutes
timer +5m / timer -1m   # Adjust active timer
timer pause | resume    # Pause or resume
timer toggle            # Toggle pause/resume (also triggered by left-clicking the bar item)
timer stop              # Stop and hide (also triggered by right-clicking the bar item)
timer prompt            # Open the quick macOS dialog (bound to Fn+T)
timer status            # Print remaining time
```
