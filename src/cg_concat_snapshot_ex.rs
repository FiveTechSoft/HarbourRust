// cg_concat_snapshot_ex, extracted from hbc.rs in round 187
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-186: the code moved verbatim. This is the whole top-level
// function L15741-L15768 (28 lines by brace count) pre-move,
// with NO own comment above it (the comment block that
// precedes it belongs to hash_cell_borrow / the Layout pass),
// confirmed by ~/workspace/hr-gate187/audit187.py (AUDIT187
// OK, 72 checks). The blank above the fn (L15740) is KEPT and
// the trailing blank L15769 is SPLICED with the fn (29 lines
// total), so exactly one blank remains between `fn
// hash_cell_borrow` (src/hash_cell_borrow.rs; round 188) and the comment "// Module
// STATIC array cells..." (src/const_array_init.rs; round 189).
// One `mod` line is added after `mod cg_concat_snapshot;`
// (hbc.rs L162):
// `mod cg_concat_snapshot_ex;`.
// NAME SHARING: the module is named the same as the fn, so
// the call sites qualify to the module path (round-160 lesson
// (2)): `cg_concat_snapshot_ex::cg_concat_snapshot_ex(...)`,
// and hbc.rs imports nothing new -- the name now denotes the
// MODULE. The fn keeps its name inside the new module (no
// `_helper` suffix, rounds 159/161/166 precedent).
// Separability audit (before touching anything): ZERO
// `return` / ZERO `break` / ZERO `continue`, so no
// return-equivalence argument is needed at all
// (round-164/167 shape). No `match` / no `=>` in the span
// (`matches!` is a macro, not a match); the `||` in the
// StrOwn guard is logical OR, not a closure (0 closure pipes
// once `||` is excluded). ZERO nested fn items. Free names
// exactly {expr_ty, cg_value, dyn_expr_owned, fresh_lbl, Ty,
// Expr, CgLocal, Sig, Target}, so the module needs exactly
// one `use super` statement (see below). The three callees
// are already modules (their calls in the body are
// module-qualified); fresh_lbl is still a plain fn in hbc.rs,
// imported through `use super` exactly like
// cg_concat_snapshot_ex was in rounds 183/184. Labels:
// exactly three fresh-label definitions in the raw span
// (LcsCopy / Lcsdone / Lcsnf, one each), counted as
// DEFINITIONS, not jumps (lesson 135); Lcsdone has 5 jumps +
// 1 def (6 total), Lcsnf 1 jump + 1 def (2 total), LcsCopy 2
// jumps + 1 def (3 total). The lesson-160 exact marker needs
// a single-letter suffix and catches none of them here
// (verified 0 in audit187.py), so the per-label exact
// regexes are the tool for this fn. A keep_int=false site
// emits no Lcsnf at all (the keep_int guards emit nothing).
// Behaviour: the STATIC arm (ty != Dyn) copies a StrOwn
// non-Var via hbc_strcpy and retags the result Str (mov $4,
// %eax) -- no snapshot labels. The Dyn arm with keep_int=true
// passes an int payload (tag 0) and tag 9 through to Lcsdone,
// clones a borrowed float payload (tag 5) via hbc_float_clone
// through Lcsnf, then falls into the same Str/owned/NIL tail
// as keep_int=false: a StrOwn/Str payload is copied if
// borrowed, an owned non-string passes through unchanged, a
// borrowed non-string becomes NIL (tag 1, payload 0).
// The fn gains pub(crate): it is called from 3 sites --
// cg_concat_snapshot.rs:77 (keep_int=false) and
// cg_dyn_dyn_plus.rs:80,82 (keep_int=true).
// Call sites, qualified with the module path: the two modules
// with an explicit `use super::{...,
// cg_concat_snapshot_ex, ...}` line (cg_concat_snapshot.rs:71,
// cg_dyn_dyn_plus.rs:73) keep those lines TEXTUALLY UNCHANGED
// (they now bind the module instead of the fn, round-160
// lesson (2)).
// LIVE POINTERS (round-165 lesson (2)): FOUR, all naming
// this fn's lines, rewritten here WITHOUT a line number
// (round-181 precedent) to name src/cg_concat_snapshot_ex.rs:
// cg_concat_snapshot.rs:8 and :10, cg_dyn_dyn_plus.rs:11,
// cg_mul_snapshot.rs:10, and cg_concat_drop.rs:10 (whose
// "(closes L15763)" was already wrong before the move:
// L15763 is the interior `} else {` of the dyn_expr_owned
// if/else; the fn closes at L15768). The other mentions of
// the name in module headers are round-181/183/184/185/186
// historical geometry prose, not live pointers, and stay
// untouched, as do the historical notes under docs/.
// `mod cg_concat_snapshot_ex;` sits at hbc.rs L163, right
// after `mod cg_concat_snapshot;`.
// Coverage note: probes in ~/workspace/hr-gate187/probes/,
// verified on the before binary (probe187.py, PROBE187 OK,
// 147 probes x 2 modes): p187-floatloc -- Dyn+Dyn float
// concat via NIL-initialised locals (keep_int=true, both
// operands borrowed floats), LcsCopy/Lcsdone/Lcsnf defs 2
// each, float_clone 4 (2 snapshot clones + 2 background
// from the assignment path; stdout '4.0');
// p187-boolbool -- Dyn+Dyn bool concat (keep_int=true),
// same snapshot labels, float_clone 4; the plus dispatch
// rejects bools at runtime (run rc 1, BASE/1081);
// p187-dynfloat-str -- Dyn float + Str literal
// (keep_int=false), ONE snapshot, LcsCopy/Lcsdone defs 1,
// Lcsnf def 0, float_clone 1 (background only); the owned
// Dyn float passes through and the concat dispatch rejects
// it after both operands evaluated (run rc 1, BASE/1081).
// Plus the 144 round-186 probes as controls. No admissible
// probe for an array-index Dyn operand: float array literals
// are a compile reject, and string-index operands are
// statically typed Str (no snapshot labels at all). The
// StrOwn-Var arm (`matches!(e, Expr::Var(_))`) has no new
// probe; it is covered by the p181-strown-dyn control.
use super::{cg_value, dyn_expr_owned, expr_ty, fresh_lbl, CgLocal, Expr, Sig, Target, Ty};

pub(crate) fn cg_concat_snapshot_ex(e:&Expr,env:&[CgLocal],sigs:&[Sig],strs:&mut Vec<String>,out:&mut String,target:Target,keep_int:bool) {
    let ty=expr_ty::expr_ty(e,env,sigs);
    cg_value::cg_value(e,env,sigs,strs,out,target);
    if ty!=Ty::Dyn {
        if ty!=Ty::StrOwn || matches!(e,Expr::Var(_)) {
            out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n");
        }
        out.push_str("    mov %rax, %rdx\n    mov $4, %eax\n");
    } else {
        let k=fresh_lbl();
        // Dyn+Dyn dispatch keeps an integer payload (tag 0) unchanged:
        // nothing heap-owned, nothing to copy or release.
        if keep_int { out.push_str(&format!("    @HBC_TAG_KIND@cmp $0, %rax@HBC_TAG_END@\n    je .Lcsdone{k}\n    @HBC_TAG_KIND@cmp $9, %rax@HBC_TAG_END@\n    je .Lcsdone{k}\n")); }
        // Dyn+Dyn also keeps a float payload: an owned clone of a borrowed one (a legacy inline float owns nothing).
        if keep_int {
            out.push_str(&format!("    cmp $5, %al\n    jne .Lcsnf{k}\n"));
            if !dyn_expr_owned::dyn_expr_owned(e) { out.push_str("    call hbc_float_clone\n"); }
            out.push_str(&format!("    jmp .Lcsdone{k}\n.Lcsnf{k}:\n"));
        }
        out.push_str(&format!("    @HBC_TAG_KIND@cmp $2, %rax@HBC_TAG_END@\n    je .Lcscopy{k}\n    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@\n"));
        if dyn_expr_owned::dyn_expr_owned(e) {
            out.push_str(&format!("    jmp .Lcsdone{k}\n"));
        } else {
            out.push_str(&format!("    je .Lcscopy{k}\n    mov $1, %eax\n    xor %edx, %edx\n    jmp .Lcsdone{k}\n"));
        }
        out.push_str(&format!(".Lcscopy{k}:\n    mov %rdx, %rdi\n    mov -8(%rdx), %rsi\n    call hbc_strcpy\n    mov %rax, %rdx\n    mov $4, %eax\n.Lcsdone{k}:\n"));
    }
}
