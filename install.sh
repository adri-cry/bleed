#!/bin/sh
# Install a prebuilt bleed binary from GitHub Releases.
set -eu

REPO="adri-cry/bleed"
INSTALL_DIR="${INSTALL_DIR:-$HOME/.local/bin}"
VERSION="${BLEED_VERSION:-latest}"

fail() {
  echo "install: $*" >&2
  exit 1
}

command -v curl >/dev/null 2>&1 || fail "curl is required"
command -v tar >/dev/null 2>&1 || fail "tar is required"

os="$(uname -s)"
arch="$(uname -m)"
case "$os:$arch" in
  Linux:x86_64 | Linux:amd64) asset="bleed-linux-x86_64.tar.gz" ;;
  Linux:aarch64 | Linux:arm64) asset="bleed-linux-arm64.tar.gz" ;;
  Darwin:arm64) asset="bleed-darwin-arm64.tar.gz" ;;
  *) fail "unsupported platform: $os $arch (see https://github.com/$REPO/releases)" ;;
esac

if [ "$VERSION" = "latest" ]; then
  base="https://github.com/$REPO/releases/latest/download"
else
  case "$VERSION" in
    v*) ;;
    *) VERSION="v$VERSION" ;;
  esac
  base="https://github.com/$REPO/releases/download/$VERSION"
fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

echo "Downloading $asset ($VERSION)..."
curl -fsSL "$base/$asset" -o "$tmp/$asset" || fail "download failed: $base/$asset"
curl -fsSL "$base/SHA256SUMS" -o "$tmp/SHA256SUMS" || fail "could not download SHA256SUMS"

expected="$(awk -v a="$asset" '$2 == a { print $1 }' "$tmp/SHA256SUMS")"
[ -n "$expected" ] || fail "no checksum found for $asset"
if command -v sha256sum >/dev/null 2>&1; then
  actual="$(sha256sum "$tmp/$asset" | awk '{ print $1 }')"
elif command -v shasum >/dev/null 2>&1; then
  actual="$(shasum -a 256 "$tmp/$asset" | awk '{ print $1 }')"
else
  fail "sha256sum or shasum is required to verify the download"
fi
[ "$actual" = "$expected" ] || fail "checksum mismatch for $asset"

tar -xzf "$tmp/$asset" -C "$tmp" bleed || fail "failed to extract $asset"
mkdir -p "$INSTALL_DIR"
install -m 755 "$tmp/bleed" "$INSTALL_DIR/bleed" 2>/dev/null || {
  cp "$tmp/bleed" "$INSTALL_DIR/bleed"
  chmod 755 "$INSTALL_DIR/bleed"
}

echo "Installed $INSTALL_DIR/bleed"
case ":$PATH:" in
  *":$INSTALL_DIR:"*) ;;
  *) echo "Add to PATH: export PATH=\"$INSTALL_DIR:\$PATH\"" ;;
esac
"$INSTALL_DIR/bleed" --version
