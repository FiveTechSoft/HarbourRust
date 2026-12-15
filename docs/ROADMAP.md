# Roadmap and current limits

This is an index of agreed work, not a completion percentage or a claim that
an entire Harbour application already runs unchanged. Detailed scope and
evidence live in the linked records. No delivery dates are promised here.

## Published source checkpoint: 2026-12-09

Checked against main `dace2f7115eb7479dbcb6749e62ba775730ea5e6` (tag
`v0.11.7`). "Published" here means source in main, not that every downloadable
compiler or release asset has been rebuilt. Tests under Wine, external GAS, the
internal executable writers and native hardware are distinct evidence.

| Unit in main | Commit | Admitted scope and remaining limits |
| --- | --- | --- |
| M2 catalog reaches eight builtins | `eeb71d24`, `f735178b`, `773df32e` | Chr/Asc (IDs 4/5), Space (ID 6) and Left/Right (IDs 7/8) join Upper/Lower/Round on the M2 dispatcher (`runtime/hrmacro.c`). Oracle-measured argument classes and BASE/11xx error texts; the rest of the catalog remains unbuilt. Space and Left/Right were source-only until 2026-12-09 (the embedded blob was stale); the blob was regenerated, a Left/Right shim payload bug fixed, and both verified on native Windows PE. BASE/1108/1109 remain unconfirmed against the oracle. [Space record](MACRO-M2-SPACE-2026-12-07.md), [Left/Right record](MACRO-M2-LEFT-RIGHT-2026-12-07.md). |
| Oracle error format for NIL operands | `00925416`, `f3c8ff46`, `0c93ea80` | RT-1..3: stderr oracle-format errors for NIL operands of arithmetic/ordering, ++/--, conditions, builtins and string concatenation. ELF only; PE64 and macho untouched. |
| dbCreate statement | `a1922c3e` | Literal file name and literal field rows write the oracle's DBF header. |
| TOK-2 member-slot stores | `3256604c` | Member-slot array stores, SETGET, `METHOD Class:Name` header, inline member assignment value, skipped message arguments, chained literal array stores. |
| THREAD STATIC | `8dd7aa4d` | TSTATIC-2: module-scope THREAD STATIC rides the module-static route (TSTATIC-1 landed earlier). |
| Built-in standard headers | `f83a1e24`, `6459a96b` | HDR-1/2: fourteen standard headers built in as data; names public, values probed on the oracle. |
| hbmk2 mode widened | `71d3a029` | HBMK-1: several .prg units, @list files and no-effect options. Still not Windows and not .hbp/.hbc projects. |
| Multi-unit builds | `11fbdc86` | MULTI-1: `--with=unit.prg` links extra source units into the build. |
| D6a work-area table | `730ca489`, `ce57eba9` | Eight-slot work-area table, SELECT/Select()/Alias()/Used()/CLOSE DATABASES, USE NEW; Linux blob regenerated, Windows alias staging unconditional but emit-only (PE gate 1957 PASS / 0 FAIL), no Windows execution. [Field-context record](FIELD-CONTEXT-2026-12-01.md). |
| D6b alias->field | `800beeee` | `alias->field` and `alias->(expr)` select the alias's own area on Linux, restored after the access; Windows alias->field reads remain compile-time-only. |
| D7 query commands | `aac5b860` | COUNT, SUM, LOCATE, CONTINUE expanded over SKIP loops; LOCATE sets Found(). |
| D7/D7b index maintenance on write | `47c7bbd9`, `fa5899e2`, `ae7ce1b5`, `1c426d3d`, `2a10dc2d`, `06bbd293` | NTX and CDX index updates on write via bounded rebuild; structural CDX opens on a writable open; differential gate; Windows calling-convention and flush fixes. Locking (RLock/FLock) remains explicitly out of scope (`src/hbc.rs`). |
| MEMO-1 memo tables | `a3a133e7` | dBASE III memo tables (0x83 + .dbt) read-only on Linux; Windows blob unchanged. |
| DEL-1 SET DELETED | `dfe12029` | SET DELETED / Set(11) for DBF reads in physical order, Linux. |
| Windows DBF runtime corrections | `36579161`, `69fc8390`, `d13f5f75` | SELECT() crash fix (missing hrdbf_app_* defines in the Windows unity build), Win64 ABI fixes (ALIAS() struct-return, six symbols), SELECT() regression test. |
| Label-collision audit | `45f6b8ca`, `d2f3ee1b` | Audit script and t1711 fixture; AFill/Dyn label collisions fixed; [inherited-failures record](INHERITED-FAILURES-2026-12-08.md) closed. |

None of these rows establishes that a full ERP application runs. The ERP
battery repeat (issue #1), DBF locking and the real-application goal below
remain open.

## Previous published source checkpoint: 2026-11-16

Checked against main `5cdc4d50dbef708802b4611e65569362ea334b8b`.
"Published" here means source in main, not that every downloadable compiler
or release asset has been rebuilt. Tests under Wine, external GAS, the
internal executable writers and native hardware are distinct evidence.

| Unit in main | Commit | Admitted scope and remaining limits |
| --- | --- | --- |
| MEMVAR ownership bridge B1 | `89b6389a` | Context-owned storage and compiler export; isolated bridge, not frontend completeness. [B1 record](MEMVAR-OWNERSHIP-BRIDGE-B1-2026-11-15.md). |
| Scoped MEMVAR/evaluator integration B2 | `6f3927f` | PRIVATE/PUBLIC scope, inherited bindings, supported strings/floats and staged parse/fold/runtime. No field context, non-ASCII names or recoverable raise. [B2 record](MEMVAR-MACRO-B2-2026-11-15.md). |
| PE fixed-base policy | `6e18360` | Disables ASLR flags when no relocation directory is emitted, preserves NX. Not general relocation support. [PE record](PE-FIXED-IMAGEBASE-2026-11-15.md). |
| Windows QOut newline | `189ded9` | CRLF for QOut newlines only, not every output operation. |
| Evaluator/native-Windows corrections | `4d22971` | Shared evaluator semantics and Windows crash correction; [runtime record](MACRO-M1-RUNTIME-2026-11-15.md). |
| Native Windows battery row support | `d0b102a` | Runner accepts posx2/streams2. Runner support alone is not proof that every row passes. |
| M2 first builtin dispatch unit | `5cdc4d50` | Upper/Lower/Round through owned argument cells and production helpers. ASCII case, maximum 64 arguments, truncated Round decimals -15..15, terminal-only errors. Other names remain explicit limits. [M2 record](MACRO-M2-2026-11-16.md). |
| Windows read-only DBF/NTX/CDX | `a1812d5` | Bounded reader in main, not a write-capable RDD. [Windows reader record](DBF-WINDOWS-READONLY.md). |
| Omitted output argument | `a278b69` | Derives a case-preserving executable name from the input stem; .exe on the Windows target. Explicit output names are preserved too. |

The B1/B2 records retain dated package-stage wording and measurements. Their
reachable main commits above establish source publication; their limits and
test descriptions still matter. M2's full 1743-row comparison on each target
had zero raw BASE regressions, not a blanket raw-green manifest: inherited
fixture mismatches and 12 compile-blocked PE positives remain documented in
its record. No project-completion percentage follows from those counts.

## Immediate macro sequence

1. **Extend the builtin catalog on the M2 dispatcher.** The catalog now
   reaches eight builtins (Upper/Lower/Round, Chr/Asc, Space, Left/Right;
   IDs 1-8 in `runtime/hrmacro.c`); it is not the whole catalog. Select the
   next bounded unit from measured coverage and dependencies, then repeat
   oracle, ownership, error ordering, ABI, limits and regression review
   before publication. No fixed order for the remaining individual builtins
   is promised here.
2. **Field-context semantics (M3)** remain separate: the design record
   [FIELD-CONTEXT-2026-12-01](FIELD-CONTEXT-2026-12-01.md) captures the
   field-first bare-name contract, the D6a/D6b work-area landings and the
   remaining gates. The bounded first unit — field-first resolution of
   macro-text bare names through an optional DBF callback — landed at the
   source layer (`fb57f37a`) and its macro blob was regenerated 2026-12-09;
   it is wired only in DBF-using programs, rejects N fields with decimals and
   D fields by name, and has no dedicated test program yet. Windows alias->field
   execution remains emit-only (D6a) and the BASE/1002/1003 error contracts are
   uncaptured. The scoped MEMVAR context alone does not implement them.
3. **Later macro forms (M4)** include assignments and array/hash/codeblock
   literals. TOK-2 member-slot stores, SETGET and `METHOD Class:Name` headers
   plus TSTATIC-1/2 THREAD STATIC have landed; user-code calls, recoverable
   ErrorBlock/BREAK/RECOVER and thread context propagation are not unlocked by
   them. Their scope and order need separate measured units, not an implied
   grant of general macro compatibility.

This records the macro lane without replacing the application/DBF goals
below or claiming that their independent work has been completed.

## Application and DBF milestones

1. **Windows read-only DBF/NTX/CDX adapter: source published, bounded.** Keep
   the single-area, six-argument shared=.F./readonly=.T. reader subset,
   explicit index opening and ASCII path contract. No writes, structural
   CDX autoopen or general RDD compatibility is implied. See [Windows adapter
   scope and evidence](DBF-WINDOWS-READONLY.md), [DBF](DBF-READONLY.md),
   [NTX](NTX-READONLY.md) and [CDX](CDX-READONLY.md). Adapter execution evidence
   is under Wine11, not native Windows certification. This does not establish
   that a customer's DBF or a full tstseek/USE NEW SHARED program works.

2. **Repeat the ERP coverage battery with the current compiler.** Re-run the
   probe kit from the still-open [Windows ERP coverage issue #1](https://github.com/FiveTechSoft/HarbourRust/issues/1)
   and retain the exact compiler version/hash, toolchain, original probe
   sources, stdout/stderr/exit status and real Harbour oracle for each case.
   Reconcile results with the issue's historical baseline, distinguishing
   exact matches, mismatches, explicit unsupported cases and runtime failures.
   The original issue measured an older compiler on native Windows11; a new
   Wine run must be labelled separately and cannot replace that platform
   evidence silently. Do not mark the issue resolved just because individual
   functions or the DBF adapter have landed. The generic probe kit, not private
   ERP source, is the intended first input; recovering the original kit and
   agreeing the repeat environment are prerequisites to a full-battery claim.
   As of 2026-12-09 the issue remains OPEN; the newest run recorded on it
   tested v0.11.1 and no repeat with a newer compiler is recorded here.

3. **DBF writes, index updates and locking.** Record writes (REPLACE, APPEND
   BLANK, DELETE/RECALL command forms), record-state flags (dbDelete/dbRecall/
   dbCommit), the D7 query commands and NTX/CDX index maintenance on write have
   landed in main (see the 2026-12-09 checkpoint). The opt-in `--harbour-rdd`
   mode (`8fbc6bad`; Windows, requires a Harbour 3.2 install and gcc) serves
   reads, writes, memos, index creation with VM-evaluated keys, seeks and
   several work areas behind the same seam, byte-checked against Harbour 3.2 by
   `tests/dbf/harbour-rdd/`. **Locking remains open:** RLock/FLock and the file
   lock protocol are explicitly outside the landed increments (`src/hbc.rs`),
   and Windows write execution evidence is still limited (D6a Windows is
   emit-only). The read-only snapshot adapter alone is not a write-capable RDD
   or a locking implementation. See the current exclusions in
   [DBF](DBF-READONLY.md), [NTX](NTX-READONLY.md) and
   [CDX](CDX-READONLY.md). No general locking support is claimed now.

4. **Compile and run a real Harbour application on Windows without rewriting
   its code.** This is the application-level goal, not a capability already
   established by small probes or hand-ported routines. Select a concrete
   application with permission to test it, record its unmodified source and
   dependencies, and compare actual behavior with real Harbour on Windows.
   Missing language, library, RDD, GUI or C-extension dependencies remain
   explicit blockers rather than reasons to silently rewrite the application
   into a smaller subset. Completion requires application execution evidence,
   not compilation alone. This goal does not promise general compatibility
   with every Harbour/FiveWin application.

## Other recorded work and boundaries

- **Embedded C in PRG files:** `#pragma BEGINDUMP` ... `#pragma ENDDUMP` is
  currently recognised and rejected explicitly because hbc has no C stage.
  The recorded future goal is real embedded-C support through a C toolchain
  path, such as hbmk2: extract each block into a separate C unit, compile it
  and link through the existing C bridge. This is relevant to Harbour contrib
  and FiveWin-style code. Recognising the pragma without compiling its C is
  not full support. It is not implemented by this roadmap entry and is not
  inserted ahead of the ordered milestones above. See [C Extend bridge,
  named limits](EXTEND-BRIDGE.md#not-in-milestone-1-named-limits) and the
  [current hbmk2 adapter](HBMK2-ADAPTER.md), whose own limits still apply.
- **hbmk2:** the [bounded external adapter](HBMK2-ADAPTER.md) exists for Linux
  x86-64 with optional supported C/object inputs; HBMK-1 (`71d3a029`) widened
  it to several .prg units, @list files and no-effect options. Official hbmk2
  remains an external tool. This is not a Windows adapter or a port of the
  whole hbmk2 interface; existing .hbp/.hbc projects, plugins/resources and
  general libraries are not made compatible by it.
- **Native ARM64:** output is in main with named limits — `hbc` writes a native
  arm64 Mach-O executable instead of rejecting ([ARM64 record](ARM64-NATIVE-2026-11-16.md),
  updated 2026-11-17) — but it is not in a release asset. Remaining work: the
  loader/signing path and retiring the named limits. Experimental Intel Mach-O
  or Rosetta execution is not native ARM64. See [platform evidence and
  limits](MACHO-INTEL.md).
- **Platform and backend scope:** [build instructions](../BUILDING.md),
  [host target defaults](HOST-TARGET-DEFAULT.md), [experimental Intel Mach-O
  and ARM64 limits](MACHO-INTEL.md), [classes](CLASSES.md) and
  [threads](THREADS.md). A pass under one backend or Wine is not a claim about
  another backend or native hardware.

## Reading current evidence

Use the [documentation index](README.md), [diagnostic baseline](BASELINE-2026-11-13.md)
and individual increment records. Keep dated measurements dated; the original
ERP issue remains its historical report until a fresh repeat is recorded.

## Possible improvement sources noted 2026-12-15: Blood language ideas

Noted at Antonio's request (2026-12-15) from the Blood language
(Anomaly/OpenCode, Kit Langton) as a possible source of improvements for
HarbourRust. No language change is implied. These are candidates only:
each enters, if the round chain chooses it, as a concrete experiment with
a falsifiable gate declared before measuring, and is retired if the gate
is not met. Nothing here is started or scheduled by this note.

1. **Incremental verification by content hash.** Hash each body and its
   dependencies; re-verify only what a change affects and reuse
   deterministic test results whose dependencies did not change, instead
   of repeating the whole assembler-identity gate every round.
   Gate: identical verdicts to the full gate across a batch, with the
   time saved measured; retired if any reused result ever disagrees with
   a full re-run.
2. **Declared effects in the checker.** Each function declares whether
   it touches disk, network, clock or global state, and the compiler
   verifies the declaration. Directly useful when moving bodies into
   dispatch modules, where shared thread-local/static access is audited
   by hand today.
   Gate: catches a seeded undeclared effect at compile time with no
   false positives on the manifest corpus.
3. **Contracts as refinement types.** Preconditions and invariants live
   in the signature and are checked at compile time, instead of only in
   tests and dated notes.
   Gate: a violated contract is a named compile-time rejection and the
   manifest stays green.
4. **Compiler as oracle by definition.** Formalize the current compiler
   as the oracle per definition rather than per archived output file, in
   line with the byte-exact output discipline already in use.
   Gate: oracle identity stated and checked per definition, not per
   stored output file.
