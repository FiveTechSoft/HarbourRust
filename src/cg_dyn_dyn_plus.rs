// cg_dyn_dyn_plus, extracted from hbc.rs in round 183
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-182: the code moved verbatim. This is the whole top-level
// function L15766-L15788 (23 lines by brace count) pre-move,
// with NO own comment above it (the comment block that follows
// it belongs to cg_mul_snapshot), confirmed by
// ~/workspace/hr-gate183/audit183.py (AUDIT183 OK, 80 checks).
// The blank L15765 above the fn is KEPT and the trailing
// blank L15789 is removed with the splice (round-174 splice
// shape), so exactly one blank remains between
// `fn cg_concat_snapshot_ex` (src/cg_concat_snapshot_ex.rs) and the
// cg_mul_snapshot comment. The splice removes exactly fn +
// trailing blank L15766-L15789 (24 lines). One `mod` line is
// added after `mod cg_concat_drop;` (hbc.rs L163):
// `mod cg_dyn_dyn_plus;`.
// NAME SHARING: the module is named the same as the fn, so
// the call site qualifies to the module path (round-160 lesson
// (2)): the qualified call, and hbc.rs imports nothing new --
// the name now denotes the MODULE. The fn keeps its name
// inside the new module (no `_helper` suffix, rounds 159/161/
// 166 precedent).
// Separability audit (before touching anything):
// straight-line emission, ZERO `return` / ZERO `break` /
// ZERO `continue`, so no return-equivalence argument is
// needed at all (round-164/167 shape). TWO closures `|c|`
// (the CG_ARENA_ROOT.with and CHECKED_I64.with predicates),
// each capturing nothing: `c` is its own parameter, verified
// by exact-line match (round-176 lesson (2)). ZERO nested fn
// items. Free names exactly {fresh_lbl, CG_ARENA_ROOT,
// cg_concat_snapshot_ex, cg_concat_drop, CHECKED_I64, Expr,
// CgLocal, Sig, Target}, so the module needs exactly one
// `use super` statement (see below). The snapshot calls are
// bare; the drop calls are already module-qualified in the
// body. Labels: exactly ten fresh-label definitions in the
// raw span (one per arm of the Dyn+Dyn dispatch), counted as
// DEFINITIONS, not jumps (lesson 135); the lesson-160 exact
// marker needs a single-letter suffix and catches none of
// them here (verified 0 in audit183.py), so the per-label
// exact regexes are the tool for this fn. The snapshot labels
// come from cg_concat_snapshot_ex, not from this fn (0 in
// this span). The fn gains pub(crate): it is called from 1
// site -- cg_bin_expr.rs:92, the Dyn+Dyn `+` arm of the Bin
// dispatcher.
// Call sites, qualified with the module path: the module with
// an explicit `use super::{..., cg_dyn_dyn_plus, ...}` line
// (cg_bin_expr.rs:50) keeps it TEXTUALLY UNCHANGED (it now
// binds the module instead of the fn, round-160 lesson (2)).
// LIVE POINTERS (round-165 lesson (2)): none -- no line
// pointer anywhere names this fn's lines; the three prose
// mentions of the name in module comments stay untouched,
// as do the historical notes under docs/.
// `mod cg_dyn_dyn_plus;` sits at hbc.rs L164, right after
// `mod cg_concat_drop;`.
// Coverage note: probes in ~/workspace/hr-gate183/probes/,
// verified on the before binary (probe183.py, PROBE183 OK,
// 120 probes x 2 modes): p183-strstr -- Dyn+Dyn string
// concat, all 10 label defs 1 (stdout 'abcd'); p183-intint --
// Dyn+Dyn int concat, same plus markers (stdout 7);
// p183-float -- Dyn+Dyn float concat, float_new 3 (stdout
// '4.0'); p183-mixfail -- Dyn str + Dyn int, the mixed path
// returns -1 into the error arm (run rc 1, BASE/1081);
// p183-ovf -- Dyn int overflow, the overflow arm fires (run
// rc 1, integer-overflow limit); p183-seq -- Dyn+Dyn concat
// inside a plain BEGIN SEQUENCE, the TRY pad registers at
// runtime (stdout 'abcd' / 'after'); p183-seqerr -- Dyn str
// + Dyn int inside BEGIN SEQUENCE WITH Break, the error
// unwinds through the catch pad into RECOVER (stdout
// 'caught' / 'after'). Plus the 113 round-182/181/180/179/
// 178/177/176/175/174/173/172/171/170/169 probes as controls.
// The parenthesised comma form does NOT reach this fn (the
// Bin inside a Seq is not dynplus-marked; it takes the
// numeric-conversion path) -- documented, not probed.
use super::{cg_concat_drop, cg_concat_snapshot_ex, cg_value, dyn_expr_owned, fresh_lbl, CG_ARENA_ROOT, CHECKED_I64, CgLocal, Expr, Sig, Target};

pub(crate) fn cg_dyn_dyn_plus(a:&Expr,b:&Expr,env:&[CgLocal],sigs:&[Sig],strs:&mut Vec<String>,out:&mut String,target:Target) {
    let k=fresh_lbl();
    let arena_root=CG_ARENA_ROOT.with(|c|c.replace(false));
    // PERF6 (measured, longstr2): a bare VARIABLE operand is read straight
    // from its slot instead of being copied into an exclusively owned
    // snapshot. Reading a variable has no side effects, so the other
    // operand's evaluation cannot invalidate these bytes; hbc_strcat and
    // hbc_dyn_addf both COPY their operands and never release them; and
    // the drop below is skipped for this side, so no borrowed payload
    // reaches the release path (the invariant the snapshot exists to
    // keep). A rodata slot (tag 2) is retagged to the owned-string tag 4
    // WITHOUT copying, purely for the dispatch test: strcat copies the
    // bytes and nothing frees the rodata.
    // CALLER PRECONDITION: cg_bin_expr.rs reaches this arm only when both
    // operands are statically Ty::Dyn, and it is the fn's only call site.
    // The borrow below is sound for that shape; a future second call site
    // that admits another type (a typed Str slot, say) must re-check it,
    // because a non-Dyn slot's payload can carry provenance this arm does
    // not expect.
    // BOTH operands or neither: borrowing only one side would leave an
    // earlier-captured pointer exposed to the other side's side effects
    // (`x + Mut()`, where Mut frees and replaces x's string - Harbour
    // prints the value x had when it was read, oracle probe c6). Two bare
    // variable reads have no side effects at all, which is what makes the
    // pair safe to hold borrowed across the whole concat.
    let both_vars = matches!(a, Expr::Var(_)) && matches!(b, Expr::Var(_))
        && !dyn_expr_owned::dyn_expr_owned(a) && !dyn_expr_owned::dyn_expr_owned(b);
    let (borrow_a, borrow_b) = (both_vars, both_vars);
    let (la, lb) = (fresh_lbl(), fresh_lbl());
    // Same two-snapshot frame and TRY landing pad as the Dyn+Str concat.
    // Result is a Dyn cell: rax=tag (4 owned string / 0 integer), rdx=payload.
    if borrow_a {
        cg_value::cg_value(a,env,sigs,strs,out,target);
        out.push_str(&format!("    @HBC_TAG_KIND@cmp $2, %rax@HBC_TAG_END@\n    jne .LcborA{la}\n    mov $4, %eax\n.LcborA{la}:\n"));
    } else {
        cg_concat_snapshot_ex::cg_concat_snapshot_ex(a,env,sigs,strs,out,target,true);
    }
    out.push_str(&format!("    sub $64, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    movq $1, 16(%rsp)\n    movq $0, 24(%rsp)\n    movq $0, 48(%rsp)\n    cmpq $0, hbc_seq_edepth(%rip)\n    je .Lcseval{k}\n    lea .Lcscatch{k}(%rip), %rdi\n    call hbc_seq_push\n    movq $1, 48(%rsp)\n.Lcseval{k}:\n"));
    if borrow_b {
        cg_value::cg_value(b,env,sigs,strs,out,target);
        out.push_str(&format!("    @HBC_TAG_KIND@cmp $2, %rax@HBC_TAG_END@\n    jne .LcborB{lb}\n    mov $4, %eax\n.LcborB{lb}:\n"));
    } else {
        cg_concat_snapshot_ex::cg_concat_snapshot_ex(b,env,sigs,strs,out,target,true);
    }
    out.push_str(&format!("    mov %rax, 16(%rsp)\n    mov %rdx, 24(%rsp)\n    cmpq $0, 48(%rsp)\n    je .Lcscheck{k}\n    call hbc_seq_pop\n.Lcscheck{k}:\n    @HBC_TAG_KIND@cmpq $4, (%rsp)@HBC_TAG_END@\n    jne .Lcsint{k}\n    @HBC_TAG_KIND@cmpq $4, 16(%rsp)@HBC_TAG_END@\n    jne .Lcserror{k}\n    mov 8(%rsp), %rdi\n    mov -8(%rdi), %rsi\n    mov 24(%rsp), %rdx\n    mov -8(%rdx), %rcx\n"));
    if arena_root {out.push_str("    movb $1, hbc_arena_ok(%rip)\n");}
    out.push_str("    call hbc_strcat\n");
    if arena_root {out.push_str("    movb $0, hbc_arena_ok(%rip)\n");}
    out.push_str("    mov %rax, 32(%rsp)\n    mov %rdx, 40(%rsp)\n");
    if !borrow_a {cg_concat_drop::cg_concat_drop(out,0);}if !borrow_b {cg_concat_drop::cg_concat_drop(out,16);}
    let (ovf, ovfl) = if CHECKED_I64.with(|c| c.get()) { (format!("    jo .Lcsovf{}\n", k), format!(".Lcsovf{}:\n    add $64, %rsp\n    jmp hbc_static_overflow\n", k)) } else { (String::new(), String::new()) };
    out.push_str(&format!("    mov 32(%rsp), %rdx\n    mov $4, %eax\n    add $64, %rsp\n    jmp .Lcsend{k}\n.Lcsint{k}:\n    @HBC_TAG_KIND@cmpq $0, (%rsp)@HBC_TAG_END@\n    je .Lcsia{k}\n    @HBC_TAG_KIND@cmpq $9, (%rsp)@HBC_TAG_END@\n    jne .Lcsmix{k}\n.Lcsia{k}:\n    @HBC_TAG_KIND@cmpq $0, 16(%rsp)@HBC_TAG_END@\n    je .Lcsib{k}\n    @HBC_TAG_KIND@cmpq $9, 16(%rsp)@HBC_TAG_END@\n    jne .Lcsmix{k}\n.Lcsib{k}:\n    mov 8(%rsp), %rdx\n    add 24(%rsp), %rdx\n{ovf}    xor %eax, %eax\n    add $64, %rsp\n    jmp .Lcsend{k}\n{ovfl}.Lcsmix{k}:\n    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    mov 16(%rsp), %rdx\n    mov 24(%rsp), %rcx\n    call hbc_dyn_addf\n    cmp $-1, %rax\n    je .Lcserror{k}\n    mov %rax, 32(%rsp)\n    mov %rdx, 40(%rsp)\n"));
    if !borrow_a {cg_concat_drop::cg_concat_drop(out,0);}if !borrow_b {cg_concat_drop::cg_concat_drop(out,16);}
    out.push_str(&format!("    mov 32(%rsp), %rax\n    mov 40(%rsp), %rdx\n    add $64, %rsp\n    jmp .Lcsend{k}\n.Lcserror{k}:\n"));
    if !borrow_a {cg_concat_drop::cg_concat_drop(out,0);}if !borrow_b {cg_concat_drop::cg_concat_drop(out,16);}
    out.push_str(&format!("    add $64, %rsp\n    jmp hbc_strarg_error\n.Lcscatch{k}:\n"));
    if !borrow_a {cg_concat_drop::cg_concat_drop(out,0);}if !borrow_b {cg_concat_drop::cg_concat_drop(out,16);}
    out.push_str(&format!("    add $64, %rsp\n    jmp hbc_seq_unwind\n.Lcsend{k}:\n"));
}
