// emit_class_runtime_dispatch, extracted
// from hbc.rs in round 297 (2026-12-13).
// Split of src/hbc.rs, same method as
// rounds 14-296: the code moved verbatim,
// modulo a uniform four-space dedent (the
// span was the whole body of
// emit_class_runtime, one level shallower
// here). No blank lines, no column-0
// lines, no line ending with a backslash
// (so no backslash continuation can be
// touched), no odd-quote lines and no raw
// or multiline string literals. The
// inverse check in move297.py re-indents
// and compares 0 lines different, before
// writing hbc.rs.
// Re-measured on the push-prep6 tree
// (1ae914e, rounds 292-296; that batch
// already in remote as 184447a, tree
// identical): emit_class_runtime,
// lower_dyn_send and
// bare_local_stores_only each measure 43
// lines (one-line signature, 41-line
// body, closing brace); real_main 407,
// check_stmts 970 and emit_asm_inner
// 3,379 remain pending. Chosen:
// emit_class_runtime -- no return, one
// production call site, no recursion, no
// closures; lower_dyn_send has several
// early returns and a recursive nested
// fn, bare_local_stores_only several
// early returns and a recursive nested
// walk.
// One production call site, in
// emit_asm_inner (guarded by nclasses >
// 0), which keeps calling the hbc.rs
// wrapper with name and signature exact,
// so the caller is unchanged.
// The span emits the class runtime for
// every registered class: one
// hrobj_init_<i> per class with DATA INIT
// values (each value via cg_data_value,
// stored at its flat 16-byte slot), then
// per class the .Lclsname/.Lclsupper
// strings, the .Lclsmt method table when
// slots exist, and the hrobj_desc_<i>
// descriptor (parent descriptor or 0,
// own_start/ndatas, slot count, method
// table or 0, init fn or 0, plus a lock
// quad under THREADS); finally the
// object runtime blob selected by
// (THREADS, Windows target) --
// method_results::runtime() instead when
// that profile is active on Linux --
// patched for object-valued DATA slots
// when DATA_OBJ is non-empty, and a
// closing .text re-entry.
// DESIGN (whole body as one helper): the
// init fns, descriptors and blob are one
// emission in a fixed order; splitting
// by phase would scatter the descriptor
// layout across files. The whole-body
// inputs are already exactly the
// caller's: sigs, strs, out, target.
// EQUIVALENCE: every statement runs in
// the original order exactly once;
// nothing is evaluated in the caller
// beyond passing the same references.
// There is no return and no break; the
// single continue sits inside the first
// for loop and moves with it. No nested
// fn, no closures. The three thread-local
// declarations (CLASSES, THREADS,
// DATA_OBJ) stay in hbc.rs (other code
// reads them); the body reads CLASSES
// once, THREADS twice and DATA_OBJ once,
// in the original order, via super::.
// Free names via super::: types Sig and
// Target, fn cg_data_value and
// hrobj_blob_object_slots, modules
// method_results and timestamp, consts
// HROBJ_BLOB, HROBJ_BLOB_MT,
// HROBJ_BLOB_WIN and HROBJ_BLOB_MT_WIN,
// and the thread-locals CLASSES, THREADS
// and DATA_OBJ.

use super::{
    cg_data_value, hrobj_blob_object_slots, method_results, timestamp, Sig, Target, CLASSES,
    DATA_OBJ, HROBJ_BLOB, HROBJ_BLOB_MT, HROBJ_BLOB_MT_WIN, HROBJ_BLOB_WIN, THREADS,
};

pub(crate) fn emit_class_runtime_dispatch(sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
let classes = CLASSES.with(|c| c.borrow().clone());
for (i, c) in classes.iter().enumerate() {
    if c.inits.is_empty() { continue; }
    out.push_str(&format!("hrobj_init_{}:\n    push %rbp\n    mov %rsp, %rbp\n    push %rbx\n    mov %rdi, %rbx\n", i));
    for (off, e) in &c.inits {
        cg_data_value(e, &[], sigs, strs, out, target);
        out.push_str(&format!("    mov %rax, {}(%rbx)\n    mov %rdx, {}(%rbx)\n", 16 * *off, 16 * *off + 8));
    }
    out.push_str("    pop %rbx\n    pop %rbp\n    ret\n");
}
for (i, c) in classes.iter().enumerate() {
    out.push_str(&format!("    .section .rodata\n.Lclsname{}: .asciz \"{}\"\n", i, c.name));
    out.push_str(&format!(".Lclsupper{}: .ascii \"{}\"\n", i, c.name.to_ascii_uppercase()));
    if !c.slots.is_empty() {
        out.push_str(&format!("    .align 8\n.Lclsmt{}:\n", i));
        for (_, f) in &c.slots {
            out.push_str(&format!("    .quad hbc_fn_{}\n", f));
        }
    }
    let parent = c.parent.map(|p| format!("hrobj_desc_{}", p)).unwrap_or_else(|| "0".to_string());
    let mt = if c.slots.is_empty() { "0".to_string() } else { format!(".Lclsmt{}", i) };
    let init = if c.inits.is_empty() { "0".to_string() } else { format!("hrobj_init_{}", i) };
    let lock = if THREADS.with(|c| c.get()) { "    .quad 0\n" } else { "" };
    out.push_str(&format!("    .data\n    .align 8\nhrobj_desc_{}:\n    .quad .Lclsname{}\n    .quad {}\n    .long {}, {}\n    .long {}, 0\n    .quad {}\n    .quad {}\n    .quad 0\n    .quad 0\n    .quad 0\n    .quad 0\n{}    .text\n", i, i, parent, c.own_start, c.ndatas, c.slots.len(), mt, init, lock));
}
let blob = match (THREADS.with(|c| c.get()), matches!(target, Target::Windows)) {
    (false, false) if method_results::active()||timestamp::object_lifetimes() => {out.push_str(&method_results::runtime()); ""},
    (false, false) => HROBJ_BLOB,
    (true, false) => HROBJ_BLOB_MT,
    (false, true) => HROBJ_BLOB_WIN,
    (true, true) => HROBJ_BLOB_MT_WIN,
};
// Object-valued DATA: the release routine also frees tag-13 (object) slots,
// by recursive release. Only programs with an object DATA get this text;
// every other program keeps the original blob byte for byte.
let patched: String;
let blob = if !blob.is_empty() && DATA_OBJ.with(|m| !m.borrow().is_empty()) { patched = hrobj_blob_object_slots(blob); patched.as_str() } else { blob };
out.push_str(blob);
// The Linux blobs end in `.note` marker sections and the Windows
// ones may end mid-body; re-enter .text for whatever comes next.
out.push_str("\n    .text\n");
}
