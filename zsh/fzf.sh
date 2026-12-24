#!/usr/bin/env zsh

# Shell integration: Ctrl-T files, Ctrl-R history, Alt-C directories.
source <(fzf --zsh 2>/dev/null)

# Debian names the fd and bat executables fdfind and batcat, everyone else fd and bat.
(( $+commands[fdfind] )) && export FD_BIN=fdfind || export FD_BIN=fd
(( $+commands[batcat] )) && export BAT_BIN=batcat || export BAT_BIN=bat
export FZF_DEFAULT_COMMAND="$FD_BIN --hidden --follow --strip-cwd-prefix --exclude .git"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND="$FD_BIN --type=d --hidden --follow --strip-cwd-prefix --exclude .git"

_fzf_compgen_path() {
  $FD_BIN --hidden --follow --exclude .git . "$1"
}

_fzf_compgen_dir() {
  $FD_BIN --type=d --hidden --follow --exclude .git . "$1"
}

# Ctrl-N opens a fuzzy-selected file in Neovim.
bindkey -s '^N' 'fv\n'
# Ctrl-F searches text inside the files of this folder (frg).
bindkey -s '^F' 'frg\n'

# Gruvbox Material (dark, medium)
export FZF_DEFAULT_OPTS="
  --color=bg+:#504945,bg:#282828,spinner:#89b482,hl:#a9b665
  --color=fg:#d4be98,header:#7c6f64,info:#d8a657,pointer:#ea6962
  --color=marker:#e78a4e,fg+:#d4be98,prompt:#7daea3,hl+:#a9b665
  --color=selected-bg:#3c3836
  --color=border:#7c6f64,label:#d4be98
  --layout=reverse
  --border=rounded
  --border-label=''
  --prompt='  '
  --pointer='▶ '
  --marker='✓ '
  --separator='─'
  --scrollbar='│'
  --height=~60%
  --min-height=12
  --info=inline-right
  --highlight-line
  --cycle
  --bind='ctrl-/:change-preview-window(right,70%|down,40%|hidden)'
  --bind='ctrl-u:preview-half-page-up'
  --bind='ctrl-d:preview-half-page-down'
  --bind='ctrl-f:preview-page-down'
  --bind='ctrl-b:preview-page-up'
  --bind='ctrl-a:select-all'
  --bind='ctrl-space:toggle'
  --bind='alt-j:preview-down'
  --bind='alt-k:preview-up'
  --bind='?:toggle-preview'
"

export FZF_CTRL_T_OPTS="
  --walker-skip .git,node_modules,target,.cache
  --preview '
    if [ -d {} ]; then
      eza --tree --color=always --icons=always --level=2 {} 2>/dev/null \
        || tree -C {} 2>/dev/null \
        || ls --color=always {}
    else
      $BAT_BIN --color=always --style=numbers,changes --line-range=:300 {} 2>/dev/null \
        || cat {}
    fi
  '
  --bind='ctrl-/:change-preview-window(right,70%|down,40%|hidden)'
  --color=header:italic
  --header='  CTRL-/ to cycle preview  │  TAB to multi-select'
"

export FZF_CTRL_R_OPTS="
  --preview='echo {}'
  --preview-window=down:3:hidden:wrap
  --bind='?:toggle-preview'
  --bind='ctrl-y:execute-silent(echo -n {2..} | win32yank.exe -i 2>/dev/null || echo -n {2..} | wl-copy 2>/dev/null || echo -n {2..} | xclip -selection clipboard 2>/dev/null)+abort'
  --color=header:italic
  --header='  ?:preview  │  CTRL-Y:copy to clipboard'
"

export FZF_ALT_C_OPTS="
  --walker-skip .git,node_modules,target,.cache
  --preview='eza --tree --color=always --icons=always --level=3 {} 2>/dev/null || tree -C {} 2>/dev/null | head -100'
  --color=header:italic
  --header='  Jump to directory'
"

_fzf_comprun() {
  local cmd="$1"
  shift
  case "$cmd" in
    cd|pushd|rmdir)
      fzf --preview 'eza --tree --color=always --icons=always {} 2>/dev/null || tree -C {} | head -100' "$@" ;;
    export|unset)
      fzf --preview "eval 'echo \$'{}" "$@" ;;
    ssh|mosh)
      fzf --preview 'dig +short {}' "$@" ;;
    kill|killall)
      fzf --preview 'ps -p {} -o pid,ppid,%cpu,%mem,cmd 2>/dev/null' "$@" ;;
    *)
      fzf --preview '
        if [ -d {} ]; then
          eza --tree --color=always --icons=always --level=2 {} 2>/dev/null || tree -C {} | head -80
        else
          $BAT_BIN --color=always --style=numbers --line-range=:300 {} 2>/dev/null || cat {}
        fi
      ' "$@" ;;
  esac
}

fv() {
  local files
  files=$(fzf \
    --multi \
    --preview='$BAT_BIN --color=always --style=numbers --line-range=:300 {} 2>/dev/null || cat {}' \
    --header='  Select file(s) to open in nvim  │  TAB to multi-select') \
    && [[ -n "$files" ]] && nvim -- ${(f)files}
}

fcd() {
  local dir
  dir=$($FD_BIN --type d --hidden --follow --exclude .git 2>/dev/null |
    fzf \
      --preview='eza --tree --color=always --icons=always --level=2 {} 2>/dev/null || tree -C {} | head -80' \
      --header='  Jump to directory') \
    && cd "$dir"
}

frg() {
  local sel file line
  sel=$(rg --color=always --line-number --no-heading --smart-case "${*:-}" |
    fzf --ansi \
      --color 'hl:-1:underline,hl+:-1:underline:reverse' \
      --delimiter=':' \
      --preview='$BAT_BIN --color=always --style=numbers --highlight-line={2} {1} 2>/dev/null' \
      --preview-window='right,60%,border-left,+{2}+3/3,~3' \
      --header='  Live rg  │  open in nvim at match line') ||
    return
  file=$(echo "$sel" | cut -d: -f1)
  line=$(echo "$sel" | cut -d: -f2)
  nvim +"$line" -- "$file"
}

fh() {
  local out key num cmd
  out=$(fc -rl 1 |
    fzf --scheme=history --expect=ctrl-e \
      --preview='echo {2..}' \
      --preview-window=down:3:hidden:wrap \
      --bind='?:toggle-preview' \
      --header='  History  │  ENTER to run  │  CTRL-E to edit') || return
  key=${out%%$'\n'*}
  num=${${=${out#*$'\n'}}[1]%\*}
  cmd=$history[$num]
  [[ -n "$cmd" ]] || return
  if [[ $key == ctrl-e ]]; then
    print -z -- "$cmd"
  else
    print -s -- "$cmd"
    eval "$cmd"
  fi
}
