// The `Expr::Inc` arm of `cg_expr_inner`, extracted from hbc.rs
// in round 143 (2026-12-09). Split of src/hbc.rs, same method as
// rounds 14-142: the code moved verbatim. This is the single arm
// L15639-L15660 pre-move (22 lines: 1 pattern, 20 body lines, 1
// closing line), confirmed by ~/workspace/hr-gate143/audit143.py.
// Separability audit (before touching anything; audit143.py): the
// arm is a single contiguous run among the tail arms of
// `cg_expr_inner`, found by exact pattern text restricted to the
// cg_expr_inner span -- the text occurs in many other functions,
// but within the span it hits ONCE (L15639), immediately after the
// round-142 LAnd/LOr/Cmp catch-all and before the Var arm.
// 0 `return` / 0 `break` / 0 `continue`; ONE closure
// `|v| v.name == *id`, which moves verbatim because it captures
// only `id`, a dispatcher parameter (round-120 lesson). Braces
// 19/19 in the span: 1 arm open + 1 Dyn `if` + 3 in the Dyn
// format (1 `{}` for the offset + 2 `{k}`) + 2 `if *delta>0
// {...} else {...}` + 1 `if *prefix` + 1 `} else {` + 1 typed
// `if RefI64` + 1 `{}` in the mov format + 1 `} else {` + 1
// `{}` in the lea format + 2 in the `if I64||meta
// {...}else{...}` + 2 `if *delta > 0 {...} else {...}` + 1
// `if I64||meta {...}` + 1 `if *prefix {...}` (round-139/142
// lesson: the format braces count -- the first pass counted
// 18/18, missing the `{}` offset in the Dyn format string).
// The body uses `id` 1, `delta` 2, `prefix` 2, `env` 1, `out`
// 13, `fresh_lbl` 1, `i64_meta_ref` 2, `Ty` 4 (Dyn 1, RefI64 1,
// I64 2); no `sigs`, `strs`, `target`, `e`, `args`. Free names
// beyond the parameters: fresh_lbl, i64_meta_ref, CgLocal, Ty
// -- all imported by name via `use super::{...}` (Ty needed
// for the guard comparisons, round-126 lesson).
// Forced deviations from the usual dispatcher shape:
// (a) the pattern is unguarded, so `handles()` takes no
// arguments and is always true (cg_index_builtins / cg_lnot
// precedent).
// (b) exhaustivity (E0004, round-137 lesson): guards do not
// count, and after moving the arm NO later arm in cg_expr_inner
// matches Inc, so a catch-all `Expr::Inc(..) =>
// unreachable!("inc handled by cg_inc"),` follows the dispatch
// arm. It is really unreachable (`handles()` always true) and
// emits nothing.
// (c) the dispatcher takes the three payload bindings as
// references (`id: &String, delta: &i8, prefix: &bool` --
// Expr::Inc(String, i8, bool), hbc.rs:941) plus (env, out);
// every parameter is used, so NONE carries the `_` prefix.
// (d) no other cg_* module holds an Expr::Inc codegen arm
// (audit143.py). The only cg_* mention is cg_substr.rs:92, a
// matches!() predicate in snapshot suppression -- not an arm.
// (e) the arm has TWO branches (round-142 warning): Dyn
// (Ty::Dyn) vs typed (RefI64 `mov` vs `lea`, I64 /
// i64_meta_ref second-word handling), each with its own
// `if *prefix` tail; the span and the brace count were
// measured before deciding separability.
// Coverage note: the Dyn branch emits, per Dyn inc site,
// exactly one `.Ldyninc{k}:` label definition. `.Ldyninc`
// occurs only in this arm in all of src/*.rs (audit143.py),
// so counting `^\.Ldyninc\d+:` DEFINITIONS in a .s is
// arm-specific (round-123/134/135 lessons: jumps repeat the
// label text, so only definitions count; `jo hbc_inc_overflow`
// is NOT a marker -- both branches emit it). The typed branch
// emits no label; its RefI64 sub-branch loads the address with
// `mov -off(%rbp), %r10` instead of `lea -off(%rbp), %r10`,
// which the covcheck asserts as a secondary classifier.
// Reachability (learned while writing the probes): statement
// `n++` never reaches this arm -- it is rewritten to an
// assignment (hbc.rs:3307) -- so ALL probes use value position
// (`? n++` / `? ++n` / `RETURN n++`). A Dyn frame local with
// ordinary storage is the TRY/CATCH variable (a fresh 16-byte
// Dyn slot, hbc.rs layout_locals / codegen); PRIVATE
// value-position inc is a compile rejection ("Dyn expression
// ++/-- requires ordinary Linux non-macro local storage"), not
// a codegen path. Probes in ~/workspace/hr-gate143/probes/,
// all verified mode-stable on the before binary
// (covcheck143.py, FAILURES: 0): inc_dyn_post, inc_dyn_prefix,
// inc_dyn_dec, inc_dyn_two_sites, inc_typed_post_value,
// inc_typed_prefix, inc_typed_dec, inc_refi64_prefix,
// inc_refi64_post, plus the round-142/141/140/139/138/137/136
// neighbor probes and dyndisp check.sh. The next arm after the
// splice is printed by move143.py.
use super::{fresh_lbl, i64_meta_ref, CgLocal, Ty};

/// True always -- the original pattern is unguarded. Positional:
/// the dispatcher must stay exactly where the arm stood (after the
/// LAnd/LOr/Cmp catch-all, before the `Var` arm).
pub(crate) fn handles() -> bool {
    true
}

/// Codegen for `++` / `--` in value position (hk: prefix returns
/// the new value, postfix the old one). The moved arm, verbatim:
/// the Dyn branch type-checks the tag (9) and re-tags the cell,
/// the typed branch increments the slot in place, and each
/// branch's `if *prefix` tail materializes the value in rax/rdx
/// (postfix leaves the old value in rax).
pub(crate) fn cg_inc_builtin(id: &String, delta: &i8, prefix: &bool, env: &[CgLocal], out: &mut String) {
    let v = env.iter().rev().find(|v| v.name == *id).expect("checked");
    if v.ty==Ty::Dyn {
        let k=fresh_lbl();
        out.push_str(&format!("    lea -{}(%rbp), %r10\n    mov (%r10), %rdx\n    test %rdx, %rdx\n    je .Ldyninc{k}\n    cmp $9, %rdx\n    jne hbc_type_error\n.Ldyninc{k}:\n    cmp $9, %rdx\n    sete %dl\n    movzbq %dl, %rdx\n    mov 8(%r10), %rax\n    mov %rax, %r11\n",v.off));
        out.push_str(if *delta>0 {"    add $1, %r11\n"} else {"    sub $1, %r11\n"});
        out.push_str("    jo hbc_inc_overflow\n    movq $0, (%r10)\n    mov %r11, 8(%r10)\n");
        if *prefix {out.push_str("    mov %r11, %rax\n    xor %edx, %edx\n");}
    } else {
    if v.ty == Ty::RefI64 {
        out.push_str(&format!("    mov -{}(%rbp), %r10\n", v.off));
    } else {
        out.push_str(&format!("    lea -{}(%rbp), %r10\n", v.off));
    }
    if v.ty==Ty::I64 || i64_meta_ref(v) {out.push_str("    mov 8(%r10), %rdx\n");}else{out.push_str("    xor %edx, %edx\n");}
    out.push_str("    mov (%r10), %rax\n    mov %rax, %r11\n");
    out.push_str(if *delta > 0 { "    add $1, %r11\n" } else { "    sub $1, %r11\n" });
    out.push_str("    jo hbc_inc_overflow\n    mov %r11, (%r10)\n");
    if v.ty==Ty::I64 || i64_meta_ref(v) {out.push_str("    movq $0, 8(%r10)\n");}
    if *prefix { out.push_str("    mov %r11, %rax\n    xor %edx, %edx\n"); }
    }
}
