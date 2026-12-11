# HBC-SPLIT: lit_origin_names -> src/lit_origin_names.rs (round 203, 2026-12-11)

## What moved

`lit_origin_names` WAS separable whole and moved to new
`src/lit_origin_names.rs` (93 lines, measured: 26-line header
+ 6-line BI1b comment + 61-line fn), same shape as rounds
166-202 (one module per fn, shared module/fn name, `pub(crate)
fn`, free names via `super::` -- here there are none to
import). The BI1b comment moves WITH the fn (round-201
precedent: it describes this analysis itself, unlike the BI1
comment, which stays because it describes the asm
`str_origin_asm` emits -- round-202 precedent). `mod
lit_origin_names;` after `mod lit_origin;` (L178
post-splice). `hbc.rs`: 27,807 -> **27,741 lines** (-66 net:
67 lines removed -- comment + fn -- plus 1 mod line).

The fn (old lines 17334-17394, 61 lines; BI1b comment old
lines 17328-17333): the text-level analysis that fills the
`LIT_ORIGIN` set -- names declared only as `LOCAL name :=
<digits>` (one name per statement) and otherwise used only as
a by-value operand (call argument or arithmetic/comparison
operand). Text-level and conservative: any other appearance
(parameter, loop variable, `@name`, `name :=`, `name++`, `name
+=`, STATIC/PRIVATE/PUBLIC/MEMVAR/FIELD/FOR/DO/RECOVER lines,
`o:name`, `name[`, in a string or comment) removes the name; a
`&` anywhere or a preprocessor directive other than `#include
"hbclass.ch"` disables the whole analysis. The set is consumed
by `lit_origin` (round 202); when a name is in it, Str()/CStr()
skip the +-999999999 range check.

## Audit (~/workspace/hr-gate203/audit203.py, AUDIT203 OK)

Single contiguous span; braces 30/30; `=>` 5 (all inside
`match` arms of the analysis, not a dispatcher); the two
`return res;` are early value-returns from THIS fn itself
(not from a dispatcher -- this is a plain fn move, rounds
201/202 shape, so they move verbatim); the two `continue`
belong to the inner `while j < lb.len()` token loop, which
sits wholly inside the span; the two closures `|c: u8|`
(`isid`) and `|c|` (in `all(|c| c.is_ascii_digit())`) are pure
functions of their parameter and capture nothing, so they move
verbatim (round-120 lesson); capitalized idents are only
`HashSet`, `None`, `Option`, `Some`, `String` (all
std/prelude); no `LIT_ORIGIN`, no `super::` in the body. One
call site: `parse()` L3993, qualified to
`lit_origin_names::lit_origin_names(src)` (L3994 post-splice).
The `lit_origin.rs` header comment that referenced "the BI1b
comment above lit_origin_names in hbc.rs" is updated to point
at the new module (comment-only edit; otherwise it dangles).
Verbatim: **0 lines different** (inverse check in `move203.py`,
BEFORE writing `hbc.rs` -- round-122 lesson).

## Coverage: PASS, in both modes, before and after

`probe203.py` (PROBE203 OK; 332 probes: 12 new p203 + 320
controls p202...p169; `probe203-before/` vs `probe203-after/`
byte-identical excluding `.bin`/`.exe`, round-129 lesson).
Marker (whole file): `ja hbc_str_origin_limit` -- 1 per
checked Str()/CStr() call, 0 when the name is in the set
(`lea 999999999(%rdi), %r9` counts identically, cross-checked
in `measure203.py`). All counts and outputs measured on the
before binary, mode-stable:
- p203-lit: baseline, `LOCAL n := 12345`, `? Str(n)`: ja 0.
- p203-macro: a real macro-eval `? &( "1" )` anywhere disables
  the WHOLE analysis: ja 1.
- p203-assign / -inc / -plusassign: `n := n + 1`, `n++`,
  `n += 1` remove n: ja 1 each.
- p203-forvar: `FOR m := 1 TO 3` removes m (FOR line), n stays
  lit: ja 1 (m's Str only).
- p203-two-names: `LOCAL n := 12345, m := 678` is not an exact
  one-name declaration: ja 1.
- p203-include: `#include "hbclass.ch"` is the allowed
  directive, analysis still runs: ja 0.
- p203-callarg: n as a call argument `F(n)` is a by-value
  operand, keeps n lit: ja 0.
- p203-strlit: the name inside a string `? "n"` removes n:
  ja 1.
- p203-param: `FUNCTION F(n)` -- a parameter appearance
  anywhere in the text removes n globally: ja 1.
- p203-cstr: `? HB_CStr(n)` with lit n: ja 0.

## Three findings about the fn's guards (pre-existing, NOT regressions)

All measured on the before binary, in both modes. The fn
receives the POST-preprocessor source (`parse(&src)` is called
after `pp::process`, hbc.rs L26079), so:
1. A `&` inside a COMMENT or a `#define` line never reaches
   the fn: pp strips comments and consumes/rejects every
   directive except the allowed `#include "hbclass.ch"`
   (measured ja 0 for both; `#pragma pack(1)` is rejected by
   pp, `#foo` is an unknown directive, `#command` is consumed).
   The disabling branches are exercised by real macro-eval
   `&(...)` in code; the directive guard is defensive in
   practice.
2. The `@name` removal branch is unreachable for lit
   candidates: `@n` of a typed int is rejected at the call
   ("argument 1 of `f` must be a dynamic value, got an
   integer") -- byref requires Dyn, lit-origin requires a
   typed `LOCAL name := <digits>` decl.
3. None of this is of the moved fn's doing: the fn is correct
   as written; the guards are conservative by design. Fixing
   or removing them is a separate change.

## Incident: the call site is BEFORE the splice (lesson of this round)

The first run of `move203.py` aborted on its own assert:
it computed the post-splice call-site index as
3992 - 67 + 1 = 3926, but the call site (`parse()`, L3993)
sits BEFORE the fn definition (L17334) in the file, so the
deletion does not move it at all -- only the mod-line insert
at L177 shifts it by +1, to L3994. The abort happened BEFORE
`hbc.rs` was written (round-122 lesson working as intended);
the module file had already been written and was verified
correct (93 lines, inverse check 0 lines different). Fixed
the index to 3993 (0-based) and re-ran clean.
LESSON: before computing a shifted call-site index, check
whether the call site is before or after the splice -- a fn
defined late in hbc.rs is usually CALLED from much earlier
in the file (`parse()` is at L3993, the BI1 cluster at
L17328+). The byte-offset check settled it: the call site is
at byte 255254, the BI1b comment at ~byte 1074000.

## Assembler gate: PASS, 827/827 in both modes

`gate203.sh` on `list203.txt` (copied from round 202; the
LIST default was corrected to `list203.txt` before running --
round-131 lesson): 827 programs, 643 with `.s` in
--instrument, 645 in normal, **0 differences**. Before binary
`d0fd9594...` (same sha as the round-202 after binary -- the
tree was unchanged between rounds), after binary
`9bfd9981...`.

## General verification (rustc 1.100.1, logs in ~/workspace/hr-gate203/)

- Build OK in 1m28s, **9 warnings** (`build203-after.log`;
  before binary built with a full rebuild, `touch src/*.rs`,
  round-129 lesson, in 1m26s, `build203-before.log`).
- `cargo test --release`: **142/142** (`cargotest203.log`).
- `tools/audit_labels.py`: 0 collisions (539 templates, 1593
  occurrences, unchanged vs rounds 201-202).
- Hello byte-exact (50 bytes), t1711 byte-exact (41 bytes),
  t1523 (73 bytes), t1534 (26 bytes), before vs after
  identical in both modes (`byteexact203.log`).
- Manifest `--instrument`: **2010/2010**, header `instrument
  true`, row-audited (2015 lines = 5 + 2010 rows, all
  `pass=true`, `gen/linux-full-instrument-r203/`).
- Manifest normal (`--normal`, header `instrument false`):
  **2009/2010**; 2015 lines; only FAIL
  `tests/t230_registry_guard.prg`, the known instrument-only
  guard (`gen/linux-full-normal-r203/`).
- Remote verified at start and end: `544247a`, no changes; no
  rebase or merge. No commit, no push. README and
  `docs/BASELINE-2026-11-13.md` intact.

## Changes and accumulated patch state

- New module `src/lit_origin_names.rs` (93 lines) and new note
  `docs/HBC-SPLIT-LIT-ORIGIN-NAMES-2026-12-11.md`. `hbc.rs`
  changes: 1 mod line + the qualified call site + the removed
  comment/fn span. Comment-only edit in `src/lit_origin.rs`
  (header reference to the moved BI1b comment).
- On top of `1a92ed0` (tree identical to remote `544247a`),
  uncommitted: 4 modified files (`src/hbc.rs`,
  `src/cg_bin_expr.rs`, `src/cg_cstr_dyn.rs`,
  `src/cg_str_dyn_helper.rs`) + 3 new modules + 3 new notes
  (9 git status entries; gen/ ignored). Rounds keep
  accumulating locally; the next push is prepared with another
  rebase over remote main.
- Next candidate: the next codegen fn after `lit_origin_names`
  in hbc.rs order: `str_origin_asm` (L17329 post-splice),
  then `ovf_label` / `ovf_jump`.
