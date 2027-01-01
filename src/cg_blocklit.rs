// The two `Expr::BlockLit` arms of `cg_expr_inner`, extracted from
// hbc.rs in round 146 (2026-12-09). Split of src/hbc.rs, same
// method as rounds 14-145: the code moved verbatim. These are the
// arms L15724-L15746 (guarded CLOSURE-1, 23 lines) and L15747-L15750
// (plain, 4 lines) pre-move, confirmed by
// ~/workspace/hr-gate146/audit146.py. The two arms are NOT collapsed
// into one dispatcher (round-144 precedent): collapsing would
// restructure the guard into an if/else and break the purely-verbatim
// inverse check. Two dispatch arms in one module, in the original
// order, preserve semantics exactly.
// Separability audit (before touching anything; audit146.py):
// both arms are single contiguous runs among the tail arms of
// `cg_expr_inner`, found by exact pattern text restricted to the
// cg_expr_inner span -- the guarded pattern hits ONCE (L15724),
// the plain pattern ONCE (L15747), the plain arm starting on the
// line after the guarded arm ends; prev arm is the HashLit
// unreachable, next arm is the Call / cg_eval_pcount_builtins
// dispatch arm. 0 `return` / 0 `break` / 0 `continue`
// (word-boundary regex, round-119 lesson); the match closes as the
// last statement of cg_expr_inner, so a return inside would be
// equivalent anyway. Braces 18/18 (guarded: 1 arm open + 1 comment
// `{}` pair + 1 for + 3 format `{}` + 1 for + 1 if + 5 format `{}`
// + 1 else + 4 format `{}`; round-139 lesson: format-string braces
// count) and 2/2 (plain: 1 arm open + 1 format `{}`). The arms DO
// contain closures (round-120 lesson), all single-line, all
// capturing only dispatcher parameters or body locals, so they move
// verbatim: guard `|set|` free {BLOCK_CAPTURES, id}, `|m|` free
// {id}, `|v|` free {}; body `|m|` free {id}, `|x|` free {cname}
// (loop var, body local), `|(o, _)|` free {}. The guarded body uses
// `id` 2, `env` 1, `out` 4, `Ty` 2; the plain body uses `id` 1,
// `out` 1; neither uses `sigs` / `strs` / `target` / `args` /
// whole `e`. Free names beyond the parameters: `ESCAPE_BLOCKS`,
// `BLOCK_CAPTURES` -- thread-locals imported by name via
// `use super::{...}` (precedent cg_array_builtins.rs:45 imports
// BLOCK_CAPTURES the same way) -- and `Ty` (round-126 lesson: the
// body compares against `Ty::Str`, so `Ty` must be in the use
// list). `CgLocal` types the `env` parameter.
// Forced deviations from the usual dispatcher shape:
// (a) exhaustivity (E0004, round-137/140 lessons): the guarded
// dispatch arm needs NO catch-all of its own -- the plain arm that
// follows immediately covers the variant. The plain dispatch arm
// carries `if cg_blocklit::handles()` (always true), guards do not
// count, and no later arm matches BlockLit, so a catch-all
// `Expr::BlockLit(_, _, _) =>
// unreachable!("blocklit handled by cg_blocklit"),` follows it
// (DArrNew shape, round 145). It is really unreachable
// (`handles()` always true) and emits nothing.
// (b) the guarded pattern hits exactly once in the cg_expr_inner
// span, the plain pattern exactly once. Other `Expr::BlockLit`
// hits in hbc.rs are in DIFFERENT functions (round-142 lesson).
// (c) no cg_* module holds either moved arm (exact pattern text).
// Markers: `lea hbc_blk_` with `%rcx` occurs once in src/*.rs
// (this arm), with `%rax` once (plain arm), with `%r8` once
// (ASort, cg_array_builtins.rs:115). `or $1, %rax` occurs 4 times
// in src/*.rs, so it is NOT arm-specific -- the closure marker is
// the lea %rcx line.
// (d) `handles_closure(id: &usize)` reproduces the guard verbatim;
// `id` binds as `&usize` by match ergonomics, so `.contains(id)`
// / `.get(id)` / `format!("{}", id)` typecheck unchanged.
// Coverage note: probes in ~/workspace/hr-gate146/probes/, all
// verified mode-stable on the before binary (probe146.py):
// blocklit_plain_local (plain=1, "4 0"), blocklit_plain_assign
// (plain=1, "99"), blocklit_plain_direct (Eval({|| 99}), plain=1,
// "99" -- the direct literal does NOT inline away the lea),
// blocklit_closure_factory (closure=1, "8"),
// blocklit_closure_str (closure=1, "30", Str-copy path),
// blocklit_closure_two (two AddTo instances, closure=1 -- one
// literal, one lea -- "35 105"), blocklit_factory_nocap
// (MakeConst() RETURN {|| 97}, closure=0 plain=1, "97" -- guard
// false when captures are empty), plus blocklit_value_neg
// (`? {|| 99}` -> rc=1, "cannot print a codeblock in this
// increment", both modes). Neighbor regression: the round-145
// DArrNew probes and the dyndisp check.sh. The next arm after the
// splice is printed by move146.py.
use super::{BLOCK_CAPTURES, CgLocal, ESCAPE_BLOCKS, Ty};

/// True when the block is an escaping factory block with captures
/// (CLOSURE-1): the block id is in ESCAPE_BLOCKS and BLOCK_CAPTURES
/// records a non-empty capture list. The guard, verbatim.
/// Positional: this dispatcher must stay exactly where the guarded
/// BlockLit arm stood (after the HashLit unreachable, before the
/// plain BlockLit arm).
pub(crate) fn handles_closure(id: &usize) -> bool {
    ESCAPE_BLOCKS.with(|set|set.borrow().contains(id)) && BLOCK_CAPTURES.with(|m|m.borrow().get(id).map_or(false,|v|!v.is_empty()))
}

/// Codegen for an escaping factory block with captures (CLOSURE-1):
/// a heap environment {code, S, slots}; the value is the object
/// pointer with bit 0 set. The moved arm, verbatim.
pub(crate) fn cg_blocklit_closure_builtin(id: &usize, env: &[CgLocal], out: &mut String) {
    // CLOSURE-1: heap environment {code, S, slots}; the value is the object pointer
    // with bit 0 set. Slot offsets mirror the owner's frame relative to r10 = base+16+S,
    // so the block prologue reads them unchanged. Strings are copied; the object is
    // never freed (program lifetime).
    let caps = BLOCK_CAPTURES.with(|m|m.borrow().get(id).cloned()).unwrap_or_default();
    let mut slots: Vec<(usize, Ty)> = Vec::new();
    for (cname, _) in &caps {
        let l = env.iter().rev().find(|x| x.name == *cname).expect("checked capture");
        slots.push((l.off, l.ty));
    }
    let sz = (slots.iter().map(|(o, _)| *o).max().unwrap_or(16) + 15) & !15;
    out.push_str(&format!("    mov ${}, %rdi\n    call hbc_alloc\n    sub $16, %rsp\n    mov %rax, (%rsp)\n    lea hbc_blk_{}(%rip), %rcx\n    mov %rcx, (%rax)\n    movq ${}, 8(%rax)\n", 16 + sz, id, sz));
    for (off, ty) in &slots {
        let d0 = 16 + sz - off;
        if *ty == Ty::Str {
            out.push_str(&format!("    mov -{}(%rbp), %rdi\n    mov -{}(%rbp), %rsi\n    call hbc_strcpy\n    mov (%rsp), %r9\n    mov %rax, {}(%r9)\n    mov -{}(%rbp), %rcx\n    mov %rcx, {}(%r9)\n", off, off - 8, d0, off - 8, d0 + 8));
        } else {
            out.push_str(&format!("    mov (%rsp), %r9\n    mov -{}(%rbp), %rcx\n    mov %rcx, {}(%r9)\n    mov -{}(%rbp), %rcx\n    mov %rcx, {}(%r9)\n", off, d0, off - 8, d0 + 8));
        }
    }
    out.push_str("    mov (%rsp), %rax\n    add $16, %rsp\n    or $1, %rax\n");
}

/// True always -- the original plain pattern is unguarded.
/// Positional: this dispatcher must stay exactly where the plain
/// BlockLit arm stood (after the guarded BlockLit dispatch arm,
/// before the Call / cg_eval_pcount_builtins dispatch arm).
pub(crate) fn handles() -> bool {
    true
}

/// Codegen for a plain (non-escaping, or capture-free) block: the
/// block's value is its code pointer (8 bytes, Copy). The moved
/// arm, verbatim.
pub(crate) fn cg_blocklit_builtin(id: &usize, out: &mut String) {
    // A scoped event descriptor is stored in its owner's frame.
    // Its only consumer is the native event registry, which detaches it
    // before the owner returns. Bit 0 distinguishes it from plain code.
    if super::gui_native::scoped_event(*id) {
        let off = super::aview_scratch();
        out.push_str(&format!("    lea -{}(%rbp), %rax\n    lea hbc_blk_{}(%rip), %r11\n    mov %r11, (%rax)\n    mov %rbp, 8(%rax)\n    or $1, %rax\n", off, id));
        return;
    }
    // The block's value is its code pointer (8 bytes, Copy).
    out.push_str(&format!("    lea hbc_blk_{}(%rip), %rax\n", id));
}
