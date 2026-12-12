#!/bin/sh
# Bootstrap a new machine: Homebrew (macOS) -> chezmoi -> chezmoi init --apply.
#
#   curl -fsSL https://raw.githubusercontent.com/lewismorgan/dotfiles/main/install.sh | sh
#
# Safe to re-run. Set DOTFILES_REPO to use a different repo (default lewismorgan/dotfiles).
set -eu

REPO="${DOTFILES_REPO:-lewismorgan/dotfiles}"

say() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
die() { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }

have() { command -v "$1" >/dev/null 2>&1; }

brew_shellenv() {
  for b in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
    if [ -x "$b" ]; then eval "$("$b" shellenv)"; return 0; fi
  done
  return 1
}

OS="$(uname -s)"

if [ "$OS" = "Darwin" ]; then
  # Homebrew (also pulls in the Xcode command line tools)
  brew_shellenv || true
  if ! have brew; then
    say "Installing Homebrew"
    NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    brew_shellenv || die "Homebrew installed but brew not found"
  fi
  if ! have chezmoi; then
    say "Installing chezmoi"
    brew install chezmoi
  fi
else
  # Linux / WSL: the apply script installs Homebrew-free tools itself,
  # so only chezmoi is needed up front.
  brew_shellenv || true
  if ! have chezmoi; then
    say "Installing chezmoi to ~/.local/bin"
    sh -c "$(curl -fsLS get.chezmoi.io)" -- -b "$HOME/.local/bin"
    PATH="$HOME/.local/bin:$PATH"
  fi
fi

if [ -d "$(chezmoi source-path 2>/dev/null || echo /nonexistent)/.git" ]; then
  say "chezmoi already initialised; applying"
  chezmoi apply
else
  say "Running chezmoi init --apply $REPO"
  chezmoi init --apply "$REPO"
fi

say "Done. Open a new shell."
