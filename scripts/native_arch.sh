#!/bin/sh
# Print the Mac's native architecture: arm64 (Apple Silicon) or x86_64 (Intel).
# hw.optional.arm64 is 1 on Apple Silicon even inside a Rosetta shell, where
# uname -m would wrongly report x86_64. CoreAudio always runs natively, so the
# driver must match the hardware, not the calling shell.
set -eu
if [ "$(/usr/sbin/sysctl -n hw.optional.arm64 2>/dev/null || true)" = 1 ]; then
    echo arm64
else
    case "$(/usr/bin/uname -m)" in
        x86_64) echo x86_64 ;;
        *) echo "Unsupported architecture: $(/usr/bin/uname -m)" >&2; exit 1 ;;
    esac
fi
