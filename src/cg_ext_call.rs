// cg_ext_call, extracted from hbc.rs in round 174
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-173: the code moved verbatim. This is the whole top-level
// function L15733-L15805 (73 lines by brace count) pre-move,
// confirmed by ~/workspace/hr-gate174/audit174.py (AUDIT174 OK,
// 65 checks, first pass), plus the 9-line "Extend-System C
// boundary" comment L15724-L15732, which moves WITH the fn: it
// sits directly above the fn with no blank between and documents
// exactly this fn's contract (each argument marshals to a 16-byte
// Dyn casilla, strings cross as owned clones the caller frees,
// a final slot carries the argument count for hb_pcount, the
// thunk calls HBHBR_FN_<NAME> directly). The 4-line "Layout
// pass" comment L15719-L15722 stays in hbc.rs: it documents the
// layout pass above, not this fn. The splice removes comment +
// fn + trailing blank L15724-L15806 (83 lines) and KEEPS the
// blank L15723, so exactly one blank remains between the Layout
// comment and the obj_fresh comment. One `mod` line is added
// after `mod cg_dyn_free_old;` (hbc.rs L154): `mod cg_ext_call;`.
// NAME SHARING: none. No module named cg_ext_call exists
// and no same-named fn exists anywhere else, so no `_helper`
// suffix applies (rounds 159/161/166 precedent); the fn keeps
// its name inside src/cg_ext_call.rs.
// Separability audit (before touching anything): ONE `return`,
// the internal `return false` on the guard line (round-163
// shape: the fn returns from itself, not from a dispatcher;
// the tail is the plain expression `true`); ONE `continue`
// inside the fn's own `for` loop (ByRef arm), moving verbatim
// with the loop (round-120); ZERO `break`. THREE closures,
// moving verbatim with the body (round-120): `|v|` and `|c|`
// capture only param `id`, `|x|` captures only local `vn`.
// Free names exactly {CgLocal, EXTERNS, Expr, Sig, Target,
// Ty, cg_dyn_stack_release, cg_f64_load, cg_value,
// dyn_expr_owned, expr_ty}, so the module needs exactly one
// `use super` statement (see below). EXTERNS is the
// thread_local at hbc.rs:4173; cg_f64_load is the top-level fn
// at hbc.rs:590; dyn_expr_owned is now src/dyn_expr_owned.rs (round 178);
// cg_dyn_stack_release is now src/cg_dyn_stack_release.rs (round 179); expr_ty and cg_value
// are already-moved modules. The fn emits NO fresh labels
// (no fresh_lbl call; the per-call thunk labels live in
// emit_asm), so no label-collision question arises. The fn
// gains pub(crate): it is called from one site, in the
// already-moved module cg_generic_call_builtins.rs:84.
// Call sites, qualified with the module path (round-160
// lesson (2)): the `use super::{..., cg_ext_call, ...}`
// import line in cg_generic_call_builtins.rs stays textually
// identical -- the imported name now denotes the MODULE --
// and only the call site qualifies to the module path.
// `mod cg_ext_call;` sits at hbc.rs L155, right after
// `mod cg_dyn_free_old;`.
// Coverage note: probes in ~/workspace/hr-gate174/probes/,
// verified on the before binary (probe174.py, PROBE174 OK):
// p174-extdemo -- the extend/demo program (I64/Str/Bool/0-arg
// arms, run through the bridge with myext.o + hbhbr.o);
// p174-apiecho/p174-apif64 -- F64 arm; p174-apiref -- ByRef
// (@u, tag 10) arm; p174-apiarr -- Dyn-held array arm;
// p174-apieval -- Block (tag 7) arm; p174-apiitem -- mixed
// arms incl. a Dyn-owned temp release. Plus the
// round-173/172/171/170/169 probes as controls.
use super::{cg_dyn_stack_release, cg_f64_load, cg_value, dyn_expr_owned, expr_ty, EXTERNS, CgLocal, Expr, Sig, Target, Ty};

// Extend-System C boundary (docs/EXTEND-BRIDGE.md). Returns true when
// the call was emitted through the bridge. Each argument is marshaled
// to a 16-byte Dyn casilla pushed left to right: integers as {0, v},
// logicals as {3, b}, NIL as {1, 0}; strings cross as OWNED clones
// (tag 4, via hbc_strcpy) that the caller frees right after the call -
// the C side only borrows during the call. Dyn values pass through,
// with the registered clean rejection for a Dyn-held array (tag 8).
// A final 16-byte slot carries the argument count for hb_pcount; the
// thunk hbc_fn_<name> calls HBHBR_FN_<NAME> directly (H2.0 decision).
pub(crate) fn cg_ext_call(id: &str, args: &[Expr], env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) -> bool {
    if sigs.iter().any(|v| v.name == id) || !EXTERNS.with(|c| c.borrow().contains(id)) { return false; }
    // The marshal below is target-independent: arguments cross as
    // 16-byte stack casillas and the per-target thunk owns the ABI
    // details of the C call itself.
    let mut str_slots: Vec<usize> = Vec::new();
    let mut dyn_temp_slots: Vec<usize> = Vec::new();
    for (ai, a) in args.iter().enumerate() {
        if let Expr::ByRef(vn) = a {
            // Byref (milestone 2.2): push the ADDRESS of the Dyn casilla
            // with marker tag 10; hb_par* read through, hb_stor* write
            // through (docs/EXTEND-BRIDGE.md).
            let var = env.iter().rev().find(|x| x.name == *vn).expect("checked");
            out.push_str(&format!("    lea -{}(%rbp), %rax\n    sub $16, %rsp\n    movq $10, (%rsp)\n    mov %rax, 8(%rsp)\n", var.off));
            continue;
        }
        match expr_ty::expr_ty(a, env, sigs) {
            Ty::Str | Ty::StrOwn => {
                cg_value::cg_value(a, env, sigs, strs, out, target); // rax=ptr, rdx=len
                out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n    sub $16, %rsp\n    movq $4, (%rsp)\n    mov %rax, 8(%rsp)\n");
                str_slots.push(ai);
            }
            Ty::Bool => {
                cg_value::cg_value(a, env, sigs, strs, out, target); // rax=0/1
                out.push_str("    sub $16, %rsp\n    movq $3, (%rsp)\n    mov %rax, 8(%rsp)\n");
            }
            Ty::Dyn => {
                // Milestone 2.4: a Dyn-held array (tag 8) crosses to C as
                // its borrowed casilla (read-only contract; the caller
                // keeps ownership, C never frees). hb_arrayLen /
                // hb_arrayGet* / hb_arrayGetItemPtr read it; the .prg
                // internal param/return gates stay (ownership).
                cg_value::cg_value(a, env, sigs, strs, out, target); // rax=tag, rdx=payload
                out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                if dyn_expr_owned::dyn_expr_owned(a) {dyn_temp_slots.push(ai);}
            }
            Ty::F64 => {
                // Heap kind5 preserves the complete F64 formatting metadata.
                // The bridge emits legacy inline values only for old callers.
                cg_f64_load(a, env, sigs, strs, out, target); // xmm0=value, rdi=(width<<16)|dec
                out.push_str("    mov %rdi, %rsi\n    movq %xmm0, %rdi\n    call hbc_float_new\n    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                str_slots.push(ai);
            }
            Ty::Block(..) => {
                // Milestone 2.5: the block value is its 8-byte code
                // pointer (Copy); it crosses as a tag-7 Dyn casilla.
                // The checker already pinned BRet::Int (a NIL-returning
                // block is a named rejection).
                cg_value::cg_value(a, env, sigs, strs, out, target); // rax=codeptr
                out.push_str("    sub $16, %rsp\n    movq $7, (%rsp)\n    mov %rax, 8(%rsp)\n");
            }
            _ => {
                // I64 (the checker rejects every other type).
                cg_value::cg_value(a, env, sigs, strs, out, target); // rax=value
                out.push_str("    sub $16, %rsp\n    movq $0, (%rsp)\n    mov %rax, 8(%rsp)\n");
            }
        }
    }
    let n = args.len();
    out.push_str(&format!("    sub $16, %rsp\n    movq ${}, (%rsp)\n    movq $0, 8(%rsp)\n    call hbc_fn_{}\n", n, id));
    // The returned Dyn pair waits in the now-dead argc slot while the
    // owned string argument clones are released with the same helper
    // the epilogue uses (hbc_freestr clobbers rax/rdx).
    out.push_str("    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
    for ai in &str_slots {
        out.push_str(&format!("    mov {}(%rsp), %rdi\n    call hbc_freestr\n", 16 * (n - ai) + 8));
    }
    for ai in dyn_temp_slots {
        cg_dyn_stack_release::cg_dyn_stack_release(out,16*(n-ai),false);
    }
    out.push_str(&format!("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add ${}, %rsp\n", 16 * (n + 1)));
    true
}
