#!/usr/bin/env bash
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
cd "$HERE"
mkdir -p bin

P3_BIN="${P3_BIN:-$(command -v p3 || true)}"
if [ -z "$P3_BIN" ] && [ -x "$HOME/Documents/Projects/pascal-compiler/build-mac/bin/p3" ]; then
  P3_BIN="$HOME/Documents/Projects/pascal-compiler/build-mac/bin/p3"
fi
if [ -z "$P3_BIN" ]; then
  echo "build.sh: p3 compiler not found" >&2
  exit 1
fi

RTL_DIR="${P3_RTL_DIR:-}"
if [ -z "$RTL_DIR" ] && [ -d "/usr/local/p3/rtl" ]; then
  RTL_DIR="/usr/local/p3/rtl"
elif [ -z "$RTL_DIR" ] && [ -d "$HOME/Documents/Projects/pascal-compiler/rtl" ]; then
  RTL_DIR="$HOME/Documents/Projects/pascal-compiler/rtl"
fi

RTL_ARGS=()
if [ -n "$RTL_DIR" ]; then
  RTL_ARGS=(-I"$RTL_DIR")
fi

"$P3_BIN" --mode=objfpc -O3 "${RTL_ARGS[@]}" -I"$HERE/src" "$HERE/src/main.pas" -o "$HERE/bin/p3-mmo"
