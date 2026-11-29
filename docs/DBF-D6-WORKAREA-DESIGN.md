# D6 design note: work-area table and the Windows/Linux blobs (written before D4)

Status: design only. No code. Applies to D6 (multi-area). D1-D5 do not touch the runtime.

## 1. What exists today (read from our own code)
- One global area: `hrdbf_app_state.area` (runtime/hrdbf_app.c) of type `hrdbf_area` (runtime/hrdbf.h).
  `hrdbf_area` holds `fields[2046]` (16 bytes each, about 32.7 KB) plus header counters and a 160-byte
  diagnostic. It lives in static storage on purpose: the runtime is freestanding (no libc, no stack probes,
  no `__chkstk` on Windows), so no frame may hold an area.
- Compiled programs call the runtime with no area argument. The area is implicit, so the compiler ABI
  does not carry an area index. Aliases known at compile time are in `DBF_ALIASES` (literal alias checks only).
- Linux and Windows runtime code reaches programs as embedded assembly blobs
  (`runtime/hrdbf_embedded_linux.c`, `..._windows.c`, output in `generated/`), regenerated only by the
  pinned workflow `.github/workflows/dbf-blobs.yml` (Ubuntu gcc 11.4, mingw-w64 gcc 10 posix).
  `generated/*recipe.json` records a sha256 per source dependency, so ANY edit of hrdbf*.c/h invalidates
  both blobs until the workflow reruns.

## 2. Target struct (D6a)
```
#define HRDBF_NAREAS 8                 /* start small; static */
typedef struct { hrdbf_area area; char alias[64]; unsigned char used, readonly, shared; } hrdbf_wa;
static hrdbf_wa hrdbf_wa_tab[HRDBF_NAREAS];
static unsigned hrdbf_wa_cur;          /* 0-based selected slot */
```
- Every existing entry point replaces `&hrdbf_app_state.area` by `&hrdbf_wa_tab[hrdbf_wa_cur].area`
  through one inline accessor, so single-area behaviour is byte-identical when only slot 0 is used.
- Write/index state that is now global (`hrdbf_app_state` record buffer, NTX/CDX order list, dirty flag) moves
  into `hrdbf_wa` too; otherwise a SELECT leaks the old area's pending write. This is the main risk.
- New entry points only (no signature change of the old ones): select(n), select_alias(ptr,len), select(),
  alias(n), used(alias). Compiled code reaches them by new symbols, so old programs emit unchanged asm.
- Size: 8 x about 33 KB = 264 KB of .bss. Linux: no issue. Windows PE: bss counts in SizeOfUninitializedData;
  the PE writer must reserve it (check the existing section sizing before D6a; this is a compiler change in
  the PE emitter, not only a blob change).

## 3. Blob impact and how a change reaches both targets
1. Edit runtime sources (D6a only).
2. Both blobs go stale (recipe hashes). The workflow regenerates them on pinned toolchains; I cannot run
   mingw here, so Windows blob output is verified by the bridge/CI, not by me. Linux blob I can regenerate
   only if the pinned gcc 11.4 is present; if not, same path through the workflow.
3. Gates for D6a: Linux oracle differential (tests/dbf/check_oracle.py) must stay at its current pass count;
   asm gate on programs that do not use areas must show 0 diffs (new symbols only appear when used);
   Windows evidence stays emit-only until the workflow's blobs land.
4. Delivery: D6a ships the runtime patch, a request to run dbf-blobs, and the blob commit is a separate
   follow-up package from the bridge. I do not push or run the workflow myself.

## 4. D6 split
- D6a: table + SELECT n / SELECT alias / Select() / Alias() / Used(), USE NEW into the next free slot, area
  numbers after USE NEW and CLOSE (oracle probes first). Slot 0 behaviour unchanged.
- D6b: `alias->(expr)` select-evaluate-restore, `alias->field` against non-selected areas (today the
  compile-time alias check only knows the open one).
- D6c: CLOSE DATABASES / closing the selected area then Select().
Not in D6: locking, shared opens, RELATION, FILTER.

## 5. What D1-D5 must not do (so D6 stays cheap)
- No new global runtime state keyed to "the" area; keep all new compile-time state per function.
- D1 `USE ... NEW`: before D6, NEW on an already-open area is a named rejection (no silent reuse of slot 0).
- Keep `DBF_ALIASES` as a compile-time list; D6b generalises it, D1 must not hard-code single-alias rules.

## 6. Open questions for D6a (answer by oracle probe, not assumption)
Maximum areas in the pin (Select numbers up to 250 or more?); default alias for names with dots/digits;
behaviour of SELECT of an unused area; area number reuse order after CLOSE.
