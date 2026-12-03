#!/bin/bash
# -*- coding: utf-8, tab-width: 2 -*-


function pswd_letter_frequency_cli_init () {
  export LANG{,UAGE}=en_US.UTF-8  # make error messages search engine-friendly
  set -o errexit -o pipefail
  trap 'echo T: "Failed at $BASH_SOURCE line $LINENO: $BASH_COMMAND" >&2' ERR
  tty --silent && echo D: 'Reading password from stdin.' >&2 || true
  local MIN_RANK="${1:-2}"; shift || true
  local PSWD= RANK= CHAR=

  # When we have pasted clipboard on stdin without a final newline,
  # the built-in read command would fail. Thus we use `head`.
  PSWD="$(head --lines=1)" && [ -n "$PSWD" ] || return 4$(
    echo E: Failed to read password from stdin. >&2)

  echo ">=$MIN_RANK"$'\t'"$PSWD"
  while [ -n "$PSWD" ]; do
    CHAR="${PSWD:0:1}"
    PSWD="${PSWD:1}"
    case "$CHAR" in
      ' ' ) ;;
      * ) echo "$CHAR";;
    esac
  done | LANG=C sort | LANG=C uniq --count --repeated |
    sort --version-sort --reverse | sed -re 's!^\s+!!' |
    while IFS= read -r CHAR; do
      RANK="${CHAR%% *}"
      [ "$RANK" -ge "$MIN_RANK" ] || break
      CHAR="${CHAR#* }"
      echo "$RANK"$'\t'"${PSWD//[^"$CHAR"]/ }"
    done
}










pswd_letter_frequency_cli_init "$@"; exit $?
