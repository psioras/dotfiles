#!/usr/bin/env bash
# Claude Code status line
#
#  [ Opus 5.6 ] high   nvim   main ●3 ↑1   ctx ━━━━━━━━ 45%   5h ━━━━━━ 12% 2h10m   7d ━━━━━━ 30% 3d4h
#
# - Model pill uses the tmux accent purple; everything else follows the terminal palette.
# - Percentages/bars are green < 50, yellow < 80, red >= 80.
# - ●N = changed files, ↑N/↓N = commits ahead/behind.
# - 5h/7d only appear once Claude Code reports them, with the time until reset.
# - Under 110 columns the bars and reset times are dropped. Needs a Nerd Font.

mapfile -t f < <(jq -r '
  .model.display_name // "",
  .effort.level // "",
  .workspace.current_dir // .cwd // "",
  .context_window.used_percentage // "",
  .rate_limits.five_hour.used_percentage // "",
  .rate_limits.five_hour.resets_at // "",
  .rate_limits.seven_day.used_percentage // "",
  .rate_limits.seven_day.resets_at // ""')
model=${f[0]} effort=${f[1]} dir=${f[2]} ctx=${f[3]}
five=${f[4]} five_reset=${f[5]} week=${f[6]} week_reset=${f[7]}

reset=$'\033[0m' bold=$'\033[1m' grey=$'\033[90m'
red=$'\033[31m' green=$'\033[32m' yellow=$'\033[33m' blue=$'\033[34m' cyan=$'\033[36m'
pill=$'\033[1;30;48;2;187;154;247m'   # black on #bb9af7, same as the tmux session name
icon_dir=$'\uf07b' icon_branch=$'\ue0a0'

wide=1
[ "${COLUMNS:-200}" -lt 110 ] && wide=

# Time left until an epoch timestamp: 3d4h, 2h10m, 8m.
left() {
  [[ $1 =~ ^[0-9]+$ ]] || return
  local s=$(( $1 - EPOCHSECONDS ))
  [ "$s" -le 0 ] && return
  if [ "$s" -ge 86400 ]; then printf '%dd%dh' $((s / 86400)) $((s % 86400 / 3600))
  elif [ "$s" -ge 3600 ]; then printf '%dh%02dm' $((s / 3600)) $((s % 3600 / 60))
  else printf '%dm' $((s / 60 + 1))
  fi
}

# gauge LABEL PERCENT CELLS [RESET_EPOCH]
gauge() {
  local p color filled i on="" off="" t
  p=$(LC_NUMERIC=C printf '%.0f' "$2")
  if [ "$p" -ge 80 ]; then color=$red; elif [ "$p" -ge 50 ]; then color=$yellow; else color=$green; fi
  printf '%s%s ' "$grey" "$1"
  if [ -n "$wide" ]; then
    filled=$(( (p * $3 + 50) / 100 ))
    [ "$p" -gt 0 ] && [ "$filled" -eq 0 ] && filled=1
    for ((i = 0; i < $3; i++)); do
      if [ "$i" -lt "$filled" ]; then on+="━"; else off+="━"; fi
    done
    printf '%s%s%s%s ' "$color" "$on" "$grey" "$off"
  fi
  printf '%s%s%%%s' "$color" "$p" "$reset"
  t=$(left "$4")
  [ -n "$wide" ] && [ -n "$t" ] && printf ' %s%s%s' "$grey" "$t" "$reset"
}

parts=()
if [ -n "$model" ]; then
  s="${pill} ${model} ${reset}"
  [ -n "$effort" ] && s+=" ${grey}${effort}${reset}"
  parts+=("$s")
fi

if [ -n "$dir" ]; then
  name=${dir##*/}
  [ "$dir" = "$HOME" ] && name="~"
  parts+=("${blue}${icon_dir} ${bold}${name:-/}${reset}")

  branch="" changed=0 ahead=0 behind=0
  while read -r tag key a b _; do
    case "$tag $key" in
      "# branch.head") branch=$a ;;
      "# branch.ab") ahead=${a#+} behind=${b#-} ;;
      "# "*) ;;
      *) changed=$((changed + 1)) ;;
    esac
  done < <(timeout 1 git --no-optional-locks -C "$dir" status --porcelain=v2 --branch 2>/dev/null)
  if [ -n "$branch" ]; then
    s="${cyan}${icon_branch} ${branch}${reset}"
    [ "$changed" -gt 0 ] && s+=" ${yellow}●${changed}${reset}"
    [ "$ahead" -gt 0 ] && s+=" ${green}↑${ahead}${reset}"
    [ "$behind" -gt 0 ] && s+=" ${red}↓${behind}${reset}"
    parts+=("$s")
  fi
fi

[ -n "$ctx" ] && parts+=("$(gauge ctx "$ctx" 8)")
[ -n "$five" ] && parts+=("$(gauge 5h "$five" 6 "$five_reset")")
[ -n "$week" ] && parts+=("$(gauge 7d "$week" 6 "$week_reset")")

out=""
for p in "${parts[@]}"; do out+="${out:+   }$p"; done
printf '%s' "$out"
