#!/usr/bin/env bash
set -euo pipefail

if ! command -v p3 >/dev/null 2>&1; then
  apt-get update -qq
  apt-get install -y -qq curl ca-certificates gcc tar xz-utils
  ARCH="$(uname -m)"
  # Pinned p3 compiler release, checked against the release's published SHA-256
  case "$ARCH" in
    x86_64)  TARGET="linux-x86_64"; SHA256="7e51085e0c5a5199026e038ba8265f3724998948320938c9b04a7add72b79b0c" ;;
    aarch64) TARGET="linux-arm64";  SHA256="8ea7e93ab4ab677dd4bc736484b8eb130c989465a16a8f64cf8a89fc3c7ef11c" ;;
    *) echo "Unsupported arch: $ARCH" >&2; exit 1 ;;
  esac
  # Install it into /usr/local/p3 and link /usr/local/bin/p3
  P3_TAG="v0.1.5-rc.1"
  P3_VER="0.1.5-rc.1"
  URL="https://github.com/MrLuis/p3/releases/download/${P3_TAG}/p3-${P3_VER}-${TARGET}.tar.xz"
  ARCHIVE="$(mktemp)"
  curl -fsSL "$URL" -o "$ARCHIVE"
  echo "${SHA256}  ${ARCHIVE}" | sha256sum -c --quiet -
  mkdir -p /usr/local/p3
  tar -xJf "$ARCHIVE" -C /usr/local/p3 --strip-components=1
  rm -f "$ARCHIVE"
  ln -sf /usr/local/p3/bin/p3 /usr/local/bin/p3
fi
