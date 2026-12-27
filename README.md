## Mercer

A personal "Empathy box" for my machine. It's a provisioning protocol to sync my packages and reality. Why the name *Mercer*, because i like the book *Do Androis Dream of Electric Sheep?*.

## The collectives (`packages/`)

Mercer sources its applicants from `packages/`:

### `pacman.conf`

Bash arrays: `SYSTEM_PKGS`, `DEV_PKGS`, `HYPR_PKGS`, `LANG_PKGS`. Packages are installed with pacman; anything not in the official repositories is sent through the AUR with `yay`.

### `flatpak.conf`

One flatpak app per line, pasted straight from flathub's install instructions (`flatpak install flathub com.brave.Browser`). Plain app names (`brave`) and full flatpak IDs also work.

### `curl.conf`

`CURL_APPS` — `name::url` pairs downloaded to `~/.local/bin` and marked executable. Keep it empty and add an entry when a tool only ships as a binary URL.

## What the protocol does

1. Updates the system and installs the pacman collectives (AUR fallback through `yay`).
2. Ascends the flatpak applicants to the off-world colonies.
3. Retrieves curl artifacts into `~/.local/bin`.
4. Clones or pulls `jesusjsg/dotfiles` into `~/dotfiles` and stows `wallpapers`, `kitty`, `zsh`, `hypr` and `tmux`.
5. Installs oh-my-zsh with `--unattended --keep-zshrc` — the stowed zshrc is already the omz config and is never replaced.
6. Sets zsh as the default shell (idempotent).
7. Clones tpm (Tmux Plugin Manager) into `~/.tmux/plugins/tpm`. Press `prefix + I` inside tmux to install the plugins it finds in your config.
