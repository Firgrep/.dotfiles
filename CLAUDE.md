# Dotfiles repo notes

## Multiple machines

These dotfiles are stowed on more than one machine, and not every machine has the same
software (e.g. one has GNOME + Forge, another may not). Anything added here must be safe
on a machine that lacks the thing it configures:

- Guard machine-specific systemd units with `ConditionPathExists=` (or similar) so they
  skip themselves silently instead of failing in a restart loop.
- Don't auto-enable services or assume tools exist in scripts. Check first, or fail quietly.
- Don't hardcode machine-specific values (hostnames, monitor names, device IDs) in shared config.
- Say explicitly when a change is machine-specific, and what happens on the other machines.

## Stow

- Linked with `just stow` (`stow -t ~ .`). Files ignored by stow are listed in `.stow-local-ignore`
  (`*.md`, `docs`, `internal`, `assets`, `justfile`, ...).
- If a target directory doesn't exist in `~`, stow symlinks the whole directory into this repo
  ("folding"). For directories other tools also write into (`~/.claude`, `~/.config/systemd/user`),
  pre-create them in the `stow` recipe in `justfile`. Do the same for any new such directory.

## Docs

Write-ups of issues and fixes go in `docs/troubleshooting/` (stow-ignored). Add one when
a non-obvious machine problem has been solved, so it can be found again.
