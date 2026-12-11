// f64_intmul_guard, extracted from hbc.rs in round 200
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-199: the code moved verbatim. This is the whole top-level
// function L17119-L17123 (5 lines by brace count) pre-move,
// WITH its own 12-line comment above it, L17107-L17118
// (lesson 190): the L17107-L17109 paragraph names the
// overflow jump this guard emits (`jmp {trap}` -- round 199's
// note already says this block documents "the ovf jump /
// f64_intmul_guard below"); the BI1 paragraph (L17110-L17114)
// says "This guard (after the imul) stops loudly..." -- the
// guard itself (its `prod`/`ops` names are bigmul_guard's
// parameter names, a pre-existing comment imprecision
// preserved verbatim; bigmul_guard below has its OWN comment,
// L17125-L17128 FD2e-a, so the block does not document it);
// the FD2e-a2/a3 paragraph (L17115-L17118) names `extra`,
// %xmm1, %rdi -- this fn's signature and body. The splice
// removes comment + fn = 17 lines, leaving exactly one blank
// (L17106) between the CgFrame enum (L17105) and bigmul_guard
// (now L17108); there is NO blank between the fn close
// (L17123) and bigmul_guard (L17124), so no blank is removed
// below. One mod line is added after mod
// stmt_may_raise_or_call (hbc.rs L174): mod f64_intmul_guard.
// hbc.rs: 27585 -> 27569 lines (-16 net).
// NAME SHARING: the module is named the same as the fn, so
// the four external call sites qualify to the module path
// (round-160 lesson (2)):
// f64_intmul_guard::f64_intmul_guard(...), and the fn keeps
// its name inside src/f64_intmul_guard.rs (no _helper suffix,
// rounds 159/161/166 precedent). All four sites are in
// src/cg_f64_bin.rs, which already imports the name -- after
// the move that import denotes the MODULE: L136 float_var_rhs
// `+`/`-` (extra 0), L140 float_var_rhs `*` (extra 0), L203
// generic `+`/`-` (extra 32), L218 generic `*` (extra 32).
// No other src file calls the fn (hbc.rs has only the def).
// Separability audit (before touching anything): ZERO returns
// in the span (word-boundary regex, lesson 119), ZERO break,
// ZERO continue, ZERO closures (no `|` in code at all), ZERO
// `match`, ZERO `=>`, ZERO nested fn items. Free names in
// CODE (strings stripped FIRST, then comments, lesson 190):
// `fresh_lbl` (1 use) and `String` (prelude, no import).
// The module needs the one import line below; NO line of the
// body changes.
// Labels: the fn emits TWO label templates per call, inside
// one format string: `.Lf64ig{k}` (def + 2 jumps) and
// `.Lf64it{k}` (def + 2 jumps). Raw span counts: `.Lf64ig`
// 3, `.Lf64it` 3. No other src file emits them.
// Coverage note: probes in ~/workspace/hr-gate200/probes/,
// verified on the before binary (probe200.py, PROBE200 OK,
// 302 probes x 2 modes -- 12 new + 290 round-199/198/197/
// 196/195/194/193/192/191/190/189/188/187/186/185/184/183/
// 182/181/180/179/178/177/176/175/174/173/172/171/170/169
// controls). Markers are the `.Lf64it{k}:` / `.Lf64ig{k}:`
// defs (1 per guard call) plus the pad shape: extra 0 emits
// the def followed directly by `jmp hbc_static_overflow`,
// extra 32 emits `add $32, %rsp` then the jmp. The
// float_var_rhs block falls through to the generic path in
// the emitted asm (it ends with `jmp .Lf64nt`), so a
// float_var_rhs probe emits BOTH its own extra-0 guard AND
// the generic extra-32 guard for the same op; a generic
// probe (rhs not a Var) emits only the generic guard. All
// four sites pinned: fvr `+`/`-`/`*` (pad0 1, pad32 1),
// generic `+`/`-`/`*` (pad32 1), `/` and `^` arms emit no
// guard (controls, 0/0), two-op program (3 guards, pad0 1,
// pad32 2). The runtime trap IS pinned: p200-trap-val
// (`Val("3000000001") * 3000000001`) -- Val is a genuine
// double with dec 0, so the summed dec is 0 and |product|
// = 9e18 >= 2^53: run rc 1, the hbc_static_overflow message
// ("Limit: integer overflow needs numeric promotion") +
// callstack at line 3; the guard's jmp is the only trap
// source in the .s. Non-trapping shapes documented, not
// forced: p200-trap-lit (float literal carries dec 1, the
// double-rounded product prints) and p200-trap-var (f turns
// Dyn after the int assignment; the imul fast path wins at
// runtime and prints the exact product).

use super::fresh_lbl;

// The jump an overflowing fixed-i64 operation takes. In a statement that
// wrote its trace it goes straight to the handler; in one that skipped it
// (overflow being its only way to stop) it goes to the statement's stub.
// BI1: Harbour multiplies two int32-range operands exactly in 64 bits, but computes the product as a double
// as soon as one operand is outside int32 (oracle tests/bi1). Equal to an exact i64 while |product| <= 2^53; above
// that the oracle value is rounded. This guard (after the imul) stops loudly when an operand is outside int32
// and |product| > 2^53. `prod` holds the product, `ops` the two operand locations (register or memory), `trap`
// the label of the loud stop. Only %r9 is used as scratch.
// FD2e-a2/a3: the F64 multiply/add/sub route cannot tell an integer item from a double with dec 0. When the summed dec is 0 (both operands
// integer-like) and |product| >= 2^53, Harbour's int*int path gives exact digits of the double-rounded INTEGER while this route
// prints a double (16 digits): a silent difference (fd1 h26). Stop loudly instead (declared false reject: a real double with dec 0).
// `extra` = bytes of spill slot still on the stack at this point. Needs the result in %xmm1 and the summed dec in %rdi; clobbers %xmm2 %xmm3 %r9.
pub(crate) fn f64_intmul_guard(trap: &str, extra: u32) -> String {
    let k = fresh_lbl();
    let pad = if extra > 0 { format!("    add ${}, %rsp\n", extra) } else { String::new() };
    format!("    test %rdi, %rdi\n    jnz .Lf64ig{k}\n    movabs $0x4340000000000000, %r9\n    movq %r9, %xmm2\n    ucomisd %xmm2, %xmm1\n    jae .Lf64it{k}\n    movabs $0xc340000000000000, %r9\n    movq %r9, %xmm3\n    ucomisd %xmm1, %xmm3\n    jae .Lf64it{k}\n    jmp .Lf64ig{k}\n.Lf64it{k}:\n{pad}    jmp {t}\n.Lf64ig{k}:\n", k = k, pad = pad, t = trap)
}
