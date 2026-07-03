#!/bin/bash
# Claude Code statusline: model + current-session (5h) and weekly (7d) usage.
# rate_limits are present only for Pro/Max plans, and only after the first
# API response of the session; we degrade gracefully when absent.

input=$(cat)

model=$(printf '%s' "$input" | jq -r '.model.display_name // "?"')

# Format a rate-limit window as "NN% (resets in Xh Ym)".
fmt_window() {
  local pct="$1" resets_at="$2"
  [ -z "$pct" ] && { printf -- '--'; return; }
  local pct_int
  pct_int=$(printf '%.0f' "$pct")
  if [ -n "$resets_at" ]; then
    local now delta h m
    now=$(date +%s)
    delta=$(( resets_at - now ))
    if [ "$delta" -gt 0 ]; then
      h=$(( delta / 3600 )); m=$(( (delta % 3600) / 60 ))
      printf '%s%% (resets in %dh %dm)' "$pct_int" "$h" "$m"
      return
    fi
  fi
  printf '%s%%' "$pct_int"
}

session_pct=$(printf '%s' "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
session_reset=$(printf '%s' "$input" | jq -r '.rate_limits.five_hour.resets_at // empty')
week_pct=$(printf '%s' "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')
week_reset=$(printf '%s' "$input" | jq -r '.rate_limits.seven_day.resets_at // empty')

if [ -n "$session_pct" ] || [ -n "$week_pct" ]; then
  printf '[%s] session: %s | weekly: %s' \
    "$model" \
    "$(fmt_window "$session_pct" "$session_reset")" \
    "$(fmt_window "$week_pct" "$week_reset")"
else
  # Pre-first-response, or a non-subscriber plan: fall back to session cost.
  cost=$(printf '%s' "$input" | jq -r '.cost.total_cost_usd // 0')
  printf '[%s] usage pending... | $%.2f this session' "$model" "$cost"
fi
