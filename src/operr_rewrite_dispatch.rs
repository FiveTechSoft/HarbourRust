// operr_rewrite_dispatch,
// extracted from hbc.rs in round
// 332 (2026-12-15). Split of
// src/hbc.rs, same method as
// rounds 14-331: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of
// operr_rewrite, one level
// shallower here). The inverse
// check in move332.py re-indents
// and compares 0 lines different,
// before writing hbc.rs. No blank
// or exempt lines in the body.
// Sixth round of batch 327-336,
// accumulated uncommitted on
// b6d86578 plus rounds 327-331
// (push-prep10; rounds 317-326
// plus the Blood roadmap section
// confirmed pushed as remote
// main 07d8b75, tree identical
// to b6d86578).
// Re-measured on that tree plus
// rounds 327-331 (hbc.rs 9,959
// lines; census332.log in
// ~/workspace/hr-gate332/): below
// the pending giants
// emit_asm_inner 3,379,
// check_stmts 970 and real_main
// 447, two whole bodies tie at
// 27 lines: operr_rewrite and
// compute_int_only.
// operr_rewrite goes first as
// the smaller blast radius of
// the two: it rewrites only the
// emitted text tail its caller
// hands it and mints labels,
// where compute_int_only writes
// four thread-locals that the
// checker reads program-wide and
// dereferences raw pointers
// under unsafe.
// What it does: it rewrites the
// plain error jumps emitted
// since `start` into stubs that
// record the operator code in
// hbc_err_op first, so the
// BASE argument-error dispatch
// (operr_helper, round 328) can
// name the operator. It is a
// no-op off Linux (operr_enabled
// also excludes both Mach-O
// modes) and when start is past
// the end. A conditional jump
// to hbc_type_error -- or to
// the hbc_len_error,
// hbc_val_arg_error or
// hbc_strarg_error variants,
// normalized to hbc_type_error
// for matching -- becomes the
// inverted jump to a fresh
// .Lopok label, the movq of the
// code, and a jmp to the
// original target; a plain jmp
// becomes movq plus jmp to the
// original target; a call to
// hbc_divarg_error or
// hbc_val_arg_error gets the
// movq inserted before it and
// is otherwise kept; every
// other line, including other
// call ..._error lines, passes
// through unchanged. Sites
// already rewritten no longer
// match the conditional forms,
// though a stub's jmp line can
// be rewritten again by an
// enclosing operator, which is
// why a nested (n * 2) + 1
// failure reports the outer
// code. Callers: cg_expr_dispatch
// for Bin/Call/Inc/Cmp and
// cg_f64_load for Bin/Call in
// float context, each passing
// the output length from before
// the expression was emitted.
// AUDIT: the return type is
// unit and the body ends with
// out.push_str(&res);, so the
// wrapper tail call returns
// exactly what the original
// returned on every path. The
// two early `return;`s return
// from the dispatch fn instead
// of the original, which is
// equivalent because the
// wrapper does nothing after
// the call and the caller
// observes only `out`, not yet
// touched on either early path
// (the split_off happens after
// both guards). No break
// anywhere; the one `continue`
// stays inside the for loop it
// belonged to, moved whole with
// it. No thread-local or static
// is read or written directly
// and no declaration moves: the
// shared state stays behind the
// two helpers, operr_enabled
// (reads the Mach-O flags) and
// fresh_lbl (the label counter),
// called in the same order and
// number of times as before.
// Free names via super::: the
// type Target and the fns
// operr_enabled and fresh_lbl.
// All six call sites keep
// calling the hbc.rs wrapper
// with name and signature
// exact, so the callers are
// unchanged.
// DESIGN (whole body as one
// helper): the tail scan, the
// target normalization and the
// stub rendering are one
// rewrite of one emitted tail;
// splitting the per-line match
// from the guard and splice
// would publish half a rewrite
// for no gain. The whole-body
// inputs are already exactly
// the callers': target, output,
// start offset and code in,
// the rewritten tail appended
// back in place.
// EQUIVALENCE: the same emitted
// tail is rewritten to the same
// stub text, with the same
// fresh labels minted in the
// same order, or left alone on
// the same guard, exactly as
// before.

use super::{fresh_lbl, operr_enabled, Target};

pub(crate) fn operr_rewrite_dispatch(target: Target, out: &mut String, start: usize, code: u32) {
if !operr_enabled(target) { return; }
if start > out.len() { return; }
let tail = out.split_off(start);
let mut res = String::with_capacity(tail.len() + 64);
for line in tail.split_inclusive('\n') {
    let t = line.trim_end_matches('\n');
    let tgt = ["hbc_type_error", "hbc_len_error", "hbc_val_arg_error", "hbc_strarg_error"].iter().find(|g| t.ends_with(&format!(" {}", g))).copied();
    let t2 = match tgt { Some(g) => t.replace(g, "hbc_type_error"), None => t.to_string() };
    let t_orig = t;
    let t = if t_orig.trim_start().starts_with("call") { t_orig } else { t2.as_str() };
    let inv = match t {
        "    jne hbc_type_error" => Some("je"),
        "    je hbc_type_error" => Some("jne"),
        "    jnz hbc_type_error" => Some("jz"),
        "    jmp hbc_type_error" => Some(""),
        "    call hbc_divarg_error" | "    call hbc_val_arg_error" => { res.push_str(&format!("    movq ${}, hbc_err_op(%rip)\n", code)); res.push_str(line); continue; }
        _ => None,
    };
    match inv {
        Some("") => res.push_str(&format!("    movq ${}, hbc_err_op(%rip)\n    jmp {}\n", code, tgt.unwrap_or("hbc_type_error"))),
        Some(i) => { let l = fresh_lbl(); res.push_str(&format!("    {} .Lopok{}\n    movq ${}, hbc_err_op(%rip)\n    jmp {}\n.Lopok{}:\n", i, l, code, tgt.unwrap_or("hbc_type_error"), l)); }
        None => res.push_str(line),
    }
}
out.push_str(&res);
}
