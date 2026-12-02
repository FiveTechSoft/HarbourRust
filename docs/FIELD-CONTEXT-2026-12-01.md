# Field-context semantics design, 2026-12-01

Design only. No change to hrmacro, compiler, generated assembly, manifests or storage implementation.

Status: proposed + M3 source implementation committed 2026-12-01 (not yet linked: macro blob regen pending). Pinned at HEAD `3e2b1ec0` (2026-12-01); oracle measurements from the same host/date.

## Pinned evidence

- HEAD `3e2b1ec0` (2026-12-01, post dbf-blobs-24 regeneration + new Dyn/count rows): `2d051bfd`/`fd77b4ea` rebuilt both blobs with the pinned toolchains; **both** now contain the D6a work-area table. The "Windows blob predates D6a" statements recorded elsewhere are now stale (relaxed in the follow-up commit).
- PE gate at HEAD: `1957 PASS / 35 known-mismatch / 0 FAIL` (emit-only; no PE execution). Manifest: 658 neg + 1365 positive rows.
- The regenerated blobs carry the current runtime sources (source hashes in `generated/recipe.json` and `generated/windows-recipe.json`).

The oracle captures below are from measuring against `5b0b3309` (pre-rebase), on the same host:

## Oracle measurements (this host, 2026-12-01)

Probes from `tests/dbf/fields/` (built as NTX; this Harbour install has no structural CDX driver).
Byte-exact stdout captures (CRLF-normalized):

**f01_loop** (full iteration plus post-Eof read):

```
         1 ANA           34  1250.50 .T. 01/15/26 |
         2 LUIS          45    -3.25 .F. 12/31/25 |
         3 Ma Jose        7     0.00 .T.   /  /   |
  0     0.00 .F.   /  /   .T. |
```

The fourth line is the post-loop `? EDAD, SALDO, ACTIVO, ALTA, Eof()`: after Eof(), field reads return zero-filled values and Eof() is `.T.`.

**f02_alias** (`clie->nombre, Field->EDAD, CLIE->Saldo, _FIELD->activo, cLiE->ALTA`; dbSkip then `CLIE->NOMBRE, clie->edad`):

```
ANA           34  1250.50 .T. 01/15/26 |
LUIS          45 |
```

Alias names are case-insensitive; `_FIELD->` works.

**f03_scope** (`LOCAL nombre := "local wins"`; `? nombre, CLIE->NOMBRE, "|"`):

```
local wins ANA          |
 34          4 |
```

LOCAL wins over the field. The function-scoped `Edad()` reads the open workarea (`EDAD` = `34`); `Twice()` uses its own local `edad := 2` (`2 * 2 = 4`).

**f04_numeric** (`EDAD + 1, EDAD * 2, EDAD > 40, EDAD == 34, Empty(EDAD), ValType(NOMBRE)`; then dbSkip(2), `EDAD, Empty(SALDO), Empty(ALTA), Empty(NOMBRE)`):

```
        35         68 .F. .T. .F. C |
  7 .T. .T. .F. |
```

After dbSkip(2) the record moves to record 3, `Empty(SALDO)`/`Empty(ALTA)` are `.T.` (zero/blank fields), `Empty(NOMBRE)` is `.F.`.

## Oracle measurements: bare names in macro text (this host, 2026-12-01)

Native Harbour (hbmk2 -gtstd, aarch64), fixture `fields.dbf` (3 records). Byte-exact stdout captures:

| Probe | Contract (byte-exact) |
| --- | --- |
| `&("EDAD")` (record 1) | ` 34` |
| `&("NOMBRE")` (record 1) | `ANA` |
| `&("EDAD + 1")` | `        35` |
| `&("EDAD")` after dbSkip (record 2) | `  45` |
| `private v := 42`; `&("v")` (non-field name) | `        42` |
| `private nombre := "PRIVATE"`; `&("nombre")` (NOMBRE is a field) | `ANA` (field wins over private) |
| `private EDAD := 999`; `&("edad")` (EDAD is a field) | ` 34` (field wins) |
| `LOCAL nombre := "local wins"`; `&("nombre")` (NOMBRE is a field) | `ANA` (LOCAL invisible) |
| `LOCAL ed := 99`; `&("ed")` (no field `ED`) | `BASE/1003  Variable does not exist: ED` (dialog; not completable headless) |
| `&("M->nombre")` (NOMBRE is not a memvar) | `BASE/1003  Variable does not exist: NOMBRE` |

Reading: in macro text, a bare name resolves to **DBF field first**, then MEMVAR (`private`/`memvar` declarations — these are the MEMVAR storage), then **BASE/1003**; explicit `M->` consults **MEMVAR only**; LOCAL/STATIC remain invisible (not a field or memvar → falls through to field/1003). `private` IS a MEMVAR in Harbour (it lowers to `HB_FS_MEMVAR`), not an ordinary LOCAL.

Current `hbc` behavior for these scenarios: macro text bare names resolve through the MEMVAR storage only (`hrmacro_lookup` → `hrmb_get_copy` → `hrmv_get_copy`), so the field-first contract is **not implemented** (the field cases above fail/mismatch today).

**Blocked on this host (honest limit).** f05/f06/f07/f08/f09/f10/f11 trigger the BASE/1002 (alias) and BASE/1003 (field/closed area) error paths. Harbour renders an interactive Quit/Retry terminal dialog on those paths; with no TTY and no stdin the process hangs (measured at the 60s and 120s harness timeouts). The error-path byte-contracts are therefore NOT captured here. They must be run under the `tests/dbf/fields/check_fields.py` harness (Windows/CI host, which strips the alert line) or on native Windows before an error-path change lands.

## Current code state (main @ 3e2b1ec0)

- **Single-workarea adapter.** `dbCommit` admits and ignores its optional integer workarea argument (one workarea adapter). No other operation may silently ignore an area argument either; any such handling is undocumented, not an established contract.
- **Field-by-name resolution is codegen-only.** Undeclared identifiers are rewritten to `dbffieldref` (`src/hbc.rs` `rewrite_field_expr`, ~line 7943) with the alias provenance from the lowercase FIELD_MAP; explicit `alias->name` (~3817) and bare `FIELD`/`_FIELD` and `Field` forms (~3581, ~3770) are parsed; aliases are case-insensitive at compile time and runtime.
- **Work-area selection (D6a) landed in the blobs (2026-12-01) and the stale Windows gates were relaxed the same day** (follow-up commit). `SELECT`/`Select()`/`Alias()`/`Used()`/`dbCloseAll`/`dbsetfound`/`dbaliasexpr` are now admitted on both targets; Windows alias staging is unconditional so alias-by-name resolves. `alias->field` alias-select (D6b enter) remains Linux-only and Windows alias->field reads remain compile-time-only. Remaining state: Windows emit-only (PE gate `1957 PASS / 0 FAIL`), no execution.
- **D6b is not implemented.** `alias->(expr)` (select-evaluate-restore) and field access in a non-selected area are rejected by name on both targets (`src/hbc.rs`, ~8683: "alias->(expr) needs the D6a runtime").
- **MEMVAR context does not do field context.** Explicit `M->` consults MEMVAR only. Bare-name field-vs-MEMVAR precedence is explicitly unresolved: "Unqualified field-vs-MEMVAR precedence remains the work-area resolver's responsibility." LOCAL wins at codegen (measured: f03); a bare name that is neither declared nor a field is a runtime BASE/1003, named and deferred, not an evaluator error.
- The runtime carries the work-area table (`hrdbf_wa_tab`, 8 slots, static) on both targets now; the compiler still emits single-workarea code.

## Named gaps

1. **Bare-name precedence contract in the evaluator.** The oracle (captured above) shows macro-text bare names resolve to **DBF field first**, then MEMVAR (`private`/`memvar` — these are MEMVAR storage), then **BASE/1003**; explicit `M->` consults MEMVAR only; LOCAL/STATIC remain invisible. Note the contrast with ordinary codegen, where LOCAL wins over the field (f03). Today the evaluator resolves bare names through MEMVAR only, so the field-first contract is not implemented.
2. **Alias lifecycle and workarea lifetime.** `alias->(expr)` select-evaluate-restore, field access vs non-selected areas (D6b), `CLOSE DATABASES`, and CLOSE/reopen behavior across areas are all unspecified here. Today: single-area adapter, named rejections for D6b on both targets.
3. **Error contracts for the error paths.** BASE/1002 (alias state) and BASE/1003 (field / closed area) are the Harbour 3.2 contract; this project rejects some of these by name with a compiler error instead of the runtime error. No error-path byte-contract is captured on this host (see below); none may be implemented by guess.
4. **Stale compiler gate — resolved 2026-12-01.** The Windows D6a rejection (see above) predated the blob regeneration; it was relaxed with the PE-gate emit-only evidence, not kept stale.

## M3 implementation status (2026-12-01, source committed)

The bounded first unit above is implemented at the source layer; the macro blob
regeneration is the remaining step (see Named limits).

**Source changes.** The option is wired only in DBF-used macro-mode programs:

- `src/memvar_field_shims.s` (new): `hrm_field_get` - resolves a bare name via
  `hrdbf_app_fieldpos` (ordinal) then `hrdbf_app_get` with `copy=hbc_strcpy`,
  writes the cell {tag,payload} to `&out`, returns HRMV_OK(0) on hit,
  HRMV_UNDEFINED(1) on a miss. Embedded only in DBF-used macro-mode programs
  (it references the DBF runtime symbols, which are absent otherwise).
- `src/hbc.rs`: `macro_helpers(target, dbf_used)` embeds the shim only when the
  program uses DBF; `_start` (Linux + Windows) calls `hrmacro_enable_field`
  after `hrmacro_start` when both macro context and DBF are present.
- `src/hrmacro.c` `hrmacro_enable_field` wires the callback through the
  bridge. The `N_LOOKUP` branch tries the field first: on HRMV_OK the cell is
  decoded (0=int, 1=NIL, 3=logical, 4=string, 12=int when zero decimals);
  on HRMV_UNDEFINED it falls through to MEMVAR exactly as before; on any other
  status it raises the error named for the status. Explicit `M->` (MEMVAR only)
  is unchanged.
- `runtime/hrmembridge.h/.c`: `hrmb_field_fn` typedef, optional
  `field_get` in `hrmb_context`, `hrmb_set_field_get`, `hrmb_field_get`.
  Unwired (NULL) callback reports HRMV_UNDEFINED -> caller falls through.
- Named rejection (fails closed, never a silent NIL): date fields (tag 11) and
  decimal-valued numeric fields (tag 12 with decimals > 0) carry explicit
  messages naming the field; both are declared gaps - a byte-faithful print of
  a decimal/date must route through the DBF render path, which needs a raw
  passthrough of the tag-12/11 cell rather than conversion through INT/DOUBLE.
  See the design doc note at the top for the oracle evidence this follows.

**Gates verified.** Cargo: 133/133. PE gate: `1957 PASS / 35 known-mismatch /
0 FAIL`. ASM gate: macro-only and DBF-only programs are byte-identical to the
pre-change compiler; the macro+DBF asm shows only the two new hunks (the
`hrmacro_enable_field` call in `_start` and the embedded shim). `as` is not
run here; the stale blob makes the macro+DBF link fail with
`hrmacro_enable_field` undefined - the expected pre-blob-regen state.

**Named limits of this change.**
- The macro blob (`generated/hrmacro.s`) is STALE relative to the source
  change. `.github/workflows/macro-blobs.yml` (added same-day) regenerates
  it on the pinned toolchain; until it is run and its work branch is merged,
  macro+DBF programs cannot link. This is the one required step before the
  feature works.
- Execution evidence (Linux/Windows) does not exist on this host (aarch64);
  the four captured scenarios must be differentialed on a native host.
- Error-path scenarios (f05-f11) remain uncapturable here; no error-path
  change was made or may land without Windows/CI evidence.
- The ordinary codegen path (LOCAL wins, field-after) is unchanged; this
  adds the field-first precedence ONLY in the macro-text evaluator.

## Bounded first unit (design only)

Resolve the bare-name precedence contract in the evaluator layer — field first, then MEMVAR, then deferred BASE/1003, explicit `M->` unchanged (MEMVAR only), LOCAL/STATIC invisible — without touching the DBF adapter, the Dyn paths or the manifest, and without changing the ordinal precedence of the ordinary codegen path (LOCAL wins there). Gate: asm diff gate on non-field-context programs (0 diffs), oracle differential of the four captured scenarios on Linux, and a named refusal, not a change, for (a) error-path semantics (needs Windows host evidence). The stale Windows gate was relaxed same-day (emit-only evidence); no further Windows-side action beyond the blob regen is outstanding for D6a.

## Gates

- No manifest re-pin without oracle evidence.
- ASM diff gate: programs without field-context constructs produce 0 diffs (new resolver applies only when relevant).
- Oracle differential on the captured f01/f02/f03/f04 scenarios: byte-exact vs native Harbour (this host) or CI.
- Error-path scenarios (f05/f06/f07/f08): NOT executable on this host (dialog hang) — evidence required on Windows/CI before any error-path change.
- Windows blobs regenerated 2026-12-01 (both exported the D6a table + staging shim); the D6a gating was relaxed same-day with PE-gate emit-only evidence. Windows execution evidence remains outstanding (Wine/native host).

## Named limits

- Structural CDX driver unavailable on this host (probes run as NTX); no error-path evidence here.
- Windows blobs are emit-only until Wine/native Windows passes exist.
- Non-ASCII names, RELEASE masks, ErrorBlock/recovery, unmeasured types: out of scope.
- The MEMVAR `M->` surface is unchanged by this design.
- No code changes in this document.
