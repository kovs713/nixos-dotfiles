#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(realpath "$(dirname "${BASH_SOURCE[0]}")/../..")
TMP_DIR=$(mktemp -d)
TMUX_SOCK="$TMP_DIR/tmux.sock"
TMUX_CONF="$ROOT_DIR/home/themed/tmux.conf"
GHOSTTY_CONF="$ROOT_DIR/home/terminal/ghostty/config"

cleanup() {
  tmux -S "$TMUX_SOCK" kill-server 2>/dev/null || true
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT

t() {
  tmux -S "$TMUX_SOCK" "$@"
}

assert_eq() {
  local actual="$1" expected="$2" label="$3"
  if [[ "$actual" != "$expected" ]]; then
    echo "FAIL [$label]: expected '$expected', got '$actual'" >&2
    exit 1
  fi
}

TMUX= t -f /dev/null new-session -d -s config-check 'sleep 60'
t source-file "$TMUX_CONF"

assert_eq "$(t show-options -gv default-terminal)" "tmux-256color" "default-terminal"
assert_eq "$(t show-options -gv prefix)" "C-Space" "prefix"

before=$(t show-options -s terminal-features)
t source-file "$TMUX_CONF"
after=$(t show-options -s terminal-features)
assert_eq "$after" "$before" "terminal-features idempotency"

XDG_CONFIG_HOME="$TMP_DIR" ghostty +validate-config --config-file="$GHOSTTY_CONF"
