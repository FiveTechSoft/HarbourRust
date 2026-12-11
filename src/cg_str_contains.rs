// cg_str_contains, extracted from hbc.rs in round 191
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-190: the code moved verbatim. This is the whole top-level
// function L15987-L15990 (4 lines by brace count) pre-move,
// confirmed by ~/workspace/hr-gate191/audit191.py (AUDIT191
// OK, 49 checks). Its own 5-line comment (the dollar
// containment scan, oracle hk341) moves WITH the fn into this
// module (round-186 precedent; lesson 190: the comment
// documents cg_str_contains itself, not the fn above it).
// The trailing blank L15991 is SPLICED with the fn (10 lines
// removed total: comment 5 + fn 4 + blank 1). One mod line
// is added after mod cg_str_cmp_inline (hbc.rs L166):
// mod cg_str_contains.
// NAME SHARING: the module is named the same as the fn, so
// the three call sites qualify to the module path
// (round-160 lesson (2)):
// cg_str_contains::cg_str_contains(...), and no file imports
// anything new -- the name now denotes the MODULE. The fn
// keeps its name inside src/cg_str_contains.rs (no _helper
// suffix, rounds 159/161/166 precedent).
// Separability audit (before touching anything): ZERO
// return / ZERO break / ZERO continue (word-boundary regex,
// lesson 119), so no return-equivalence argument is needed
// at all (round-164/167 shape). The fn is a single push_str
// of one format string: ZERO match expressions, ZERO
// matches macro, ZERO closures (no pipe at all once string
// literals are stripped), ZERO nested fn items. Free names:
// NONE besides the params out and k and std String, usize
// and format, so the module needs NO use super statement.
// Labels: the fn EMITS five label families, all with the k
// counter -- Lsct_o / Lsct_i / Lsct_n / Lsct_f / Lsct_d --
// one DEFINITION each per emission, plus jumps: je and ja
// to f, jb to i, jne to n, jmp to d, jnz to o. The k comes
// from the call-site fresh_lbl, so no two emissions
// collide.
// Call sites, all qualified with the module path:
// hbc.rs:16144 (the Str-literal dollar Dyn-Var arm of the
// Cmp codegen, with the Ldcstring type prologue -- the
// cmp 2 / cmp 4 / jne hbc_type_error guard before the
// scan); hbc.rs:16461 (the a_tmp or b_tmp branch of the Str
// Cmp codegen, owned temporaries); hbc.rs:16488 (the
// borrowed-operands Contains arm). No comment mentions of
// the name in hbc.rs.
// LIVE POINTERS (round-165 lesson (2)): none -- no other
// src file uses the fn; the only other src mention is the
// round-190 header comment in src/cg_str_cmp_inline.rs (2
// lines), a historical record, not a live pointer.
// Coverage note: probes in ~/workspace/hr-gate191/probes/,
// verified on the before binary (probe191.py, PROBE191 OK,
// 188 probes x 2 modes -- 13 new + 175 round-190
// controls): p191-loc-true / -false / -empty / -longer /
// -end / -case (two LOCAL string vars, site 3; empty needle
// takes a copy: strcpy 1, freestr 2), p191-dyn-true /
// -false / -empty / -longer (Str literal dollar Dyn var,
// site 1; Ldcstring 1, strcpy 2, freestr 6 -- the Dyn var
// is a LOCAL seeded NIL then assigned the string, since a
// PRIVATE memvar does NOT admit the site: the checker arm
// requires no shared_local active, and any memvar activates
// it; a function parameter is inferred Str from its call
// site and routes through the borrowed arm instead),
// p191-dyn-memvar-reject (PRIVATE shape, compile rejection
// rc 1, hk341 string-in-string-only diagnostic),
// p191-tmp-hay / -tmp-needle (owned-temp operand, site 2;
// freestr 1, strcat 1; the sub 16 rsp stack save plus
// freestr after the compare confirm the a_tmp or b_tmp
// branch). Marker signature (whole .s, both modes
// identical): every run probe has Lsct_o/i/n/f/d
// definitions 1 each and pstrt 2.

// `$` containment scan (oracle hk341): needle in rax/rdx, haystack in
// rcx/r8; result 0/1 in rax. Empty needle or needle longer than the
// haystack is .F. (measured). Case-sensitive byte compare. Clobbers rcx,
// r8, r10, r11 and rax; leaf code with no calls and no stack use, so it
// adds no ABI surface (no helper symbol, no canary needed).
pub(crate) fn cg_str_contains(out: &mut String, k: usize) {

    out.push_str(&format!("    test %rdx, %rdx\n    je .Lsct_f{k}\n    cmp %r8, %rdx\n    ja .Lsct_f{k}\n    sub %rdx, %r8\n    inc %r8\n.Lsct_o{k}:\n    xor %r10, %r10\n.Lsct_i{k}:\n    movzbl (%rcx,%r10), %r11d\n    cmp (%rax,%r10), %r11b\n    jne .Lsct_n{k}\n    inc %r10\n    cmp %rdx, %r10\n    jb .Lsct_i{k}\n    mov $1, %r11d\n    jmp .Lsct_d{k}\n.Lsct_n{k}:\n    inc %rcx\n    dec %r8\n    jnz .Lsct_o{k}\n.Lsct_f{k}:\n    xor %r11d, %r11d\n.Lsct_d{k}:\n    mov %r11d, %eax\n"));
}
