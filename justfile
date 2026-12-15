install:
	bash install.sh

stow:
	# pre-create ~/.claude so stow links only .claude/mods instead of folding the whole dir into a symlink
	mkdir -p ~/.claude
	# same for systemd user units, so stow links individual unit files instead of folding ~/.config/systemd
	mkdir -p ~/.config/systemd/user
	stow -t ~ .

unstow:
	stow -D -t ~ .

restow:
	mkdir -p ~/.claude
	stow -R -t ~ .
