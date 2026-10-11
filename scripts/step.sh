#!/usr/bin/env bash
set -e

MSG="$1"
shift

V_FLAG="${V:-0}"
if [ "$VERBOSE" = "1" ]; then
  V_FLAG="1"
fi

GOAL_NAME="${GOAL:-all}"

if [ "$V_FLAG" = "1" ]; then
  printf "  \033[36m➜\033[0m %-52s\n" "$MSG..."
  "$@" || {
    echo ""
    echo "❌ Failed: $MSG"
    exit 1
  }
else
  printf "  \033[36m➜\033[0m %-52s " "$MSG..."
  TMP_LOG=$(mktemp)
  if "$@" >"$TMP_LOG" 2>&1; then
    printf "\033[32m[OK]\033[0m\n"
    rm -f "$TMP_LOG"
  else
    printf "\033[31m[FAIL]\033[0m\n"
    echo ""
    echo -e "\033[1;31m━━━━━━━━━━━━━━━━━━━━ Step Failed: $MSG ━━━━━━━━━━━━━━━━━━━━\033[0m"
    if [ -s "$TMP_LOG" ]; then
      cat "$TMP_LOG"
    else
      echo "(Command exited with an error but produced no output)"
    fi
    rm -f "$TMP_LOG"
    echo -e "\033[1;31m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m"
    echo ""
    echo -e "💡 To view full detailed output stream, re-run with verbose mode:"
    echo -e "   \033[33mmake V=1 ${GOAL_NAME}\033[0m"
    echo ""
    exit 1
  fi
fi
