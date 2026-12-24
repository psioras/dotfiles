#!/bin/bash
# Installs everything my zsh, tmux, nvim, lazygit and git configs use.
# Debian 13+, Fedora or Arch, x86_64. Safe to run again.
set -e
[ "$(id -u)" = 0 ] && sudo= || sudo=sudo

common="zsh zsh-autosuggestions zsh-syntax-highlighting tmux git git-lfs git-delta
fzf bat eza zoxide ripgrep jq keychain wl-clipboard xclip tree unzip curl nodejs npm"

if command -v apt >/dev/null; then
  $sudo apt update
  $sudo apt install -y $common fd-find starship build-essential python3-venv default-jre-headless xz-utils procps
elif command -v dnf >/dev/null; then
  $sudo dnf install -y $common fd-find neovim lazygit k9s gcc make java-latest-openjdk-headless tar xz
elif command -v pacman >/dev/null; then
  $sudo pacman -Syu --needed --noconfirm $common fd starship neovim lazygit k9s base-devel python jre-openjdk-headless openssh
else
  echo "No apt, dnf or pacman found"; exit 1
fi

# --- Not packaged, or too old for these configs: latest release from GitHub ---
mkdir -p ~/.local/bin
gh=https://github.com
latest() { basename "$(curl -fsSLo /dev/null -w '%{url_effective}' "$gh/$1/releases/latest")"; }
# Download fully before unpacking, so a dropped connection leaves nothing half-installed
tmp=$(mktemp); trap 'rm -f "$tmp"' EXIT
get() { curl -fsSL -o "$tmp" "$1" && tar xzf "$tmp" -C ~/.local/bin "$2"; }   # url, file inside the archive

if command -v apt >/dev/null; then
  if [ ! -x /opt/nvim-linux-x86_64/bin/nvim ]; then        # .zshrc has this folder on PATH
    curl -fsSL -o "$tmp" $gh/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz
    $sudo tar xzf "$tmp" --no-same-owner -C /opt
  fi
  if ! command -v lazygit >/dev/null && [ ! -x ~/.local/bin/lazygit ]; then
    v=$(latest jesseduffield/lazygit)
    get "$gh/jesseduffield/lazygit/releases/download/$v/lazygit_${v#v}_linux_x86_64.tar.gz" lazygit
  fi
  [ -x ~/.local/bin/k9s ] || get $gh/derailed/k9s/releases/latest/download/k9s_Linux_amd64.tar.gz k9s
fi
if ! command -v starship >/dev/null && [ ! -x ~/.local/bin/starship ]; then   # Fedora
  get $gh/starship/starship/releases/latest/download/starship-x86_64-unknown-linux-gnu.tar.gz starship
fi

# Icons font (on WSL the font belongs to Windows Terminal, so skip it there)
fonts=~/.local/share/fonts/JetBrainsMonoNerd
if ! grep -qi microsoft /proc/version && [ ! -d "$fonts" ]; then
  curl -fsSL -o "$tmp" $gh/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz
  mkdir -p "$fonts"
  tar xJf "$tmp" -C "$fonts"
fi

# zsh looks for ~/.zshrc, so link it to the one in this repo (an existing one is kept as .old)
if [ ! -L ~/.zshrc ]; then
  [ -e ~/.zshrc ] && mv ~/.zshrc ~/.zshrc.old
  ln -s ~/.config/zsh/.zshrc ~/.zshrc
fi
# Claude Code: my instructions and status line. Linked even if Claude isn't installed yet,
# so they're ready when it is (existing files are kept as .old)
mkdir -p ~/.claude
for f in CLAUDE.md statusline-command.sh; do
  if [ ! -L ~/.claude/$f ]; then
    [ -e ~/.claude/$f ] && mv ~/.claude/$f ~/.claude/$f.old
    ln -s ~/.config/claude/$f ~/.claude/$f
  fi
done
[ -e ~/.gitconfig ] && echo "Note: ~/.gitconfig exists and overrides ~/.config/git/config"

echo
echo "Done. Make zsh your shell with: chsh -s \$(command -v zsh)"
echo "Then open nvim once and let it install its plugins."
