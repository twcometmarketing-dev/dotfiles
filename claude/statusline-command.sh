#!/usr/bin/env bash
# Claude Code Status Line
# Shows: model, token usage bar, context%, rate limits, git branch, session name

input=$(cat)

# ANSI color codes (using $'...' for correct escape interpretation)
BOLD=$'\033[1m'
DIM=$'\033[2m'
CYAN=$'\033[36m'
YELLOW=$'\033[33m'
MAGENTA=$'\033[35m'
GREEN=$'\033[32m'
RED=$'\033[31m'
RESET=$'\033[0m'

# --- Model ---
model=$(echo "$input" | jq -r '.model.display_name // "Claude"')

# --- Context window ---
used_pct=$(echo "$input" | jq -r '.context_window.used_percentage // empty')

# Build a 10-block usage bar with per-block colors (green→yellow→red, empty=dim)
build_bar() {
  local pct="$1"
  if [ -z "$pct" ]; then
    printf ""
    return
  fi
  local filled
  filled=$(echo "$pct" | awk '{printf "%d", int($1/10 + 0.5)}')
  [ "$filled" -gt 10 ] && filled=10
  local empty=$((10 - filled))

  local bar=""
  local i
  for i in $(seq 1 "$filled"); do
    if   [ "$i" -le 4 ]; then bar+="${GREEN}█${RESET}"
    elif [ "$i" -le 7 ]; then bar+="${YELLOW}█${RESET}"
    else                      bar+="${RED}█${RESET}"
    fi
  done
  for i in $(seq 1 "$empty"); do
    bar+="${DIM}░${RESET}"
  done

  printf "%s" "$bar"
}

bar=$(build_bar "$used_pct")

# --- Rate limits ---
five_hr_pct=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage  // empty')
five_hr_rst=$(echo "$input" | jq -r '.rate_limits.five_hour.resets_at        // empty')
seven_d_pct=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage  // empty')
seven_d_rst=$(echo "$input" | jq -r '.rate_limits.seven_day.resets_at        // empty')

# Format seconds-until-reset as HhMm
fmt_remaining() {
  local resets_at="$1"
  if [ -z "$resets_at" ]; then printf ""; return; fi
  local now
  now=$(date +%s)
  local secs=$(( resets_at - now ))
  [ "$secs" -lt 0 ] && secs=0
  local h=$(( secs / 3600 ))
  local m=$(( (secs % 3600) / 60 ))
  printf "%dH%02dm" "$h" "$m"
}

five_hr_time=$(fmt_remaining "$five_hr_rst")
seven_d_time=$(fmt_remaining "$seven_d_rst")

# --- Git branch (best-effort, no lock files needed) ---
cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // empty')
git_branch=""
if [ -n "$cwd" ]; then
  git_branch=$(git -C "$cwd" --no-optional-locks symbolic-ref --short HEAD 2>/dev/null)
fi

# --- Session name ---
session_name=$(echo "$input" | jq -r '.session_name // empty')

# ── Assemble the status line ─────────────────────────────────────────────────

# Line 1: ⚡ Model  [bar] 45%  |  4H37m 99%  |  132H27m 88%
line1="${BOLD}${YELLOW}⚡ ${model}${RESET}"

if [ -n "$used_pct" ]; then
  used_int=$(printf "%.0f" "$used_pct")
  line1+="  ${bar}  ${CYAN}${used_int}%${RESET}"
fi

if [ -n "$five_hr_pct" ] && [ -n "$five_hr_time" ]; then
  five_int=$(printf "%.0f" "$five_hr_pct")
  line1+="  ${DIM}|${RESET}  ${MAGENTA}${five_hr_time} ${five_int}%${RESET}"
fi

if [ -n "$seven_d_pct" ] && [ -n "$seven_d_time" ]; then
  seven_int=$(printf "%.0f" "$seven_d_pct")
  line1+="  ${DIM}|${RESET}  ${GREEN}${seven_d_time} ${seven_int}%${RESET}"
fi

# Line 2: git branch | session name
line2_parts=()
[ -n "$git_branch"   ] && line2_parts+=("${DIM}${GREEN}${git_branch}${RESET}")
[ -n "$session_name" ] && line2_parts+=("${DIM}${session_name}${RESET}")

if [ "${#line2_parts[@]}" -gt 0 ]; then
  line2="${line2_parts[0]}"
  for part in "${line2_parts[@]:1}"; do
    line2+="  ${DIM}|${RESET}  ${part}"
  done
  printf "%s\n%s" "$line1" "$line2"
else
  printf "%s" "$line1"
fi
