#!/usr/bin/env bash

# Fastfetch Anime Themes installer
# Copies the config to ~/.config/fastfetch and configures aliases + startup
# fastfetch for fish, zsh, bash and nushell.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
DEST_DIR="$CONFIG_HOME/fastfetch"

echo "→ Installation de Fastfetch Anime Themes dans $DEST_DIR"

mkdir -p "$DEST_DIR"
if [ "$(cd "$DEST_DIR" && pwd)" != "$REPO_DIR" ]; then
    ( cd "$REPO_DIR" && tar --exclude='./.git' -cf - . ) | ( cd "$DEST_DIR" && tar -xf - )
fi

chmod +x "$DEST_DIR/fftheme.sh" "$DEST_DIR/launch.sh" "$DEST_DIR/logo_toggle.sh"

MARKER="fastfetch-theme"
START="# >>> ${MARKER} >>>"
END="# <<< ${MARKER} <<<"

add_block() {
    local file="$1"
    local body="$2"

    mkdir -p "$(dirname "$file")"
    touch "$file"

    # Replace an existing block to keep the installer idempotent.
    if grep -qF "$START" "$file"; then
        awk -v s="$START" -v e="$END" '
            $0 == s { skip = 1; next }
            $0 == e { skip = 0; next }
            !skip { print }
        ' "$file" > "${file}.fastfetch.tmp" && mv "${file}.fastfetch.tmp" "$file"
    fi

    {
        printf '\n%s\n' "$START"
        printf '%s\n' "$body"
        printf '%s\n' "$END"
    } >> "$file"
    echo "  ✓ $file"
}

FISH_RC="$CONFIG_HOME/fish/config.fish"
ZSH_RC="${ZDOTDIR:-$HOME}/.zshrc"
BASH_RC="$HOME/.bashrc"
NU_RC="$CONFIG_HOME/nushell/config.nu"

FISH_BLOCK=$(cat <<'EOF'
alias fastfetchTheme="$HOME/.config/fastfetch/fftheme.sh"
alias fft=fastfetchTheme
alias ff="$HOME/.config/fastfetch/launch.sh"
alias fastfetch='ff'
alias pin="$HOME/.config/fastfetch/logo_toggle.sh"
alias unpin="$HOME/.config/fastfetch/logo_toggle.sh"

if isatty stdout
    and test "$TERM" != dumb
    and test -z "$INTEGRATED_TERMINAL$ANTIGRAVITY_IDE$VSCODE_INJECTION$ZED_TERM"
    and test "$TERM_PROGRAM" != Zed
    and not set -q FASTFETCH_SHOWN
    "$HOME/.config/fastfetch/launch.sh"
    set -gx FASTFETCH_SHOWN 1
end
EOF
)

POSIX_BLOCK=$(cat <<'EOF'
alias fastfetchTheme="$HOME/.config/fastfetch/fftheme.sh"
alias fft=fastfetchTheme
alias ff="$HOME/.config/fastfetch/launch.sh"
alias fastfetch='ff'
alias pin="$HOME/.config/fastfetch/logo_toggle.sh"
alias unpin="$HOME/.config/fastfetch/logo_toggle.sh"

if [[ $- == *i* ]]; then
    if [[ -t 1 ]] \
        && [[ "${TERM:-}" != "dumb" ]] \
        && [[ -z "${INTEGRATED_TERMINAL:-}${ANTIGRAVITY_IDE:-}${VSCODE_INJECTION:-}${ZED_TERM:-}" ]] \
        && [[ "${TERM_PROGRAM:-}" != "Zed" ]] \
        && [[ -z "${FASTFETCH_SHOWN:-}" ]]; then
        "$HOME/.config/fastfetch/launch.sh"
        export FASTFETCH_SHOWN=1
    fi
fi
EOF
)

NU_BLOCK=$(cat <<'EOF'
def --env ff [] {
    ^($env.HOME | path join ".config/fastfetch/launch.sh")
}
def --env fastfetchTheme [...args] {
    ^($env.HOME | path join ".config/fastfetch/fftheme.sh") ...$args
}
def --env pin [...args] {
    ^($env.HOME | path join ".config/fastfetch/logo_toggle.sh") ...$args
}
def --env unpin [...args] {
    ^($env.HOME | path join ".config/fastfetch/logo_toggle.sh") ...$args
}
alias fastfetch = ff
alias fft = fastfetchTheme
alias fastfetchthemes = fft

if $nu.is-interactive and (($env.TERM? | default "") != "dumb") and ((($env.INTEGRATED_TERMINAL? | default "") + ($env.ANTIGRAVITY_IDE? | default "") + ($env.VSCODE_INJECTION? | default "") + ($env.ZED_TERM? | default "")) == "") and (($env.TERM_PROGRAM? | default "") != "Zed") and (($env.FASTFETCH_SHOWN? | default "") == "") {
    ff
    $env.FASTFETCH_SHOWN = "1"
}
EOF
)

echo "→ Configuration des shells"

if [ -f "$FISH_RC" ] || command -v fish >/dev/null 2>&1; then
    add_block "$FISH_RC" "$FISH_BLOCK"
fi

if [ -f "$ZSH_RC" ] || command -v zsh >/dev/null 2>&1; then
    add_block "$ZSH_RC" "$POSIX_BLOCK"
fi

if [ -f "$BASH_RC" ] || command -v bash >/dev/null 2>&1; then
    add_block "$BASH_RC" "$POSIX_BLOCK"
fi

if [ -f "$NU_RC" ] || command -v nu >/dev/null 2>&1; then
    add_block "$NU_RC" "$NU_BLOCK"
fi

echo "✓ Installation terminée. Ouvre un nouveau terminal ou relance ton shell."
