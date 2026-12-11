// cg_dyn_free_old, extracted from hbc.rs in round 173
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-172: the code moved verbatim. This is the whole top-level
// function L15727-L15742 (16 lines by brace count) pre-move,
// confirmed by ~/workspace/hr-gate173/audit173.py (AUDIT173 OK,
// 84 checks), plus the 5-line "Dyn slot write preludes (hk242)"
// comment L15722-L15726, which moves WITH the fn: it sits
// directly above the fn with no blank between and documents
// exactly this fn's contract (every store into a Dyn slot first
// releases a live tag-4 payload). The 4-line "Layout pass"
// comment L15718-L15721 stays in hbc.rs: it documents the layout
// pass above, not this fn. The splice removes comment + fn
// L15722-L15742 (21 lines) and KEEPS the trailing blank L15743,
// so exactly one blank remains between the Layout comment and
// the Extend-System comment. One `mod` line is added after
// `mod dyn_live_cg;` (hbc.rs L153): `mod cg_dyn_free_old;`.
// NAME SHARING: none. No module named cg_dyn_free_old exists
// and no same-named fn exists anywhere else, so no `_helper`
// suffix applies (rounds 159/161/166 precedent); the fn keeps
// its name inside src/cg_dyn_free_old.rs.
// Separability audit (before touching anything): straight-line
// emission, ZERO return / break / continue, so no
// return-equivalence argument is needed at all (round-164/167
// shape). ONE closure, moving verbatim with the body
// (round-120): the CLASSES emptiness test captures nothing --
// its body uses only its own parameter. Free names exactly
// {CLASSES, fresh_lbl} (the format macro, the method names
// after `.`, the params/locals and the `String` std type are not
// free names, rounds 159/162/163/164 lessons), so the module
// needs exactly one `use super` statement (see below). CLASSES
// is the thread_local at hbc.rs:4461; fresh_lbl is the top-level
// fn at hbc.rs:782. The fn gains pub(crate): it is called from
// hbc.rs itself (13 sites) and from three already-moved modules
// (cg_send.rs:325, cg_seq_set_self.rs:173 and :184,
// cg_str_builtins.rs:209).
// Call sites, qualified with the module path (round-160
// lesson (2)): the three `use super::{..., cg_dyn_free_old,
// ...}` import lines stay textually identical -- the imported
// name now denotes the MODULE -- and only the call sites
// qualify to the module path. `mod cg_dyn_free_old;` sits at
// hbc.rs L154, right after `mod dyn_live_cg;`.
// Coverage note: probes in ~/workspace/hr-gate173/probes/,
// verified on the before binary (probe173.py, PROBE173 OK):
// p173-dynstr -- Dyn local, 4 stores (string/longer/int/string),
// no-classes branch; p173-dynarr -- 3 stores incl. two array
// literals; p173-dynfloat -- 3 stores incl. two floats;
// p173-dynint -- control, 2 int stores; p173-dynstrcls -- same
// 4 stores as dynstr but with a class defined, so every emission
// takes the tag-13 arm; p173-dynobj2 -- control with zero
// markers: a Dyn param holding an object is released by the
// specialized param-assign path, not by this fn. Plus the
// round-172/171/170/169 probes as controls.
use super::{CLASSES, fresh_lbl};

// Dyn slot write preludes (hk242). INVARIANT: tag 2 = a BORROWED string
// view (FOR EACH over hash keys; payload-8 is the length header) and is
// never freed; tag 4 = an OWNED string (16-byte header layout) freed by
// exactly one owner (slot overwrite, epilogue, or a print/compare temp).
// Every store into a Dyn slot first releases a live tag-4 payload.
pub(crate) fn cg_dyn_free_old(out: &mut String, off: usize) {
    // Marked heap floats share the owned-payload lifetime, not the string kind.
    out.push_str(&format!("    mov -{}(%rbp), %rax\n    mov -{}(%rbp), %rdx\n    call hbc_float_release\n", off, off-8));
    // ains P2 stage 1: a live tag-8 payload (OWNED scalar-cell array,
    // 8-byte count header, DATA pointer) is released with hbc_dfree
    // verbatim; -8(DATA) is the live count (equal to capacity in this
    // no-resize stage). Tag 4 keeps the owned-string path; tag 2
    // (borrowed) and scalar tags own nothing. .L labels only: a numeric
    // local label could hijack an enclosing snippet's reference.
    let k = fresh_lbl();
    if CLASSES.with(|c| !c.borrow().is_empty()) {
        out.push_str(&format!("    @HBC_TAG_KIND@cmpq $4, -{}(%rbp)@HBC_TAG_END@\n    jne .Ld8a{}\n    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je .Ld8z{}\n    call hbc_freestr\n    jmp .Ld8z{}\n.Ld8a{}:\n    @HBC_TAG_KIND@cmpq $8, -{}(%rbp)@HBC_TAG_END@\n    jne .Ld8b{}\n    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je .Ld8z{}\n    mov -8(%rdi), %rsi\n    call hbc_dfree\n    jmp .Ld8z{}\n.Ld8b{}:\n    @HBC_TAG_KIND@cmpq $13, -{}(%rbp)@HBC_TAG_END@\n    jne .Ld8z{}\n    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je .Ld8z{}\n    call hrobj_release\n.Ld8z{}:\n", off, k, off - 8, k, k, k, off, k, off - 8, k, k, k, off, k, off - 8, k, k));
    } else {
        // No classes: tag 13 is impossible, keep the pristine shape.
        out.push_str(&format!("    @HBC_TAG_KIND@cmpq $4, -{}(%rbp)@HBC_TAG_END@\n    jne .Ld8a{}\n    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je .Ld8z{}\n    call hbc_freestr\n    jmp .Ld8z{}\n.Ld8a{}:\n    @HBC_TAG_KIND@cmpq $8, -{}(%rbp)@HBC_TAG_END@\n    jne .Ld8z{}\n    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je .Ld8z{}\n    mov -8(%rdi), %rsi\n    call hbc_dfree\n.Ld8z{}:\n", off, k, off - 8, k, k, k, off, k, off - 8, k, k));
    }}
