// cg_str_cmp_inline, extracted from hbc.rs in round 190
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-189: the code moved verbatim. This is the whole top-level
// function L15997-L16045 (49 lines by brace count) pre-move,
// confirmed by ~/workspace/hr-gate190/audit190.py (AUDIT190
// OK, 43 checks). Its own 11-line comment ("Inline word-wise
// string comparison for borrowed operands ... Emits the jump
// to true_label itself; the false path falls through.") moves
// WITH the fn into this module (round-186 precedent). The
// 5-line comment directly above it (the `$` containment scan)
// documents cg_str_contains, the fn BELOW this one, so it
// STAYS in hbc.rs, where after the splice it lands directly
// above `fn cg_str_contains`. The trailing blank L16046 is
// SPLICED with the fn (61 lines removed total: comment 11 +
// fn 49 + blank 1). One `mod` line is added after
// `mod const_array_init;` (hbc.rs L165):
// `mod cg_str_cmp_inline;`.
// NAME SHARING: the module is named the same as the fn, so
// the single call site qualifies to the module path
// (round-160 lesson (2)):
// `cg_str_cmp_inline::cg_str_cmp_inline(...)`, and no file
// imports anything new -- the name now denotes the MODULE.
// The fn keeps its name inside src/cg_str_cmp_inline.rs (no
// `_helper` suffix, rounds 159/161/166 precedent).
// Separability audit (before touching anything): ZERO
// `return` / ZERO `break` / ZERO `continue` (word-boundary
// regex, lesson 119), so no return-equivalence argument is
// needed at all (round-164/167 shape). The fn is a plain
// sequence of push_str calls ending in a `match op` with 3
// arms (EqEq / Eq|Ne / `_` ordering), the ordering arm
// holding a nested `match op` with 5 arms (Lt / Le / Gt /
// Ge / `_` unreachable). ONE `matches!` (the Eq test inside
// the Eq|Ne arm). ZERO closures: the single `|` (L16010,
// `CmpOp::Eq | CmpOp::Ne`) is an or-pattern in a match arm
// (lesson 187). ZERO nested fn items. Free names exactly
// {CmpOp} (plus std `String`, `usize`, `format!`), so the
// module needs exactly one `use super` statement (see
// below). Labels: the fn EMITS ten label families, all with
// the `{k}` counter -- Lsiw / Lsit / Lsipd / Lsicb / Lsin /
// Lsiy / Lsib / Lsim / Lsiz / Lsig -- definitions per arm:
// EqEq emits Lsiw, Lsit, Lsiy, Lsin (no pad block); Eq|Ne
// emits Lsiw, Lsit, Lsipd, Lsicb, Lsiy, Lsin; ordering emits
// Lsiw, Lsit, Lsipd, Lsicb, Lsib, Lsim, Lsiz, Lsig. The `{k}`
// comes from the call-site `fresh_lbl()`, so no two
// emissions collide. The three shared strings (word_phase /
// byte_tail / pad_block) are defined once at the fn top and
// reused by the Eq|Ne and ordering arms.
// Call site, qualified with the module path: hbc.rs:16533
// (the `!a_tmp && !b_tmp && !matches!(op, CmpOp::Contains)`
// branch of the Str Cmp codegen -- borrowed operands, no
// owned temporaries), plus a comment mention at :16531-16532
// that stays as-is.
// LIVE POINTERS (round-165 lesson (2)): none -- no other
// src file mentions the fn (audit190.py checked all of
// src/*.rs), and the only docs mention is the round-189
// note's "Next candidate" paragraph, a historical record,
// not a live pointer.
// Coverage note: probes in ~/workspace/hr-gate190/probes/,
// verified on the before binary (probe190.py, PROBE190 OK,
// 175 probes x 2 modes -- 12 new + 163 round-189 controls):
// p190-eq-long / p190-eq-short / p190-eq-false / p190-eq-pad
// (Eq arm, incl. the NUL-pad path), p190-ne-true /
// p190-ne-false (`#` arm), p190-xeq-true / p190-xeq-false
// (`==` arm, no pad block), p190-lt-true / p190-lt-false /
// p190-ord-rest (Gt/Ge/Le/Lt exit arrangements) /
// p190-ord-prefix (byte-tail ordering path). Marker
// signature (whole .s, both modes identical): label
// DEFINITIONS only (lesson 135) + pstrt.
use super::CmpOp;

// Inline word-wise string comparison for borrowed operands (no owned
// temporaries): the exact xBase semantics of hbc_str_eq / hbc_str_xeq /
// hbc_str_cmp - compare over the RIGHT operand's length with the left
// read NUL-padded past its end; `==` is the exact byte compare - but
// eight bytes per step and without the call. Inputs like the helpers:
// %rax,%rdx = lhs ptr,len; %rcx,%r8 = rhs ptr,len. Clobbers r9-r11 only
// (the helpers also return a result in rax). Word loads never cross
// either operand's end: a word step runs only while i+8 stays within
// the right operand's full words AND i+8 <= lhs len; anything else
// falls into the byte loop, so no out-of-bounds read is possible.
// Emits the jump to true_label itself; the false path falls through.
pub(crate) fn cg_str_cmp_inline(out: &mut String, k: usize, op: &CmpOp, true_label: &str) {
    // Word phase preamble shared by `=`/`#` and the ordering ops.
    let word_phase = format!("    xor %r11d, %r11d\n    mov %r8, %r9\n    and $-8, %r9\n.Lsiw{k}:\n    cmp %r9, %r11\n    jae .Lsit{k}\n    lea 8(%r11), %r10\n    cmp %rdx, %r10\n    ja .Lsit{k}\n    mov (%rax,%r11), %r10\n    cmp (%rcx,%r11), %r10\n");
    // Byte tail over the right operand's length, left NUL-padded (the
    // same scan as the helpers, entered at the word phase's stop index).
    let byte_tail = format!(".Lsit{k}:\n    cmp %r8, %r11\n");
    let pad_block = format!("    movzbl (%rcx,%r11), %r10d\n    cmp %rdx, %r11\n    jae .Lsipd{k}\n    movzbl (%rax,%r11), %r9d\n    jmp .Lsicb{k}\n.Lsipd{k}:\n    xor %r9d, %r9d\n.Lsicb{k}:\n    cmp %r9b, %r10b\n");
    match op {
        CmpOp::EqEq => {
            // Exact compare: equal lengths first, then words and tail
            // over that length (no padding can occur).
            out.push_str(&format!("    cmp %r8, %rdx\n    jne .Lsin{k}\n    xor %r11d, %r11d\n    mov %rdx, %r9\n    and $-8, %r9\n.Lsiw{k}:\n    cmp %r9, %r11\n    jae .Lsit{k}\n    mov (%rax,%r11), %r10\n    cmp (%rcx,%r11), %r10\n    jne .Lsin{k}\n    add $8, %r11\n    jmp .Lsiw{k}\n.Lsit{k}:\n    cmp %rdx, %r11\n    jae .Lsiy{k}\n    movzbl (%rcx,%r11), %r10d\n    movzbl (%rax,%r11), %r9d\n    cmp %r9b, %r10b\n    jne .Lsin{k}\n    inc %r11\n    jmp .Lsit{k}\n.Lsiy{k}:\n    jmp {true_label}\n.Lsin{k}:\n"));
        }
        CmpOp::Eq | CmpOp::Ne => {
            out.push_str(&word_phase);
            out.push_str(&format!("    jne .Lsin{k}\n    add $8, %r11\n    jmp .Lsiw{k}\n"));
            out.push_str(&byte_tail);
            out.push_str(&format!("    jae .Lsiy{k}\n"));
            out.push_str(&pad_block);
            out.push_str(&format!("    jne .Lsin{k}\n    inc %r11\n    jmp .Lsit{k}\n"));
            // The true block goes last so the false path falls through.
            if matches!(op, CmpOp::Eq) {
                out.push_str(&format!(".Lsiy{k}:\n    jmp {true_label}\n.Lsin{k}:\n"));
            } else {
                out.push_str(&format!(".Lsin{k}:\n    jmp {true_label}\n.Lsiy{k}:\n"));
            }
        }
        _ => {
            // Ordering: a word mismatch scans that word byte-wise (both
            // operands in bounds there). Exits mirror hbc_str_cmp:
            // rhs byte > lhs byte is a<b (.Lsim, its -1), rhs < lhs is
            // a>b (.Lsig, its +1), equal over the right operand's
            // length is .Lsiz (its 0).
            out.push_str(&word_phase);
            out.push_str(&format!("    jne .Lsib{k}\n    add $8, %r11\n    jmp .Lsiw{k}\n.Lsib{k}:\n    movzbl (%rcx,%r11), %r10d\n    movzbl (%rax,%r11), %r9d\n    cmp %r9b, %r10b\n    jb .Lsig{k}\n    ja .Lsim{k}\n    inc %r11\n    jmp .Lsib{k}\n"));
            out.push_str(&byte_tail);
            out.push_str(&format!("    jae .Lsiz{k}\n"));
            out.push_str(&pad_block);
            out.push_str(&format!("    jb .Lsig{k}\n    ja .Lsim{k}\n    inc %r11\n    jmp .Lsit{k}\n"));
            match op {
                CmpOp::Lt => out.push_str(&format!(".Lsim{k}:\n    jmp {true_label}\n.Lsiz{k}:\n.Lsig{k}:\n")),
                CmpOp::Le => out.push_str(&format!(".Lsim{k}:\n.Lsiz{k}:\n    jmp {true_label}\n.Lsig{k}:\n")),
                CmpOp::Gt => out.push_str(&format!(".Lsig{k}:\n    jmp {true_label}\n.Lsiz{k}:\n.Lsim{k}:\n")),
                CmpOp::Ge => out.push_str(&format!(".Lsig{k}:\n.Lsiz{k}:\n    jmp {true_label}\n.Lsim{k}:\n")),
                _ => unreachable!("Eq/Ne/EqEq/Contains handled outside"),
            }
        }
    }
}
