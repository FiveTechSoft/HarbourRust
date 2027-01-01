// The two `Expr::Var` arms of `cg_expr_inner`, extracted from
// hbc.rs in round 144 (2026-12-09). Split of src/hbc.rs, same
// method as rounds 14-143: the code moved verbatim. These are the
// two adjacent arms L15642-L15678 pre-move (37 lines: 4-line
// memvar-guard arm + 33-line plain arm with a nested `match v.ty`
// of 11 arms incl. the S4 shared-module-array sub-branch),
// confirmed by ~/workspace/hr-gate144/audit144.py.
// Separability audit (before touching anything; audit144.py):
// the arms are a single contiguous run among the tail arms of
// `cg_expr_inner`, found by exact pattern text restricted to the
// cg_expr_inner span -- the memvar pattern hits ONCE (L15642),
// immediately after the round-143 Inc catch-all, and the plain
// pattern hits ONCE (L15646), immediately after the memvar arm
// closes; the next arm is the Call/dbf_result dispatch arm.
// 0 `return` / 0 `break` / 0 `continue`; closures
// `|v|v.name==*id&&v.off==0` (guard) and `|v| v.name == *id`
// (find) capture only `id`, a dispatcher parameter, and
// `|c| c.borrow().clone()` twice (S4 + Obj branches) captures
// nothing -- all move verbatim (round-120 lesson). Braces
// 18/18 in the combined span: memvar 3/3 (1 arm open + 2
// format `{}`s: `.Lstr{}` and `${}`) and plain 15/15 (1 arm
// open + 1 `match` open + 3 block-arm opens + 10 format
// `{}`s: RefI64 1, RefDyn 1, I64-group 1, S4 2, Str-group 2,
// DArrRef 1, Obj-module 1, Obj-plain 1) (round-139/142/143
// lessons: the format braces count -- the first pass of the
// audit counted Ty:: 29 and was corrected to 27 by the script,
// which is the authority). The memvar body uses `id` 2, `strs`
// 2, `out` 2, `cg_memvar_context` 1, no `env` (only its guard
// uses env); the plain body uses `id` 6, `env` 1, `out` 9,
// `Ty::` 27; no `sigs`, `strs`, `target`, `e`, `args`. Free
// names beyond the parameters: cg_memvar_context, is_sarr,
// module_static, CUR_FN, CgLocal, Ty -- all imported by name
// via `use super::{...}` (cg_memvar_read.rs imports
// cg_memvar_context; cg_array_builtins.rs imports
// module_static, CUR_FN, CgLocal, Ty; cg_index_builtins.rs
// imports is_sarr; Ty needed for the `match v.ty` arms,
// round-126 lesson).
// Forced deviations from the usual dispatcher shape:
// (a) the two arms move TOGETHER into this one module as two
// dispatch arms at the positions where they stood (memvar
// first, plain second -- order preserved exactly). The
// round-133 collapse into a single arm with an internal
// if/else was NOT used: keeping the two-arm shape keeps the
// inverse check purely verbatim, same as round 143 applied
// twice.
// (b) exhaustivity (E0004, round-137 lesson): BOTH dispatch
// arms carry guards (handles_memvar / always-true handles),
// guards do not count, and after moving the arms NO later arm
// in cg_expr_inner matches Var, so a catch-all
// `Expr::Var(_) => unreachable!("var handled by cg_var"),`
// follows the plain dispatch arm. It is really unreachable
// (`handles()` always true) and emits nothing.
// (c) the guard text is reproduced EXACTLY in
// `handles_memvar`, spacing included
// (`|v|v.name==*id&&v.off==0`, no spaces -- round-122
// lesson: the exact spacing of the original line must be
// reproduced as-is in the module).
// (d) `handles()` takes no arguments and is always true (the
// plain pattern is unguarded -- cg_index_builtins / cg_lnot
// / cg_inc precedent). Both dispatchers take `id: &String`
// (round-136 lesson: `id.clone()` / `id.len()` and
// `is_sarr(id)` / `is_module_binding(id)` / `storage(...,
// id)` need `&String`, not `&str`).
// (e) no other cg_* module holds the cg_expr_inner Var arm
// (audit144.py): the memvar guard text and the S4 format text
// occur in no cg_*.rs file; `hrmacro_lookup` occurs in
// cg_*.rs only at cg_memvar_read.rs:94, the memvar READ
// builtin's own format string (explicit `m->name` reads), a
// different arm. The two other `Expr::Var(` hits in the
// cg_expr_inner span are `matches!(e, Expr::Var(_))`
// predicates in another arm's body (L15503/L15505), not arms
// (round-142 lesson).
// Coverage note: the memvar branch emits `call
// hrmacro_lookup` (the only other code emitter in src/*.rs
// is the memvar READ builtin, explicit `m->name` reads, so
// in a probe with no `m->` reads the count pins this branch);
// the S4 branch is the only `mov hbc_module_i64_N(%rip),
// %rax` + `mov hbc_module_i64_N+8(%rip), %rdx` pair emitter
// for a bare-name read; the RefI64 sub-branch is pinned by
// the 2-line `mov -N(%rbp), %r11` + `mov (%r11), %rax` pair
// (RefDyn adds a third line `mov 8(%r11), %rdx`, so the
// 3-line count must be 0 in the RefI64 probe -- round-143
// precedent). Probes in ~/workspace/hr-gate144/probes/, all
// verified mode-stable on the before binary (covcheck144.py,
// FAILURES: 0): var_memvar, var_s4_alias (rebuild), var_s4_len
// (output-only: len(a) never reaches the Var arm,
// cg_len_builtins intercepts it), var_refi64, var_i64,
// var_str, var_dyn (output-only), var_obj_module (regression
// probe: the Obj-module branch does not fire for a NIL-typed
// static; covered by the assembler gate over
// tests/module-static-objects/programs/*.prg), plus the
// round-143/142/141/140/139/138/137/136 neighbor probes and
// the dyndisp check.sh. The next arm after the splice is
// printed by move144.py.
use super::{cg_memvar_context, is_sarr, module_static, CUR_FN, CgLocal, Ty};

/// True when the name resolves to a memvar slot (Dyn, off==0) --
/// exactly the original guard, verbatim, spacing included:
/// `env.iter().rev().any(|v|v.name==*id&&v.off==0)`.
/// Positional: this dispatcher must stay exactly where the
/// memvar arm stood (after the Inc catch-all, before the plain
/// `Var` arm).
pub(crate) fn handles_memvar(id: &String, env: &[CgLocal]) -> bool {
    env.iter().rev().any(|v|v.name==*id&&v.off==0)
}

/// Codegen for a bare-name read of a memvar: register the literal
/// name, emit the memvar context, and look the name up at runtime
/// with `hrmacro_lookup`. The moved memvar arm, verbatim.
pub(crate) fn cg_var_memvar_builtin(id: &String, strs: &mut Vec<String>, out: &mut String) {
    let ix=strs.len();strs.push(id.clone());cg_memvar_context(out);
    out.push_str(&format!("    lea .Lstr{}(%rip), %rsi\n    mov ${}, %edx\n    call hrmacro_lookup\n",ix,id.len()));
}

/// True always -- the original plain pattern is unguarded.
/// Positional: this dispatcher must stay exactly where the plain
/// arm stood (after the memvar dispatch arm, before the
/// Call/dbf_result dispatch arm).
pub(crate) fn handles() -> bool {
    true
}

/// Codegen for a bare-name read of an ordinary local: look the
/// name up in the frame and emit the load for its type. The moved
/// plain arm, verbatim: RefI64 loads through the pointer,
/// RefDyn/RefStrOwn load both words, the I64/Block/Bool/Date/
/// AView group loads one word, the Dyn S4 branch loads the
/// canonical .data casilla fresh, the Str/DArr/Dyn/Hash group
/// loads ptr + len, DArrRef/DArrRef2 load the address word with
/// a zeroed second word, and the Obj module branch loads the
/// canonical .data word (NumLocal, F64 and Arr are unreachable
/// here: those load through cg_num / cg_f64_load /
/// cg_array_value).
pub(crate) fn cg_var_builtin(id: &String, env: &[CgLocal], out: &mut String) {
    let v = env.iter().rev().find(|v| v.name == *id).expect("checked");
    match v.ty {
        Ty::RefI64 => out.push_str(&format!("    mov -{}(%rbp), %r11\n    mov (%r11), %rax\n", v.off)),
        Ty::RefDyn | Ty::RefStrOwn => out.push_str(&format!("    mov -{}(%rbp), %r11\n    mov (%r11), %rax\n    mov 8(%r11), %rdx\n", v.off)),
        Ty::NumLocal => unreachable!("numeric locals load through cg_num"),
        Ty::F64 => unreachable!("floats load through cg_f64_load (xmm0/rdi), never the rax/rdx channel"),
        Ty::I64 | Ty::Block(..) | Ty::Bool | Ty::Date | Ty::AView => out.push_str(&format!("    mov -{}(%rbp), %rax\n", v.off)),
        Ty::Dyn if is_sarr(id) && module_static::is_module_binding(id) => {
            // S4 shared module array: the name has no stable frame
            // copy - a rebuild in ANY frame replaces the canonical
            // .data casilla, so every bare-name read loads it fresh
            // (probe: len(a)/LOCAL b:=a after a callee rebuild).
            let label = module_static::storage(&CUR_FN.with(|c| c.borrow().clone()), id);
            out.push_str(&format!("    mov {}(%rip), %rax\n    mov {}+8(%rip), %rdx\n", label, label));
        }
        Ty::Str | Ty::StrOwn | Ty::DArr | Ty::DArrU | Ty::DArr2 | Ty::DArr3 | Ty::DArr4 | Ty::DArrS | Ty::Dyn | Ty::Hash | Ty::DArrDyn => {
            // ptr at -(off), len at -(off-8) - same layout as the store
            out.push_str(&format!("    mov -{}(%rbp), %rax\n", v.off));
            out.push_str(&format!("    mov -{}(%rbp), %rdx\n", v.off - 8));
        }
        // Only the address word is meaningful; value-position use
        // of a borrowed parameter is rejected by the escape
        // post-pass, so the second word never matters.
        Ty::DArrRef | Ty::DArrRef2 => out.push_str(&format!("    mov -{}(%rbp), %rax\n    xor %edx, %edx\n", v.off)),
        Ty::Arr(_) => unreachable!("whole-array values are emitted via cg_array_value"),
        Ty::Obj(_) if module_static::is_module_binding(id) => {
            let label=module_static::storage(&CUR_FN.with(|c|c.borrow().clone()),id);
            out.push_str(&format!("    mov {}(%rip), %rax\n",label));
        }
        Ty::DArrObj(_) => unreachable!("A1 whole object-array values are rejected in analysis"),
        Ty::Obj(_) => out.push_str(&format!("    mov -{}(%rbp), %rax\n", v.off)),
    }
}
