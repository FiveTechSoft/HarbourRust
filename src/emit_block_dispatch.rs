// emit_block_dispatch, extracted from hbc.rs
// in round 272 (2026-12-12). Split of
// src/hbc.rs, same method as rounds 14-271: the
// code moved verbatim, modulo a uniform
// four-space dedent (the span was the whole body
// of emit_block, one level shallower here).
// No exempt lines: no blank lines, no column-0
// lines, no line ending with a backslash (so no
// backslash continuation can be touched), no
// odd-quote lines and no raw or multiline string
// literals. The inverse check in move272.py
// re-indents and compares 0 lines different,
// before writing hbc.rs.
// Re-measured after round 271: emit_block is 88
// lines (body 86) with no call lines in hbc.rs
// and one call line in cg_func_dispatch, which
// imports it via super::; the wrapper keeps the
// name and type that call line uses. No direct
// recursion: the body evaluates block
// expressions through cg_expr, which may emit
// nested blocks only through the same wrapper
// path as before.
// The span emits one codeblock as a function:
// parameter layout from BLOCK_PARAM_TYS (with
// the shared-Dyn parameter swap in
// SHARED_BLOCK_PARAMS), capture slots above the
// parked owner frame pointer (the module-static
// integer capture taking its storage address and
// continuing the loop), trace link/location,
// parameter copies, body evaluation in order
// (shared-callback literal tail, for-inline
// Dyn-to-i64 call, intermediate discard comment),
// escaping-capture writeback, trace unlink and
// the shared-parameter restore.
// Alternatives studied and left: escape_analysis
// (85, body 78 under a six-line signature) is
// clean but smaller and saves less; real_main
// (393) still needs a non-self-referential span
// (pos borrows args / default_output);
// check_stmts (935) still needs the enum-observe
// design for its post-match observe;
// emit_asm_inner is the large remaining span and
// would need a separable contiguous sub-span
// study. emit_block goes now because it is the
// largest remaining clean whole-body candidate.
// DESIGN (whole body as one helper): splitting
// prologue/body/epilogue would scatter one frame
// contract (lenv, ctx_off, cap_offs, trace_off,
// prev_shared restore) across two files; the
// whole body inputs and output are already
// exactly the caller's: owner, id, params, body,
// sigs, strs, out, target, caps in, () out, with
// emission written through strs and out.
// EQUIVALENCE: every statement runs in the
// original order exactly once; nothing is
// evaluated in the caller beyond passing the same
// references and the Copy target. There is no
// return or break in the span; the one continue
// stays inside the capture loop it belonged to.
// Side effects (thread-local reads/writes
// BLOCK_PARAM_TYS, SHARED_BLOCK_PARAMS,
// MACRO_CONTEXT, PROC_NAME, CUR_FN,
// TRACE_BLOCK_LINES, SHARED_CALLBACK_IDS,
// FOR_INLINE_BLOCKS, ESCAPE_MUT, and strs/out
// appends) run exactly once, inside the helper,
// on the same statics via super::, as before.
// Closures capture only locals of the span.
// Free names via super::: fns cg_expr,
// module_scalar_getter, size_of, trace_link,
// trace_location, trace_unlink; modules expr_ty,
// module_static; types CgLocal, Expr, Sig,
// Target, Ty; thread-locals BLOCK_PARAM_TYS,
// CUR_FN, ESCAPE_MUT, FOR_INLINE_BLOCKS,
// MACRO_CONTEXT, PROC_NAME, SHARED_BLOCK_PARAMS,
// SHARED_CALLBACK_IDS, TRACE_BLOCK_LINES.
// NAME SHARING: module and fn share the name, so
// the caller qualifies to the module path
// (round-200 precedent).

use super::{
    cg_expr, expr_ty, module_scalar_getter,
    module_static, size_of, trace_link,
    trace_location, trace_unlink, CgLocal, Expr,
    Sig, Target, Ty, BLOCK_PARAM_TYS, CUR_FN,
    ESCAPE_MUT, FOR_INLINE_BLOCKS, MACRO_CONTEXT,
    PROC_NAME, SHARED_BLOCK_PARAMS,
    SHARED_CALLBACK_IDS, TRACE_BLOCK_LINES,
};

pub(crate) fn emit_block_dispatch(owner: &str, id: usize, params: &[String], body: &[Expr], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target, caps: &[(String, usize, Ty)]) {
let mut lenv: Vec<CgLocal> = Vec::new();
let mut frame = 0usize;
let ptys = BLOCK_PARAM_TYS.with(|m| m.borrow().get(&id).cloned());
let prev_shared=SHARED_BLOCK_PARAMS.with(|v|v.replace(if ptys.as_ref().map_or(false,|ts|ts.iter().all(|t|*t==Ty::Dyn)){params.to_vec()}else{Vec::new()}));
for (i, p) in params.iter().enumerate() {
    let ty = ptys.as_ref().and_then(|v| v.get(i).copied()).unwrap_or(Ty::I64);
    frame += size_of(ty);
    lenv.push(CgLocal { name: p.clone(), ty, off: frame });
}
let np = params.len();
// The owner's frame pointer arrives in %r10 (set at the callsite when
// captures exist). Parked in the block's own frame before any helper
// call can clobber the register; each capture reloads it. Each capture
// tuple carries the OWNER's slot offset (source) and type; the block
// reserves its own slot (destination) right above the parked ctx
// pointer. Parameter source offsets stay keyed to the parameter count:
// the caller pushes exactly the parameters.
let ctx_off = frame + 8;
let mut cap_offs: Vec<(String, usize)> = Vec::new();
let mut f = ctx_off;
for (cname, _, cty) in caps {
    f += size_of(*cty).max(16);
    cap_offs.push((cname.clone(), f));
    lenv.push(CgLocal { name: cname.clone(), ty: *cty, off: f });
}
frame = f;
let trace_off = frame + if MACRO_CONTEXT.with(|c|c.get()){64}else{48};
frame = trace_off;
out.push_str(&format!("    .align 2\nhbc_blk_{}:\n", id));
out.push_str("    push %rbp\n    mov %rsp, %rbp\n");
// Blocks can now call output/string helpers: align both targets.
let frame = (frame + 15) & !15;
if frame > 0 {
    out.push_str(&format!("    sub ${}, %rsp\n", frame));
}
if !caps.is_empty() {
    out.push_str(&format!("    mov %r10, -{}(%rbp)\n", ctx_off));
    for (cname, ooff, cty) in caps {
        let off = cap_offs.iter().find(|(n, _)| n == cname).map(|(_, o)| *o).expect("checked capture");
        if *ooff==0 && *cty==Ty::RefI64 && module_static::integer_slot(owner,cname) {
            let label=module_static::storage(owner,cname);
            out.push_str(&format!("    lea {}(%rip), %rax\n    mov %rax, -{}(%rbp)\n",label,off));
            continue;
        }
        out.push_str(&format!("    mov -{}(%rbp), %r10\n", ctx_off));
        out.push_str(&format!("    mov -{}(%r10), %rax\n    mov -{}(%r10), %rdx\n", ooff, ooff - 8));
        out.push_str(&format!("    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n", off, off - 8));
    }
}
PROC_NAME.with(|v| *v.borrow_mut() = format!("(b){}", owner.split("__br").next().unwrap_or(owner).to_ascii_uppercase()));
// hb_PValue never reaches a codeblock body (named checker rejection);
// the marker keeps a missed case a panic, never a silent miscompile.
CUR_FN.with(|c| *c.borrow_mut() = format!("(blk){}", owner));
trace_link(trace_off, strs, out);
let block_line = TRACE_BLOCK_LINES.with(|m| m.borrow().get(&id).copied()).unwrap_or(0);
trace_location(&format!("<block#{}>", id), block_line, strs, out);
for (k, p) in params.iter().enumerate() {
    let v = lenv.iter().find(|l| l.name == *p).expect("checked parameter");
    let src = 16 * (np - k);
    out.push_str(&format!("    mov {}(%rbp), %rax\n    mov {}(%rbp), %rdx\n", src,src+8));
    out.push_str(&format!("    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n", v.off,v.off-8));
}
for (i, e) in body.iter().enumerate() {
    if SHARED_CALLBACK_IDS.with(|v|v.borrow().contains(&id)) && i+1==body.len() && matches!(e,Expr::Nil|Expr::Int(_)|Expr::Str(_)) {
        let truth=!matches!(e,Expr::Int(t)if t.parse::<i64>()==Ok(0));
        out.push_str(if truth{"    mov $1, %eax\n"}else{"    xor %eax, %eax\n"});
    }else{cg_expr(e, &lenv, sigs, strs, out, target);}
    if FOR_INLINE_BLOCKS.with(|v|v.borrow().contains(&id)) && body.len()==1 && module_scalar_getter(e) && expr_ty::expr_ty(e,&lenv,sigs)==Ty::Dyn {out.push_str("    call hbc_dyn_to_i64\n");}
    if i + 1 < body.len() {
        out.push_str("    # intermediate block expression: value discarded (probe c4)\n");
    }
}
if let Some(muts) = ESCAPE_MUT.with(|m|m.borrow().get(&id).cloned()) {
    // CLOSURE-1: write the assigned captures back into the block's own heap environment.
    out.push_str("    mov %rax, %r8\n    mov %rdx, %r9\n");
    for nm in &muts {
        if let Some((_, off)) = cap_offs.iter().find(|(n, _)| n == nm) {
            let ooff = caps.iter().find(|(c, _, _)| c == nm).map(|(_, o, _)| *o).expect("capture");
            out.push_str(&format!("    mov -{}(%rbp), %r10\n    mov -{}(%rbp), %rcx\n    mov %rcx, -{}(%r10)\n    mov -{}(%rbp), %rcx\n    mov %rcx, -{}(%r10)\n", ctx_off, off, ooff, off - 8, ooff - 8));
        }
    }
    out.push_str("    mov %r8, %rax\n    mov %r9, %rdx\n");
}
trace_unlink(trace_off, out);
out.push_str("    leave\n    ret\n\n");
SHARED_BLOCK_PARAMS.with(|v|*v.borrow_mut()=prev_shared);
}
