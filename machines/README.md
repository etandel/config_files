# Per-machine configuration

`etc/` and `home/` at the top level hold configuration that is the same on every
machine. Anything that only makes sense on one box lives here, under
`machines/<hostname>/`, mirroring the same layout (`etc/`, `home/`, `pkg/`).

Nothing in here should ever be copied onto a different machine without reading
it first: these files encode disk UUIDs, PCI bus addresses and kernel hooks.

## freyja

The current laptop: Comet Lake-U, Intel UHD + NVIDIA GeForce MX230 (GP108M,
Pascal) on PRIME offload, LUKS-on-LVM root.

 * `etc/fstab` — UUIDs of this machine's volumes.
 * `etc/mkinitcpio.conf` — the `encrypt` and `lvm2` hooks are what make the
   LUKS-on-LVM root bootable. Removing either one bricks the boot.
 * `etc/vconsole.conf` — `br-abnt` keymap, `latarcyrheb-sun16` console font
   (8x16 cell, 240x67 on this panel, full Latin-1 coverage). Applied by the
   `consolefont` hook, so `mkinitcpio -P` after any change.
 * `etc/X11/xorg.conf.d/00-keyboard.conf` — `br` layout, Menu key as Compose.
 * `etc/X11/xorg.conf.d/35-touchpad.conf` — tap-to-click, two-finger right click.
 * `pkg/gpu-deps/` — the graphics stack metapackage. Machine-specific because
   the `nvidia-580xx-*` branch is the last one supporting Pascal; see the
   PKGBUILD header.

There is deliberately **no** `xorg.conf` entry for the NVIDIA card: PRIME
offload needs none, and writing one breaks the Intel-driven display.

## echobravo1

A desktop from 2012, kept for reference only. Pre-systemd (`rc.conf`), the
`pacman.conf` still lists `[community]` and sets `SigLevel = Never`, and the
`mirrorlist` was generated in 2011. The `mkinitcpio.conf` uses the old string
`HOOKS=` syntax with `pata`/`scsi`/`sata` and has no `encrypt`, `lvm2` or
`block` — applying it to an encrypted machine produces an unbootable system.

`home/.bashrc` belongs to the same box: the user there was `echobravo`, so every
path in it (`/home/echobravo/Programming/...`, `YMSim`, `tecmake`, `ILuaJIT`) and
every `source` line is dead anywhere else. It also calls `wicd-curses` and
`virtualenvwrapper.sh`. freyja has its own nine-line stock `~/.bashrc`, untracked,
which is fine — zsh is the login shell.

## unnamed-laptop

X11 input and NVIDIA snippets from a laptop used roughly 2017-2022; its
hostname was never recorded in the repo. `20-nvidia.conf` pins
`BusID "PCI:8:0:0"`, which is that machine's bus address and nothing else's.
`40-libinput.conf` and `70-synaptics.conf` are unmodified distribution example
files and can probably just be deleted.
