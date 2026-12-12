# dotfiles

My shell, git, ssh and editor config, managed with [chezmoi](https://www.chezmoi.io).
Primary target is macOS; WSL and Linux are supported through templates.

## Set up a new machine

```sh
# macOS
brew install chezmoi
# Linux / WSL
sh -c "$(curl -fsLS get.chezmoi.io)"

chezmoi init --apply lewismorgan/dotfiles
```

Applying reads one secret from 1Password, so the `op` CLI must be signed in first.
Without `op`, the apply still works and just skips that secret.

## What's managed

| Config | Source |
| --- | --- |
| zsh | `dot_zshrc.tmpl`, `dot_zprofile.tmpl`, `dot_zshenv` |
| bash | `dot_bashrc` |
| Shared shell (PATH, aliases, env) | `dot_config/shell/private_common.sh.tmpl` |
| git | `dot_gitconfig.tmpl` |
| ssh | `private_dot_ssh/private_config.tmpl` |
| Neovim (NvChad) | `dot_config/nvim/` |
| Prompt (oh-my-posh) | `dot_config/oh-my-posh/` |
| gh | `dot_config/gh/` |
| Node (fnm + pnpm) | `.chezmoidata/packages.yaml`, `.chezmoiscripts/run_onchange_before_install-node.sh.tmpl` |
| dircolors (trapd00r/LS_COLORS, downloaded on apply) | `.chezmoiexternal.toml` |
| iTerm2 (macOS only) | `dot_config/iterm2/`, `.chezmoiscripts/run_once_after_iterm2-prefs.sh.tmpl` |

Files ending in `.tmpl` branch on `isMac`, `isWSL` and `isLinux`, defined in `.chezmoi.toml.tmpl`.

## Daily use

Edit files in this repo, not in `~`.

```sh
chezmoi edit --apply ~/.zshrc   # edit a managed file and apply it
chezmoi diff --no-pager         # preview what apply would change
chezmoi apply                   # write the repo state into ~
chezmoi re-add                  # pull edits made directly in ~ back here (not for templates)
```

## iTerm2

On macOS, a one-time script points iTerm2 at `~/.config/iterm2` and tells it to load its prefs from there.
Quit iTerm2 before the first `chezmoi apply`. In iTerm2 > Settings > General > Settings, set
"Save changes" to Automatically, then run `chezmoi re-add` after changing prefs to capture them in this repo.
Applying without re-adding overwrites prefs changed in iTerm2, so check `chezmoi diff --no-pager` first.

## Secrets

Nothing secret is committed. Templates fetch values from 1Password at apply time with `onepasswordRead`.
Never managed: `~/.config/gh/hosts.yml`, ssh keys, `known_hosts`, shell history.

## Not yet done

- Package installs beyond Node (Homebrew, apt); the Node script and `.chezmoidata/packages.yaml` are the pattern to extend
- Linux/WSL path of the Node install script is untested
- WSL end-to-end test (git signing, credential helper, ssh agent)
