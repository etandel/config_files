##1) About
These are my configuration files for different programs.

##2) Files
 * home - files and config directories that go into $HOME
 * etc  - files and dirs on /etc
 * pkg  - metapackages that pull in the system packages these configs need
 * machines/<hostname> - the same layout again, for files that apply to one
   machine only (disk UUIDs, PCI bus addresses, kernel hooks). See
   machines/README.md; never copy these onto another box unread.

##3) After install
 * Neovim deps: `cd pkg/nvim-config-deps && makepkg -si` (metapackage; LSP servers are optdepends).
 * zram + earlyoom: `cd pkg/memory-protection-deps && makepkg -si`, then copy the configs (steps in its PKGBUILD).
 * i3 desktop and utilities: `cd pkg/desktop-deps && makepkg -si` (oh-my-zsh is not packaged; install it separately).
 * GPU stack, freyja only (Intel display + NVIDIA MX230 PRIME offload):
   `cd machines/freyja/pkg/gpu-deps && makepkg -si`; the nvidia-580xx-* packages come from the AUR, so install
   them first or use `makepkg -di` (see the PKGBUILD header).
 * Neovim installs its plugins on first start (`nvim --headless +qa`). Per-project LSP settings go in the untracked
   `~/.config/nvim/lua/project_lsp_settings.lua` (see the `.example` file next to it).
 * Machine-local zsh settings go in the untracked `~/.zshrc.local`.
 * After copying the docker slice: `sudo systemctl daemon-reload && sudo systemctl restart docker`.
 * `sudo systemctl enable --now earlyoom`.

##4) Author
Elias Tandel Barrionovo \<elias 'dot' tandel 'at' gmail 'dot' com\>
