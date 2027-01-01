#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
sed 's/\.section \.rdata,"r"/.section .rodata,"a"/' src/hrgui_win.s | awk '/^(hbc_fn_hrgui_.*|hrgui_detach_frame):$/ { n=$0; sub(/:$/,"",n); print ".globl " n } {print}' > "$tmp/gui.s"
gcc -Wall -Wextra -Werror -O0 -g -no-pie tests/gui-native/mock_win.c tests/gui-native/mock_invoke.s "$tmp/gui.s" -Wl,-z,noexecstack -o "$tmp/check"
if [ "$#" -eq 0 ]; then
    "$tmp/check" --modal-stack
    "$tmp/check" --modal-quit
    "$tmp/check" --fix03
    "$tmp/check" --browse-event
    "$tmp/check" --browse-dblclick
    "$tmp/check" --virtual-browse
    "$tmp/check" --dbgrid
    "$tmp/check" --dashboard-buttons
    "$tmp/check" --resources
    "$tmp/check" --remember-user
fi
"$tmp/check" "$@"
