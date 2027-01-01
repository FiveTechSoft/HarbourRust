#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
extra=()
if [[ "${1:-}" == "--sanitize" ]]; then
    extra=(-fsanitize=address,undefined -fno-omit-frame-pointer)
elif [[ "$#" != 0 ]]; then
    echo "usage: $0 [--sanitize]" >&2
    exit 2
fi
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
for target in linux windows; do
    bridge=()
    if [[ "$target" == linux ]]; then
        source=src/hbc.rs
        object=src/hrobj_blob.s
    else
        source=src/asm_helpers.rs
        object=src/hrobj_blob_win.s
        bridge=(-DHR_OARR_MSABI tests/object-array-native/win_abi_bridge.s)
    fi
    # Use the existing array allocator's actual implementation.
    # Same internal RDI/RSI/RDX contract on both x86-64 emitters.
    {
        printf '.text\n.globl hbc_aadd\n'
        sed -n '/^hbc_aadd:/,/^# hbc_asize:/{ /^# hbc_asize:/d; p; }' "$source"
        printf '.section .note.GNU-stack,"",@progbits\n'
    } > "$tmp/aadd.s"
    gcc -Wall -Wextra -Werror -g -O0 -no-pie -Wl,-z,noexecstack "${extra[@]}" \
        tests/object-array-native/mock_runtime.c "${bridge[@]}" src/object_array.s "$tmp/aadd.s" "$object" \
        -o "$tmp/check"
    printf '%s emitter: ' "$target"
    "$tmp/check"
done
