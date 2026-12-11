// cg_send_discard, extracted from hbc.rs in round 193
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-192: the code moved verbatim. This is the whole top-level
// function L15984-L16005 (22 lines by brace count) pre-move,
// confirmed by ~/workspace/hr-gate193/audit193.py (AUDIT193
// OK, 61 checks). There is NO trailing blank: the 3-line
// comment below the fn belongs to cg_cond_jump (it names
// true_label, a cg_cond_jump parameter; relocated there in
// round 192) and stays in hbc.rs. The splice removes exactly
// the 22 fn lines; the blank above the fn stays. One mod line
// is added after mod cg_dbf_scalar_container (hbc.rs L168):
// mod cg_send_discard. hbc.rs: 27769 -> 27748 lines (-21 net).
// NAME SHARING: the module is named the same as the fn, so
// the hbc.rs call site qualifies to the module path
// (round-160 lesson (2)):
// cg_send_discard::cg_send_discard(...), and the fn keeps
// its name inside src/cg_send_discard.rs (no _helper suffix,
// rounds 159/161/166 precedent).
// LIVE POINTER (round-192 note): src/cg_dynchain.rs already
// imported the fn in its brace list; the import is re-pointed
// at the module path (a new import line after the brace-list
// line, dbf_scan.rs precedent), so the call-site text at
// cg_dynchain.rs:133 stays byte-identical; the header comment
// there is corrected in the same two lines.
// Separability audit (before touching anything): ZERO
// return / ZERO break / ZERO continue (word-boundary regex,
// lesson 119), so no return-equivalence argument is needed
// at all (round-164/167 shape). The match on expr_ty is the
// last statement of the fn, but with zero returns that is
// moot. One closure, written as pipe-c-pipe space bang-c-dot
// borrow, captures NOTHING (c is its own parameter), moves
// verbatim (lesson 120/135). Free names: CLASSES
// (thread-local), cg_value / dyn_expr_owned / expr_ty
// (modules), Ty, plus the signature types Expr, CgLocal,
// Sig, Target -- so the module needs the one import line
// below (same combination as cg_date_math_builtins.rs).
// Labels: the fn EMITS no dot-labels -- only the numeric
// assembler-local labels 81 and 82 (forward refs 81f/82f),
// scoped per emission site by the assembler and emitted
// verbatim like every other numeric label in the tree.
// Defs in the span: 81 twice (once per push_str), 82 once.
// Call sites: hbc.rs:17692 (Stmt::SendStmt) and
// src/cg_dynchain.rs:133 (the @dynchain_d disc branch).
// No comment mentions of the name in hbc.rs.
// Coverage note: probes in ~/workspace/hr-gate193/probes/,
// verified on the before binary (probe193.py, PROBE193 OK,
// 216 probes x 2 modes -- 8 new + 208 round-192/191/190/
// 189/188/187/186/185/184/183/182/181/180/179/178/177/
// 176/175/174/173/172/171/170/169 controls). The arms are
// pinned by differential .s analysis on the before binary
// (each probe compiled with and without its discarded send):
// Dyn + classes (p193-dynclass-discard, full 81/82 tail),
// Dyn + classless (p193-enumvalue-writeback, 81-only tail),
// Dyn borrowed read (p193-enumvalue-discard, no release),
// StrOwn (p193-enumkey-discard, mov rax-rdi + freestr),
// Obj via both sites (p193-ctor-discard, p193-dynchain-
// discard, mov rax-rdi + hrobj_release), default arm
// (p193-sendstr-discard, p193-dynchain-dyn, no release).

use super::{cg_value, dyn_expr_owned, expr_ty, CLASSES, CgLocal, Expr, Sig, Target, Ty};
pub(crate) fn cg_send_discard(e: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
        cg_value::cg_value(e, env, sigs, strs, out, target);
        match expr_ty::expr_ty(e, env, sigs) {
            Ty::Dyn => {
                // Discarded casilla: owned string or object. Tag
                // 13 exists only when classes are in the program
                // (ungated hrobj_release breaks classless Dyn
                // sends such as `__enumvalue` write-back). A
                // borrowed `__enumvalue()` read is never
                // released (it is the container's own cell).
                if !dyn_expr_owned::dyn_expr_owned(e) {
                } else if CLASSES.with(|c| !c.borrow().is_empty()) {
                    out.push_str("    call hbc_float_release\n    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@\n    jne 82f\n    mov %rdx, %rdi\n    call hbc_freestr\n    jmp 81f\n82:\n    @HBC_TAG_KIND@cmp $13, %rax@HBC_TAG_END@\n    jne 81f\n    mov %rdx, %rdi\n    call hrobj_release\n81:\n");
                } else {
                    out.push_str("    call hbc_float_release\n    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@\n    jne 81f\n    mov %rdx, %rdi\n    call hbc_freestr\n81:\n");
                }
            }
            Ty::Obj(_) => out.push_str("    mov %rax, %rdi\n    call hrobj_release\n"),
            Ty::StrOwn => out.push_str("    mov %rax, %rdi\n    call hbc_freestr\n"),
            _ => {}
        }
}
