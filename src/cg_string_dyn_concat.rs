// cg_string_dyn_concat, extracted from hbc.rs in round 185
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-184: the code moved verbatim. This is the whole top-level
// function L15792-L15815 (24 lines by brace count) pre-move,
// with NO own comment above it (the comment block that precedes
// it belongs to cg_mul_snapshot), confirmed by
// ~/workspace/hr-gate185/audit185.py (AUDIT185 OK, 78 checks).
// The blank above (L15791) is KEPT and the trailing blank
// L15816 is SPLICED with the fn (25 lines total), so exactly
// one blank remains between cg_mul_snapshot
// (src/cg_mul_snapshot.rs) and the comment "// Module STATIC array cells..."
// (src/const_array_init.rs; round 189). One `mod` line is
// added after `mod cg_dyn_dyn_mul;` (hbc.rs L165):
// `mod cg_string_dyn_concat;`.
// NAME SHARING: the module is named the same as the fn, so
// the call site qualifies to the module path (round-160 lesson
// (2)): the qualified call, and hbc.rs imports nothing new --
// the name now denotes the MODULE. The fn keeps its name
// inside the new module (no `_helper` suffix, rounds 159/161/
// 166 precedent).
// Separability audit (before touching anything):
// straight-line emission, ZERO `return` / ZERO `break` /
// ZERO `continue`, so no return-equivalence argument is
// needed at all (round-164/167 shape). ONE closure `|c|`
// (the CG_ARENA_ROOT.with predicate), capturing nothing: `c`
// is its own parameter, verified by exact-line match
// (round-176 lesson (2)). ZERO nested fn items. Free names
// exactly {fresh_lbl, CG_ARENA_ROOT, cg_concat_snapshot,
// cg_concat_drop, Expr, CgLocal, Sig, Target}, so the module
// needs exactly one `use super` statement (see below). The
// snapshot and drop calls are already module-qualified in the
// body. Labels: exactly five fresh-label definitions in the
// raw span (one per arm), counted as DEFINITIONS, not jumps
// (lesson 135); the lesson-160 exact marker needs a
// single-letter suffix and catches none of them here
// (verified 0 in audit185.py), so the per-label exact
// regexes are the tool for this fn. The snapshot labels come
// from cg_concat_snapshot, not from this fn (0 snapshot
// labels in this span); the Lcscopy/Lcsdone/Lcsnf labels of
// cg_concat_snapshot_ex are likewise 0 in this span's text.
// The fn gains pub(crate): it is called from 1 site --
// cg_bin_expr.rs:100, the Dyn+Str / Str+Dyn `+` arm of the
// Bin dispatcher. Unlike its siblings cg_dyn_dyn_plus and
// cg_dyn_dyn_mul, this fn has NO int/float/mixed arm and NO
// overflow/bigmul guard: after the check both slots must be
// tag 4 (owned string), else the error arm jumps to
// hbc_strarg_error (BASE/1081), NOT hbc_type_error; the
// result is a plain Str (rax=ptr, rdx=len), not a Dyn cell;
// and it has THREE cg_concat_drop lines (result / error /
// catch x 2 slots = 6 calls).
// Call sites, qualified with the module path: the module with
// an explicit `use super::{..., cg_string_dyn_concat, ...}`
// line (cg_bin_expr.rs:50) keeps it TEXTUALLY UNCHANGED (it
// now binds the module instead of the fn, round-160 lesson
// (2)).
// LIVE POINTERS (round-165 lesson (2)): two, both ALREADY
// STALE, both rewritten here WITHOUT line numbers (round-181
// precedent): src/cg_concat_snapshot.rs:37 named the two
// snapshot call sites "(L15851, L15857)" (true lines now
// L15797/L15803; after the move they live in this module);
// src/cg_dyn_dyn_mul.rs:12 named the fn "(fn L15807)" (the
// pre-move number; true post-184 line L15792). The prose
// mention of the name in cg_bin_expr.rs:24 is not a pointer
// and stays untouched, as do the historical notes under
// docs/.
// `mod cg_string_dyn_concat;` sits at hbc.rs L166, right
// after `mod cg_dyn_dyn_mul;`.
// Coverage note: probes in ~/workspace/hr-gate185/probes/,
// verified on the before binary (probe185.py, PROBE185 OK,
// 136 probes x 2 modes): p185-dynstr -- Dyn str + Str
// literal, all 5 label defs 1, strcat 1, cscopy/csdone 1
// (stdout 'abcd'); p185-strdyn -- Str literal + Dyn str,
// same markers (stdout 'abcd'); p185-memvar -- PRIVATE
// memvar Dyn + Str, float_clone 0 (the memvar is owned),
// type_error 2, seq_unwind 4, float_new 2, cvtsi2sd 34
// (stdout 'abcd'); p185-dynint / p185-dynnil /
// p185-dynfloat -- Dyn int / nil / float + Str, the tag
// check fails into the error arm (run rc 1, BASE/1081);
// p185-seq -- Dyn str + Str inside a plain BEGIN SEQUENCE,
// the TRY pad registers at runtime (seq_pop 2, seq_unwind
// 4, dfree 11; stdout 'abcd' / 'after'); p185-seqerr --
// Dyn int + Str inside BEGIN SEQUENCE WITH Break, the error
// unwinds through the catch pad into RECOVER (seq_push 2;
// stdout 'caught' / 'after'). Plus the 128 round-184
// probes as controls. The Dyn+Dyn `+` case does NOT reach
// this fn (the plus arm in cg_bin_expr.rs fires first) --
// verified 0 Lcsint/Lcsia/Lcsib/Lcsmix markers in the
// p185 .s files; documented, not probed.
use super::{cg_concat_drop, cg_concat_snapshot, fresh_lbl, CG_ARENA_ROOT, CgLocal, Expr, Sig, Target};

pub(crate) fn cg_string_dyn_concat(a:&Expr,b:&Expr,env:&[CgLocal],sigs:&[Sig],strs:&mut Vec<String>,out:&mut String,target:Target) {
    let k=fresh_lbl();
    let arena_root=CG_ARENA_ROOT.with(|c|c.replace(false));
    // Stack: two owned {kind,payload} snapshots, result ptr/len, guard
    // flag, padding. No local or array borrow survives RHS evaluation.
    cg_concat_snapshot::cg_concat_snapshot(a,env,sigs,strs,out,target);
    out.push_str(&format!("    sub $64, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    movq $1, 16(%rsp)\n    movq $0, 24(%rsp)\n    movq $0, 48(%rsp)\n    cmpq $0, hbc_seq_edepth(%rip)\n    je .Lcseval{k}\n    lea .Lcscatch{k}(%rip), %rdi\n    call hbc_seq_push\n    movq $1, 48(%rsp)\n.Lcseval{k}:\n"));
    // An internal landing pad exists only under an already active user
    // TRY. It releases the left snapshot when RHS raises/Breaks, then
    // propagates the unchanged pending exception. No new sequence stack
    // usage is introduced into non-TRY/thread programs.
    cg_concat_snapshot::cg_concat_snapshot(b,env,sigs,strs,out,target);
    out.push_str(&format!("    mov %rax, 16(%rsp)\n    mov %rdx, 24(%rsp)\n    cmpq $0, 48(%rsp)\n    je .Lcscheck{k}\n    call hbc_seq_pop\n.Lcscheck{k}:\n    @HBC_TAG_KIND@cmpq $4, (%rsp)@HBC_TAG_END@\n    jne .Lcserror{k}\n    @HBC_TAG_KIND@cmpq $4, 16(%rsp)@HBC_TAG_END@\n    jne .Lcserror{k}\n    mov 8(%rsp), %rdi\n    mov -8(%rdi), %rsi\n    mov 24(%rsp), %rdx\n    mov -8(%rdx), %rcx\n"));
    if arena_root {out.push_str("    movb $1, hbc_arena_ok(%rip)\n");}
    out.push_str("    call hbc_strcat\n");
    if arena_root {out.push_str("    movb $0, hbc_arena_ok(%rip)\n");}
    out.push_str("    mov %rax, 32(%rsp)\n    mov %rdx, 40(%rsp)\n");
    cg_concat_drop::cg_concat_drop(out,0);cg_concat_drop::cg_concat_drop(out,16);
    out.push_str(&format!("    mov 32(%rsp), %rax\n    mov 40(%rsp), %rdx\n    add $64, %rsp\n    jmp .Lcsend{k}\n.Lcserror{k}:\n"));
    cg_concat_drop::cg_concat_drop(out,0);cg_concat_drop::cg_concat_drop(out,16);
    out.push_str(&format!("    add $64, %rsp\n    jmp hbc_strarg_error\n.Lcscatch{k}:\n"));
    cg_concat_drop::cg_concat_drop(out,0);cg_concat_drop::cg_concat_drop(out,16);
    out.push_str(&format!("    add $64, %rsp\n    jmp hbc_seq_unwind\n.Lcsend{k}:\n"));
}
