# dotfiles

Managed with [chezmoi](https://www.chezmoi.io). This repo is the chezmoi source directory; edit here, never in `~`.

## New machine
- macOS: `brew install chezmoi`
- Linux/WSL: `sh -c "$(curl -fsLS get.chezmoi.io)"`

Then `chezmoi init --apply <github-user>/dotfiles` (or, for a local clone, `chezmoi init --source ~/dev/dotfiles --apply`).

## Daily workflow
- `chezmoi edit --apply ~/.zshrc` edit a managed file and apply it
- `chezmoi diff --no-pager` preview what `apply` would change
- `chezmoi apply` write the repo state into `~`
- `chezmoi re-add` pull edits made directly in `~` back into the repo (templates are not re-added)

## Layout
- `.chezmoi.toml.tmpl` template data: `isMac`, `isWSL`, `isLinux`
- `dot_config/shell/private_common.sh.tmpl` shared PATH, aliases and env for zsh and bash (POSIX)
- `dot_zshrc.tmpl`, `dot_bashrc` shell-specific parts only
- `dot_gitconfig.tmpl`, `private_dot_ssh/private_config.tmpl` per-OS signing, credential and agent paths

## Secrets
Never committed. Use `onepasswordRead` in templates (needs the `op` CLI signed in).
`VERCEL_AUTOMATION_BYPASS_SECRET` comes from 1Password item `op://Personal/Vercel automation bypass/credential`; the rendered `~/.config/shell/common.sh` is mode 0600.
Not managed: `~/.config/gh/hosts.yml`, ssh keys, `known_hosts`, shell history.
