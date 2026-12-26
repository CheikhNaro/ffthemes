## GNOME

https://github.com/user-attachments/assets/43485a87-a9a7-4221-a5d7-df082bb19041

## Hyprland

https://github.com/user-attachments/assets/acdf7d2c-8954-4740-a73c-a4460cd5ffea


# Fastfetch Anime Themes

A collection of Fastfetch themes with an interactive selector and sequential image display.

## 📋 Prerequisites

- **Fastfetch**: The main system information tool.
- **Gum**: (Optional) For the interactive theme selection menu.
- **ImageMagick**: (Optional) For automatic image padding adjustment.
- **Compatible terminal** (kitty, wezterm, ghostty, foot, etc...): For image display.
- **A supported shell**: fish, zsh, bash or nushell.

## 🚀 Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/CheikhNaro/ffthemes.git
   cd ffthemes
   ```

2. **Run the installer:**
   ```bash
   ./install.sh
   ```

   The installer will:
   - Copy the configuration to `~/.config/fastfetch/`
   - Make the scripts executable
   - Add the aliases (`ff`, `fft`, `fastfetchTheme`, `fastfetch`, `logo_toggle`, `logofix`) to your shell config: `~/.config/fish/config.fish`, `~/.zshrc`, `~/.bashrc` and/or `~/.config/nushell/config.nu`
   - Add the automatic Fastfetch display when opening a terminal for each detected shell

3. **Reload your shell** (or open a new terminal):
   ```bash
   exec fish   # or: exec zsh / exec bash / exec nu
   ```

4. **Change theme:**
   ```bash
   fft
   ```

> The installer is idempotent: it updates its own `# >>> fastfetch-theme >>>` block instead of duplicating it.

## 🛠️ Usage

- **`fft`** or **`fastfetchTheme`**: Open the theme selector.
- **`ff`** or **`fastfetch`**: Lance Fastfetch avec rotation d'images.
- **`logo_toggle`** ou **`logofix`**: Alterne entre mode rotation et mode logo fixe.

Le mode est sauvegardé automatiquement d'un lancement à l'autre grâce au fichier `.fixed_logo`.

## ⌨️ Fastfetch at terminal startup

By default, Fastfetch is displayed automatically when you open an interactive terminal (it is skipped in IDEs, Zed, and dumb terminals). This is configured in a `# >>> fastfetch-theme >>> ... # <<< fastfetch-theme <<<` block in your shell config:

- fish: `~/.config/fish/config.fish`
- zsh: `~/.zshrc`
- bash: `~/.bashrc`
- nushell: `~/.config/nushell/config.nu`

### Disable automatic Fastfetch

To disable the startup display, simply **comment out the startup lines** in the relevant shell config file (or comment out the whole startup `if` block). Keep the alias lines if you still want to use `ff`, `fft`, etc.

For fish, comment the lines of the startup check:
```fish
# if isatty stdout
#     and test "$TERM" != dumb
#     and test -z "$INTEGRATED_TERMINAL$ANTIGRAVITY_IDE$VSCODE_INJECTION$ZED_TERM"
#     and test "$TERM_PROGRAM" != Zed
#     and not set -q FASTFETCH_SHOWN
#     "$HOME/.config/fastfetch/launch.sh"
#     set -gx FASTFETCH_SHOWN 1
# end
```

For zsh/bash, comment the startup `if ... fi` block:
```zsh
# if [[ $- == *i* ]]; then
#     if [[ -t 1 ]] \
#         && [[ "${TERM:-}" != "dumb" ]] \
#         && [[ -z "${INTEGRATED_TERMINAL:-}${ANTIGRAVITY_IDE:-}${VSCODE_INJECTION:-}${ZED_TERM:-}" ]] \
#         && [[ "${TERM_PROGRAM:-}" != "Zed" ]] \
#         && [[ -z "${FASTFETCH_SHOWN:-}" ]]; then
#         "$HOME/.config/fastfetch/launch.sh"
#         export FASTFETCH_SHOWN=1
#     fi
# fi
```

For nushell, comment the startup `if ... { ... }` block:
```nu
# if $nu.is-interactive and (($env.TERM? | default "") != "dumb") ... {
#     ff
#     $env.FASTFETCH_SHOWN = "1"
# }
```

You can still launch Fastfetch manually anytime with `ff`.

## ✨ Create your own theme

To create your own theme:
1. Go to `~/.config/fastfetch/themes`.
2. Create a new folder named after your theme (e.g., `dbz`).
3. Add your images inside this folder.

**Rules:**
- **Naming the theme's images:** Use the theme name followed by a number (e.g., `dbz1.png`, `dbz2.png`, `dbz3.png`, ...).
- **No Spaces:** Avoid spaces in folder or file names.
- **Formats:** Supported formats are PNG, GIF, JPG, JPEG, and WEBP.
- **Size:** Image height must not exceed **400px** (recommended: **350px** max).

To switch to your new theme, run `fastfetchTheme` or `fft` in your terminal.
