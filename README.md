# dotfiles

How I like things configured.

## Install

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/codysmithd/dotfiles/main/install.sh)"
```

_(Requires `git`, `zsh`, and `curl`.)_

## Local config

Put machine-specific files in `~/.config/zsh/conf.d/*.zsh` (respects `XDG_CONFIG_HOME`) or `~/.zshrc.local`. Both load after `zsh/*.zsh`.

## Updating

Interactive shells check for updates quietly in the background at most once every 15 minutes (only pulling when clean and on `main`). Run `~/.dotfiles/install.sh` to update manually.
