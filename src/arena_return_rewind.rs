// arena_return_rewind, extracted from hbc.rs in round 197
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-196: the code moved verbatim. This is the whole top-level
// function L17106-L17119 (14 lines by brace count) pre-move,
// WITH its 2-line comment L17104-L17105, which documents this
// fn (lesson 190): "The result is already evaluated and
// follows the normal return ABI" + "No pending arena marks
// means no emitted instructions (non-arena identity)" name
// the result-evaluated ABI and the marks==0 identity, which
// belong to this fn, not to the CgFrame enum above it and not
// to expr_may_raise_or_call below it. The splice removes the
// blank (L17103) + the comment + the fn = 17 lines, leaving
// exactly one blank (L17120) between the enum (L17102) and the
// expr_may_raise_or_call comment (L17121). One mod line is
// added after mod cg_persistent_store (hbc.rs L171): mod
// arena_return_rewind. hbc.rs: 27696 -> 27680 lines (-16 net).
// NAME SHARING: the module is named the same as the fn, so
// the four hbc.rs call sites qualify to the module path
// (round-160 lesson (2)):
// arena_return_rewind::arena_return_rewind(...), and the
// fn keeps its name inside src/arena_return_rewind.rs (no
// _helper suffix, rounds 159/161/166 precedent).
// Separability audit (before touching anything): ONE return
// in the span (word-boundary regex, lesson 119) -- the early
// `if marks == 0 { return; }`, internal to the fn's OWN body,
// so a whole-fn verbatim move preserves it (precedent 186:
// a return internal to the moved fn's own body is kept,
// both return; there were the last statement of their
// static `if`, no `match`/`=>` in the span). ZERO break,
// ZERO continue, ZERO closures (no `|` at all in the span),
// the `match` keyword is ABSENT, ZERO `=>`, ZERO nested fn
// items. Free names: NONE beyond the signature types
// (usize, bool, String -- all prelude), so the module needs
// NO import line.
// Labels: the fn emits NO labels at all -- no dot-labels, no
// numeric labels, no fresh_lbl; the only runtime call is the
// fixed `call hbc_arena_rewind` (once per mark, inside the
// for loop). The save/restore blocks are the fn's whole
// observable emission: non-f64 save `sub $16, %rsp / mov
// %rax, (%rsp) / mov %rdx, 8(%rsp)`, non-f64 restore `mov
// (%rsp), %rax / mov 8(%rsp), %rdx / add $16, %rsp`, f64 save
// `sub $16, %rsp / movsd %xmm0, (%rsp) / mov %rdi, 8(%rsp)`,
// f64 restore `movsd (%rsp), %xmm0 / mov 8(%rsp), %rdi /
// add $16, %rsp`.
// Call sites: hbc.rs:18003 (static-array return, f64=false),
// 18015 (F64 return, f64 = !dynret), 18089 (general-value
// return, f64=false), 18098 (bare-RETURN branch, f64=false);
// post-move they land at L17987, L17999, L18073, L18082
// (-16). No other src file calls the fn
// (cg_persistent_store.rs mentions the name in prose only).
// Coverage note: probes in ~/workspace/hr-gate197/probes/,
// verified on the before binary (probe197.py, PROBE197 OK,
// 254 probes x 2 modes -- 9 new + 245 round-196/195/194/
// 193/192/191/190/189/188/187/186/185/184/183/182/181/180/
// 179/178/177/176/175/174/173/172/171/170/169 controls).
// Markers are counted in the `work` segment (hbc_fn_work: ..
// Lret_work:) -- whole-file counts are polluted by the
// runtime helpers appended to every .s. Segment markers:
// `call hbc_arena_rewind` = loop-end rewinds (1 per arena
// loop) + return-path rewinds (marks per RETURN); `call
// hbc_arena_mark` = 1 per arena loop header; the non-f64
// and f64 save/restore blocks above; `call hbc_float_new`
// (the Dyn-boxing of an F64 return); `call hbc_alloc` (0 in
// Work: the array materialization emits hbc_valloc);
// `movq $3, (%rax)` / `mov $3, %edx` (the Arr
// materialization, k=3).
//   p197-ret-i64: FOR loop, `return Asc(s)` -- site 18089,
//     marks=1: rewind 2, mark 1, save-i64 1, restore-i64 1,
//     f64 0/0 -- prints 65.
//   p197-ret-f64: FOR loop, `return Len(s)*1.5` -- site
//     18015, dynret=false so f64=true: rewind 2, mark 1,
//     save-f64 1, restore-f64 1, i64 0/0 -- prints 105001.5.
//   p197-ret-nil: FOR loop, `return nil` -- site 18098,
//     marks=1: rewind 2, mark 1, save-i64 1, restore-i64 1
//     -- prints NIL.
//   p197-ret-arr: FOR loop, `return a` with
//     `local a:={10,20,30}` -- site 18003, marks=1: rewind
//     2, mark 1, restore-i64 1, movq3 2, mov3edx 2 (two Arr
//     materializations: the in-loop return and the trailing
//     `return a`). The save-i64 block is 0 here: the Arr
//     branch's own `add $16, %rsp` and the rewind's
//     `sub $16, %rsp` cancel in a peephole fold, so the save
//     has no preceding `sub $16` line; the restore block
//     survives intact. Prints 20 (r[2]).
//   p197-ret-nested: two nested FOR loops, each with its own
//     concat-routed slot -- marks=2 at the inner return:
//     rewind 4 (2 loop-ends + 2 return-path), mark 2,
//     save-i64 1, restore-i64 1 -- prints 67.
//   p197-ret-while: DO WHILE loop, `return Asc(s)` -- site
//     18089 via the While frame: rewind 2, mark 1, save-i64
//     1, restore-i64 1 -- prints 65.
//   p197-ret-foreach: FOR EACH loop, `return Asc(s)` -- site
//     18089 via the Foreach frame: rewind 2, mark 1,
//     save-i64 1, restore-i64 2 (the foreach epilogue emits
//     a second restore block) -- prints 65.
//   p197-ret-zero: control, plain `return 42` with no loop
//     at all -- marks=0 identity: all markers 0 -- prints 42.
//   p197-ret-dynf64: FOR loop, `return Len(s)*1.5` under an
//     `if i==1`, plus a trailing `return nil` -- the bare
//     return unifies the fn's ret to Dyn, so at site 18015
//     dynret=true and f64_result=false: rewind 2, mark 1,
//     save-i64 1, restore-i64 1, float_new 1 (the boxing),
//     f64 0/0 -- prints 105001.5.
// Branches without an admissible probe: none -- every call
// site and both f64_result values have a probe above; the
// marks==0 identity is pinned by p197-ret-zero.

// The result is already evaluated and follows the normal return ABI.
// No pending arena marks means no emitted instructions (non-arena identity).
pub(crate) fn arena_return_rewind(marks: usize, f64_result: bool, out: &mut String) {
    if marks == 0 { return; }
    out.push_str(if f64_result {
        "    sub $16, %rsp\n    movsd %xmm0, (%rsp)\n    mov %rdi, 8(%rsp)\n"
    } else {
        "    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n"
    });
    for _ in 0..marks { out.push_str("    call hbc_arena_rewind\n"); }
    out.push_str(if f64_result {
        "    movsd (%rsp), %xmm0\n    mov 8(%rsp), %rdi\n    add $16, %rsp\n"
    } else {
        "    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n"
    });
}
