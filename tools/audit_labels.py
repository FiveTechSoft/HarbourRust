#!/usr/bin/env python3
"""Audit fresh_lbl() label templates in src/*.rs for name collisions.

A label is a literal prefix plus one or more counter slots written as
`{name}` (Rust format) or `@K@` (manual substitution), all fed by the
single global counter `fresh_lbl()` (src/hbc.rs). Two templates collide
when some counter assignment renders both to the same assembly label,
which makes `as` fail with "symbol ... is already defined".

Two such collisions were found and fixed in December 2026 (see
docs/LABEL-COLLISION-AUDIT-2026-12-08.md):
  - AFill `.Lft@K@` vs `.Lft2@K@` (k=4 vs k=24 both render `.Lft24`);
  - Dyn `.Lcsi{k}` vs `.Lcsi1{k}` / `.Lcsi2{k}` (k=8 vs k=28 both
    render `.Lcsi28`).

Checked two ways:
  (a) brute force: render every template with k in 0..999 (1 slot),
      0..99 x 0..99 (2 slots), 0..29^3 (3 slots), collect duplicates;
  (b) syntactic: template A can collide with B if one literal prefix
      extends the other by digits only (unbounded-range check).

Usage: python3 tools/audit_labels.py [--root <repo-root>]
Exit 0 when no collision is found, 1 otherwise.
"""
import argparse
import collections
import itertools
import pathlib
import re
import sys

# Slots that hold strings, not counters, and are therefore not part of
# the fresh_lbl() namespace.
STRING_SLOTS = {"fname", "name", "cls", "m", "func", "s", "id", "tag"}

TOK_RE = re.compile(r"\.L[A-Za-z0-9_]+(?:\{[^{}]*\}|@K@)?")


def collect(root: pathlib.Path):
    templates = collections.Counter()
    for path in sorted((root / "src").glob("*.rs")):
        text = path.read_text(errors="replace")
        for m in TOK_RE.finditer(text):
            tok = m.group(0)
            slots = re.findall(r"\{([^{}]*)\}", tok)
            if not slots and "@K@" not in tok:
                continue  # fixed label, not a fresh_lbl() template
            if any(s in STRING_SLOTS for s in slots):
                continue
            skel = re.sub(r"\{[^{}]*\}", "{}", tok).replace("@K@", "{}")
            templates[skel] += 1
    return templates


def render(skel, ks):
    out = skel
    for k in ks:
        out = out.replace("{}", str(k), 1)
    return out


def brute_force(templates):
    seen = {}
    collisions = set()
    for skel in templates:
        n = skel.count("{}")
        ranges = (
            [range(1000)]
            if n == 1
            else ([range(100)] * 2 if n == 2 else [range(30)] * 3 if n == 3 else None)
        )
        if ranges is None:
            print(f"SKIP (>{3} slots): {skel}")
            continue
        for ks in itertools.product(*ranges):
            r = render(skel, ks)
            if r in seen and seen[r] != skel:
                collisions.add(tuple(sorted((seen[r], skel))))
            else:
                seen.setdefault(r, skel)
    return collisions


def syntactic(templates):
    def split1(skel):
        i = skel.index("{}")
        return skel[:i], skel[i + 2 :]

    singles = [s for s in templates if s.count("{}") == 1]
    found = set()
    for a, b in itertools.combinations(sorted(singles), 2):
        pa, sa = split1(a)
        pb, sb = split1(b)
        for (p1, s1, p2, s2) in [(pa, sa, pb, sb), (pb, sb, pa, sa)]:
            if p2.startswith(p1) and p2[len(p1) :].isdigit() and sa == s2:
                found.add(tuple(sorted((a, b))))
    return found


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", default=str(pathlib.Path(__file__).resolve().parent.parent))
    a = ap.parse_args()
    templates = collect(pathlib.Path(a.root))
    print(f"distinct templates: {len(templates)}")
    print(f"total occurrences: {sum(templates.values())}")
    bf = brute_force(templates)
    print(f"brute-force collisions: {len(bf)}")
    for x, y in sorted(bf):
        print(f"  COLLIDE: {x!r} <-> {y!r}")
    sy = syntactic(templates)
    print(f"syntactic collisions: {len(sy)}")
    for x, y in sorted(sy):
        print(f"  SYN-COLLIDE: {x!r} <-> {y!r}")
    return 1 if (bf or sy) else 0


if __name__ == "__main__":
    sys.exit(main())
