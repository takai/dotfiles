# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Is

Dotfiles and development environment for macOS (Apple Silicon) and Debian-based Linux, managed with mise. The repository is itself the global mise configuration: `mise bootstrap --adopt takai/dotfiles` clones it to `~/.config/mise`. It is public, so never commit identities, signing keys, or credentials.

## Key Commands

```sh
mise bootstrap --dry-run         # Preview everything
mise bootstrap                   # Install packages, link dotfiles, install tools
mise bootstrap --update          # Pull the repository first
mise dot status                  # Show the state of managed dotfiles
mise dot apply --dry-run         # Preview dotfile changes
mise bootstrap packages status   # Show the state of system packages
```

These act on the live machine. To test a change, copy the repository to a scratch Git repository and adopt that with `HOME` set to an empty directory. Run from a directory outside the real home, or mise also reads the live `~/.config/mise`. Pass `--skip packages` on macOS, because Homebrew packages are machine-wide; test packages in a Debian container.

## Architecture

**mise** (`config.toml`, `conf.d/`): `config.toml` holds settings only; `conf.d/` is split into `tools.toml`, `env.toml`, `packages.toml`, and `dotfiles.toml`. `settings.write_targets` sends `mise use -g` and similar commands to the matching file.

**Tools vs. packages**: Command-line tools go in `conf.d/tools.toml`, by registry name where one exists. `conf.d/packages.toml` is for system packages and native libraries. Never declare a tool in both. Give `brew:` entries `os = "macos"`, because mise also installs Homebrew formulae on Linux. `brew:openssl@4` is there because the prebuilt macOS sheldon links against it.

**Dotfiles** (`home/`, `conf.d/dotfiles.toml`): Files keep their real names and paths. Sources are relative to `conf.d/`, hence `../home/...`. Everything is symlinked. Link individual files, or use `symlink-each`, where the target directory also holds files the repository does not own (`~/.emacs.d`, `~/.config/git-ai-commit`, `~/.config/zsh`).

**Shell (zsh)**: `home/.zshrc` activates mise, then sources sheldon; the order matters because mise provides sheldon. It appends `~/.local/bin` to `PATH` so that mise is found there. All other config is modular under `home/.config/zsh/`:
- `settings/` — config, history, path, platform (OS-specific aliases via `$OSTYPE`), key bindings, prompt
- `functions/` — ghq repo navigation (`repo.zsh`), Claude plans browser (`plans.zsh`)
- `completions/` — pre-generated completions for mairu, mise, sheldon

**Sheldon** (`home/.config/sheldon/plugins.toml`): Zsh plugin manager with deferred loading. Loads community plugins and the local directories above. Do not activate mise here.

**Git** (`home/.gitconfig`): Shared settings only. Includes `~/.gitconfig.local` last for identity and signing. Uses `merge.ff = only` and `push.default = current`.

**Emacs** (`home/.emacs.d/init.el`): Uses MELPA Stable, configures ddskk (Japanese input) and platform-specific fonts. `~/.emacs.d` is kept at mode 0700.

## Machine-Specific Files

Not in the repository: `~/.gitconfig.local`, `~/.zsh-local`, and `*.local.toml` in `~/.config/mise`.
