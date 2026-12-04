#!/bin/sh
# Sincra Studio installer for macOS.
#
#   curl -fsSL https://sincrastudio.com/install.sh | sh
#
# Installs "Sincra Studio.app" in ~/Applications (the app and ffmpeg inside). Files fetched with curl carry no
# quarantine flag, so Gatekeeper does not block the app even though it is not notarized.
#
# Environment variables:
#   SINCRA_STUDIO_VERSION=v0.2.0   install a specific release instead of the latest
#   SINCRA_STUDIO_UNINSTALL=1      remove the app
set -eu

REPO="${SINCRA_STUDIO_REPO:-alexclaz/sincra-set-releases}"
APP_NAME="Sincra Studio.app"
APP_DIR="$HOME/Applications"

say() { printf '\033[1m%s\033[0m\n' "$*"; }
die() { printf '\033[31merror:\033[0m %s\n' "$*" >&2; exit 1; }

if [ "${SINCRA_STUDIO_UNINSTALL:-}" = "1" ]; then
    rm -rf "$APP_DIR/$APP_NAME"
    say "Sincra Studio removed. (audio cache: ~/Library/Caches/sincra)"
    exit 0
fi

[ "$(uname -s)" = "Darwin" ] || die "this installer is for macOS. On Windows (PowerShell): irm https://sincrastudio.com/install.ps1 | iex"

case "$(uname -m)" in
    arm64 | aarch64) ARCH=arm64 ;;
    x86_64)
        # a shell running under Rosetta reports x86_64 on Apple Silicon
        if [ "$(sysctl -n sysctl.proc_translated 2>/dev/null || echo 0)" = "1" ]; then ARCH=arm64; else ARCH=x64; fi ;;
    *) die "unsupported architecture: $(uname -m)" ;;
esac

ASSET="sincra-studio-macos-$ARCH.tar.gz"
if [ -n "${SINCRA_STUDIO_VERSION:-}" ]; then
    URL="https://github.com/$REPO/releases/download/$SINCRA_STUDIO_VERSION/$ASSET"
else
    URL="https://github.com/$REPO/releases/latest/download/$ASSET"
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

if [ -n "${SINCRA_STUDIO_PACKAGE:-}" ]; then  # local tarball (testing)
    cp "$SINCRA_STUDIO_PACKAGE" "$TMP/$ASSET"
else
    say "Downloading $ASSET..."
    curl -fL --progress-bar "$URL" -o "$TMP/$ASSET" || die "download failed: $URL"
fi
tar -xzf "$TMP/$ASSET" -C "$TMP"
[ -d "$TMP/$APP_NAME" ] || die "invalid package"

mkdir -p "$APP_DIR"
rm -rf "$APP_DIR/$APP_NAME"
mv "$TMP/$APP_NAME" "$APP_DIR/"
xattr -dr com.apple.quarantine "$APP_DIR/$APP_NAME" 2>/dev/null || true

say "Installed in $APP_DIR/$APP_NAME"
echo
echo "  Open 'Sincra Studio' from Spotlight / Launchpad (DaVinci Resolve Studio open, for the Resolve mode)."
echo "  Uninstall:  curl -fsSL https://sincrastudio.com/install.sh | SINCRA_STUDIO_UNINSTALL=1 sh"
