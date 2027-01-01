#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
unset PYTHONOPTIMIZE
python3 tests/generate_linux_asm.py
cargo build --release
python3 tests/dbf-v0008/check_v0063_elf.py --compiler target/release/hbc
python3 tests/dbf-v0008/check_v0064_regression.py
python3 tests/dbf-v0008/check_v0065_interop.py "$@"
