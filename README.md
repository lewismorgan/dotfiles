# dotfiles

My shell, git, ssh and editor config, managed with [chezmoi](https://www.chezmoi.io).
Primary target is macOS; WSL and Linux are supported through templates.

## Set up a new machine

```sh
curl -fsSL https://raw.githubusercontent.com/lewismorgan/dotfiles/main/install.sh | sh
```

`install.sh` installs Homebrew (macOS), then chezmoi, then runs `chezmoi init --apply lewismorgan/dotfiles`.
It is safe to re-run. To do it by hand instead: install chezmoi, then `chezmoi init --apply lewismorgan/dotfiles`.

On macOS, the shell reads secrets from the login Keychain (see [Secrets](#secrets)).
On Linux and WSL, applying reads one secret from 1Password, so the `op` CLI must be signed in first.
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
| Packages (Homebrew formulae, casks, fonts) | `.chezmoidata/packages.yaml`, `.chezmoiscripts/run_onchange_before_10-packages.sh.tmpl` |
| Node (fnm LTS + pnpm) | `.chezmoiscripts/run_onchange_before_20-node.sh.tmpl` |
| dircolors (trapd00r/LS_COLORS, downloaded on apply) | `.chezmoiexternal.toml` |
| iTerm2 (macOS only) | `dot_config/iterm2/`, `.chezmoiscripts/run_once_after_iterm2-prefs.sh.tmpl` |
| Claude Code (`~/.claude`): global CLAUDE.md, skills (`/pr`, `/review-comments`, `/merge-cleanup`), initial settings, plugins | `dot_claude/`, `.chezmoidata/claude.yaml` |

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
Quit iTerm2 before the first `chezmoi apply`.

The plist there is only a starting point for new machines: `dot_config/iterm2/create_com.googlecode.iterm2.plist`
is written when the file doesn't exist, and chezmoi never changes it after that. To refresh the baseline, copy
`~/.config/iterm2/com.googlecode.iterm2.plist` over that file and check the diff before committing, because
iTerm2 can also write local-only data there, such as Dynamic Profiles.

## Claude Code

`dot_claude/` installs a global `CLAUDE.md` and three skills into `~/.claude`. chezmoi only adds files there and never prunes, because Claude Code keeps its own state in that folder.

`~/.claude/settings.json` is only a starting point for new machines. `dot_claude/create_settings.json.tmpl` (model, theme, `permissions`, plugins disabled) is written when the file doesn't exist, and chezmoi never changes it after that. If Claude Code has already created the file, it is left as it is.

The plugins in `.chezmoidata/claude.yaml` are installed at user scope and disabled when first installed; enable what a project needs in that project's settings.

## Secrets

Nothing secret is committed. On macOS, `common.sh` reads tokens from the login Keychain when the shell starts.
Add each one once per machine (the command prompts for the value):

```sh
security add-generic-password -U -a "$USER" -s github-mcp-token -w
security add-generic-password -U -a "$USER" -s vercel-automation-bypass -w
```

On Linux and WSL, the GitHub token comes from `gh`, and the Vercel secret is read from 1Password at apply time.
Never managed: `~/.config/gh/hosts.yml`, ssh keys, `known_hosts`, shell history.

### VS Code Agents window (macOS)

This lets the Claude agent in VS Code's Agents window use a Claude subscription, while terminals keep the normal `claude login`
(see [anthropics/claude-code#104837](https://github.com/anthropics/claude-code/issues/104837)).
`.zshrc` exports the token only while VS Code reads the shell environment.

1. In a terminal outside VS Code, run `claude setup-token` and copy the token. It lasts one year.
2. Save it, pasting at the prompt: `security add-generic-password -U -a "$USER" -s vscode-claude-oauth -w`
3. In VS Code's user `settings.json` (not managed here), keep the token out of its terminals:
   ```json
   "terminal.integrated.env.osx": { "CLAUDE_CODE_OAUTH_TOKEN": null }
   ```
4. Quit VS Code and reopen it from the Dock or Spotlight, not with `code`.
5. In the Agents window, start a session with the **Claude** agent and send a message. The first one downloads the Claude SDK; reopen VS Code if the models don't appear.

The model names without version numbers (Opus, Sonnet, ...) use the subscription; the versioned ones use Copilot.

## Not yet done

- Linux/WSL: the package and Node scripts are untested there (packages are skipped without Homebrew; apt is not covered)
- WSL end-to-end test (git signing, credential helper, ssh agent)
