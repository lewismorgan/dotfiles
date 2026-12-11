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
| gh, dircolors | `dot_config/gh/`, `dot_dircolors` |

Files ending in `.tmpl` branch on `isMac`, `isWSL` and `isLinux`, defined in `.chezmoi.toml.tmpl`.

## Daily use

Edit files in this repo, not in `~`.

```sh
chezmoi edit --apply ~/.zshrc   # edit a managed file and apply it
chezmoi diff --no-pager         # preview what apply would change
chezmoi apply                   # write the repo state into ~
chezmoi re-add                  # pull edits made directly in ~ back here (not for templates)
```

## Secrets

Nothing secret is committed. Templates fetch values from 1Password at apply time with `onepasswordRead`.
Never managed: `~/.config/gh/hosts.yml`, ssh keys, `known_hosts`, shell history.

## Not yet done

- Package installs (Homebrew, apt) as chezmoi run-once scripts
- WSL end-to-end test (git signing, credential helper, ssh agent)
