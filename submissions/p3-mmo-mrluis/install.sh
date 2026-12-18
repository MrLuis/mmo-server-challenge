#!/usr/bin/env bash
set -euo pipefail

if ! command -v p3 >/dev/null 2>&1; then
  apt-get update -qq
  apt-get install -y -qq curl ca-certificates gcc tar xz-utils
  ARCH="$(uname -m)"
  case "$ARCH" in
    x86_64)  TARGET="linux-x86_64" ;;
    aarch64) TARGET="linux-arm64" ;;
    *) echo "Unsupported arch: $ARCH" >&2; exit 1 ;;
  esac
  # Install newest p3 compiler release archive into /usr/local/p3 and link /usr/local/bin/p3
  URL="$(curl -fsSL "https://api.github.com/repos/MrLuis/p3/releases?per_page=10" \
    | grep -o "https://github.com/MrLuis/p3/releases/download/[^\"]*${TARGET}\.tar\.xz" \
    | head -n1)"
  if [ -z "$URL" ]; then
    echo "Could not find ${TARGET}.tar.xz in MrLuis/p3 releases" >&2
    exit 1
  fi
  mkdir -p /usr/local/p3
  curl -fsSL "$URL" | tar -xJf - -C /usr/local/p3 --strip-components=1
  ln -sf /usr/local/p3/bin/p3 /usr/local/bin/p3
fi
