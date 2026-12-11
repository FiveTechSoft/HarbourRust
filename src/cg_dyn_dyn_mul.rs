// cg_dyn_dyn_mul, extracted from hbc.rs in round 184
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-183: the code moved verbatim. This is the whole top-level
// function L15790-L15805 (16 lines by brace count) pre-move,
// with NO own comment above it (the comment block that precedes
// it belongs to cg_mul_snapshot), confirmed by
// ~/workspace/hr-gate184/audit184.py (AUDIT184 OK, 76 checks).
// There is NO blank above the fn (L15789 is the closing brace
// of cg_mul_snapshot); the trailing blank L15806 is KEPT, so
// the splice removes the fn ONLY (16 lines) and exactly one
// blank remains between cg_mul_snapshot and
// cg_string_dyn_concat (src/cg_string_dyn_concat.rs). One `mod` line is added
// after `mod cg_dyn_dyn_plus;` (hbc.rs L164):
// `mod cg_dyn_dyn_mul;`.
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
// (the CHECKED_I64.with predicate), capturing nothing: `c`
// is its own parameter, verified by exact-line match
// (round-176 lesson (2)). ZERO nested fn items. Free names
// exactly {fresh_lbl, cg_mul_snapshot, bigmul_guard,
// CHECKED_I64, cg_concat_drop, Expr, CgLocal, Sig, Target},
// so the module needs exactly one `use super` statement (see
// below). cg_mul_snapshot and bigmul_guard are still plain
// fns in hbc.rs, imported through `use super` exactly like
// cg_concat_snapshot_ex was in round 183. The drop calls are
// already module-qualified in the body. Labels: exactly ten
// fresh-label definitions in the raw span (one per arm of the
// Dyn+Dyn dispatch), counted as DEFINITIONS, not jumps
// (lesson 135); the lesson-160 exact marker needs a
// single-letter suffix and catches none of them here
// (verified 0 in audit184.py), so the per-label exact
// regexes are the tool for this fn. The snapshot labels come
// from cg_mul_snapshot, not from this fn (0 in this span).
// The fn gains pub(crate): it is called from 1 site --
// cg_bin_expr.rs:96, the Dyn+Dyn `*`/`-` arm (and the
// Dyn/mixed `*`/`+`/`-` arm via mul_mixed_tys) of the Bin
// dispatcher. Unlike its sibling cg_dyn_dyn_plus, this fn
// has NO str arm and NO int-split label: after the check it
// goes straight to the int check (both slots tag 0/9 ->
// integer imul/sub/add with jo to the overflow label), the
// float/mixed path calls the dyn float helper and -1 goes to
// the error arm, which jumps to hbc_type_error (not
// hbc_strarg_error); and it has THREE drop lines, not four
// (the int path jumps straight to the end label with nothing
// owned to free). The bigmul guard is emitted only when
// op == '*', so the bm label def exists only for `*`.
// Call sites, qualified with the module path: the module with
// an explicit `use super::{..., cg_dyn_dyn_mul, ...}` line
// (cg_bin_expr.rs:50) keeps it TEXTUALLY UNCHANGED (it now
// binds the module instead of the fn, round-160 lesson (2)).
// LIVE POINTERS (round-165 lesson (2)): none -- no line
// pointer anywhere names this fn's lines; the two prose
// mentions of the name in module comments stay untouched,
// as do the historical notes under docs/.
// `mod cg_dyn_dyn_mul;` sits at hbc.rs L165, right after
// `mod cg_dyn_dyn_plus;`.
// Coverage note: probes in ~/workspace/hr-gate184/probes/,
// verified on the before binary (probe184.py, PROBE184 OK,
// 128 probes x 2 modes): p184-intmul -- Dyn int * Dyn int,
// all 10 label defs 1 (stdout 12); p184-intsub -- Dyn int -
// Dyn int, 9 defs (no bm def: the guard is emitted only for
// `*`) plus the sub int-op marker (stdout 5); p184-floatmul
// -- Dyn float * Dyn float, float_new 3 (stdout '4.00');
// p184-mixed -- Dyn * I64 literal via mul_mixed_tys, one
// snapshot only (msdone/msnf 1, stdout 6); p184-mixfail --
// Dyn str * Dyn int, the mixed path returns -1 into the
// error arm (run rc 1, BASE/1083); p184-ovf -- Dyn int
// overflow, the overflow arm fires (run rc 1, integer-
// overflow limit); p184-seq -- Dyn int * Dyn int inside a
// plain BEGIN SEQUENCE, the TRY pad registers at runtime
// (stdout 12 / 'after'); p184-seqerr -- Dyn str * Dyn int
// inside BEGIN SEQUENCE WITH Break, the error unwinds
// through the catch pad into RECOVER (stdout 'caught' /
// 'after'). Plus the 120 round-183 probes as controls.
// The `+` Dyn+Dyn case does NOT reach this fn (the plus arm
// in cg_bin_expr.rs fires first); the `+` arm here is
// reachable only via mul_mixed_tys (mixed Dyn/numeric) --
// documented, not probed separately.
use super::{bigmul_guard, cg_concat_drop, cg_mul_snapshot, fresh_lbl, CHECKED_I64, CgLocal, Expr, Sig, Target};

pub(crate) fn cg_dyn_dyn_mul(op:char,a:&Expr,b:&Expr,env:&[CgLocal],sigs:&[Sig],strs:&mut Vec<String>,out:&mut String,target:Target) {
    let k=fresh_lbl();
    let (iop,hf)=match op {'+'=>("add","hbc_dyn_addf"),'-'=>("sub","hbc_dyn_subf"),_=>("imul","hbc_dyn_mulf")};
    cg_mul_snapshot::cg_mul_snapshot(a,env,sigs,strs,out,target);
    out.push_str(&format!("    sub $64, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    movq $1, 16(%rsp)\n    movq $0, 24(%rsp)\n    movq $0, 48(%rsp)\n    cmpq $0, hbc_seq_edepth(%rip)\n    je .Lcseval{k}\n    lea .Lcscatch{k}(%rip), %rdi\n    call hbc_seq_push\n    movq $1, 48(%rsp)\n.Lcseval{k}:\n"));
    cg_mul_snapshot::cg_mul_snapshot(b,env,sigs,strs,out,target);
    let (bmg, bml) = if op == '*' { (bigmul_guard("%rdx", &["8(%rsp)", "24(%rsp)"], &format!(".Lcsbm{}", k)), format!(".Lcsbm{}:\n    add $64, %rsp\n    jmp hbc_static_overflow\n", k)) } else { (String::new(), String::new()) };
    let (ovf, ovfl) = if CHECKED_I64.with(|c| c.get()) { (format!("    jo .Lcsovf{}\n", k), format!(".Lcsovf{}:\n    add $64, %rsp\n    jmp hbc_static_overflow\n", k)) } else { (String::new(), String::new()) };
    out.push_str(&format!("    mov %rax, 16(%rsp)\n    mov %rdx, 24(%rsp)\n    cmpq $0, 48(%rsp)\n    je .Lcscheck{k}\n    call hbc_seq_pop\n.Lcscheck{k}:\n    @HBC_TAG_KIND@cmpq $0, (%rsp)@HBC_TAG_END@\n    je .Lcsia{k}\n    @HBC_TAG_KIND@cmpq $9, (%rsp)@HBC_TAG_END@\n    jne .Lcsmix{k}\n.Lcsia{k}:\n    @HBC_TAG_KIND@cmpq $0, 16(%rsp)@HBC_TAG_END@\n    je .Lcsib{k}\n    @HBC_TAG_KIND@cmpq $9, 16(%rsp)@HBC_TAG_END@\n    jne .Lcsmix{k}\n.Lcsib{k}:\n    mov 8(%rsp), %rdx\n    {iop} 24(%rsp), %rdx\n{ovf}{bmg}    xor %eax, %eax\n    add $64, %rsp\n    jmp .Lcsend{k}\n{ovfl}{bml}.Lcsmix{k}:\n    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    mov 16(%rsp), %rdx\n    mov 24(%rsp), %rcx\n    call {hf}\n    cmp $-1, %rax\n    je .Lcserror{k}\n    mov %rax, 32(%rsp)\n    mov %rdx, 40(%rsp)\n"));
    cg_concat_drop::cg_concat_drop(out,0);cg_concat_drop::cg_concat_drop(out,16);
    out.push_str(&format!("    mov 32(%rsp), %rax\n    mov 40(%rsp), %rdx\n    add $64, %rsp\n    jmp .Lcsend{k}\n.Lcserror{k}:\n"));
    cg_concat_drop::cg_concat_drop(out,0);cg_concat_drop::cg_concat_drop(out,16);
    out.push_str(&format!("    add $64, %rsp\n    jmp hbc_type_error\n.Lcscatch{k}:\n"));
    cg_concat_drop::cg_concat_drop(out,0);cg_concat_drop::cg_concat_drop(out,16);
    out.push_str(&format!("    add $64, %rsp\n    jmp hbc_seq_unwind\n.Lcsend{k}:\n"));
}
