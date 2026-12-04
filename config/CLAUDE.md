# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

This is the global mise config for one macOS machine (`~/.config/mise`). It declares the whole machine setup: tools, Homebrew packages, dotfiles, git settings, SSH config and the login shell. `mise bootstrap` applies it. There is no build or test suite. It is not a git repo; the `mise-history` service tracks changes instead (see below).

## Layout

- `config.toml`: global settings (`experimental = true`), XDG env vars, macOS bootstrap, and the `mise-history` service.
- `conf.d/<module>/mise.toml`: one file per topic (`git`, `shell`, `ssh`, `go`, `node`, ...). mise merges all of them. Some are empty placeholders.
- `conf.d/packages/mise.toml`: the default home for `[tools]` and generic `[bootstrap.packages]` (brew formulae and casks). Topic-specific packages can live in their module instead (`shell` and `git` do this).
- `config.local.toml`: machine-local config. Keep it out of history.

## Commands

```sh
mise bootstrap --dry-run                  # preview everything, prints hooks instead of running them
mise bootstrap --only packages            # apply one part (see `mise bootstrap --help` for part names)
mise bootstrap plan / status              # resource-level diff / current state
mise bootstrap packages status            # what differs from [bootstrap.packages]
mise bootstrap packages brew tap --dry-run -p conf.d/<mod>/mise.toml <owner/repo> <url>
mise dot paths                            # files tracked by mise history
```

Run `--dry-run` before applying.

## Conventions and gotchas

- Packages: `"brew:<formula>" = "latest"` or `"brew-cask:<cask>" = ...`. Use `{ adopt = true }` for apps that were already installed by hand.
- mise auto-resolves third-party taps at `github.com/<owner>/homebrew-<repo>`. A tap that lives at another URL needs `[bootstrap.brew.taps]."owner/repo" = "<url>"`.
- mise resolves `brew:` tap formulae over GitHub (using `[bootstrap.brew.taps]` or the `homebrew-<repo>` guess) and evaluates them in its own Ruby sandbox. It does this even when the tap is already tapped locally. Some formulae break in that sandbox: `voidzero-dev/vite-plus/vp` fails on `.presence` (mise 2026.12.2). Those must be installed by a hook that calls `brew` directly.
- Hooks run on every bootstrap, so guard them (`brew list --formula X >/dev/null 2>&1 || ...`). The same hook name in several `conf.d` files adds to the list instead of replacing it, so each module can own its own `post-packages` hook.
- Completions that a tool does not ship go to `~/.local/share/fish/vendor_completions.d/`. Generate them from a `postinstall` (mise tools) or a `post-packages` hook (brew). The login shell is fish.
- Dotfiles outside this directory are listed under `[dotfiles]` with `mode = "track"` in the module that owns them.
- Git identity and signing live in `[bootstrap.settings.git]` (`conf.d/git`). Signing goes through 1Password `op-ssh-sign`, with per-forge identity switched by `includeIf`.
