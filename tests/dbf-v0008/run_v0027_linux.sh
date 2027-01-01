#!/usr/bin/env bash
# Real Linux executable gates. Existing generated DBF ASM contains SSE2 ops
# not yet accepted by HASM; use the compiler's existing GNU as/ld backend.
set -euo pipefail
cd "$(dirname "$0")/../.."
if [[ "$(uname -m)" != x86_64 || "$(uname -s)" != Linux ]]; then
    echo "This gate requires Linux x86_64." >&2
    exit 2
fi
export HR_V27_HBC="$(realpath "${1:-target/release/hbc}")"
if [[ ! -x "$HR_V27_HBC" ]]; then
    echo "Build hbc first: cargo build --release" >&2
    exit 2
fi
command -v as >/dev/null
command -v ld >/dev/null
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cat > "$tmp/hbc-gnu" <<'WRAPPER'
#!/usr/bin/env sh
exec "$HR_V27_HBC" "$@" --external-as
WRAPPER
chmod +x "$tmp/hbc-gnu"
python3 -u tests/object-array-native/check_a1.py --compiler "$HR_V27_HBC" --direct-members
python3 -u tests/dbf-v0008/check_b13_table.py --compiler "$tmp/hbc-gnu"
python3 -u tests/dbf-v0008/check_b14b_datasource.py --compiler "$tmp/hbc-gnu"
python3 -u tests/dbf-v0008/check_b14c1_datasource_edit.py --compiler "$tmp/hbc-gnu"
echo "PASS V0027 Linux x86_64 (A1 HASM; DBF GNU assembler; no native Windows GUI/RDD validation)"
