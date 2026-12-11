// iif_mixed, extracted from hbc.rs in round 176
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-175: the code moved verbatim. This is the whole top-level
// function L15736-L15745 (10 lines by brace count) pre-move,
// confirmed by ~/workspace/hr-gate176/audit176.py (AUDIT176 OK,
// 65 checks), plus the 10-line iif comment L15726-L15735,
// which moves WITH the fn: it sits directly above the fn with
// no blank between and documents exactly this fn's contract
// (mixed scalar branches, or one scalar and a literal NIL,
// admit a fresh OWNED Dyn cell; borrowed Dyn variable arms
// are accepted in that scope; only the chosen arm is
// evaluated; a runtime scalar screen rejects container/date/
// object tags before any borrowed payload is cloned). The
// 4-line "Layout pass" comment L15721-L15724 stays in hbc.rs:
// it documents the layout pass above (object_dyn_slots closes
// L15719; "the codegen walk below rebuilds the exact same
// env, so offsets match"), not this fn. The splice removes
// comment + fn L15726-L15745 (20 lines; there is NO trailing
// blank -- the cg_iif_tagged comment starts directly at
// L15746) and KEEPS the blank L15725, so exactly one blank
// remains between the Layout comment and the cg_iif_tagged
// comment. One `mod` line is added after `mod obj_fresh;`
// (hbc.rs L156): `mod iif_mixed;`.
// NAME SHARING: none. No module named iif_mixed exists
// and no same-named fn exists anywhere else, so no `_helper`
// suffix applies (rounds 159/161/166 precedent); the fn keeps
// its name inside src/iif_mixed.rs.
// Separability audit (before touching anything): FIVE internal
// `return false` (round-163 precedent: internal returns are
// fine in a top-level fn); ZERO `break` / ZERO `continue`;
// ZERO bare `return;`. TWO closures moving verbatim
// (round-120 lesson): `|v|v.get()` captures nothing, and
// `|e: &Expr, t: Ty| ...` captures only `dyn_arm`, a
// `let`-bound local of the body on the line directly above.
// Free names exactly {DECIMAL_LOCAL_PROFILE, Expr, Ty,
// shared_local}, so the module needs exactly one `use super`
// statement (see below). DECIMAL_LOCAL_PROFILE is the
// thread-local static at hbc.rs:4845; Ty is the enum at
// hbc.rs:324, Expr at hbc.rs:789; shared_local is the
// already-moved module (mod at hbc.rs:19). The fn emits NO
// fresh labels (no fresh_lbl call; the Liifscalar / Liift /
// Liife labels live at CALL sites in cg_iif.rs and
// cg_iif_tagged, not in this fn), so no label-collision
// question arises. The fn gains pub(crate): it is called from
// 3 sites -- 1 in hbc.rs (the checker, L7128) and 2 in
// already-moved modules (cg_iif.rs:143, expr_ty.rs:359).
// Call sites, qualified with the module path (round-160
// lesson (2)): the `use super::{..., iif_mixed, ...}` import
// lines in the two modules stay textually identical -- the
// imported name now denotes the MODULE -- and only the call
// sites qualify to the module path; the hbc.rs call site
// qualifies the same way.
// `mod iif_mixed;` sits at hbc.rs L157, right after
// `mod obj_fresh;`.
// Coverage note: probes in ~/workspace/hr-gate176/probes/,
// verified on the before binary (probe176.py, PROBE176 OK,
// 80 probes x 2 modes): p176-mixed-str-int -- output
// position, Str vs I64 arms; p176-mixed-dynvar -- borrowed
// Dyn variable arm (the only probe with Liifscalar defs);
// p176-mixed-scalar-nil -- scalar vs literal NIL;
// p176-mixed-assign -- Dyn-var initializer;
// p176-mixed-return -- RETURN position;
// p176-nomixed-f64-int -- F64 vs I64, f64side path;
// p176-nomixed-str-str -- Str vs Str, StrOwn unification;
// p176-nomixed-same-int -- same-type path;
// p176-both-nil -- NIL vs NIL bypasses iif_mixed via the
// checker's nil_arm path (not a reject);
// p176-reject-dynidx -- REJECT (raw array-cell arms stay
// excluded: the Index disjunct needs shared_local active +
// current, which no tried shape admits);
// p176-reject-consumer -- REJECT (checker-site iif_mixed=true
// in a disallowed consumer). Plus the round-175/174/173/172/
// 171/170/169 probes as controls.
use super::{shared_local, DECIMAL_LOCAL_PROFILE, Expr, Ty};

// rax=tag, rdx=payload -> the pair with any string (tag 2 or 4) cloned
// into a fresh owned tag-4 copy. Scalar tags pass through untouched.
// A language call produces its own temporary; sequence tails preserve that
// ownership. IIF Dyn arms are normalized on the selected branch below.
// iif() whose branches are scalars of DIFFERENT types (string, integer,
// logical, float) or one scalar and a literal NIL. The taken branch keeps
// its own type, so the result is a fresh OWNED Dyn cell (tag + payload).
// Ordinary Linux also accepts borrowed Dyn variable arms in that scope.
// Only the chosen arm is evaluated; a runtime scalar screen rejects its
// container/date/object tags before any borrowed payload is cloned.
pub(crate) fn iif_mixed(a: &Expr, b: &Expr, ta: Ty, tb: Ty) -> bool {
    let dyn_arm = DECIMAL_LOCAL_PROFILE.with(|v|v.get()) && (ta==Ty::Dyn || tb==Ty::Dyn);
    let arm = |e: &Expr, t: Ty| matches!(t, Ty::I64 | Ty::Bool | Ty::Str | Ty::StrOwn | Ty::F64) || matches!(e, Expr::Nil) || (dyn_arm && t==Ty::Dyn && (matches!(e,Expr::Var(_))||(shared_local::active()&&matches!(e,Expr::Index(v,_)if shared_local::current(v)))));
    if !arm(a, ta) || !arm(b, tb) { return false; }
    if matches!(a, Expr::Nil) && matches!(b, Expr::Nil) { return false; }
    if ta == tb && !(dyn_arm && ta==Ty::Dyn) { return false; }
    if matches!((ta, tb), (Ty::F64, Ty::I64) | (Ty::I64, Ty::F64)) { return false; }
    if matches!(ta, Ty::Str | Ty::StrOwn) && matches!(tb, Ty::Str | Ty::StrOwn) { return false; }
    true
}
