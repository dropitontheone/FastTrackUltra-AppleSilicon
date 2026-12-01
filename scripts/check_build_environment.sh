#!/bin/sh
set -eu
[ "$(uname -s)" = Darwin ] || { echo 'Build on a Mac.' >&2; exit 1; }
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
arch=$(/bin/sh "$here/native_arch.sh")
if [ "$arch" = arm64 ] && [ "$(uname -m)" != arm64 ]; then
    echo 'Build on Apple Silicon in a native (not Rosetta) terminal.' >&2
    exit 1
fi
for tool in clang make python3 cargo rustc; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "Missing $tool. See docs/INSTALLATION.md for prerequisites." >&2
        exit 1
    fi
done
xcrun --find clang >/dev/null
case "$arch" in
    arm64) rust_host=aarch64-apple-darwin; label='Apple Silicon' ;;
    x86_64) rust_host=x86_64-apple-darwin; label='Intel' ;;
esac
case "$(rustc -vV)" in
    *"host: $rust_host"*) ;;
    *) echo "Use the native $label Rust toolchain ($rust_host)." >&2; exit 1 ;;
esac
echo "Build prerequisites found: native $label ($arch), Xcode tools, Python 3 and Rust."
