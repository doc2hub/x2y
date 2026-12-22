#!/bin/sh
# x2y installer for Linux / macOS (POSIX sh).
# Env:
#   X2Y_REPO           GitHub repo owner/name (default placeholder, change before release)
#   X2Y_VERSION        Pin a version (default: latest from latest.json)
#   X2Y_TAG            Override release tag (default: v<version>)
#   X2Y_DOWNLOAD_BASE  Mirror/download base directory URL (default: GitHub release asset base)
#   X2Y_INSTALL_DIR    Install directory (default: $HOME/.local/bin)
set -eu

REPO="${X2Y_REPO:-flashtype193/x2y}"
INSTALL_DIR="${X2Y_INSTALL_DIR:-$HOME/.local/bin}"

fail() {
  echo "x2y install: $*" >&2
  exit 1
}

have() { command -v "$1" >/dev/null 2>&1; }

if have curl; then
  fetch() { curl -fsSL "$1"; }
  download() { curl -fsSL -o "$2" "$1"; }
elif have wget; then
  fetch() { wget -qO- "$1"; }
  download() { wget -qO "$2" "$1"; }
else
  fail "curl or wget is required"
fi

OS="$(uname -s)"
ARCH="$(uname -m)"
case "$OS" in
  Linux)
    case "$ARCH" in
      x86_64|amd64) TARGET="x86_64-unknown-linux-musl" ;;
      aarch64|arm64) TARGET="aarch64-unknown-linux-musl" ;;
      *) fail "unsupported Linux architecture: $ARCH (supported: x86_64, aarch64)" ;;
    esac
    ;;
  Darwin)
    case "$ARCH" in
      x86_64|amd64) TARGET="x86_64-apple-darwin" ;;
      arm64|aarch64) TARGET="aarch64-apple-darwin" ;;
      *) fail "unsupported macOS architecture: $ARCH (supported: x86_64, arm64)" ;;
    esac
    ;;
  *) fail "unsupported OS: $OS (Windows users: use install.ps1)" ;;
esac

VERSION="${X2Y_VERSION:-}"
if [ -z "$VERSION" ]; then
  if [ -n "${X2Y_DOWNLOAD_BASE:-}" ]; then
    MANIFEST_URL="${X2Y_DOWNLOAD_BASE%/}/latest.json"
  else
    MANIFEST_URL="https://github.com/$REPO/releases/latest/download/latest.json"
  fi
  MANIFEST="$(fetch "$MANIFEST_URL" 2>/dev/null)" || fail "cannot fetch latest release manifest: $MANIFEST_URL"
  VERSION="$(printf '%s' "$MANIFEST" | sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' | head -n 1)"
  [ -n "$VERSION" ] || fail "could not read version from $MANIFEST_URL"
fi
TAG="${X2Y_TAG:-v$VERSION}"

if [ -n "${X2Y_DOWNLOAD_BASE:-}" ]; then
  BASE="${X2Y_DOWNLOAD_BASE%/}"
else
  BASE="https://github.com/$REPO/releases/download/$TAG"
fi
FILE="x2y-$VERSION-$TARGET.tar.gz"
URL="$BASE/$FILE"

TMPDIR="$(mktemp -d 2>/dev/null || mktemp -d -t x2y)"
trap 'rm -rf "$TMPDIR"' EXIT INT TERM
ARCHIVE="$TMPDIR/$FILE"

echo "x2y install: version $VERSION, target $TARGET"
download "$URL" "$ARCHIVE" || fail "download failed: $URL"

EXPECTED=""
if SUMS="$(fetch "$BASE/SHA256SUMS" 2>/dev/null)"; then
  EXPECTED="$(printf '%s\n' "$SUMS" | awk -v f="$FILE" '$2 == f { print $1; exit }')"
fi
if [ -n "$EXPECTED" ]; then
  if have sha256sum; then
    ACTUAL="$(sha256sum "$ARCHIVE" | awk '{print $1}')"
  elif have shasum; then
    ACTUAL="$(shasum -a 256 "$ARCHIVE" | awk '{print $1}')"
  else
    fail "no sha256sum/shasum available to verify download"
  fi
  if [ "$ACTUAL" != "$EXPECTED" ]; then
    fail "checksum mismatch for $FILE (expected $EXPECTED, got $ACTUAL)"
  fi
  echo "x2y install: checksum ok"
else
  echo "x2y install: warning: SHA256SUMS entry not found; skipping checksum verification" >&2
fi

mkdir -p "$TMPDIR/extract"
tar -xzf "$ARCHIVE" -C "$TMPDIR/extract" || fail "cannot extract $FILE"
BIN="$TMPDIR/extract/x2y"
[ -f "$BIN" ] || fail "archive does not contain x2y"
mkdir -p "$INSTALL_DIR"
if have install; then
  install -m 755 "$BIN" "$INSTALL_DIR/x2y"
else
  cp "$BIN" "$INSTALL_DIR/x2y"
  chmod 755 "$INSTALL_DIR/x2y"
fi
if [ "$OS" = "Darwin" ] && have xattr; then
  xattr -d com.apple.quarantine "$INSTALL_DIR/x2y" 2>/dev/null || true
fi
echo "x2y install: installed $INSTALL_DIR/x2y"
"$INSTALL_DIR/x2y" --version
case ":$PATH:" in
  *":$INSTALL_DIR:"*) ;;
  *) echo 'x2y install: add '"$INSTALL_DIR"' to PATH (e.g. export PATH="'"$INSTALL_DIR"':$PATH")' ;;
esac
