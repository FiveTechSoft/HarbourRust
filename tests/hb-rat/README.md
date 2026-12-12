# `hb_RAt`: bounded reverse byte search

Ordinary native Linux in the fixed EN profile. The builtin takes two typed
strings and zero, one or two typed I64 bounds or literal `NIL`. Operands must
be local bindings or literals (constant integer arithmetic is also accepted).
Evaluate calls and other computed operands before passing their results. It finds the
last complete match in the inclusive byte interval and returns its 1-based
byte position or zero. Empty needles do not match. Embedded NUL is a byte.
Bounds default to 1 and the haystack length. A start below 1 becomes 1.
The last possible start offset is `end - needle_length` using the measured
signed 64-bit wrap, capped by `haystack_length - needle_length`; an empty
or inverted interval returns zero. This includes the pinned oracle's
near-minimum-I64 end behavior without permitting out-of-bounds access.

The existing `hb_At` left-to-right evaluation, snapshots and unwind cleanup
are shared. A separate range calculation calls the unchanged `RAt` byte
scanner. User functions and explicitly linked C extensions keep precedence.
No codepage registration, translation or UTF-8 character search is added.
The intact external `utf8at.prg` still does not compile.

Run with the pinned Harbour executable from the corpus inventory:

```sh
python3 tests/hb-rat/check.py --compiler /path/hbc --baseline /path/pre-hb-rat-hbc \
  --reverse-baseline /path/published-hb-rat-hbc \
  --hbmk2 /path/hbmk2 --output /new/output
```

The MIT gate checks exact execution in independent directories, negatives,
linked dispatch and assembly identity for `At`, `RAt` and `hb_RAt`. The
pre-`hb_RAt` baseline proves new admission and keeps `At`/`RAt` assembly
identity; use the published `hb_RAt` build for reverse assembly identity.
The existing mixed `At`/`RAt`/`hb_At` case compares execution in both ELF
modes. `tests/hb-at-break` checks the `hb_At` cleanup pad and fatal boundary.
Two recoverable operand shapes
with known cleanup gaps are rejected; equivalent searches with prebound
operands are measured under both sequence profiles.
