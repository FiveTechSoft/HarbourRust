// Index family arms of `cg_expr_inner`, extracted from hbc.rs in
// round 76 (2026-12-08). Split of src/hbc.rs, same method as rounds
// 14-75: the code moved verbatim, comments included. This is the
// contiguous five-arm run, old hbc.rs lines 17625-17965 (341 lines),
// right after the round-75 generic `Call` arm and right before `Bin`:
// `IdxCompound` (48 lines, a[i] op= e on a fixed integer array),
// `Index` (143 lines, a[i] across RefDyn/Hash/AView/DArr/DArrDyn/
// Dyn/S4/DArrRef/DArrS/fixed-array roots), `Index2` (59 lines),
// `Index3` (42 lines), `Index4` (49 lines).
//
// Separability audit (before touching anything;
// ~/workspace/hr-gate76/audit76.py): the run is a single contiguous
// run of five arms, so five dispatch arms placed exactly where the
// arms stood preserve match order exactly; each variant appears
// exactly once as a top-level arm of the `cg_expr_inner` match
// (117 top-level arms), so no other arm can claim an Index variant
// first. `handles` returns true: the arms are guardless and each is
// its variant's only arm, so the predicate is unconditionally true
// *in this position* -- it is positional, not a property of the
// bindings; the dispatchers must stay exactly where the arms stood.
// No `break`/`continue` in the run; no use of bare `e`: everything
// flows through the dispatcher parameters. The 12 `return`s in the
// run (Index, Index2, Index3, Index4) are equivalent in the
// dispatchers: the match IS the last statement of `cg_expr_inner`
// (closes at old line 18222, function at 18223, nothing after), so
// returning from a dispatcher ends the arm and returns from
// `cg_expr_inner` at the same point (round-74 lesson). Free
// identifiers all resolve via `super::`: fns `bigmul_guard`,
// `cg_aview_cell`, `cg_expr`, `cg_hash_key`, `cg_sarr_index`,
// `cg_sarr_root`, `expr_ty`, `fresh_lbl`, `is_sarr`, `ovf_jump`,
// `ovf_label`; thread-locals `CHECKED_I64`, `ENUM_ARRBASE_USED`;
// module `module_static`; types `CgLocal`, `Expr`, `Sig`, `Target`,
// `Ty`. Two forced deviations from the usual dispatcher shape:
// (a) each moved arm was its variant's ONLY guardless arm, so
// guarding it made the match non-exhaustive (E0004: guards do not
// count towards exhaustivity, round-75 lesson). A trailing
// guardless arm `Expr::<Variant>(_, ...) => unreachable!(...)`
// right after each dispatcher restores exhaustivity; it can only
// fire if `handles` ever returned false, which it cannot (literal
// `true`). Five dispatchers, five trailing unreachable arms.
// (b) the dispatchers take the bindings with EXACTLY the types the
// match binds (`id: &String`, `ie`/`ie2`/`ie3`/`ie4`/`re`:
// `&Box<Expr>`, `op: &char`), not the unboxed `&Expr`/`&str`: the
// Index arm's hash branch uses `&**ie` (old line 17692), which only
// typechecks through `&Box<Expr>`. With the exact bound types the
// bodies stay 100% verbatim (inverse check: 0 lines different).
// Every line keeps its own trailing newline (round-60 lesson);
// brace balance of this module is verified ignoring braces inside
// comments and string literals (round-68 lesson, stateful scanner).
//
use super::{bigmul_guard, cg_aview_cell, cg_expr, cg_hash_key, cg_sarr_index, cg_sarr_root, expr_ty, fresh_lbl, is_sarr, module_static, ovf_jump, ovf_label, CHECKED_I64, ENUM_ARRBASE_USED, CgLocal, Expr, Sig, Target, Ty};

/// True for every call: the five Index-family arms are guardless and
/// each is its variant's only arm, so this predicate is unconditionally
/// true *in this position*. Positional: the dispatchers must stay
/// exactly where the arms stood.
pub(crate) fn handles() -> bool {
    true
}

/// Codegen for `a[i] op= e` on a fixed integer array: the moved `IdxCompound` arm, verbatim.
pub(crate) fn cg_idx_compound_builtin(id: &String, ie: &Box<Expr>, op: &char, re: &Box<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
            // a[i] op= e on a fixed integer array (arrayidx contract):
            // the index is evaluated once and FIRST, the BOUNDS CHECK
            // runs before the right side, then the right side once, and
            // the load, operation and store together. Harbour order,
            // verifier-observed (results-6de7d717 bounds_rhs_order):
            // a[0] += bump(@n) under ErrorBlock/RECOVER leaves n = 0 -
            // the bound error pre-empts the right side entirely, so no
            // rhs effect may run before the cell is known in range.
            // (The in-range order oracle is unchanged: a[++i] += Bump(@i)
            // stores into the cell the first index evaluation named.)
            // The cell is Copy i64, so no ownership is involved; the
            // expression yields the NEW cell value in rax. Wrapping
            // arithmetic, exactly like the scalar `x op= e` desugar into
            // Bin (hk246); Harbour's integer promotion to double on
            // overflow is the parked numeric decision (registered).
            let v = env.iter().rev().find(|v| v.name == *id).expect("checked");
            let k = match v.ty { Ty::Arr(k) => k, _ => unreachable!("checked") };
            cg_expr(ie, env, sigs, strs, out, target);
            out.push_str(&format!("    cmp $1, %rax\n    jl 81f\n    cmp ${}, %rax\n    jg 81f\n", k));
            match target {
                Target::Linux => out.push_str("    push %rax\n"),
                Target::Windows => out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n"),
            }
            cg_expr(re, env, sigs, strs, out, target);
            if expr_ty::expr_ty(re, env, sigs) == Ty::Dyn {
                out.push_str("    call hbc_dyn_to_i64\n");
            }
            match target {
                Target::Linux => out.push_str("    mov %rax, %rcx\n    pop %r10\n"),
                Target::Windows => out.push_str("    mov %rax, %rcx\n    mov (%rsp), %r10\n    add $16, %rsp\n"),
            }
            // %r10 = index (evaluated once, bounds already checked),
            // %rcx = right side (evaluated once, after the bounds check)
            out.push_str(&format!("    lea -{}(%rbp), %r11\n    mov -8(%r11,%r10,8), %rax\n", v.off));
            match op {
                '+' => out.push_str("    add %rcx, %rax\n"),
                '-' => out.push_str("    sub %rcx, %rax\n"),
                '*' => out.push_str("    mov %rax, %r8\n    imul %rcx, %rax\n"),
                _ => unreachable!("checked"),
            }
            // The cell keeps its old value when the result does not fit.
            if CHECKED_I64.with(|c| c.get()) {
                out.push_str(&ovf_jump::ovf_jump());
            }
            if *op == '*' { let t = ovf_label::ovf_label(); out.push_str(&bigmul_guard("%rax", &["%rcx", "%r8"], &t)); }
            out.push_str("    mov %rax, -8(%r11,%r10,8)\n    jmp 82f\n81:\n    call hbc_bound_error\n82:\n");
}

/// Codegen for `a[i]`: the moved `Index` arm, verbatim.
pub(crate) fn cg_index_builtin(id: &String, ie: &Box<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
            let v = env.iter().rev().find(|v| v.name == *id).expect("checked");
            if matches!(v.ty, Ty::DArrObj(_)) {
                // 1-based read; A0 returns an owned raw object reference.
                // obj_fresh classifies this expression as an owned temporary.
                cg_expr(ie, env, sigs, strs, out, target);
                if expr_ty::expr_ty(ie, env, sigs) == Ty::Dyn { out.push_str("    call hbc_dyn_to_i64\n"); }
                let k = fresh_lbl();
                out.push_str(&format!("    mov %rax, %rsi\n    lea -{}(%rbp), %rdi\n    call hbc_oarr_get\n    test %rax, %rax\n    jne .Loarrread_ok{k}\n    call hbc_bound_error\n.Loarrread_ok{k}:\n", v.off));
                return;
            }
            if v.ty == Ty::RefDyn {
                let k = fresh_lbl();
                out.push_str(&format!("    sub $32, %rsp\n    mov -{}(%rbp), %r11\n    @HBC_TAG_KIND@cmpq $8, (%r11)@HBC_TAG_END@\n    jne hbc_type_error\n    mov 8(%r11), %r11\n    addq $1, -16(%r11)\n    jc hbc_oom\n    mov %r11, (%rsp)\n", v.off));
                cg_expr(ie, env, sigs, strs, out, target);
                if expr_ty::expr_ty(ie,env,sigs)==Ty::Dyn {out.push_str("    call hbc_dyn_to_i64\n");}
                out.push_str(&format!("    mov (%rsp), %r11\n    cmp $1, %rax\n    jl .Lprbnd{}\n    cmp -8(%r11), %rax\n    jg .Lprbnd{}\n    dec %rax\n    shl $4, %rax\n    add %r11, %rax\n    mov 8(%rax), %rdx\n    mov (%rax), %rax\n    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n    mov (%rsp), %rdi\n    call hbc_persistent_payload_release\n    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdx\n    add $32, %rsp\n    jmp .Lprdone{}\n.Lprbnd{}:\n    call hbc_bound_error\n.Lprdone{}:\n", k,k,k,k,k));
                return;
            }
            if v.ty == Ty::Hash {
                // h["k"] read: hbc_hget scans live entries (byte compare
                // with length - probes h3b/h12). A miss is a clean bound
                // error here; Harbour shows its interactive dialog and
                // hangs headless (probes h3/h3c) - registered failure-mode
                // difference, same error condition. The lookup never
                // mutates the hash.
                cg_hash_key(ie, env, sigs, strs, out, target);
                out.push_str("    mov %rax, %rsi\n");
                let temp_key = expr_ty::expr_ty(ie, env, sigs) == Ty::StrOwn && !matches!(&**ie, Expr::Var(_));
                if temp_key {
                    // An owned key copy (e.g. h[keys[i]]): the lookup
                    // borrows it; free it right after hbc_hget returns
                    // (the lookup never retains the key bytes).
                    out.push_str("    sub $32, %rsp\n    mov %rsi, (%rsp)\n");
                }
                out.push_str(&format!("    lea -{}(%rbp), %rdi\n    call hbc_hget\n", v.off));
                if temp_key {
                    out.push_str("    mov %rax, 8(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 8(%rsp), %rax\n    add $32, %rsp\n");
                }
                out.push_str("    test %rax, %rax\n    je 81f\n    mov (%rax), %rcx\n    mov 8(%rax), %rdx\n    mov %rcx, %rax\n    jmp 82f\n81:\n    call hbc_bound_error\n82:\n");
                return;
            }
            if v.ty == Ty::AView {
                cg_aview_cell(v,ie,env,sigs,strs,out,target);
                return;
            }
            if v.ty == Ty::DArr || v.ty == Ty::DArrDyn {
                // Dynamic array read: bounds are 1..=len (runtime word);
                // elements are {tag, payload} pairs (rax=tag, rdx=payload).
                // Borrow only - nothing is moved or nulled.
                if expr_ty::expr_ty(ie, env, sigs) == Ty::Dyn {
                    cg_expr(ie, env, sigs, strs, out, target);
                    out.push_str("    call hbc_dyn_to_i64\n");
                } else {
                    cg_expr(ie, env, sigs, strs, out, target);
                }
                out.push_str(&format!("    cmp $1, %rax\n    jl 81f\n    cmp -{}(%rbp), %rax\n    jg 81f\n", v.off - 8));
                out.push_str(&format!("    mov -{}(%rbp), %r11\n", v.off));
                out.push_str("    dec %rax\n    shl $4, %rax\n    add %r11, %rax\n    mov (%rax), %r11\n    mov 8(%rax), %rdx\n    mov %r11, %rax\n    jmp 82f\n");
                out.push_str("81:\n    call hbc_bound_error\n82:\n");
                return;
            }
            if v.ty == Ty::Dyn && is_sarr(id) {
                // S4 shared module array read: the casilla payload is the
                // object O; len at O+0, 16-byte cells at O+24. The tag-16
                // guard runs BEFORE O is dereferenced; the cell pair is
                // BORROWED exactly like the tag-8 arm (print, ValType,
                // HB_IS* consume in place; alias-stores are admitted for
                // this root by the checker).
                if expr_ty::expr_ty(ie, env, sigs) == Ty::Dyn {
                    cg_expr(ie, env, sigs, strs, out, target);
                    out.push_str("    call hbc_dyn_to_i64\n");
                } else {
                    cg_expr(ie, env, sigs, strs, out, target);
                }
                cg_sarr_root(id, v.off, "%r11", out);
                out.push_str(&format!("    cmp $1, %rax\n    jl 81f\n    cmp (%r11), %rax\n    jg 81f\n", ));
                out.push_str("    mov 24(%r11), %r11\n    dec %rax\n    shl $4, %rax\n    add %r11, %rax\n    mov (%rax), %r11\n    mov 8(%rax), %rdx\n    mov %r11, %rax\n    jmp 82f\n");
                out.push_str("81:\n    call hbc_bound_error\n82:\n");
                return;
            }
            if v.ty == Ty::Dyn {
                // ains P2 stage 1: a[i] on a Dyn-held array. The tag-8
                // guard runs BEFORE the count word at -8(DATA) is
                // dereferenced; bounds 1..=count; the cell pair is
                // BORROWED (print/ValType/HB_IS* consume it in place;
                // storing it is a checker rejection). Numeric labels
                // follow the self-contained sibling-arm pattern.
                if expr_ty::expr_ty(ie, env, sigs) == Ty::Dyn {
                    cg_expr(ie, env, sigs, strs, out, target);
                    out.push_str("    call hbc_dyn_to_i64\n");
                } else {
                    cg_expr(ie, env, sigs, strs, out, target);
                }
                // S4: a Dyn alias of a shared module array (tag 16)
                // reads through the same arm: dispatch on the root tag -
                // tag 8 keeps the count-at--8 layout, tag 16 uses the
                // object layout (len at O+0, cells at O+24).
                let ab = if ENUM_ARRBASE_USED.with(|v2|v2.get()) { format!("    @HBC_TAG_KIND@cmpq $18, -{}(%rbp)@HBC_TAG_END@\n    je 85f\n    @HBC_TAG_KIND@cmpq $19, -{}(%rbp)@HBC_TAG_END@\n    je 83f\n", v.off, v.off) } else { String::new() };
                out.push_str(&format!("    mov -{}(%rbp), %r11\n    @HBC_TAG_KIND@cmpq $8, -{}(%rbp)@HBC_TAG_END@\n    je 83f\n{ab}    @HBC_TAG_KIND@cmpq $16, -{}(%rbp)@HBC_TAG_END@\n    jne hbc_type_error\n    cmp $1, %rax\n    jl 81f\n    cmp (%r11), %rax\n    jg 81f\n    mov 24(%r11), %r11\n    jmp 84f\n{ab2}83:\n    cmp $1, %rax\n    jl 81f\n    cmp -8(%r11), %rax\n    jg 81f\n84:\n", v.off - 8, v.off, v.off, ab2 = if ENUM_ARRBASE_USED.with(|v2|v2.get()) { "85:\n    cmp $1, %rax\n    jl 81f\n    cmp 8(%r11), %rax\n    jg 81f\n    mov (%r11), %r11\n    jmp 84f\n".to_string() } else { String::new() }));
                out.push_str("    dec %rax\n    shl $4, %rax\n    add %r11, %rax\n    mov (%rax), %r11\n    mov 8(%rax), %rdx\n    mov %r11, %rax\n    jmp 82f\n");
                out.push_str("81:\n    call hbc_bound_error\n82:\n");
                return;
            }
            if v.ty == Ty::DArrRef {
                // Borrowed middle array (a[i] passed to this function):
                // the slot holds the child cell's ADDRESS; bounds and the
                // element pointer load THROUGH it, so callee reads see the
                // owner's current contents (oracle hk73).
                if expr_ty::expr_ty(ie, env, sigs) == Ty::Dyn {
                    cg_expr(ie, env, sigs, strs, out, target);
                    out.push_str("    call hbc_dyn_to_i64\n");
                } else {
                    cg_expr(ie, env, sigs, strs, out, target);
                }
                out.push_str(&format!("    mov -{}(%rbp), %r11\n    cmp $1, %rax\n    jl 81f\n    cmp 8(%r11), %rax\n    jg 81f\n", v.off));
                out.push_str("    mov (%r11), %r11\n    dec %rax\n    shl $4, %rax\n    add %r11, %rax\n    mov (%rax), %r11\n    mov 8(%rax), %rdx\n    mov %r11, %rax\n    jmp 82f\n");
                out.push_str("81:\n    call hbc_bound_error\n82:\n");
                return;
            }
            if v.ty == Ty::DArrS {
                // Reading a key out of an hb_HKeys result COPIES it via
                // hbc_strcpy: the value in rax/rdx is owned by the
                // consumer (a StrOwn slot, a print item, or a hash
                // lookup), never a borrow into the array.
                if expr_ty::expr_ty(ie, env, sigs) == Ty::Dyn {
                    cg_expr(ie, env, sigs, strs, out, target);
                    out.push_str("    call hbc_dyn_to_i64\n");
                } else {
                    cg_expr(ie, env, sigs, strs, out, target);
                }
                out.push_str(&format!("    cmp $1, %rax\n    jl 81f\n    cmp -{}(%rbp), %rax\n    jg 81f\n", v.off - 8));
                out.push_str(&format!("    mov -{}(%rbp), %r11\n", v.off));
                out.push_str("    dec %rax\n    shl $4, %rax\n    add %r11, %rax\n    # A grown casilla (ASize, hk13/hk14) is NIL: a string context\n    # gets a clean error; `? k[i]` prints NIL instead (Print arm).\n    @HBC_TAG_KIND@cmpq $2, (%rax)@HBC_TAG_END@\n    jne hbc_snil_error\n    mov 8(%rax), %rdi\n    mov -8(%rdi), %rsi\n    call hbc_strcpy\n    jmp 82f\n");
                out.push_str("81:\n    call hbc_bound_error\n82:\n");
                return;
            }
            let k = match v.ty { Ty::Arr(k) => k, _ => unreachable!("checked") };
            cg_expr(ie, env, sigs, strs, out, target);
            // Harbour base 1: valid indexes are 1..=k (probe a1). A runtime
            // miss exits via hbc_bound_error (noreturn); Harbour instead
            // opens an interactive error dialog (probes a1/a2) - a
            // registered failure-mode difference, same error condition.
            out.push_str(&format!("    cmp $1, %rax\n    jl 81f\n    cmp ${}, %rax\n    jg 81f\n", k));
            // A module array reads its cells from the shared .data label;
            // a frame-resident fixed array keeps its rbp base.
            match module_static::array_base(id) {
                Some(label) => out.push_str(&format!("    lea {}(%rip), %r11\n    mov -8(%r11,%rax,8), %rax\n    jmp 82f\n", label)),
                None => out.push_str(&format!("    lea -{}(%rbp), %r11\n    mov -8(%r11,%rax,8), %rax\n    jmp 82f\n", v.off)),
            }
            out.push_str("81:\n    call hbc_bound_error\n82:\n");
}

/// Codegen for `a[i][j]`: the moved `Index2` arm, verbatim.
pub(crate) fn cg_index2_builtin(id: &String, ie: &Box<Expr>, ie2: &Box<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
            // a[i][j] read: two transient indexed borrows (probe m1). The
            // indices are evaluated left to right, then both bounds are
            // checked; a null child has length 0, so indexing it is a
            // clean bound error (Harbour would show its dialog instead -
            // registered DIVERGE-FAILMODE).
            let var = env.iter().rev().find(|v| v.name == *id).expect("checked");
            if var.ty == Ty::Dyn && is_sarr(id) {
                cg_sarr_index(id, var.off, &[ie, ie2], env, sigs, strs, out, target);
                return;
            }
            if var.ty == Ty::DArrRef2 {
                // p[i][j] through the borrowed middle of a three-level
                // array (hk93): root bounds and base load through the
                // owner's cell address; the middle cell holds the child's
                // {ptr, len}; a null child has length 0 (same bound
                // error); the innermost cell is a scalar {tag, payload}.
                if expr_ty::expr_ty(ie, env, sigs) == Ty::Dyn {
                    cg_expr(ie, env, sigs, strs, out, target);
                    out.push_str("    call hbc_dyn_to_i64\n");
                } else {
                    cg_expr(ie, env, sigs, strs, out, target);
                }
                out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
                if expr_ty::expr_ty(ie2, env, sigs) == Ty::Dyn {
                    cg_expr(ie2, env, sigs, strs, out, target);
                    out.push_str("    call hbc_dyn_to_i64\n");
                } else {
                    cg_expr(ie2, env, sigs, strs, out, target);
                }
                out.push_str("    mov (%rsp), %rcx\n    add $16, %rsp\n");
                out.push_str(&format!("    mov -{}(%rbp), %r11\n    cmp $1, %rcx\n    jl 81f\n    cmp 8(%r11), %rcx\n    jg 81f\n", var.off));
                out.push_str("    mov (%r11), %r11\n    mov %rcx, %r10\n    dec %r10\n    shl $4, %r10\n    add %r11, %r10\n");
                out.push_str("    cmp $1, %rax\n    jl 81f\n    cmp 8(%r10), %rax\n    jg 81f\n");
                out.push_str("    mov (%r10), %r11\n    dec %rax\n    shl $4, %rax\n    add %r11, %rax\n    mov (%rax), %r11\n    mov 8(%rax), %rdx\n    mov %r11, %rax\n    jmp 82f\n81:\n    call hbc_bound_error\n82:\n");
                return;
            }
            if expr_ty::expr_ty(ie, env, sigs) == Ty::Dyn {
                cg_expr(ie, env, sigs, strs, out, target);
                out.push_str("    call hbc_dyn_to_i64\n");
            } else {
                cg_expr(ie, env, sigs, strs, out, target);
            }
            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
            if expr_ty::expr_ty(ie2, env, sigs) == Ty::Dyn {
                cg_expr(ie2, env, sigs, strs, out, target);
                out.push_str("    call hbc_dyn_to_i64\n");
            } else {
                cg_expr(ie2, env, sigs, strs, out, target);
            }
            out.push_str("    mov (%rsp), %rcx\n    add $16, %rsp\n");
            // rcx = i, rax = j
            out.push_str(&format!("    cmp $1, %rcx\n    jl 81f\n    cmp -{}(%rbp), %rcx\n    jg 81f\n", var.off - 8));
            out.push_str(&format!("    mov -{}(%rbp), %r11\n", var.off));
            out.push_str("    mov %rcx, %r10\n    dec %r10\n    shl $4, %r10\n    add %r11, %r10\n");
            // r10 = child slot; bounds-check j against the child length
            out.push_str("    cmp $1, %rax\n    jl 81f\n    cmp 8(%r10), %rax\n    jg 81f\n");
            out.push_str("    mov (%r10), %r11\n    dec %rax\n    shl $4, %rax\n    add %r11, %rax\n    mov (%rax), %r11\n    mov 8(%rax), %rdx\n    mov %r11, %rax\n    jmp 82f\n81:\n    call hbc_bound_error\n82:\n");
}

/// Codegen for `a[i][j][k]`: the moved `Index3` arm, verbatim.
pub(crate) fn cg_index3_builtin(id: &String, ie: &Box<Expr>, ie2: &Box<Expr>, ie3: &Box<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
            // a[i][j][k] read: three transient borrows; indices evaluate
            // left to right, every level bounds-checked. A null child has
            // length 0, so indexing it is a clean bound error (same
            // registered failure mode as the two-level read).
            let var = env.iter().rev().find(|v| v.name == *id).expect("checked");
            if var.ty == Ty::Dyn && is_sarr(id) {
                cg_sarr_index(id, var.off, &[ie, ie2, ie3], env, sigs, strs, out, target);
                return;
            }
            if expr_ty::expr_ty(ie, env, sigs) == Ty::Dyn {
                cg_expr(ie, env, sigs, strs, out, target);
                out.push_str("    call hbc_dyn_to_i64\n");
            } else {
                cg_expr(ie, env, sigs, strs, out, target);
            }
            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
            if expr_ty::expr_ty(ie2, env, sigs) == Ty::Dyn {
                cg_expr(ie2, env, sigs, strs, out, target);
                out.push_str("    call hbc_dyn_to_i64\n");
            } else {
                cg_expr(ie2, env, sigs, strs, out, target);
            }
            out.push_str("    mov %rax, 8(%rsp)\n");
            if expr_ty::expr_ty(ie3, env, sigs) == Ty::Dyn {
                cg_expr(ie3, env, sigs, strs, out, target);
                out.push_str("    call hbc_dyn_to_i64\n");
            } else {
                cg_expr(ie3, env, sigs, strs, out, target);
            }
            // (%rsp)=i, 8(%rsp)=j, rax=k
            out.push_str(&format!("    mov (%rsp), %rcx\n    cmp $1, %rcx\n    jl 81f\n    cmp -{}(%rbp), %rcx\n    jg 81f\n", var.off - 8));
            out.push_str(&format!("    mov -{}(%rbp), %r11\n", var.off));
            out.push_str("    mov %rcx, %r10\n    dec %r10\n    shl $4, %r10\n    add %r11, %r10\n");
            // r10 = level-2 child slot; bounds-check j against its length
            out.push_str("    mov 8(%rsp), %rcx\n    cmp $1, %rcx\n    jl 81f\n    cmp 8(%r10), %rcx\n    jg 81f\n");
            out.push_str("    mov (%r10), %r11\n    mov %rcx, %r10\n    dec %r10\n    shl $4, %r10\n    add %r11, %r10\n");
            // r10 = level-3 child slot; bounds-check k against its length
            out.push_str("    cmp $1, %rax\n    jl 81f\n    cmp 8(%r10), %rax\n    jg 81f\n");
            out.push_str("    mov (%r10), %r11\n    dec %rax\n    shl $4, %rax\n    add %r11, %rax\n    mov (%rax), %r11\n    mov 8(%rax), %rdx\n    mov %r11, %rax\n");
            out.push_str("    add $16, %rsp\n    jmp 82f\n81:\n    add $16, %rsp\n    call hbc_bound_error\n82:\n");
}

/// Codegen for `a[i][j][k][l]`: the moved `Index4` arm, verbatim.
pub(crate) fn cg_index4_builtin(id: &String, ie: &Box<Expr>, ie2: &Box<Expr>, ie3: &Box<Expr>, ie4: &Box<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
            // a[i][j][k][l]: indices evaluate once, left to right (hk106),
            // every level bounds-checked; a null child has length 0, so
            // indexing it is a clean bound error (same registered failure
            // mode as the two/three-level read).
            let var = env.iter().rev().find(|v| v.name == *id).expect("checked");
            if var.ty == Ty::Dyn && is_sarr(id) {
                cg_sarr_index(id, var.off, &[ie, ie2, ie3, ie4], env, sigs, strs, out, target);
                return;
            }
            if expr_ty::expr_ty(ie, env, sigs) == Ty::Dyn {
                cg_expr(ie, env, sigs, strs, out, target);
                out.push_str("    call hbc_dyn_to_i64\n");
            } else {
                cg_expr(ie, env, sigs, strs, out, target);
            }
            out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n");
            if expr_ty::expr_ty(ie2, env, sigs) == Ty::Dyn {
                cg_expr(ie2, env, sigs, strs, out, target);
                out.push_str("    call hbc_dyn_to_i64\n");
            } else {
                cg_expr(ie2, env, sigs, strs, out, target);
            }
            out.push_str("    mov %rax, 8(%rsp)\n");
            if expr_ty::expr_ty(ie3, env, sigs) == Ty::Dyn {
                cg_expr(ie3, env, sigs, strs, out, target);
                out.push_str("    call hbc_dyn_to_i64\n");
            } else {
                cg_expr(ie3, env, sigs, strs, out, target);
            }
            out.push_str("    mov %rax, 16(%rsp)\n");
            if expr_ty::expr_ty(ie4, env, sigs) == Ty::Dyn {
                cg_expr(ie4, env, sigs, strs, out, target);
                out.push_str("    call hbc_dyn_to_i64\n");
            } else {
                cg_expr(ie4, env, sigs, strs, out, target);
            }
            // (%rsp)=i, 8(%rsp)=j, 16(%rsp)=k, rax=l
            out.push_str(&format!("    mov (%rsp), %rcx\n    cmp $1, %rcx\n    jl 81f\n    cmp -{}(%rbp), %rcx\n    jg 81f\n", var.off - 8));
            out.push_str(&format!("    mov -{}(%rbp), %r11\n", var.off));
            out.push_str("    mov %rcx, %r10\n    dec %r10\n    shl $4, %r10\n    add %r11, %r10\n");
            out.push_str("    mov 8(%rsp), %rcx\n    cmp $1, %rcx\n    jl 81f\n    cmp 8(%r10), %rcx\n    jg 81f\n");
            out.push_str("    mov (%r10), %r11\n    mov %rcx, %r10\n    dec %r10\n    shl $4, %r10\n    add %r11, %r10\n");
            out.push_str("    mov 16(%rsp), %rcx\n    cmp $1, %rcx\n    jl 81f\n    cmp 8(%r10), %rcx\n    jg 81f\n");
            out.push_str("    mov (%r10), %r11\n    mov %rcx, %r10\n    dec %r10\n    shl $4, %r10\n    add %r11, %r10\n");
            out.push_str("    cmp $1, %rax\n    jl 81f\n    cmp 8(%r10), %rax\n    jg 81f\n");
            out.push_str("    mov (%r10), %r11\n    dec %rax\n    shl $4, %rax\n    add %r11, %rax\n    mov (%rax), %r11\n    mov 8(%rax), %rdx\n    mov %r11, %rax\n");
            out.push_str("    add $32, %rsp\n    jmp 82f\n81:\n    add $32, %rsp\n    call hbc_bound_error\n82:\n");
}
