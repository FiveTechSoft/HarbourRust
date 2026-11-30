# Class suite (`tests/classes/`)

Public evidence for the classes-and-objects increment landed in v0.7.0
(main `63d81a9`). Same-source differential gate against real Harbour,
in the style of `tests/dbf`, `tests/ntx` and `tests/cdx`.

Run it (Linux x86-64, needs GNU binutils and a real Harbour `hbmk2`):

    python3 tests/classes/check_oracle.py \
        --compiler ./hbc \
        --hbmk2 /path/to/real/harbour/bin/hbmk2

Expected result: `classes gate: 100/100 pass (64 differential, 18 declared
limits, 18 named negatives)`, exit status 0. Per-probe evidence (both
build logs, both run outputs) is written to the evidence directory the
gate prints.

## What each set proves

- **26 differential probes** (`programs/`): compiled by real Harbour
  (reference `694428e1`) and by HarbourRust from the same `.prg`; both
  executables run; stdout and stderr must match byte for byte. They
  cover construction and `INIT` (lazy, once, child-first), DATA defaults
  and read/write, method calls and returns, method-wins-over-DATA,
  single inheritance of DATA and methods, virtual override dispatch,
  lax-arity NIL padding, sharing by assignment and by parameter, object
  identity `==`, `? o` printing, zero-DATA classes and a 2,000-cycle
  freelist stress.
- **3 declared-limit probes**: valid Harbour programs that Harbour runs
  and HarbourRust rejects at compile time with a named error:
  - `p07_self_chain`: the T():New():Bump() send chain as a statement is
    outside the supported subset (`p03_readwrite`, once a declared limit for
    `+=`, is a differential test since the member-chain package).
  - `p21_multi_inherit`: multiple inheritance is a named compile-time
    rejection; this increment supports single inheritance only.
- **13 named negatives** (`neg1`..`neg14_ambig_member`, except `neg4`,
  which is a runnable probe): invalid or out-of-subset programs that
  HarbourRust must reject with a named compile-time error, never a
  panic. They cover unknown members, wrong receiver pinning, ambiguous
  members across two hierarchies, object/array DATA, and other
  out-of-scope shapes.

See [docs/CLASSES.md](../../docs/CLASSES.md) for the supported scope,
the object model, and the full declared-limit list.

## Windows/PE battery (`check_windows.py`)

Run under Wine on Linux or on real Windows with Python 3 installed:

    python3 tests/classes/check_windows.py /absolute/path/to/current/hbc [--wine /path/to/wine]

Build hbc from the current checkout first. The battery compiles the 27
runnable class probes with `--target=windows`, validates each PE32+ file
(MZ header, PE signature, machine 0x8664), runs it, and checks exit
status, empty stderr and stdout against `expected/` after mapping
CRLF -> LF (Windows console output is CRLF, measured in the
windows-separators oracle fixtures; the raw CRLF counts are recorded per
case in the evidence directory). The other 16 cases must produce their
recorded named compile rejection, not an unrelated target error.
Baselines are the Linux post-fix captures, NOT a fresh Harbour oracle run
on Windows; byte-exact CRLF parity is covered separately and only by
`tests/classes/windows-separators`. On hosts without a Windows runner,
`--emit-only` checks compilation, PE structure and named rejections
(43/43 emission evidence, not execution).

Real-Windows/Wine execution of the full battery and a fresh differential
run against Harbour under Wine are PENDING. On Linux without Wine,
`--emit-only` passes 43/43 (emission evidence, not proof of running on
Windows).

## Windows differential gate (`check_windows_differential.py`)

The fresh differential run against official Harbour on Windows. Both
sides compile and run as Windows PE programs in the same environment
(Wine on Linux, or real Windows), compared byte for byte with NO
normalization:

    python3 tests/classes/check_windows_differential.py /path/to/hbc \
        --hbmk2-win /path/to/windows/hbmk2.exe --wine /path/to/wine [--write-fixtures]

`--hbmk2-win` is the official Windows hbmk2.exe with its install tree.
`--write-fixtures` versions the oracle streams (stdout, stderr, exit
code) of the 27 runnable probes into `tests/classes/expected-windows/`;
with those fixtures present the gate runs in replay mode (no
`--hbmk2-win` needed) comparing candidate runs against them: replay is
27 byte comparisons + 16 named rejections (in replay the declared-limit
probes check only the HarbourRust rejection; Harbour is not exercised).
A timeout or OS error on any run involved in a case marks it INFRA: it
counts against the gate like a FAIL and is never exported as a fixture
or satisfied by replay, so two identical infrastructure failures can
never pass as parity. The 3
declared-limit probes must compile and run under Harbour and answer
their recorded named rejection under HarbourRust; the 13 named
negatives only exercise HarbourRust's rejection (several are programs
Harbour compiles fine). Off Windows, running anything requires `--wine`;
missing runner pieces are an explicit STOP, never a FAIL rc 127. On
hosts without a Windows runner, `--emit-only` checks HarbourRust
compilation, PE32+ structure and named rejections (43/43 on Linux at
092b957f; emission evidence, not execution). A Wine/Windows runner is
PENDING; no oracle fixture has been captured yet.

## Mach-O Intel battery (`check_macho.sh`)

Run on a real Mac with Python 3 installed:

    sh tests/classes/check_macho.sh /absolute/path/to/current/hbc

Build hbc from the current checkout first. The tracked Mac binary may
predate the shared string-copy fix. An ARM64 hbc runs natively on Apple
Silicon, but its emitted x86-64 programs require Rosetta 2. An Intel Mac
needs an Intel build of hbc. This is not native ARM64 code generation.

The runner compiles 27 runnable class probes (including the former
`neg15_dyn_concat`, now a fresh Harbour differential positive) with `--target=macho`
and checks exit status, empty stderr and exact stdout against `expected/`.
These files are Linux baseline captures from the post-fix compiler at
`f31d99dccabd020c654d15a6bda22041454153d1`, not a fresh Harbour oracle run.
They test Linux-equivalent LF and QOut trailing-space semantics. The
other 16 cases must produce their recorded named compile rejection,
not an unrelated target error. `p07_self_chain` currently uses a generic syntax rejection. Compilation and execution have timeouts;
logs, return codes, compiler/source hashes and machine details remain
in the printed evidence directory.

Real-Mac execution and a fresh differential run against Harbour are
PENDING. On Linux, the 26 runnable probes emitted Mach-O x86-64 and
the other 16 produced named rejections. This is emission evidence,
not proof of loading or execution on a Mac.

Bounded Dyn/string update: the former concat negative now has a fresh
Harbour3.2 GTSTD pin. The current inventory is27 runnable +16 rejected.
The historical counts above describe the original baseline, not this update.

## Object-valued DATA: declared limits and notes

- Reference cycles are not collected. Objects are reference counted and hbc has no
  collector, so the members of an object cycle (a:peer -> b, b:peer -> a) are never freed
  by hbc, while Harbour's collector can free them. Measured with 2M cycles (C16/C17
  depth-bound.txt, reported by the parent): hbc 94 MB, Harbour 315 MB (Harbour is the
  larger one in that measurement; the cycle members themselves are still not freed by
  hbc, which is a reading of the design, not a separate measurement). p101 builds a
  cycle; there is no parity test for its release.
- Releasing a deep chain recurses once per node. On Linux a 20000-node chain releases
  fine, but the Windows PE reserves a 2 MB stack (SizeOfStackReserve 2097152, about 128-130
  bytes per level). Bridge measurement under wine 6.0.3 on the R2b build: a chain releases
  up to 16000 levels and overflows the stack from 16500. p105 (2000 nodes) and p113
  (10000 nodes) stay below that on both targets; deeper chains are a declared limit on
  Windows (about 16000 levels). Raising the PE stack reserve is a
  separate package.
- `hrobj_release(0)` tolerating a null payload is the author's reading of the first two
  instructions of `hrobj_release` in src/hrobj_blob.s (`testq %rdi,%rdi; je`), not a
  measured guarantee; the empty-slot path in p102/p112 never calls it with a null.
- p115: an error raised while the value of a store is computed (`::p := ::o:q` on an empty
  slot) is caught with BEGIN SEQUENCE WITH {|e| Break(e)}. The error happens before the
  old slot value is released, so this is not a failure in the middle of the store itself;
  no such test exists. ErrorBlock is outside the subset.

## Member chains, compound sends and Self-led statements (R3)

- `::peer:n := e`, `Self:peer:n := e`, `recv:n op= e` (op `+ - *`; `recv` a local, Self or
  `::data`) and statements that start with `Self:` (`Self:n := 5`, `Self:Bump()`) are
  accepted. The compound form reads the receiver twice, which is why chained or call
  receivers are a named limit (p118). `/=` keeps the decimal-division limit.
- Declared limits (Harbour capture each): p118 `a:peer:n += e`; p119 an object stored into an
  object DATA through a chained send (`::peer:item := t`); p120 `f():n := 5`; p121
  `a[1]:n := 7`; p122 `a:n += f(@a)` where the operand rebinds the receiver.

## Fresh receivers of a DATA read (leak fix, check_rss.py)

The DATA-read arm of a send (`recv:name`) serves any receiver, not only object DATA reads: a function or method call result (`Mk():n`, `a:Mk2():n`, `Mk():Me():n`) is a fresh owned reference too. Until this arm released it, public main (470def5a) leaked one object per evaluation (p127, 300000 iterations: 47060 KB against 9596 KB for Harbour; output was always correct). `check_rss.py` runs p123 and p127 and fails above 16000 KB peak RSS (compiler child included).
