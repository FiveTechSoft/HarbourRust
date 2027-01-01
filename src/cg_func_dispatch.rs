// cg_func_dispatch, extracted from hbc.rs in
// round 263 (2026-12-12). Split of src/hbc.rs, same
// method as rounds 14-262: the code moved verbatim,
// modulo a uniform four-space dedent (the span was
// the whole body of cg_func, one level shallower
// here). Seven lines are exempt from the dedent and
// move byte-exact as they are: three blank lines,
// and the four continuation lines of the three
// multiline string literals in the span (the
// hbc_main_argcount call, the arena enter call and
// the arena leave call), whose leading spaces are
// string content, not indentation. No line ends
// with a backslash, so no backslash continuation
// can be touched; the six odd-quote lines are
// exactly the open/close lines of those three
// multiline literals. The inverse check in
// move263.py re-indents (exempt lines unchanged)
// and compares 0 lines different, before writing
// hbc.rs.
// Re-measured after round 262: cg_func is 357
// lines with two call sites (the base body and the
// byref-variant emission in real_main): variant
// label, numeric/static setup, parameter and local
// layout, prologue emission, the cg_stmts walk,
// the owned-slot epilogue frees, block-literal
// emission and the frame-size .set. Alternatives
// studied and left: real_main (393) still needs a
// non-self-referential span, and check_stmts (935)
// still needs the enum-observe design for its
// post-match observe. cg_func goes now because its
// whole body is one self-contained emission unit,
// like type_expr (round 261) and apply_moves
// (round 262).
// DESIGN (whole body as one helper): splitting
// prologue/walk/epilogue would scatter one frame
// contract (lenv, darr_slots, pcount/trace/unwind
// offsets, arena routing) across two files; the
// whole body is 355 lines and its inputs and
// output are already exactly the caller's: f,
// sigs, strs, out, target, byref in, () out, with
// emission written through strs and out. The
// caller keeps the fn signature both call sites
// use and one line:
//   cg_func_dispatch::cg_func_dispatch(f, sigs,
//       strs, out, target, byref)
// EQUIVALENCE: every statement runs in the
// original order exactly once; nothing is
// evaluated in the caller beyond passing the same
// references and the Copy target. The span has no
// cg_func recursion and no return/break/continue
// of its own (the two return statements are inside
// the arena-routing closure, unchanged). Side
// effects (thread-local writes CUR_FN, PROC_NAME,
// CUR_METHOD_CLASS, PCOUNT_FRAME_OFF, ARENA_CUR,
// OVF_STUBS drain, fresh_lbl counter, strs/out
// appends) run exactly once, inside the helper,
// as before. Closures in the span capture only
// locals of the span itself, as before.
// FREE NAMES: types CgLocal, Expr, Func, Sig,
// Stmt, Target, Ty; fns cg_stmts,
// collect_blocks_stmts, emit_block, fresh_lbl,
// layout_locals, root_param, set_numeric, size_of,
// stmt_line, trace_link, trace_location,
// trace_unlink; modules byref_names_in, float_lit,
// module_static, vas; thread-locals ARENA_ACTIVE,
// ARENA_CUR, ARENA_MAP, AVIEW_FRAME_END,
// BLOCK_CAPTURES, CG_MEMVAR_NAMES, CHECKED_I64,
// CLASSES, CUR_FN, CUR_METHOD_CLASS,
// FE_FRAME_REFDYN, FRAME_UNWIND, I64_META_REFS,
// MACRO_CONTEXT, MAIN_PCOUNT_ARGS, METHOD_CLASS,
// OVF_STUBS, PCOUNT_FRAME_OFF, PCOUNT_FUNCTIONS,
// PERSISTENT_INTEGER_BLOCKS, PROC_NAME. All
// resolve via super::. NAME SHARING: module and
// fn share the name, so the caller qualifies to
// the module path (round-200 precedent).

use super::{
    byref_names_in, cg_stmts, collect_blocks_stmts,
    emit_block, float_lit, fresh_lbl, layout_locals,
    module_static, root_param, set_numeric, size_of,
    stmt_line, trace_link, trace_location,
    trace_unlink, vas, CgLocal, Expr, Func, Sig,
    Stmt, Target, Ty, ARENA_ACTIVE, ARENA_CUR,
    ARENA_MAP, AVIEW_FRAME_END, BLOCK_CAPTURES,
    CG_MEMVAR_NAMES, CHECKED_I64, CLASSES, CUR_FN,
    CUR_METHOD_CLASS, FE_FRAME_REFDYN, FRAME_UNWIND,
    I64_META_REFS, MACRO_CONTEXT, MAIN_PCOUNT_ARGS,
    METHOD_CLASS, OVF_STUBS, PCOUNT_FRAME_OFF,
    PCOUNT_FUNCTIONS, PERSISTENT_INTEGER_BLOCKS,
    PROC_NAME,
};

pub(crate) fn cg_func_dispatch(f: &Func, sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target, byref: Option<&Vec<bool>>) {
// Variant label: the base body is `hbc_fn_<name>`; a `@`-variant adds
// its mask (hk216 family).
let lbl: String = match byref {
    None => f.name.clone(),
    Some(m) => format!("{}__br{}", f.name, m.iter().map(|b| if *b { "1" } else { "0" }).collect::<String>()),
};
set_numeric(f);
I64_META_REFS.with(|c|{
    let mut refs=std::collections::HashSet::new();
    for st in &f.stmts {if let Stmt::Static(_,id,_)=st {refs.insert(id.clone());}}
    if let Some(mask)=byref {if let Some(sg)=sigs.iter().find(|s|s.name==f.name) {for(i,p)in f.params.iter().enumerate(){if mask.get(i).copied().unwrap_or(false)&&sg.params[i]==Ty::I64 {refs.insert(p.clone());}}}}
    *c.borrow_mut()=refs;
});
// Fixed-i64 arithmetic never wraps silently: an overflowing +, -, *,
// unary minus or a[i] op= e stops with a named limit. Harbour would
// promote the value to a double; full numeric promotion remains a
// named boundary.
CHECKED_I64.with(|c| c.set(true));
if byref.is_none() {
    for st in &f.stmts {
        if let Stmt::Static(_, id, value) = st {
            let words = match value {
                Expr::Int(n) => format!("{}, 1", n),
                Expr::Float(text,dec) => {let v=float_lit::harbour_parse_f64(text).expect("checked");format!("{}, {}",v.to_bits(),(float_lit::float_literal_width(text,v)<<16)|*dec as u32)},
                Expr::FloatV(bits,dec) => {let v=f64::from_bits(*bits);let len=if v>9999999999.0||v< -999999999.0 {20u32}else{10};format!("{}, {}",bits,(len<<16)|*dec as u32)},
                Expr::Nil if matches!(module_static::kind(&f.name,id),Some(Ty::Obj(_))) => "0, 0".to_string(),
                Expr::Nil => "1, 0".to_string(),
                Expr::Log(v) => format!("{}, 0", if *v {1}else{0}),
                Expr::Str(_) => "0, 0".to_string(),
                // Persistent fixed array (function-local STATIC):
                // one .quad per i64 cell, constants only, no init
                // hook and no cleanup. Module array literals are
                // dynamic post-flip and take the casilla arm below.
                Expr::ArrLit(es) if module_static::kind(&f.name, id) != Some(Ty::Dyn) && !es.is_empty() && es.iter().all(|e| matches!(e, Expr::Int(v) if v.parse::<i64>().is_ok())) => es.iter().map(|e| match e { Expr::Int(v) => v.clone(), _ => unreachable!("checked STATIC") }).collect::<Vec<_>>().join(", "),
                // Dynamic shared-reference array: a Dyn casilla, NIL
                // until hbc_module_arrays_init stores the object.
                Expr::ArrLit(_) | Expr::DArrNew => "1, 0".to_string(),
                _ => unreachable!("checked STATIC"),
            };
            let storage = module_static::storage(&f.name, id);
            if module_static::first_emission(&storage) {
                out.push_str(&format!("    .data\n    .align 8\n{}: .quad {}\n    .text\n", storage, words));
            }
        }
    }
}
let mut lenv: Vec<CgLocal> = Vec::new();
let mut frame = 0usize;
// Parameters occupy the first frame slots, sized by their pinned type.
// (main has no signature entry: it returns nil and takes no parameters.)
FE_FRAME_REFDYN.with(|s|{
    let mut v = s.borrow_mut();
    v.clear();
    if let Some(m) = byref {
        if let Some(own) = sigs.iter().find(|sg| sg.name == f.name) {
            for (i, pn) in f.params.iter().enumerate() {
                if m.get(i).copied().unwrap_or(false) && own.params[i] == Ty::Dyn { v.push(pn.clone()); }
            }
        }
    }
});
if !f.params.is_empty() {
    let own_sig = sigs.iter().find(|v| v.name == f.name).expect("checked");
    for (i, p) in f.params.iter().enumerate() {
        frame += size_of(own_sig.params[i]);
        // A parameter some caller feeds as `a[i]` arrives as the cell
        // ADDRESS (one word): borrow shape, never freed here.
        let pty = if own_sig.aview[i] { Ty::AView } else if own_sig.borrowed.get(i).copied().unwrap_or(false) && own_sig.params[i] == Ty::DArr { Ty::DArrRef } else if own_sig.borrowed.get(i).copied().unwrap_or(false) && own_sig.params[i] == Ty::DArr2 { Ty::DArrRef2 } else { own_sig.params[i] };
        let pty = if root_param(&f.name,p) {Ty::RefDyn} else if byref.map(|m| m.get(i).copied().unwrap_or(false)).unwrap_or(false) {
            // `@`-received parameter: the slot holds the OWNER's slot
            // address (one word); reads and writes go through it and
            // the slot is never freed here (hk216/hk218).
            match pty {
                Ty::I64 | Ty::Bool => Ty::RefI64,
                Ty::Str | Ty::StrOwn => Ty::RefStrOwn,
                // Object FOR EACH (S12a): the protocol's Dyn loop
                // variable passes by reference (forced variant).
                Ty::Dyn => Ty::RefDyn,
                other => unreachable!("the checker rejects `@` on this parameter type: {:?}", other),
            }
        } else { pty };
        lenv.push(CgLocal { name: p.clone(), ty: pty, off: frame });
    }
}
let nparams = lenv.len();
// The statement walk must start from the DECLARED param sizes (the
// same convention as the lenv offsets above): a `@`-received string
// param is remapped to the one-word RefStrOwn, but its slot still
// advances the frame by size_of(StrOwn) = 16. Summing the remapped
// types instead would start the walk 8 bytes low and collide with
// the param slot (hk238: `for` counter overwrote the byref pointer).
let params_frame = frame;
let mut darr_slots: Vec<(usize, u8)> = Vec::new();
let byref_names_layout = byref_names_in::byref_names_in(&f.stmts);
let mut slot_names: std::collections::HashMap<usize, String> = std::collections::HashMap::new();
// module_static::current() inside layout_locals resolves through
// CUR_FN: it must name THIS function before the walk, or a module
// STATIC bound here is sized from another function's binding table
// (8-byte RefI64 vs 16-byte Dyn casilla) and the frame layout
// diverges from the codegen walk below (probe pB22: segfault when a
// second function exists).
CUR_FN.with(|c| *c.borrow_mut() = f.name.clone());
layout_locals(&f.stmts, &mut lenv, sigs, &mut frame, &mut darr_slots, &f.dyn_names, &byref_names_layout, &mut slot_names);
CG_MEMVAR_NAMES.with(|c|*c.borrow_mut()=lenv.iter().filter(|v|v.off==0).map(|v|v.name.clone()).collect());
// Dynamic-array parameters are owned by this function: their slots are
// freed at the shared epilogue like any other DArr local.
for v in &lenv[..lenv.len().min(f.params.len())] {
    if v.ty == Ty::DArr {
        darr_slots.push((v.off, 0));
    }
    if v.ty == Ty::DArr2 {
        darr_slots.push((v.off, 1));
    }
    if v.ty == Ty::DArr3 {
        darr_slots.push((v.off, 3));
    }
    if v.ty == Ty::DArr4 {
        darr_slots.push((v.off, 6));
    }
    if v.ty == Ty::DArrS {
        darr_slots.push((v.off, 4));
    }
    if v.ty == Ty::StrOwn {
        darr_slots.push((v.off, 5));
    }
    if v.ty == Ty::Hash {
        darr_slots.push((v.off, 2));
    }
    if v.ty == Ty::Dyn {
        // Dyn params own their casilla: the call boundary clones any
        // string payload (tag 4), so the epilogue frees it once.
        darr_slots.push((v.off, 7));
    }
    if matches!(v.ty, Ty::Obj(_)) {
        // Object params own a reference: the boundary retained for
        // this slot; the epilogue releases it.
        darr_slots.push((v.off, 9));
    }
}

let pcount_off=if PCOUNT_FUNCTIONS.with(|v|v.borrow().contains(&f.name)) {frame+=16;frame} else {0};
PCOUNT_FRAME_OFF.with(|v|v.set(pcount_off));
let trace_off = frame + if MACRO_CONTEXT.with(|c|c.get()){64}else{48};
frame = trace_off;
let unwind_off = if FRAME_UNWIND.with(|v|v.get()) && !darr_slots.is_empty() {frame+=48;Some(frame)} else {None};
AVIEW_FRAME_END.with(|c| c.set((frame+15)&!15));
let avframe=fresh_lbl();
out.push_str(&format!("hbc_fn_{}:\n", lbl));
out.push_str("    push %rbp\n    mov %rsp, %rbp\n");
// Forward absolute expression finalized after scratch allocation.
out.push_str(&format!("    sub $.Lavframe{}, %rsp\n",avframe));
if pcount_off>0 && f.name=="main" && MAIN_PCOUNT_ARGS.with(|v|v.get()) {out.push_str(&format!("    call hbc_main_argcount
    mov %rax, -{}(%rbp)
",pcount_off));}
else if pcount_off>0 {if f.name=="main" || f.init || f.name.ends_with("$exit") {out.push_str(&format!("    movq $0, -{}(%rbp)\n",pcount_off));}else{out.push_str(&format!("    mov %r11, -{}(%rbp)\n",pcount_off));}}

PROC_NAME.with(|v| *v.borrow_mut() = f.name.split("__br").next().unwrap_or(&f.name).to_ascii_uppercase());
CUR_FN.with(|c| *c.borrow_mut() = f.name.clone());
CUR_METHOD_CLASS.with(|c| c.set(match METHOD_CLASS.with(|m| m.borrow().get(&f.name).copied()) { Some(ci) => ci as i64, None => -1 }));
trace_link(trace_off, strs, out);
trace_location(&f.name, f.stmts.first().map(stmt_line).unwrap_or(0), strs, out);
// Zero-init every dynamic-array slot (parameters included): the
// epilogue and reassignment free any non-null slot, so every slot must
// start in the known-empty state even when its declaring branch never
// runs. Argument copy-in below overwrites the parameter slots.
for (off, cls) in &darr_slots {
    if *cls == 9 || *cls == 10 {
        // 8-byte object slot: zero its single word only.
        out.push_str(&format!("    movq $0, -{}(%rbp)\n", off));
    } else {
        out.push_str(&format!("    movq $0, -{}(%rbp)\n    movq $0, -{}(%rbp)\n", off, off - 8));
    }
}
// Copy incoming arguments from the caller's stack into the parameter
// slots: arguments were pushed left to right, so arg k sits at
// 16*(n-k)(%rbp) after this prologue (the last argument is nearest).
// Two-word arguments carry pointer/length, value/format, or tag/payload.
for (k, v) in lenv[..nparams].iter().enumerate() {
    let src = 16 * (nparams - k);
    if v.ty == Ty::I64 || v.ty == Ty::Str || v.ty == Ty::DArr || v.ty == Ty::Dyn || v.ty == Ty::DArr2 || v.ty == Ty::DArr3 || v.ty == Ty::DArr4 || v.ty == Ty::DArrS || v.ty == Ty::StrOwn || v.ty == Ty::Hash || v.ty == Ty::F64 {
        // Two-word slots: (pointer, length) for owned data; (value
        // bits, packed metadata) for a float parameter (63zd).
        out.push_str(&format!("    mov {}(%rbp), %rax\n    mov {}(%rbp), %rdx\n", src, src + 8));
        out.push_str(&format!("    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n", v.off, v.off - 8));
    } else {
        out.push_str(&format!("    mov {}(%rbp), %rax\n", src));
        out.push_str(&format!("    mov %rax, -{}(%rbp)\n", v.off));
    }
}
// I2: this function's arena routing (base body only; the `@`-variants
// keep the general allocator in this increment).
let arena_fn = if byref.is_none() && ARENA_ACTIVE.with(|a| a.get()) {
    ARENA_MAP.with(|m| m.borrow().get(&f.name).cloned()).filter(|a| a.any())
} else { None };
let arena_on = arena_fn.is_some();
if arena_on {
    // Function zone: one arena scope per invocation; the eligible
    // slots' frees are suppressed and the payloads die here.
    out.push_str("    call hbc_arena_enter
");
}
ARENA_CUR.with(|c| *c.borrow_mut() = arena_fn.clone());
let mut env: Vec<CgLocal> = lenv[..nparams].to_vec();
let mut walk_frame = params_frame;
let mut label = 0usize;
let byref_names = byref_names_in::byref_names_in(&f.stmts);
if let Some(off)=unwind_off {
    // Register initialized owners with a frame-local linked record.
    // Language handlers snapshot this top without consuming a TRY pad.
    out.push_str(&format!("    lea -{off}(%rbp), %r11\n    mov hbc_frame_top(%rip), %rax\n    mov %rax, 0(%r11)\n    mov %rbp, 8(%r11)\n    mov %rsp, 16(%r11)\n    lea .Lfucatch_{lbl}(%rip), %rax\n    mov %rax, 24(%r11)\n    movq $0, 32(%r11)\n    mov %r11, hbc_frame_top(%rip)\n"));
}
cg_stmts(&f.stmts, &mut env, &mut walk_frame, sigs, strs, out, target, &lbl, &mut label, &[], &darr_slots, &f.dyn_names, &byref_names);
ARENA_CUR.with(|c| *c.borrow_mut() = None);
// Free every dynamic array still owned on this exit path. A slot is
// null when its value was moved out (moves null the source, so each
// allocation has exactly one freeing owner) or when it never held a
// value; freeing checks the pointer, so both cases are safe without
// any path tracking in codegen. The return value was moved to the
// output registers (and its slot nulled) before this point.
out.push_str(&format!(".Lret_{}:\n", lbl));
if let Some(off)=unwind_off {
    // Unlink before cleanup on either path, so propagation visits only
    // still-live outer frames. No exception is popped or replaced.
    out.push_str(&format!("    mov -{off}(%rbp), %r11\n    mov %r11, hbc_frame_top(%rip)\n    jmp .Lfuclean_{lbl}\n.Lfucatch_{lbl}:\n    movq $2, -{}(%rbp)\n.Lfuclean_{lbl}:\n",off-32));
    if MACRO_CONTEXT.with(|v|v.get()) {
        // On propagation the skipped stack can have held trace entries
        // for unregistered frames. Expose the current owner while freeing.
        out.push_str(&format!("    lea -{trace_off}(%rbp), %r11\n    mov %r11, hbc_trace_top(%rip)\n"));
    }
}
// The return value waits on the stack while the frees run: hbc_free
// clobbers rax (and rdx on Windows) and a slot still owned here must
// not destroy it. A FLOAT return rides xmm0/rdi (63zd convention):
// rdi is hbc_free's own argument register, so the pair waits on the
// same 16-byte stack slot in both targets - nested calls and return
// temporaries survive the epilogue by construction (test t770).
let f64_ret = sigs.iter().any(|s| s.name == f.name && s.ret == Some(Ty::F64));
if f64_ret {
    out.push_str("    sub $16, %rsp\n    movsd %xmm0, (%rsp)\n    mov %rdi, 8(%rsp)\n");
} else {
    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
}
// Invalidate callbacks before any captured frame storage is released.
let mut owns_scoped_events = false;
super::visit_stmts_ref(&f.stmts, &mut |_| {}, &mut |e| {
    if let Expr::BlockLit(id, ..) = e {
        owns_scoped_events |= super::gui_native::scoped_event(*id);
    }
});
if owns_scoped_events {
    out.push_str("    mov %rbp, %r10\n    call hrgui_detach_frame\n");
}
if arena_on {
    // All arena payloads of this frame die here, in one rewind; the
    // routed slots below skip their individual frees.
    out.push_str("    call hbc_arena_leave
");
}
for (i, (off, class)) in darr_slots.iter().enumerate() {
    match class {
        1 => {
            // DArr2: free each live child, then the outer block.
            out.push_str(&format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 91{}f\n    mov -{}(%rbp), %rsi\n    call hbc_free2\n91{}:\n", off, i, off - 8, i));
        }
        2 => {
            // Hash: free each live key copy, then the block.
            out.push_str(&format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 91{}f\n    mov -{}(%rbp), %rsi\n    call hbc_hfree\n91{}:\n", off, i, off - 8, i));
        }
        3 => {
            // DArr3: recursive free, two pair-levels (rdx = depth).
            out.push_str(&format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 91{}f\n    mov -{}(%rbp), %rsi\n    mov $2, %edx\n    call hbc_rfree\n91{}:\n", off, i, off - 8, i));
        }
        6 => {
            // DArr4: recursive free, three pair-levels (hk103).
            out.push_str(&format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 91{}f\n    mov -{}(%rbp), %rsi\n    mov $3, %edx\n    call hbc_rfree\n91{}:\n", off, i, off - 8, i));
        }
        4 => {
            // DArrS: free each owned key copy, then the block.
            out.push_str(&format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 91{}f\n    mov -{}(%rbp), %rsi\n    call hbc_sfree\n91{}:\n", off, i, off - 8, i));
        }
        5 => {
            // StrOwn: an owned string copy; hbc_freestr(ptr) releases
            // exactly 16 + cap bytes (cap at ptr-16, len at ptr-8).
            // I2: a function-zone slot's payload is arena-owned; the
            // rewind above released it, and hbc_freestr on it would
            // munmap arena memory (hbc_os_bad). A duplicated local
            // name (branch shadowing) conservatively keeps the free.
            let routed = arena_fn.as_ref().map_or(false, |a| {
                let names: Vec<&CgLocal> = lenv.iter().filter(|v| v.off == *off).collect();
                if names.len() == 1 { return a.routed(&names[0].name); }
                // A loop-body local is out of lenv by the epilogue but
                // keeps its registered free; resolve it by offset.
                if names.is_empty() {
                    if let Some(n) = slot_names.get(off) { return a.routed(n); }
                }
                false
            });
            if !routed {
                out.push_str(&format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 91{}f\n    call hbc_freestr\n91{}:\n", off, i, i));
            }
        }
        8 => {
            // DArrDyn (ains 1a): free owned cell payloads, then the
            // block - hbc_dfree walks the {tag, payload} cells.
            out.push_str(&format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 91{}f\n    mov -{}(%rbp), %rsi\n    call hbc_dfree\n91{}:\n", off, i, off - 8, i));
        }
        7 => {
            // Dyn slot: free the payload for an OWNED string (tag 4)
            // or an OWNED scalar-cell array (tag 8, ains P2 stage 1:
            // hbc_dfree verbatim, live count at -8(DATA)). Borrowed
            // tag-2 views (FOR EACH over hash keys) and scalar tags
            // (0/1/3) own nothing.
            out.push_str(&format!("    mov -{}(%rbp), %rax\n    mov -{}(%rbp), %rdx\n    call hbc_float_release\n",off,off-8));
            let k7 = fresh_lbl();
            if CLASSES.with(|c| !c.borrow().is_empty()) {
                out.push_str(&format!("    @HBC_TAG_KIND@cmpq $4, -{}(%rbp)@HBC_TAG_END@\n    jne .Le8a{}\n    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 91{}f\n    call hbc_freestr\n    jmp 91{}f\n.Le8a{}:\n    @HBC_TAG_KIND@cmpq $8, -{}(%rbp)@HBC_TAG_END@\n    jne .Le8b{}\n    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 91{}f\n    mov -8(%rdi), %rsi\n    call hbc_dfree\n    jmp 91{}f\n.Le8b{}:\n    @HBC_TAG_KIND@cmpq $13, -{}(%rbp)@HBC_TAG_END@\n    jne 91{}f\n    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 91{}f\n    call hrobj_release\n91{}:\n", off, k7, off - 8, i, i, k7, off, k7, off - 8, i, i, k7, off, i, off - 8, i, i));
            } else {
                // No classes: tag 13 is impossible, keep the pristine shape.
                out.push_str(&format!("    @HBC_TAG_KIND@cmpq $4, -{}(%rbp)@HBC_TAG_END@\n    jne .Le8a{}\n    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 91{}f\n    call hbc_freestr\n    jmp 91{}f\n.Le8a{}:\n    @HBC_TAG_KIND@cmpq $8, -{}(%rbp)@HBC_TAG_END@\n    jne 91{}f\n    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 91{}f\n    mov -8(%rdi), %rsi\n    call hbc_dfree\n91{}:\n", off, k7, off - 8, i, i, k7, off, i, off - 8, i, i));
            }
        }
        10 => {
            let k=fresh_lbl();out.push_str(&format!("    mov -{}(%rbp), %r11\n    test %r11, %r11\n    je .Lmutfree{k}\n    cmpq $1, 24(%r11)\n    jne .Lmutfree{k}\n    mov 8(%r11), %r11\n    mov (%r11), %rdi\n    test %rdi, %rdi\n    je .Lmutfree{k}\n    mov 8(%r11), %rsi\n    call hbc_dfree\n.Lmutfree{k}:\n",off));
        }
        11 => {
            // Exclusive local object array, including never-executed
            // declaration branches: clear accepts a zeroed slot.
            out.push_str(&format!("    lea -{}(%rbp), %rdi\n    call hbc_oarr_clear\n", off));
        }
        9 => {
            // Object slot: release the reference (refc 0 recycles the
            // instance into its class freelist).
            out.push_str(&format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 91{}f\n    call hrobj_release\n91{}:\n", off, i, i));            }
        _ => {
            vas::emit_flat(out, &format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 91{}f\n    mov -{}(%rbp), %rdx\n    call hbc_float_cells_release\n    mov $16, %esi\n    call hbc_free\n91{}:\n", off, i,off-8, i));
        }
    }
}
if f64_ret {
    out.push_str("    movsd (%rsp), %xmm0\n    mov 8(%rsp), %rdi\n    add $16, %rsp\n");
} else {
    out.push_str("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n");
}
let macro_unwind = MACRO_CONTEXT.with(|v|v.get()) && unwind_off.is_some();
let propagate = |out: &mut String| {
    if let Some(off)=unwind_off {
        out.push_str(&format!("    cmpq $2, -{}(%rbp)\n    je hbc_seq_unwind\n",off-32));
    }
};
// Normal returns leave their context frame. An exceptional exit must
// instead leave all skipped MEMVAR frames to the receiving sequence pad.
if macro_unwind { propagate(out); }
trace_unlink(trace_off, out);
if !macro_unwind { propagate(out); }
out.push_str("    leave\n    ret\n\n");
// Block literals used by this function are emitted right after it.
// Captures registered by the analysis map to THIS frame's slots: the
// tuple (name, owner offset, type) is the capture contract the block
// prologue consumes (source offsets into the owner's %rbp).
let mut blocks = Vec::new();
collect_blocks_stmts(&f.stmts, &mut blocks);
// Overflow stubs of this function's statements (ovf_jump); reached only
// by their jumps, with this function's frame.
out.push_str(&OVF_STUBS.with(|o| std::mem::take(&mut *o.borrow_mut())));
// The frame-size .set must land while the current prune owner is still
// this function: a dead block emitted after it (never referenced, e.g.
// an argument of a call that raises before evaluation) would otherwise
// own the .set line and prune::prune would drop it with the block.
let avend=AVIEW_FRAME_END.with(|c|c.get());
out.push_str(&format!(".set .Lavframe{}, {}\n",avframe,(avend+15)&!15));
for (id, ps, body) in blocks {
    let mut caps: Vec<(String, usize, Ty)> = Vec::new();
    for (cname, _) in BLOCK_CAPTURES.with(|m| m.borrow().get(&id).cloned()).unwrap_or_default() {
        let loc = lenv.iter().find(|l| l.name == cname)
            .unwrap_or_else(|| panic!("block #{} capture `{}` has no slot in `{}`", id, cname, f.name));
        let scoped = super::gui_native::scoped_event(id);
        let persistent=(scoped || PERSISTENT_INTEGER_BLOCKS.with(|v|v.borrow().contains(&id))) && module_static::integer_slot(&f.name,&cname);
        caps.push((cname, if persistent {0}else{loc.off}, if persistent || (scoped && loc.ty == Ty::I64) {Ty::RefI64}else{loc.ty}));
    }
    emit_block(&f.name, id, &ps, &body, sigs, strs, out, target, &caps);
}
out.push_str(&OVF_STUBS.with(|o| std::mem::take(&mut *o.borrow_mut())));

}
