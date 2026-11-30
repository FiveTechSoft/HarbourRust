# PP-F0: preprocessor behavioral baseline (observed, black-box)

Goal of our own preprocessor (MIT, written from scratch in Rust): support the
directive surface Harbour programs need, matching OBSERVED behaviour. This
document records only what we measured by feeding probe programs to the
Harbour toolchain (hbmk2, harbour/core @ 694428e1, built locally) and
watching what compiles, what is rejected, and what prints. The probes are
our own small programs, designed and executed purely by observed behaviour;
no Harbour code was copied or translated into this document or into the
implementation that follows it. (During the earlier licence evaluation the
GPL notices of Harbour's src/pp files were read; that is a different,
disclosed activity - this specification is behavioural, not a description
of their implementation.)

Probe set: /tmp/pp_probe, 23 probes executed (p01-p18, q13, q14, q18-q20;
each <20 lines, kept locally). q13/q14/q18 supersede p13/p14/p18, whose
test statements sat outside a function and therefore did not run.

## Observed to WORK (accepted, output verified)

- `#define X 42` (object-like, numeric): `? X` prints 42.
- `#define GREET "hola"` (object-like, string): prints hola.
- `#define F(x) x + 1` (function-like with parameter): `? F(2)` prints 3.
- `#undef B` removes a definition.
- `#ifdef` / `#ifndef` / `#else` / `#endif`, nested correctly.
- `#elif V == 2` exists and selects correctly.
- `#if V == 2` works; comparisons with `>`, `<` work; `.and.` combines them.
- `#if defined(Q)` / `#if defined(NOPE)` work.
- `#include "defs.ch"` includes a sibling file; its defines apply.
- `#error custom text` aborts compilation with an error.
- Directives are case-insensitive: `#DEFINE`, `#IfDef`, `#EnDiF` accepted.
  MACRO NAMES ARE CASE-SENSITIVE everywhere (verified with adversarial
  probes a05/a06): `#define MiXeD 5` does NOT expand a use of `mixed`
  (runtime BASE/1003), and `#ifdef LOWER` is false when only `lower` is
  defined. Our engine matches this: directive lookup ignores case, macro
  names are stored and matched exactly.
- Redefinition without #undef is accepted; the last definition wins.
- Predefined `__HARBOUR__` exists; prints 197121 (version-encoded integer).
- `#command SAY <x> => QOut( <x> )` works: user-defined commands translate.

## Observed REJECTED / limited

- `#if V = 1` (single `=`): E0025 "Error in #if expression". Use `==`.
- The `&` macro operator is a RUNTIME feature over memvars, not a
  preprocessor one: with locals it fails at runtime (BASE/1003). Out of
  preprocessor scope.
- Statements outside any function are silently not executed (observed while
  probing); unrelated to the PP, noted to keep probes honest.

## Proposed increments (own implementation, no code from Harbour)

- F1 (minimal, serves hbc programs): object-like `#define`, `#undef`,
  `#ifdef`/`#ifndef`/`#else`/`#endif`, `#elif`, `#if` with `==`, relational
  operators, `.and.`/`.or.`/`.not.`, `defined()`, `#include`, `#error`;
  case-insensitive directive names; last-wins redefinition.
- F2: function-like `#define` (observed working in Harbour; useful).
- F3: `#command`/`#xcommand`/`#translate` (large; gates Harbour's own .ch
  headers). Needs its own behavioural round before any commitment.
- Out of scope: `&` macro operator (runtime memvar feature), `#pragma`.

Version identity: we do NOT predefine `__HARBOUR__` with Harbour's value
(197121) - we are not Harbour, and that value would claim a compatibility
we have not earned. Whether and when our own identity/version symbol
appears is deferred until a real compatibility need arises; it does not
block F1.

## Adversarial round (2026-10-25, second batch)

Probes c01-c04, a01-a06 (23 -> 30 total executed):
- `#command SHOW <x> AND <y> => QOut( <x> + <y> )` works (15); `#translate
  DOUBLE( <x> ) => ( <x> * 2 )` works (42); `#xcommand` works; commands can
  expand through other commands (chained, 4).
- Circularity (`#define LOOP LOOP`) is rejected by Harbour (E0020); our
  engine rejects by expansion-depth cap - equivalent rejection, different
  mechanism and message (registered, not claimed identical).
- Forward references expand at use time in both (`42`).
- Empty-body `#define` is accepted by both.
- Macro-name case sensitivity (above) was found in this round and fixed in
  our engine the same day; the test battery stayed 84/84.
- F3a landed (scoped): #command / #xcommand (full-line, literal words +
  <param> captures, chaining) and #translate in call form (inline, via the
  function-like-define machinery). Behavioural basis: probes c01-c09
  (keyword case-insensitivity, capture-until-literal, whole strings,
  chaining, incomplete-pattern rejection). Scoped OUT: [...] optionals,
  list captures, match markers, non-call translate forms, token pasting.
- Still unprobed: parameter-substitution case sensitivity in function-like
  defines, token pasting.

## F3b round (2026-10-25, third batch)

Probes a07, b01-b03 (30 -> 34 total executed):
- Parameter substitution in function-like defines is case-SENSITIVE, same
  as macro names (a07: `#define F(x) X + 1` leaves X unsubstituted;
  Harbour fails at runtime with BASE/1003). Our engine was case-insensitive
  here - fixed the same day, regression test t88.
- Optional clauses [ ... ] work in Harbour (b01) and list captures
  <x,...> work (b02). F3b landed (scoped): both, with the result-side
  insertion marker being the plain <x> form - Harbour rejects <x,...> in
  the result with E0009, and its own standard header inserts lists via the plain
  marker (`#command ? [<explist,...>] => QOut( <explist> )`); our engine
  does the same (behavioural reference, no code copied).
- Token pasting (##): b03 only checked acceptance (PASTE never used).
  Follow-up probes: `a ## b` inside a function-like define FAILS at use
  (E0030, b04); `<n>##<i>` attached in a #command result also fails at
  use (E0030, b10c); spaced `? <a> ## <b>` compiles but produced empty
  output (b10/b10b) - whatever Harbour does here, it is NOT C-style
  token pasting and the semantics remain unclear. NOT implemented.

## Match-marker / token-paste round (2026-10-25, fourth batch)

Probes b04-b10c (34 -> 42 total executed):
- Match markers in this Harbour build (3.2.1dev r2610242111): <x> and
  <x,...> accepted, [...] optionals accepted including an optional list
  group [<x,...>] (b09: SHOW 1, 2 prints both; bare SHOW prints empty).
  <(x)> requires a PARENTHESIZED expression in the source (b14/b16:
  unparenthesized use errors E0030) and captures its inner tokens; in
  the result, <x> inserts them plain and <(x)> re-parenthesized
  (b15/b17). IMPLEMENTED scoped the same day (t91-t93).
  Optional groups NEST (b18: [TO <y> [BY <z>]] works at all three
  depths); the matcher is recursive like Harbour's behaviour.
  IMPLEMENTED (t94).
  <"x"> and <#x> are REJECTED (E0010 "Bad match marker") in both
  #command and #translate (b05, b05b, b06, b08) - NOT implemented.
- ## : see above - not C-style pasting; unimplemented.

Provenance note (corrected): this file records BEHAVIOURAL probes against
the Harbour binaries, and - stated where it happens - consultation of
Harbour's own standard command-header rules as existing specification (e.g.
the plain <x> result marker for list insertion in F3b). No Harbour
implementation code (C or .ch bodies) is copied or translated into this
MIT project; reading published rules/headers to learn behaviour is
recorded, not denied.

- Non-call #translate forms: Harbour applies them at statement start
  (b19/b20 work; b21 inline-in-expression errors E0030). IMPLEMENTED
  scoped the same day via the command machinery (t95/t96). Harbour also
  applies them after its own `?` command through standard-header chaining; this
  PoC does not emulate that indirect path (scoped difference).
- #xtranslate accepted by Harbour (b26); aliased to #translate in our
  engine like #xcommand/#command (t100). Harbour's x- priority over a
  same-pattern plain rule is NOT emulated (documented difference) - so
  this is NOT complete #xtranslate support.
- Rule specificity (b31/b31b): on the probed two-rule shapes, Harbour
  picks the rule with MORE literal words regardless of definition order;
  we used first-defined-wins and were wrong - fixed the same day (t102).
  Observed scope only: ties keep the LATEST definition (b47/b47b/b47c); abbreviations,
  wider rule shapes and the x- priority are NOT probed, so this is not
  established as Harbour's universal selection rule.
- Result-side [ ... ] in #command (b35, b36a-d): a bracket containing at
  least one BOUND marker is kept and unbound markers inside it are
  removed individually (b36a: `[+ <y> + <x>]` -> `+ 5`; b36c: `[+ <x>
  + <y>]` -> `+ 5 +`, which Harbour then rejects E0030); a bracket with
  NO bound marker is dropped whole, comma included (b36b/b36d and
  the standard header's optional-color case). t105 positive, t106 negative.
- Keyword abbreviation (b45/b45b-e): a source word matches a pattern
  literal when equal (case-insensitive) or a PREFIX of at least 4
  characters; DIS fails against DISPLAY, DISPLAYY fails too, BYE matches
  only exactly. Applies to the first word and to capture terminators.
  t115/t116. Unknown result marker: define-time error (b46, Harbour
  E0008). t117.
- Empty #command / #translate result (b40/b44): legal; the matched
  statement is deleted. Zero-parameter function-like #define (b42):
  expands only in call form `NAME()`. Marker validation (b41): only
  <x>, <(x)> and <x,...> are accepted; <{x}>, <"x">, <#x> are rejected
  at define time (Harbour: E0010). #include does NOT expand macro names
  (b43: Harbour F0030; we report "cannot find include"). t113/t114.
- Line continuation with `;` (b39/b39b/b39c/b39e): joins when the `;` is
  the last non-whitespace character outside any string; text after it
  (even a comment) is a syntax error (b39c: E0030); chains work. The
  joined statement reports its first line's number. t111/t112.
- #include <file> angle form (b38): searches the -I paths ONLY (Harbour
  F0029 without -I even with the file beside the source); the quoted
  form checks the including file's directory first, then -I. t109/t110.
- #uncommand / #untranslate (b32, b37a-f): exact-match removal - pattern
  tokens (literals case-insensitive, markers exact) AND identical result
  text (b37b); removes ONE instance of a stacked duplicate (b37f);
  unknown rule: silent (b37e). After removal, using the command is an
  error again (b32: E0030). t107/t108.
- Token pasting: no `##` anywhere in Harbour's own .ch headers;
  combined with b04/b10c/b10b there is no usable Harbour behaviour to
  match - left unimplemented.
- Arity mismatch in a function-like call (b27): Harbour leaves the call
  UNEXPANDED (fails later at link time as an unresolved function); we
  reject at compile time ("macro F takes 2 argument(s), got 1") - same
  rejection class, different phase (registered, consistent with t82).
- Nested define calls F(G(1),2) work in both with the same value (b28).
- #include: linear nesting works in both (b29b, 3 levels, t101); a
  circular chain is rejected by BOTH via depth caps (Harbour F0031, ours
  "too many nested #include levels") - same rejection class (b29).
- #command inside a dead #if 0 branch registers in neither (b30).
- #if expressions: Harbour accepts relational operators, .AND./.OR.,
  unary !, arithmetic and #elif chains (probes b24/b25). Our eval_if
  already had relational/.AND./.OR./.NOT.; extended with !, + - * / %
  (wrapping, zero-division rejected) the same day. t98/t99.

- Still scoped OUT: rejected marker forms (<"x">, <#x>), token
  pasting. No claim of general #command/#translate compatibility.

## P2 correction: identifier and wildcard markers (2026-10-29)

The earlier claim that Harbour accepts only the implemented marker forms was
too broad. Live hbpp accepts `<!x!>` and `<*x*>`; our validator rejects them.
See experiments/pp-markers for45 own-source preprocessor-only probes, including
nonmatching inputs and wildcard terminal/nonterminal distinction. This is a
recorded implementation gap, not newly completed Harbour syntax or runtime.

## Authorized marker increment (2026-10-29)

The scoped <!x!> and <*x*> implementation follows190 own-source hbpp probes.
Identifier matching is ASCII identifier only. Terminal wildcard captures the
whole nonempty remainder without requiring a valid expression; a later required
literal therefore does not match. Optional groups containing identifier markers
repeat greedily and collect captures. Existing result-marker insertion and
rule removal use the unwrapped identifier name. No class/runtime/driver support
follows from accepting a marker in an included header. In268 originals the first
blocking diagnostic moves in31sources,with no extra compilation acceptance.

Nonmatches still differ diagnostically: Harbour preprocessor leaves the source
untranslated,our engine reports incomplete command when the first word matches.
This prior behavior is retained,not a claim of identical .ppo or diagnostics.
Full command grammar,other marker forms,translation priority and other previous
limits remain. See experiments/pp-markers/README.md for tests and provenance.
