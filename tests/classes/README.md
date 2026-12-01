# Class suite (`tests/classes/`)

Public evidence for the classes-and-objects increment landed in v0.7.0
(main `63d81a9`). Same-source differential gate against real Harbour,
in the style of `tests/dbf`, `tests/ntx` and `tests/cdx`.

Run it (Linux x86-64, needs GNU binutils and a real Harbour `hbmk2`):

    python3 tests/classes/check_oracle.py \
        --compiler ./hbc \
        --hbmk2 /path/to/real/harbour/bin/hbmk2

Expected result: `classes gate: 156/156 pass (93 differential, 38 declared
limits, 25 named negatives)`, exit status 0. Per-probe evidence (both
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

## Keyword words as member names (C15)

In member-name position a keyword word is an ordinary name, as in Harbour (p128 DATA, p129 METHOD, p130 statement calls `::Loop()`, `Self:Next()`, `o:Loop()`): after `:` and `::`, and as the name on a class-body `VAR` / `DATA` / `METHOD` line. Measured against the oracle with one DATA probe and one METHOD probe per word (loop exit end next if else elseif endif do while enddo case otherwise endcase for to step in return local static function procedure method data var self begin sequence recover with break and or not field memvar private public parameters init create inherit from export hidden protected endclass func proc each switch endswitch constructor): all compile and run equal to Harbour. Harbour rejects `class` and `nil` as DATA or METHOD names and `if` as a METHOD name; hbc keeps them as keywords and rejects the line by name (neg23, neg24). The two-word spellings `METHOD FUNCTION name()` and `METHOD PROCEDURE name()` still work next to methods named `function` and `procedure` (p132; a first version of this change broke them, the census program foreach2 changed its error message and the lexer now restores the keyword when the word after METHOD is not followed by `(`). `Len(p:s)` with a string DATA is a declared limit (p131: Harbour prints 3).

## Declared performance limit: string DATA grown by appends

`p:s := p:s + "bc"` 200000 times on a string DATA (`VAR s INIT ""`): Harbour 9604 KB and 4.96 s, hbc 82892 KB and 4.87 s, same output. Final RSS scales with the final string size (25.6, 28.6, 39.4 and 82.9 MB for final strings of 50, 100, 200 and 400 KB); a local `s := s + "bc"` is flat. Cause (a hypothesis that fits the numbers, not proven by a dump): the arena allocator keeps 4 KiB size-class free lists and a freed block is reused only by its own class, so a string that grows through every class leaves about 3 to 4 freed blocks in each class it passed (3 temporaries per iteration: DATA read copy, concat result, store copy). Predicted 61 MB over baseline for the 400 KB case, observed 73 MB. Not fixed: the allocator is part of every program's runtime and changing it waits until this chain is published and green. A future package would carry an RSS gate (about 20 MB).

### Keyword member names: what is covered, and the Init rule

- `tests/classes/keyword_members/gen.py` writes the per-word probes (DATA and METHOD, 56 words) and the implicit-effect probes (a method with that name, never called explicitly, observing a message at New and at release); `oracle.tsv` holds the raw Harbour results (one line per program, captured once with the oracle); `check.py --compiler ./hbc` compares hbc with them and needs no Harbour. Result on this build: all equal except the named rejections (the 6 Harbour compile errors and `Init`, see below).
- `METHOD Init()` is accepted since C11 and `New` calls it (see the C11 section below); the first keyword change had accepted the name without that call (hbc printed `1 0 1`), which a probe without an explicit call caught. Implicit-effect matrix on the oracle (method with the name, no explicit call): only `Init` has an effect (message at :New()); `New` without CONSTRUCTOR is the called constructor (equal in hbc); `Destroy`, `Exit`, `Error`, `OnError`, `MsgNotFound`, `ClassName`, `ClassH`, `Copy`, `DeepCopy`, `Clone`, `IsDerivedFrom`, `Send`, `Dispatch`, `Super`, `Free`, `Release`, `Hash`, `ToString`, `AsString`, `Construct` have no implicit effect (nothing is called at release, p-matrix in oracle.tsv); `Class` is a Harbour compile error.
- Same-line visibility labels (`EXPORTED: DATA x`, `HIDDEN: METHOD m()`) are compile errors in Harbour and named rejections here, unchanged from main. Member names that are not keywords come out of the lexer as before (identifiers are lower-cased anywhere); the "no member" message is unchanged from main.
- Chains and call receivers with keyword members: p133, p134. `ACCESS`/`ASSIGN` virtual members (getter/setter routes, INLINE/bare/METHOD-clause forms) are supported (tests/setget, p136 covers a keyword member name); write to an ACCESS-only member (BASE/1005), read of an ASSIGN-only member (BASE/1004), and a METHOD-clause route to an INLINE method (Harbour link failure) are named rejections. `CLASS VAR name [INIT expr]` on a class without subclasses is supported (tests/classvar); a CLASS VAR whose name is a keyword stays a declared limit (p135).

### Implicit hooks, probed against the oracle (named rejections here unless marked C11; none compiled silently)

Init in a parent reached through INHERIT/FROM (p138: Harbour `10 2`, now equal, C11), `METHOD Init() INLINE` (p139: `10`), `DESTRUCTOR Bye()` + `PROCEDURE Bye() CLASS P` (p140: made, bye, end), a class with both `METHOD New() CONSTRUCTOR` and `METHOD Init()` (p141: Harbour `101`, the user New replaces the default and Init is not called; now equal, C11), `ERROR HANDLER` (p142: handler, NOTHING, end), `ON ERROR` (p143: fallback, end), top-level `INIT PROCEDURE` / `EXIT PROCEDURE` (p144: boot, main, fin). `METHOD Bye() DESTRUCTOR` and a method merely named `OnError` (a missing message is a run-time error in Harbour, BASE/1004) are negatives (neg28, neg29). The same-line visibility forms are Harbour compile errors (neg25-neg27; the raw Harbour compile errors are in expected/neg2*.harbour-compile-errors.txt).

### C11: `New` calls `Init` (default constructor)

Oracle (probes before the change, programs p137, p138, p141, p145-p148): `:New( args )` of a class without its own New runs `Init` with the same arguments (missing ones are NIL, the return value of Init is ignored, New returns the object); a user-defined New (CONSTRUCTOR or not) replaces the default and Init is NOT called; a child class without its own Init uses the parent's, and a child Init overrides it. Here: the lexer lets `METHOD Init` through, and a class whose chain has an Init gets its own synthesized `Class__new( Self, <Init params> )` whose body is `Self:Init( params )` then `Return Self` (static dispatch on the class, so overrides are honoured). Classes without an Init keep the old `return Self` New. RSS gate (check_rss.py, per program, see below): New+Init loops stay at the 4.3 MB measuring floor.

Declared limits found while probing (all named rejections, each with a Harbour capture): `::Super:Init( a )` forwarding a parameter (p149, the same boundary screen rejects `::Super:M( a )` on main); `New` with more arguments than Init declares (p150, Harbour ignores the extras); `PCount()` in a method (p151); `P():New( x )` with a parameter `x` that has no literal evidence at any call site (p152); an Init that stores a new object in object DATA (p153); `METHOD Init() INLINE` (p139). The rejection text for p149 and p153 names `q__new`/`p__new` as "never returns a value", which is the existing symptom message for a masked boundary error; the real cause is the one listed here.

Scope of the main C11 limit (p152, p159, p160): the default New takes Init's parameters, and a parameter gets its type only from LITERAL arguments at call sites. So `P():New( 5, "x" )` works, but `P():New( x )` and `P():New( i )` (loop variable) are named rejections (`New( obj )` works since C16, below), because the receiver is an object argument to a parameter without type evidence (the boundary screen; the same screen rejects `o:M( x )` for a method on main). This is a real scope limit, since forwarding a parameter or a loop variable into New is a common pattern: a class that needs it today must define its own `METHOD New() CONSTRUCTOR` with typed use, or pass literals. The error text now names the default New (`p__new`, which the user never wrote), says it forwards its arguments to Init, and gives the workaround; symptom chains ("never returns a value") are followed to the first real error. Lifting it needs a wider evidence rule (typed variables as call-site evidence) or relaxing the screen for receivers; neither was done.

More probes (oracle, programs p161-p165): `::Super:New( a )` in a user New reaches the parent's default New and its Init (p161, declared limit); a user New that calls `::Init( 9 )` explicitly (p162, equal); `VAR init` (p163) and `VAR init` plus `METHOD Init` (p165) are equal (the method wins); a child without its own Init and `New()` with no arguments (p164, equal).

### Memory gate (check_rss.py)

Each program is run alone by a helper interpreter and its own peak RSS is printed (floor about 4.3 MB; the first version printed one shared maximum, 11.8 MB, for p123/p127/p148 because it took the maximum over the compiler and all children). Limit 8000 KB. Cases: p123, p127, p148 (Init without parameters), p154 (inherited default New), p155 (string argument), p156 (Init returns Self), p158 (method with an object parameter). Control (must exceed the limit): p157, Init stores `Self` in a DATA, a reference cycle that hbc does not free (14.2 MB at 300000 iterations, 56 MB at 1200000; Harbour 49.7 MB and 190 MB for the same, so it grows there too; declared limit). Negative control on the public main build: `check_rss.py --compiler <main hbc> --only p127` fails with 47060 KB, as it must.

### C16: an object argument is call-site evidence for its parameter

Before: a method or default New parameter with no literal evidence was a tagged slot, and an object passed to it was rejected by the boundary screen (`o:Put( d )` with `::o := x`; `P():New( d )`). Now an object argument pins the parameter to that class (src/hbc.rs, one arm in the call-site evidence pass). Oracle-equal and measured (p159, p166-p170): `p:Put( d )` with `::o := x`, aliasing after the store (`d:m := 6` is seen through `p:o:m`), `x` returned, `New( d )` with `Init( x )` storing it, 300000-iteration loops at the 4.3 MB floor. Cycle through the object parameter (`p:Put( p )`) compiles and equals Harbour but leaks (14.2 MB at 300000; p171, control in the RSS gate, same declared limit as p157). Still named rejections: one parameter fed objects of two classes (p172) or a base and a subclass (p173), a fresh object plus NIL (p174). Scalar variables as arguments (p152, p160) are unchanged.

### C16b: the body's class pin is never replaced by an object argument

The (object, object) arm of the C16 evidence merge keeps the body's pin. The question was whether an unrelated class passed at a call could then be dispatched statically on the body's class. It cannot: p175 (method call) and p176 (member assignment) pin class D in the body and pass an unrelated class E; hbc rejects at the call with the existing "must be an object, got an object" message, the same as main 470def5a, and Harbour raises "Message not found" at run time (declared limits, with captures). Related classes (a subclass passed to a base-pinned parameter) keep working: p24.
