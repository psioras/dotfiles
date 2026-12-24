# History
HISTFILE="$HOME/.zsh_history"
HISTSIZE=120000   # a bit above SAVEHIST, so duplicates are dropped first
SAVEHIST=100000
setopt extended_history
setopt hist_expire_dups_first
setopt hist_ignore_dups
setopt hist_ignore_space
setopt hist_verify
setopt share_history

# Line editing: text-editor style keys (without this, zsh picks vi mode because EDITOR=nvim)
bindkey -e
WORDCHARS=${WORDCHARS//[\/.=-]/}   # deleting a word stops at / . = -  (paths, flags)
bindkey '^H'      backward-kill-word  # Ctrl+Backspace: delete word left
bindkey '^[[3;5~' kill-word           # Ctrl+Delete:    delete word right
bindkey '^[[1;5D' backward-word       # Ctrl+Left:      jump word left
bindkey '^[[1;5C' forward-word        # Ctrl+Right:     jump word right
# Already standard in this mode: Alt+Backspace (delete word), Ctrl+U (clear the line),
# Ctrl+A / Ctrl+E (start / end of line), Ctrl+K (delete to end of line)

# Native Zsh completion
autoload -Uz compinit
compinit
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' rehash true

# Inline history suggestions
# (Debian/Fedora and Arch keep zsh plugins in different folders)
for f in /usr/share{,/zsh/plugins}/zsh-autosuggestions/zsh-autosuggestions.zsh; do
  [[ -r $f ]] && source $f && break
done

# fzf: Ctrl-T files, Ctrl-R history, Alt-C directories
[[ -r "$HOME/.config/zsh/fzf.sh" ]] &&
  source "$HOME/.config/zsh/fzf.sh"

# Up/Down search history using the text already typed.
autoload -U up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey "^[[A" up-line-or-beginning-search
bindkey "^[[B" down-line-or-beginning-search
[[ -n "${terminfo[kcuu1]}" ]] &&
  bindkey "${terminfo[kcuu1]}" up-line-or-beginning-search
[[ -n "${terminfo[kcud1]}" ]] &&
  bindkey "${terminfo[kcud1]}" down-line-or-beginning-search

# Smarter directory navigation: z and zi (pick from a list)
# cd uses zoxide too: real paths work as always, otherwise it jumps to the best match
# (cd argo -> ~/projects/.../argocd-deployments). To undo, delete the cd() block.
if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init zsh)"
    cd() {
        # plain cd outside interactive shells (scripts, AI tools)
        if [[ -o interactive ]] && (( $+functions[__zoxide_z] )); then
            __zoxide_z "$@"
        else
            builtin cd "$@"
        fi
    }
    (( $+functions[__zoxide_z_complete] )) && compdef __zoxide_z_complete cd
fi

# ================================ ALIASES ================================
# Navigation
alias b='cd ..'
alias proj='cd ~/projects'
alias t='tmux new-session -A -s dev'

# Better defaults
# (Debian calls bat and fd batcat and fdfind)
if (( $+commands[batcat] )); then alias cat='batcat -pp'
elif (( $+commands[bat] )); then alias cat='bat -pp'; fi
(( $+commands[fdfind] )) && alias fd='fdfind'
alias vim='nvim'
export BAT_THEME='gruvbox-dark'

# Git
alias dotfiles='~/.config/dotfiles.sh'   # commit + push my configs: dotfiles ["message"]
alias gs='git status'   # hides ghostscript's gs; use `command gs` for that

# Listing (eza)
if (( $+commands[eza] )); then
    alias ls='eza'
    alias l='eza'
    alias ll='eza -lah --git --icons'
    alias la='eza -a'
    alias lt='eza --tree'
else
    alias ls='ls --color=auto' l='ls' ll='ls -lah' la='ls -A'
fi

# Kubernetes
alias k='kubectl'
alias kga='kubectl get -A'   # all namespaces: kga pods
alias k9s='k9s -A'           # start in all namespaces

# k3s
alias k3s-on='sudo systemctl start k3s'
alias k3s-off='sudo systemctl stop k3s'
alias k3s-status='sudo systemctl status k3s --no-pager'
# ============================ END OF ALIASES =============================

# =============================== FUNCTIONS ===============================
nv() {
    local dir="$PWD"
    local windir

    if [ -n "${WSL_DISTRO_NAME:-}" ] || grep -qi microsoft /proc/sys/kernel/osrelease 2>/dev/null; then
        if ! command -v neovide.exe >/dev/null 2>&1; then
            print -u2 "nv: neovide.exe was not found in PATH"
            return 127
        fi
        windir="$(wslpath -w "$dir")"
        [ "$1" = "." ] && shift
        (cd /mnt/c && cmd.exe /c start "" neovide.exe --chdir "$windir" "$@") >/dev/null 2>&1 & disown
    else
        [ "$1" = "." ] && shift
        if command -v neovide >/dev/null 2>&1; then
            neovide "$@" >/dev/null 2>&1 & disown
        else
            nvim "$@"
        fi
    fi
}

# Edit remote files in local nvim over scp (netrw + vinegar): vssh host[:path]
#   vssh work-vm              remote home directory
#   vssh work-vm:app/         ~/app/ on the host
#   vssh work-vm:/etc/nginx/  absolute path
# End directories with / so netrw lists them instead of opening them as a file.
vssh() {
    if [ -z "$1" ]; then
        print -u2 "usage: vssh host[:path]"
        return 1
    fi
    local host="${1%%:*}" rpath=""
    [[ "$1" == *:* ]] && rpath="${1#*:}"
    # VSSH turns on ssh connection sharing for this nvim only (see Match exec in ~/.ssh/config).
    VSSH=1 nvim "scp://${host%/}/${rpath}"
}
(( $+functions[compdef] )) && compdef vssh=scp

# Fuzzy-find a remote file with fzf and open it in local nvim: vfind host [dir]
#   vfind work-vm             search the remote home directory
#   vfind work-vm /etc/nginx  search an absolute path (don't use ~, zsh expands it locally)
# .git, node_modules, .venv and __pycache__ contents are filtered out of the list.
vfind() {
    if [ -z "$1" ]; then
        print -u2 "usage: vfind host [dir]"
        return 1
    fi
    local -x VSSH=1   # one shared ssh connection for find, previews and nvim
    local host="$1" dir="${2:-.}" file
    file=$(ssh "$host" "find ${(q)dir} -type f -not -path '*/.git/*' -not -path '*/node_modules/*' -not -path '*/.venv/*' -not -path '*/__pycache__/*' 2>/dev/null" |
        fzf --prompt="$host> " --preview "ssh $host \"head -100 -- \$(printf %q {})\"") || return
    [[ "$file" != /* ]] && file="${file#./}"
    nvim "scp://$host/$file"
}
(( $+functions[compdef] )) && compdef vfind=ssh
# =========================== END OF FUNCTIONS ============================

export PATH="/opt/nvim-linux-x86_64/bin:$HOME/.opencode/bin:$HOME/.local/bin:$PATH"

#WSL-ONLY: Windows programs on PATH (added 2026-11-23)
# /etc/wsl.conf has appendWindowsPath=false: the full Windows PATH (18 folders on /mnt/c)
# made every shell start ~3x slower and slowed tab completion. Only what's used is added
# back here; if a .exe goes "command not found", add its folder to this list.
# Windows <-> WSL file drop: ~/WSL_Synced_Folder = C:\Users\siorasp\Documents\WSL_Synced_Folder
typeset -U path   # no duplicate entries when shells are nested (tmux, nvim :terminal)
[[ -d /mnt/c/Windows ]] && path+=(
    /mnt/c/Windows/System32                                              # cmd.exe, clip.exe
    /mnt/c/Windows/System32/WindowsPowerShell/v1.0                       # powershell.exe
    "/mnt/c/Program Files/Neovide"                                       # neovide.exe (nv)
    /mnt/c/Users/siorasp/AppData/Local/Programs/Zed/bin                  # zed
    "/mnt/c/Users/siorasp/AppData/Local/Programs/Microsoft VS Code/bin"  # code
)
export EDITOR=nvim
export KUBECONFIG="$HOME/.kube/config"

# Tab completion for kubectl (also as k) and helm. Generating it takes ~0.4s, so it's
# cached in ~/.cache/zsh and only made again when the program itself is updated.
for c in kubectl helm; do
  (( $+commands[$c] )) || continue
  f=~/.cache/zsh/$c-completion.zsh
  if [[ ! -s $f || $commands[$c] -nt $f ]]; then
    mkdir -p ~/.cache/zsh && $c completion zsh > $f 2>/dev/null
  fi
  source $f
done
unset c f

# Syntax highlighting should remain near the end of interactive setup.
for f in /usr/share{,/zsh/plugins}/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh; do
  [[ -r $f ]] && source $f && break
done

# Starship owns the prompt.
command -v starship >/dev/null 2>&1 && eval "$(starship init zsh)"

# This machine only (not in the repo): extra aliases, tokens, startup commands
[[ -r ~/.zshrc.local ]] && source ~/.zshrc.local

# ssh agent, shared by all terminals. No key is loaded here, so opening a terminal never asks for a
# passphrase. With "AddKeysToAgent yes" in ~/.ssh/config, each key asks once per boot, on first use.
command -v keychain >/dev/null && eval "$(keychain --eval --quiet)"
