# DBF arc plan (USE / FIELD / GO / SKIP / EOF / BOF / REPLACE / APPEND; INDEX out)

Status: PLAN ONLY, no code. Base c268ffe6 (main with S14a/S16/S16b/S17a published). Oracle = harbour/core pin 694428e1 binary only.

## 1. What the runtime already covers (read from docs/DBF-*.md, src/hbc.rs dbf_result, runtime/, tests/dbf/)
- Function surface (one workarea, Linux + Windows x86-64, tag 12 cell): dbUseArea (SIX explicit args, literal new-area, literal DBFNTX/DBFCDX, literal alias, shared=.F., literal readonly), dbCloseArea, dbGoTop, dbGoBottom, dbGoto, dbSkip(n), RecNo, LastRec, Bof, Eof, Deleted, FieldGet, FieldPut, FCount, dbAppend, dbDelete/dbRecall/dbCommit (D6, Windows landed), dbSetOrder, dbSeek, Found, OrdListAdd/OrdListClear, NTX write (D7 landed), CDX read, CDX write fail-closed.
- Language surface: `REPLACE f WITH e`, `alias->field`, `FIELD->name`, bare field identifiers (lowered to dbffieldref at run time, declared variables win), Harbour runtime errors BASE/1003 and BASE/1002.
- Types: C N L D, version-03 tables. Memo, multiple work areas, alias selection, shared open, locking, SET DELETED/FILTER/RELATION: not implemented.
- Code: runtime/hrdbf.c, hrdbf_write.c, hrdbf_app.c, hrdbf_file_*.c, hrntx.c, hrcdx.c (own MIT, "port of OpenADS" for write encoders). Gates: tests/dbf/* (oracle differential, several Windows/Wine only).
- NOT covered (census, token-shape + a stripped-copy re-scan, no source read) for the 27 identifier-led first blockers:
  USE x [NEW] [ALIAS "a"] [EXCLUSIVE] (10 tests), FIELD a,b,c declaration (4), REQUEST name (3), plus the rest (ANNOUNCE, ACCEPT, KEYBOARD, SAVE TO, DECLARE, memvar/alias->name forms).
  After removing the USE/FIELD/REQUEST/ANNOUNCE lines from a COPY of each test, the next blockers are: COUNT TO (dbeval), CLOSE (aliaslck), INDEX ON (ntx, wcecon), SORT TO (sortbug), REPORT FORM (rpt), LABEL FORM (lbl), alias->(expr) call (dbf, largefil), SAVE TO ALL (memfile), dbinfo() (dbi), setcolor (browse), hb_gtversion (gfx2), AScan on non-variable (hsx), `@` (getblock), Version() (use). So honest forecast: D1 USE+FIELD+REQUEST alone unlocks 0 to 1 originals (aliasrt is the only one whose next line (REPLACE alias->field) is near the surface); each later package unlocks 1 to 2. The arc is infrastructure, not a quick census win.

## 2. Minimal data model (target)
- Work-area table: N areas (start 8, grow later), each = the existing tag-12 cell state (file handle, header, record buffer, recno, bof/eof, found, order list) + alias + flags. Selected-area index. Today's single global becomes area[0]; every existing entry point stays byte-identical when the program uses one area (asm gate proves it; the table is behind a sticky "multi-area" flag set in the CHECKER like previous runtime-template gating).
- Alias resolution: uppercase file stem unless ALIAS given; duplicate alias = oracle error (probe). `alias->field`, `alias->(expr)` select-evaluate-restore.
- FIELD declaration: a compile-time name list that makes bare identifiers resolve to the current-area field BEFORE memvars/globals in that function (Harbour rule, probe precedence); `FIELD a IN alias`.
- REQUEST: compile-time accept of known RDD / function names; unknown name rule from probe (hbmk2 link error vs compile accept).
- Out of scope in this arc: INDEX ON / SET INDEX / SEEK commands (D7 NTX stays as is), memo files, locking, SORT/TOTAL/REPORT/LABEL/COPY/APPEND FROM (the 4 filename-word tests need COPY TO / APPEND FROM / SDF / DELIMITED: later arc).

## 3. Oracle probes per rule (written BEFORE each package, saved under probes/ with the program source)
USE: default extension (.dbf), default driver (DBFNTX?), default EXCLUSIVE vs SHARED, alias default and uppercase, NEW vs current area, missing file error text and Alias(), duplicate alias, `USE` alone closes, ALIAS/READONLY/SHARED/EXCLUSIVE clause order, `USE (cExpr)` and `USE &mac` (macro form = limit), `USE x VIA "DBFNTX"`.
FIELD: precedence vs LOCAL/PRIVATE/STATIC, FIELD in a function with no area (BASE/1003), FIELD x IN alias, redeclaration, FIELD named like a function.
REQUEST: known RDD names, user function names, unknown.
GO/SKIP/EOF/BOF: GO TOP/BOTTOM/n/RECORD, SKIP/SKIP n/SKIP -n at both ends (Bof/Eof after, RecNo = LastRec+1), GO past end, empty table.
REPLACE/APPEND: APPEND BLANK defaults per type, REPLACE multi fields, with alias->, REPLACE with wrong type (error code), READONLY write (DBFNTX/1025 already pinned).
Multi-area: SELECT n / SELECT alias / SELECT 0, Select(), Alias(n), Used(), area numbers after USE NEW and CLOSE, `alias->(expr)` restoring the selected area, closing the selected area then Select().

## 4. Package order (one rule family each; each: probes first, asm gate 0 diffs, DBF differential gate, reviewer C2)
D0  scout/inventory doc + probe harness: tests/dbf/oracle-cmd (builds anonymized fixtures with MY OWN generator, runs the oracle, compares). No compiler change.
D1  `USE <file> [ALIAS a] [NEW] [EXCLUSIVE|SHARED] [READONLY]` and bare `USE`, desugared to the existing dbUseArea/dbCloseArea; literal file/alias only; everything else a named rejection. Single area only: `NEW` on an empty session and `USE` after USE (oracle: closes the current one) are the two accepted shapes.
D2  FIELD declaration + resolution precedence (compile-time only).
D3  REQUEST accept list.
D4  GO/GOTO/SKIP/GO TOP/BOTTOM commands, BOF/EOF/RECNO/LASTREC sentinels (thin desugar onto existing calls, edge probes at ends).
D5  APPEND BLANK, REPLACE multi-field and ALIAS-> forms, DELETE/RECALL commands (function level exists).
D6  work-area table (N areas, SELECT, Select(), Alias(), Used(), USE NEW with several areas, alias->(expr)). The risky package: runtime struct change, Linux and Windows blobs. Split by evidence: D6a table + SELECT, D6b alias->(expr).
D7  COUNT/SUM/LOCATE/CONTINUE (dbeval, simple scans); CLOSE DATABASES/ALL.
Later and separate decision: INDEX ON / SET INDEX, COPY/APPEND FROM/SDF/DELIMITED (the filename words), SORT, REPORT/LABEL.

## 5. Sharing the DBF format with OpenADS without copying GPL
- Harbour: oracle only. No Harbour source is opened, copied, or translated (standing rule; same black-box discipline as TRANSFORM/Round clean rooms). Probes are programs run through the pin binary.
- OpenADS: MIT since 2026-11-16 (fc792b7), relicensed so HarbourRust can reuse its DBF semantics; decision recorded in memory (openads-mit-relicense): ONE DBF source of truth. Plan: the DBF byte-level rules (header, field descriptors, record flag, append, numeric/date/logical encoders, NTX/CDX structures, locking offsets) are specified once in a spec doc docs/DBF-FORMAT-SPEC.md derived from OpenADS (MIT, attributed, commit-pinned) and from oracle byte comparisons; hrdbf*.c implements that spec in HarbourRust's C scaffolding (current step (a)); the later Rust port (b) implements the same spec. Each file header names its provenance (OpenADS commit or oracle probe) and carries the MIT notice; no OpenADS code is vendored unless Antonio decides (c).
- Shared conformance: the fixtures generator and the oracle differential cases live in a neutral directory both repos can use (tests/dbf-shared/: generator + expected bytes), so OpenADS and HarbourRust run the SAME vectors. Pushing anything into FiveTechSoft/OpenADS is outside my remit unless the user says so (token scope is his decision); I only propose the layout.
- Data hygiene: fixtures are synthetic (generated by my own mk_fixture with invented names/numbers, fixed seed); no customer data (rule harbourrust-no-customer-data; M_CLIE.DBF never enters). Acceptance programs keep only code, never his tables. Each fixture README says "synthetic".

## 6. Risks and open points to settle before D1
1. Windows blobs (hrdbf_embedded_windows.c, regenerated through the pinned dbf-blobs workflow with mingw) and Linux embedded C: confirm how a runtime change reaches both targets before D6 (D1-D5 should need no runtime change).
2. The Windows-only parts of the DBF gates (Wine) are not runnable in my workspace: they gate on Linux oracle differential only; Windows evidence stays emit-only unless the bridge runs Wine.
3. Default driver / EXCLUSIVE defaults are probe results, not assumptions; if the oracle default RDD is DBFNTX and the existing adapter only admits literal DBFNTX/DBFCDX, USE inherits that limit.
4. One census-honest expectation: this arc is multi-package; the first unlocks appear at D5-D7. Ask: approve the order, or reorder D6 earlier if you want multi-area first.
