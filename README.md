# dotfiles

Development environment for macOS (Apple Silicon) and Debian-based Linux,
managed with [mise](https://mise.jdx.dev). This repository is the global mise
configuration: it is cloned to `~/.config/mise`, and `mise bootstrap` installs
the system packages, links the dotfiles, and installs the tools it declares.

```text
config.toml          mise settings
conf.d/tools.toml    command-line tools and languages
conf.d/env.toml      environment variables
conf.d/packages.toml system packages (apt, Homebrew)
conf.d/dotfiles.toml which files in home/ are linked where
home/                the dotfiles, laid out as in $HOME
```

## Prerequisites

- **macOS**: Xcode Command Line Tools (`xcode-select --install`). Homebrew
  itself is not required; mise installs the formulae.
- **Debian-based Linux**: `sudo`, `curl`, `ca-certificates`, and `git`.
- **mise**: `curl https://mise.run | sh` installs it to `~/.local/bin`. Use a
  current release; this setup was tested with 2026.12.22.
- **GitHub access**: `yt-transcript` is in a private repository, so Git needs
  credentials for it (for example `gh auth login && gh auth setup-git`).
  Without them that tool fails and bootstrap exits with an error. To leave it
  out, prefix the command with
  `MISE_DISABLE_TOOLS=go:github.com/takai/yt-transcript/cmd/yt-transcript`.

## Set up a new machine

If the machine already has a mise configuration or dotfiles, follow
[Migrate from chezmoi](#migrate-from-chezmoi) instead.

```sh
~/.local/bin/mise bootstrap --adopt takai/dotfiles
```

Then [configure Git](#machine-specific-git-settings) and start a new zsh. On
Linux, make zsh the login shell if it is not already:

```sh
chsh -s "$(command -v zsh)"
```

Bootstrap never overwrites a regular file with a link. If one is in the way, it
stops after installing system packages and lists the conflicting files.

## Update

```sh
mise bootstrap --update            # pull this repository and apply it
mise bootstrap --update --upgrade  # also upgrade installed tools and packages
```

Add `--dry-run` to preview. Running `mise bootstrap` again is safe: anything
already in place is left alone.

## Migrate from chezmoi

Do not run `chezmoi apply` or `chezmoi update` once the chezmoi source directory
has this layout: chezmoi would copy the repository's own files, such as
`config.toml` and `home/`, into your home directory.

1. Save the Git settings chezmoi generated, before `~/.gitconfig` is replaced.
   Look them up with the commands below, then write them to `~/.gitconfig.local`
   as shown in [Machine-specific Git settings](#machine-specific-git-settings).

   ```sh
   git config --global --get-regexp '^(user|gpg|commit\.gpgsign)'
   ```

2. Back up the current files and move the existing mise configuration aside.
   mise refuses to adopt into a directory that is not a checkout of this
   repository.

   ```sh
   backup=~/dotfiles-backup-$(date +%Y%m%d)
   mkdir "$backup"
   cp -a ~/.zshrc ~/.gitconfig ~/.gitignore ~/.emacs.d/init.el \
     ~/.config/zsh ~/.config/sheldon ~/.config/git-ai-commit "$backup"
   mv ~/.config/mise "$backup/mise"
   ```

   Compare the backup with this repository. Local edits that should be shared
   belong in a commit here; machine-specific ones go in `~/.zsh-local`,
   `~/.gitconfig.local`, or `~/.config/mise/config.local.toml`.

3. Adopt the repository, replacing the files chezmoi wrote:

   ```sh
   mise bootstrap --adopt takai/dotfiles --force-dotfiles
   ```

   Every regular file that a link replaces is also moved to
   `~/.local/state/mise/dotfiles-backups/`. Files this repository does not
   manage stay where they are.

4. Open a new shell and check it, along with `mise dot status` and
   `git config user.email`. Then remove what is no longer used: the
   `~/.config/zsh/completions/_chezmoi` completion, the Homebrew copies of
   `sheldon`, `bat`, and `chezmoi` (now replaced by mise), and finally
   `~/.local/share/chezmoi` and `~/.config/chezmoi`. Check the source directory
   for unpushed commits first.

To go back, remove the links and restore the files from the backup.

## Make changes

Edit the checkout in `~/.config/mise`, run `mise bootstrap`, then commit and
push from there.

### Tools

```sh
mise use -g ripgrep            # add to conf.d/tools.toml and install
mise upgrade                   # upgrade within the declared versions
```

`mise registry` lists the available names. Install a tool either here or as a
system package, not both.

### System packages

Add libraries and packages the system must provide to `conf.d/packages.toml`,
with an `apt:` entry for Linux and a `brew:` entry with `os = "macos"` for
macOS:

```toml
"apt:libpq-dev" = "latest"
"brew:libpq" = { os = "macos" }
```

```sh
mise bootstrap packages apply    # install missing packages
mise bootstrap packages upgrade  # upgrade installed ones
```

### Dotfiles

Dotfiles are symbolic links, so an edit to a managed file takes effect at once
and shows up in `git status` here. To add one, put the file under `home/` at
the same path it has in `$HOME` and declare it in `conf.d/dotfiles.toml`:

```toml
"~/.inputrc" = { source = "../home/.inputrc", mode = "symlink" }
```

```sh
mise dot apply --dry-run
mise dot apply
```

New files under `home/.config/zsh/` need no entry; run `mise dot apply` to link
them. zsh loads every `*.zsh` file in `settings/` and `functions/`.

### zsh plugins

Edit `home/.config/sheldon/plugins.toml` and start a new shell. Sheldon installs
new plugins as the shell starts. To update the installed ones:

```sh
sheldon lock --update
```

mise is activated in `.zshrc`, before Sheldon, because mise provides Sheldon.
Do not activate it again in the plugin configuration.

## Machine-specific Git settings

`~/.gitconfig` includes `~/.gitconfig.local` last, so anything there takes
precedence. Create it on each machine; it is not part of this repository:

```ini
[user]
  name = Your Name
  email = you@example.com
```

To sign commits with an SSH key, add:

```ini
[user]
  signingkey = ~/.ssh/id_ed25519.pub
[commit]
  gpgsign = true
[gpg]
  format = ssh
[gpg "ssh"]
  allowedSignersFile = ~/.config/git/allowed_signers
```

Other machine-specific settings go in `~/.zsh-local` (zsh) and
`~/.config/mise/config.local.toml` (mise). Never commit credentials.
