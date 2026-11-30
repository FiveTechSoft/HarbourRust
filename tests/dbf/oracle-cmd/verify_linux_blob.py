#!/usr/bin/env python3
"""Checks the committed Linux DBF blob against its recipe (D6a2): every source_dependencies_sha256 entry
must equal the sha256 of the file in the tree, and asm_sha256 must equal the sha256 of generated/hrdbf_linux.s.
Run from the repository root. Regeneration (needs gcc 11.4.0 Ubuntu 22.04, the recorded compiler):
    python3 tests/generate_linux_asm.py     # rewrites generated/hrdbf_linux.* and recipe.json; then rerun this script and git diff --stat generated/"""
import hashlib, json, sys
sha = lambda p: hashlib.sha256(open(p, 'rb').read()).hexdigest()
r = json.load(open('generated/recipe.json')); bad = 0
for p, h in sorted(r['source_dependencies_sha256'].items()):
    ok = sha(p) == h; bad += not ok; print('OK  ' if ok else 'STALE', p)
ok = sha('generated/hrdbf_linux.s') == r['asm_sha256']; bad += not ok
print('OK  ' if ok else 'STALE', 'generated/hrdbf_linux.s asm_sha256', r['asm_sha256'])
print('compiler recorded:', r['compiler']); sys.exit(1 if bad else 0)
