# dotfiles

Dotfiles and development environment for macOS (Apple Silicon) and Debian-based Linux, managed with mise.

## Directory Structure

- `config.toml` – mise settings only.
- `conf.d/` – tools, environment variables, system packages, and dotfile links.
- `home/` – the dotfiles, laid out as in `$HOME`.

## Documentation

- @README.md – User guide

## Commands

- `mise bootstrap --dry-run` – preview everything.
- `mise bootstrap` – install packages, link dotfiles, and install tools.
- `mise dot status` – show the state of managed dotfiles.
- `mise bootstrap packages status` – show the state of system packages.

## Development Guidelines

- This repository is public. Never commit identities, signing keys, or credentials.
- `mise bootstrap` and `mise dot apply` act on the live machine. To test a change, copy the repository to a scratch directory, commit the change there, and run `mise bootstrap --adopt <scratch-path>`:
  - Set `HOME` to an empty directory and run from outside the real home, or mise also reads the live `~/.config/mise`.
  - Pass `--skip packages` on macOS, because Homebrew packages are machine-wide. Test packages in a Debian container.
- Link individual files, or use `symlink-each`, where the target directory also holds files this repository does not own.
- Use `git ai-commit` to create commits.
  - Always include a short, clear summary in English using the `--context` option.
