// check_block_body_inner_dispatch, extracted
// from hbc.rs in round 270 (2026-12-12). Split
// of src/hbc.rs, same method as rounds 14-269:
// the code moved verbatim, modulo a uniform
// four-space dedent (the span was the whole body
// of check_block_body_inner, one level shallower
// here). No exempt lines: no blank lines, no
// column-0 lines, no line ending with a
// backslash (so no backslash continuation can be
// touched), no odd-quote lines and no raw or
// multiline string literals. The inverse check
// in move270.py re-indents and compares 0 lines
// different, before writing hbc.rs.
// Re-measured after round 269:
// check_block_body_inner is 128 lines (body 126)
// with exactly one call line, in its
// check_block_body wrapper in hbc.rs (which adds
// the EVAL_HINT string-parameter rejection
// rewrite after the call); no extracted module
// calls it directly (type_expr_blocklit_hashlit
// calls check_block_body). No direct recursion
// inside the span; the body types each block
// expression through type_expr, which may reach
// check_block_body again for a nested block
// literal, through the same wrapper, exactly as
// before.
// The span is the whole codeblock body check:
// parameter typing by capture/comparator/eval
// mode, the nested-STATIC, static-only and
// escaping-capture guards, capture resolution
// against the enclosing env (moved, byref,
// escaping and type rejections), registration of
// BLOCK_CAPTURES / BLOCK_PARAM_TYS / ESCAPE_MUT /
// PERSISTENT_INTEGER_BLOCKS, then typing every
// body expression and the discarded-NIL,
// final-NIL, final-bool, ASort-literal and
// scalar-FOR tail rules.
// Alternatives studied and left: stmt_mentions
// (104) and emit_block (88) are clean whole-body
// candidates but smaller; real_main (393) still
// needs a non-self-referential span (pos borrows
// args / default_output); check_stmts (935)
// still needs the enum-observe design for its
// post-match observe; emit_asm_inner (3,357) is
// the large remaining span and would need a
// separable contiguous sub-span study.
// check_block_body_inner goes now because it is
// the largest remaining clean whole-body
// candidate, like cg_expr_inner (round 269) and
// the whole-body rounds before.
// DESIGN (whole body as one helper): the guard
// order IS the rejection contract (nested-STATIC
// before static-only before escaping before the
// historical no-capture fallback; capture type
// checks in moved/byref/escaping/type order), so
// splitting the span would scatter that order
// across files and risk reordering rejections.
// Moving the whole body keeps every guard in the
// original sequence. The caller keeps the fn
// name and type its one call line uses and one
// delegating line.
// EQUIVALENCE: every statement runs in the
// original order exactly once; nothing is
// evaluated in the caller beyond passing the
// same references. The 12 returns keep their
// destination: returning from the helper returns
// from the wrapper at the same point, so the
// check_block_body EVAL_HINT rewrite still sees
// the same Err; the single continue (skipping a
// parameter or already-registered capture) stays
// in its own loop; there is no break. The 13
// thread-locals read or written in the span are
// the same statics via super::, with the same
// effects in the same order. Closures in the
// span capture only locals of the span itself.
// FREE NAMES: modules block_ret, module_static,
// shared_local; fns free_vars, is_output_call,
// module_scalar_getter, ty_name, type_expr,
// visit_expr_ref; types Expr, Local, Sig, Ty;
// thread-locals BLOCK_CAPTURES, BLOCK_PARAM_TYS,
// CAPTURE_MODE, COMPARATOR_MODE,
// CURDIR_LINUX_NATIVE, DECIMAL_LOCAL_PROFILE,
// ESCAPE_BLOCKS, ESCAPE_MUT, ESC_ENV_USED,
// EVAL_HINT, FOR_INLINE_BLOCKS, MACRO_CONTEXT,
// PERSISTENT_INTEGER_BLOCKS. All resolve via
// super::. NAME SHARING: module and fn share
// the name, so the caller qualifies to the
// module path (round-200 precedent).

use super::{
    block_ret, module_static, shared_local, free_vars,
    is_output_call, module_scalar_getter, ty_name, type_expr,
    visit_expr_ref, Expr, Local, Sig, Ty, BLOCK_CAPTURES,
    BLOCK_PARAM_TYS, CAPTURE_MODE, COMPARATOR_MODE,
    CURDIR_LINUX_NATIVE, DECIMAL_LOCAL_PROFILE, ESCAPE_BLOCKS,
    ESCAPE_MUT, ESC_ENV_USED, EVAL_HINT, FOR_INLINE_BLOCKS,
    MACRO_CONTEXT, PERSISTENT_INTEGER_BLOCKS,
};

pub(crate) fn check_block_body_inner_dispatch(id: usize, params: &[String], body: &[Expr], env: &[Local], sigs: &mut Vec<Sig>, n: usize) -> Result<Ty, String> {
// Parameter typing: the FIRST parameter is AScan's element (integer
// arrays deliver I64, string arrays deliver a borrowed Str); a second
// parameter is the 1-based position (integer); without the context
// parameters are integers (the historical rule). COMPARATOR_MODE
// (ASort's bOrder) types EVERY parameter as an element.
let comparator = COMPARATOR_MODE.get();
let pty = |i: usize| match CAPTURE_MODE.get() {
    Some(0) => Ty::I64,
    Some(2) => Ty::Dyn,
    Some(1) if i == 0 && !comparator => Ty::Str,
    Some(1) if comparator => Ty::Str,
    None => super::eval_call_scope::param(id, i)
        .or_else(|| EVAL_HINT.with(|m| m.borrow().0.get(&id).and_then(|v| v.get(i).copied())))
        .unwrap_or(Ty::I64),
    _ => Ty::I64,
};
// Captures: free names that are not parameters. Read-only, 16-byte
// casillas only (string borrows, integers, Dyn); anything else (or a
// moved local) is a named rejection.
let mut caps: Vec<(String, Ty)> = Vec::new();
// A process-static integer needs no detached environment: capture its
// canonical address, not an owner-frame value. Keep AScan/ASort on
// their existing read-only capture path and reject mixed local captures.
let mut nested_static=false;
for e in body {visit_expr_ref(e,&mut |e|if let Expr::BlockLit(_,ps,es)=e {
    for e in es {let mut ns=Vec::new();free_vars(e,&mut ns);if ns.iter().any(|v|!ps.contains(v)&&module_static::current_integer_slot(v)){nested_static=true;}}
});}
if CAPTURE_MODE.get().is_none() && nested_static && CURDIR_LINUX_NATIVE.with(|v|v.get()) && !MACRO_CONTEXT.with(|v|v.get()) {
    return Err(format!("line {}: persistent integer Eval capture guard: nested STATIC references need a separate environment",n));
}
let mut static_names=Vec::new();
for e in body {let mut found=Vec::new();free_vars(e,&mut found);for v in found {if !params.contains(&v) && !static_names.contains(&v) {static_names.push(v);}}}
let gui_event = super::gui_native::event_literal(id) && CAPTURE_MODE.get().is_none()
    && !MACRO_CONTEXT.with(|v|v.get()) && !super::THREADS.with(|v|v.get());
let gui_scoped = gui_event && !static_names.is_empty()
    && static_names.iter().any(|v| !module_static::current_integer_slot(v));
if gui_event {
    let mut unsupported_shape = false;
    let mut unlowered_self = false;
    for e in body {
        visit_expr_ref(e, &mut |x| {
            unlowered_self |= matches!(x, Expr::SelfObj | Expr::SelfGet(..));
            unsupported_shape |= matches!(x, Expr::ByRef(..) | Expr::RefEval(..)
                | Expr::BlockLit(..) | Expr::SelfObj | Expr::SelfGet(..)
                | Expr::Index(..) | Expr::Index2(..) | Expr::Index3(..)
                | Expr::Index4(..) | Expr::IdxCompound(..));
        });
    }
    if unlowered_self || (unsupported_shape && !static_names.is_empty()) {
        return Err(format!("line {}: GUI ACTION captures do not support nested blocks, indexed values, Self or @ aliases", n));
    }
}
if gui_scoped {
    // A live owner frame is the sole source of truth. Admit only fixed
    // integer locals and borrowed typed object receivers; no strings, Dyn or aliases.
    for name in &static_names {
        if module_static::current_integer_slot(name) { continue; }
        if !super::gui_native::local_capture(id, name)
            || !env.iter().rev().find(|v| v.name == *name)
                .is_some_and(|v| matches!(v.ty, Ty::I64 | Ty::Obj(_)) && !v.moved && !v.byref && !v.ro) {
            return Err(format!("line {}: GUI ACTION capture `{}` requires a live top-level integer/object LOCAL or integer STATIC", n, name));
        }
    }
    super::gui_native::mark_scoped(id);
}
let static_only = CAPTURE_MODE.get().is_none() && !static_names.is_empty() && static_names.iter().all(|v|module_static::current_integer_slot(v))
    && (CURDIR_LINUX_NATIVE.with(|v|v.get()) || gui_event) && !MACRO_CONTEXT.with(|v|v.get());
// Name this boundary before the historical no-capture fallback. A
// mixed frame/static block must never be accepted as a static snapshot.
let escaping_caps = CAPTURE_MODE.get().is_none() && !static_only && !static_names.is_empty()
    && ESCAPE_BLOCKS.with(|set|set.borrow().contains(&id)) && CURDIR_LINUX_NATIVE.with(|v|v.get()) && !MACRO_CONTEXT.with(|v|v.get());
let mut esc_mut: Vec<String> = Vec::new();
if escaping_caps {
    let mut other=false;
    for e in body {visit_expr_ref(e,&mut |x|match x {
        Expr::Set(nm,_)|Expr::Inc(nm,..)=>{if !esc_mut.contains(nm){esc_mut.push(nm.clone());}}
        Expr::IdxCompound(..)=>{other=true;}
        _=>{}});}
    if other {
        return Err(format!("line {}: codeblock captures are not in this increment (a block that returns from its function may not use indexed compound assignment on a capture)",n));
    }
    esc_mut.retain(|nm|!params.contains(nm));
}
if CAPTURE_MODE.get().is_none() && !static_only && !static_names.is_empty() && !escaping_caps
    && CURDIR_LINUX_NATIVE.with(|v|v.get()) && !MACRO_CONTEXT.with(|v|v.get()) {
    let unsupported=static_names.iter().find(|v|!module_static::current_integer_slot(v)).unwrap_or(&static_names[0]);
    return Err(format!("line {}: codeblock captures are not in this increment (`{}` is not a codeblock parameter); persistent integer Eval capture guard: local and mixed captures need a separate environment",n,unsupported));
}
if static_only {PERSISTENT_INTEGER_BLOCKS.with(|v|{v.borrow_mut().insert(id);});}
if CAPTURE_MODE.get().is_some() || static_only || escaping_caps || gui_scoped {
    for e in body {
        let mut found = Vec::new();
        free_vars(e, &mut found);
        for v in found {
            if params.iter().any(|p| *p == v) || caps.iter().any(|(c, _)| *c == v) {
                continue;
            }
            match env.iter().rev().find(|x| x.name == v) {
                Some(loc) => {
                    if loc.moved {
                        return Err(format!("line {}: codeblock capture of the moved value `{}` is not in this increment", n, v));
                    }
                    if loc.byref {
                        return Err(format!("line {}: codeblock capture of the `@`-parameter `{}` is not in this increment", n, v));
                    }
                    if escaping_caps && !matches!(loc.ty, Ty::Str | Ty::I64) {
                        return Err(format!("line {}: codeblock captures are not in this increment (`{}` is {}: a block that returns from its function captures integer or string parameters only)", n, v, ty_name(loc.ty)));
                    }
                    if !matches!(loc.ty, Ty::Str | Ty::StrOwn | Ty::I64 | Ty::Dyn) && !(CAPTURE_MODE.get()==Some(2)&&loc.ty==Ty::Bool) && !(gui_scoped && matches!(loc.ty, Ty::Obj(_))) {
                        return Err(format!("line {}: codeblock capture of `{}` ({}) is not in this increment (strings, integers and Dyn casillas only)", n, v, ty_name(loc.ty)));
                    }
                    caps.push((v, loc.ty));
                }
                None => return Err(format!("line {}: codeblock captures are not in this increment (`{}` is not a codeblock parameter)", n, v)),
            }
        }
    }
    if escaping_caps {
        for nm in &esc_mut {
            match caps.iter().find(|(c,_)|c==nm) {
                Some((_,Ty::I64)) => {}
                _ => return Err(format!("line {}: codeblock captures are not in this increment (`{}` is assigned inside a block that returns from its function: only integer parameters may be assigned there)", n, nm)),
            }
        }
        if !esc_mut.is_empty() {ESCAPE_MUT.with(|m|{m.borrow_mut().insert(id, esc_mut.clone());});}
    }
    if !caps.is_empty() {
        BLOCK_CAPTURES.with(|m| m.borrow_mut().insert(id, caps.clone()));
        if ESCAPE_BLOCKS.with(|set| set.borrow().contains(&id)) { ESC_ENV_USED.with(|v| v.set(true)); }
    }
} else {
    for e in body {
        let mut found = Vec::new();
        free_vars(e, &mut found);
        for v in found {
            if !params.iter().any(|p| *p == v) {
                return Err(format!("line {}: codeblock captures are not in this increment (`{}` is not a codeblock parameter)", n, v));
            }
        }
    }
}
BLOCK_PARAM_TYS.with(|m| m.borrow_mut().insert(id, (0..params.len()).map(|i| pty(i)).collect()));
let mut benv: Vec<Local> = params.iter().enumerate().map(|(i, p)| Local { name: p.clone(), ty: pty(i), moved: false, ro: false, byref: false, kd: false }).collect();
for (cname, cty) in &caps {
    benv.push(Local { name: cname.clone(), ty: *cty, moved: false, ro: matches!(cty, Ty::Obj(_)) || (!static_only && !gui_scoped && !esc_mut.contains(cname)), byref: false, kd: false });
}
for (i, e) in body.iter().enumerate() {
    let (t, gui_discarded) = super::gui_native::action_check(gui_event, || {
        let t = type_expr(e, &mut benv, sigs, n)?;
        Ok::<_, String>((t, i + 1 < body.len() && super::gui_native::action_effect(e, t)))
    })?;
    // A discarded non-final NIL-producing call runs for its effect
    // (oracle t1f: {|| 42, QOut("test") } prints and returns NIL).
    let discarded_nil = i + 1 < body.len() && matches!(e, Expr::Call(id, _) if is_output_call(id) || sigs.iter().any(|s| s.name == *id && s.nil_ret_only));
    let final_nil = i + 1 == body.len() && t == Ty::Dyn && matches!(e, Expr::Call(id, _) if is_output_call(id) || sigs.iter().any(|s| s.name == *id && s.nil_ret_only));
    let final_owned_string = i + 1 == body.len() && t == Ty::StrOwn
        && CAPTURE_MODE.get().is_none() && caps.is_empty()
        && super::local_eval_string::returns_owned_string(id);
    let final_bool = i + 1 == body.len() && t == Ty::Bool && (block_ret::block_bool_tail(e)||(CAPTURE_MODE.get()==Some(2)&&matches!(e,Expr::Call(id,_)if shared_local::trace_helper(id)||shared_local::throw_helper(id))));
    let asort_literal=CAPTURE_MODE.get()==Some(2)&&i+1==body.len()&&matches!(e,Expr::Nil|Expr::Str(_));
    let scalar_for=FOR_INLINE_BLOCKS.with(|v|v.borrow().contains(&id)) && params.is_empty()&&body.len()==1&&t==Ty::Dyn&&module_scalar_getter(e);
    if scalar_for && (!DECIMAL_LOCAL_PROFILE.with(|v|v.get())||MACRO_CONTEXT.with(|v|v.get())||shared_local::active()){return Err(format!("line {}: scalar module getter FOR blocks require ordinary Linux without threads/macros/shared captures",n));}
    if t != Ty::I64 && !gui_discarded && !discarded_nil && !final_nil && !final_bool && !final_owned_string && !asort_literal && !scalar_for {
        return Err(format!("line {}: codeblock bodies are integer expressions, NIL-only calls or a final logical comparison in this increment", n));
    }
}
Ok(Ty::Block(params.len(), block_ret::block_body_kind(id, body, sigs, is_output_call)))
}
