#!/bin/bash
set -euo pipefail

input=$(cat)

MODEL_DISPLAY=$(echo "$input" | jq -r '.model.display_name')
EFFORT=$(echo "$input" | jq -r '.effort.level // ""')
CURRENT_DIR=$(echo "$input" | jq -r '.workspace.current_dir')
CONTEXT_SIZE=$(echo "$input" | jq -r '.context_window.context_window_size')
USAGE=$(echo "$input" | jq '.context_window.current_usage')

# fable は実際は 1M コンテキストなので強制上書き（"fable-5" / "Fable 5" 等どちらでも）
if [[ "$(echo "$MODEL_DISPLAY" | tr '[:upper:]' '[:lower:]')" == *fable* ]]; then
  CONTEXT_SIZE=1000000
fi

CURRENT_TOKENS=0
PERCENT_USED=0
if [ "$USAGE" != "null" ]; then
  CURRENT_TOKENS=$(echo "$USAGE" | jq '.input_tokens + .cache_creation_input_tokens + .cache_read_input_tokens')
  PERCENT_USED=$((CURRENT_TOKENS * 100 / CONTEXT_SIZE))
fi

TOTAL_IN=$(echo "$input" | jq -r '.context_window.total_input_tokens // 0')
TOTAL_OUT=$(echo "$input" | jq -r '.context_window.total_output_tokens // 0')

format_tokens() {
  local tokens=$1
  if [ "$tokens" -ge 1000 ]; then
    local int=$((tokens / 1000))
    local frac=$(((tokens % 1000) / 100))
    echo "${int}.${frac}k"
  else
    echo "$tokens"
  fi
}

shorten_path() {
  local dir=$1
  # ~ substitution
  dir="${dir/#$HOME/~}"
  # count depth
  local IFS='/'
  local parts=($dir)
  local count=${#parts[@]}
  if [ "$count" -ge 5 ]; then
    echo "${parts[0]}/${parts[1]}/.../${parts[$((count - 2))]}/${parts[$((count - 1))]}"
  else
    echo "$dir"
  fi
}

W=$'\033[1;97m' # bright white
R=$'\033[0m'    # reset (back to default gray)

EFFORT_TEXT=""
if [ -n "$EFFORT" ]; then
  EFFORT_TEXT=" E:${W}${EFFORT}${R}"
fi

echo "${W}$(shorten_path "$CURRENT_DIR")${R} | M:${W}${MODEL_DISPLAY}${R}${EFFORT_TEXT} C:${W}$(format_tokens "$CURRENT_TOKENS")/$(format_tokens "$CONTEXT_SIZE") (${PERCENT_USED}%)${R} IO:${W}$(format_tokens "$TOTAL_IN")/$(format_tokens "$TOTAL_OUT")${R}"
