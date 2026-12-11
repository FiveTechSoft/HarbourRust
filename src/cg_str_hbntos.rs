// The generic `str` / `hb_ntos` `Expr::Call` arm of `cg_expr_inner`,
// extracted from hbc.rs in round 128 (2026-12-09). Split of src/hbc.rs,
// same method as rounds 14-127: the code moved verbatim.
// This is the single arm L15740-15766 pre-move (27 lines, 2 names),
// confirmed by ~/workspace/hr-gate128/audit128.py -- the figure
// inherited from the round-127 note was exact.
// Separability audit (before touching anything; audit128.py): the arm
// is the only top-level arm of the `cg_expr_inner` match whose guard
// mentions `"str"` or `"hb_ntos"` (74 top-level Call arms). The other
// CODE mentions of `"str"` / `"hb_ntos"` in src/cg_*.rs are the four
// sibling dispatchers' `handles` -- cg_str_dyn (str + Dyn, L109),
// cg_str_f64 (str + str_needs_f64, L111), cg_hb_ntos_f64 (hb_ntos +
// F64, L108), cg_ntos_dyn (hb_ntos + Dyn, L122) -- all placed BEFORE
// this arm in match order and all disjoint from it by guard, so a Dyn
// or F64 `str` / `hb_ntos` still hits them first and a statically
// typed integer still falls through to this generic arm -- the same
// order argument as round 122 established for `abs` vs
// `cg_num_at_builtins`. One dispatch arm placed exactly where the arm
// stood preserves the order (after the `cg_hb_cstr` dispatcher,
// before the `cg_substr` dispatcher).
// 0 `return` / 0 `break` / 0 `continue`; 0 closures; braces 6/6 in
// the span. The `cg_expr_inner` match DOES close as the last
// statement of the function (fn ends L15916) -- moot here anyway,
// since the body has 0 returns.
// Forced deviations from the usual dispatcher shape:
// (a) the guard inspects ONLY `id` (`is_builtin(id, "str") ||
// is_builtin(id, "hb_ntos")`), so `handles` is the plain
// one-parameter form `handles(id: &str) -> bool` (round-115
// precedent). But the BODY uses `id` 1 time -- the
// `is_builtin(id, "hb_ntos")` branch choice -- so the dispatcher
// DOES take `id` (round-121 precedent) and passes it through.
// (b) the body uses `args` 5, `env` 3, `sigs` 3, `strs` 2, `out` 9
// and `target` 2 times -- every parameter is used, so NONE carries
// the `_` prefix. `args` keeps the exact bound type `&Vec<Expr>`
// (round-76 lesson); `handles` takes `&str` only.
// (c) the body uses bare `e` ZERO times, so the dispatcher needs NO
// extra `e` parameter (round-77/79/80/84 lesson).
// (d) the helpers stay in hbc.rs and are called via `super::`:
// `cg_expr` (L15104), `str_origin_asm` (L19145), `expr_ty` (L16504)
// and `is_builtin` (re-exported at hbc.rs L136, precedent:
// `cg_str_dyn` imports `cg_str_dyn`, `expr_ty` and `is_builtin` the
// same way). `CgLocal`, `Expr`, `Sig`, `Target` and `Ty` likewise --
// `Ty` because the body compares against `Ty::Dyn` (precedent:
// `cg_abs_dyn`, `cg_str_dyn`, `cg_minmax_dyn` import `Ty` the same
// way). Only the one arm moves. The inverse check below proves the
// arm body appears verbatim in the module.
// (e) the body contains a multi-line string literal (L15746-15747):
// `out.push_str("    call hbc_dyn_to_i64\n");` spans two physical
// lines and the continuation line carries NO leading spaces. Dedent
// strips 8 spaces only from lines that start with them, so the
// continuation survives verbatim (round-122 lesson on exact spacing).
// Reachability note (verified against the checker before writing
// this, round-102 lesson): `type_expr` L7731 admits `str` with 1-3
// args (arg 0 I64|F64, or Dyn for `str` -- check_str_num_args L16017,
// which also sets the STR_DYN flag; width/dec must be I64) and L7740
// admits `hb_ntos` with exactly 1 arg of type I64|F64|Dyn; `expr_ty`
// returns `Ty::StrOwn` for both. So the arm is exercised whenever
// the first argument types I64 -- in BOTH gate modes, with no target
// gate on this path -- plus the Dyn-expression case below.
// The Dyn conditional inside the body (`if expr_ty(&args[0], env,
// sigs) == Ty::Dyn { call hbc_dyn_to_i64 }`) is INERT in practice
// and is documented as such, not as live behaviour: a first argument
// that types Dyn is always grabbed first by the earlier dispatchers
// (`cg_str_dyn` for `str`, `cg_ntos_dyn` for `hb_ntos`), and a Dyn
// EXPRESSION argument types I64, not Dyn -- `hb_ntos(n + 1)` with
// `PRIVATE n` goes through this generic arm with `hrmacro_lookup` +
// `hbc_dyn_to_i64` + `hbc_str_int_plain`, where the `hbc_dyn_to_i64`
// is the Bin's own operand conversion, not this conditional
// (round-127 lesson). The checker comment at L7743-7748 still
// describes the conversion as the tag-0 guard for a Dyn argument;
// the conditional stays verbatim as defensive code.
// BI1 (default width of Str(n), comment L15757-15761): a literal
// keeps its written width (max(10, digits+1)), an arithmetic result
// gets 10 when -999999999 <= n <= 9999999999 and 20 otherwise, a
// variable/call has an unknown origin: loud stop outside
// +-999999999 (where every origin gives width 10). `str_origin_asm`
// emits `xor %esi, %esi` (literal / literal-origin), `mov $-2, %rsi`
// (Bin) or the `lea 999999999(%rdi), %r9` loud-stop check (other).
// Coverage on the before binary BEFORE the move
// (~/workspace/hr-gate128/cov-before/, covcheck128.py, both modes):
// 11 probes -- Str literal (`Str(42)` -> "        42", 1
// `hbc_str_int_field`), Str var (`LOCAL n := 42`, `Str(n)` -> "42",
// 1 field), Str width (`Str(n, 5)` -> "   42"), Str folded Bin
// (`Str(1 + 2)` -> "         3", folded to Int(3) by round-15
// numeric folding, so the literal-origin path), Str Bin var
// (`Str(n + 1)` -> "        42", `mov $-2, %rsi`), Str call
// (`Str(Len("abcd"))` -> "         4", unknown-origin loud-stop
// check), hb_ntos literal (`hb_ntos(42)` -> "42", 1
// `hbc_str_int_plain`), hb_ntos var (`hb_ntos(n)` -> "42"),
// hb_ntos Dyn expression (`hb_ntos(n + 1)` with `PRIVATE n` -> "41",
// `hrmacro_lookup` + 1 `hbc_dyn_to_i64` + 1 `hbc_str_int_plain`),
// negative control f64 (`LOCAL f := 1.5`, `Str(f)` -> "         1.5",
// ZERO field/plain, f64 arm) -- plus the Dyn-arm control
// `Str(PRIVATE n)` -> "        42" with 5 `.Lsdyn` label defs: it
// hits `cg_str_dyn` (round 124), NOT this arm -- and 4 negative
// compile controls rejected with the named error (`hb_ntos(n, 2)`,
// `hb_ntos("hi")`, `Str(n, 1, 2, 3)`, `Str("hi")`) -- plus 6
// fixtures (c2-hbntos.prg: `hb_ntos((a+b))` with Dyn locals -- the
// Bin converts both operands, 2 dyn_to_i64, and types I64, so the
// single site is this generic arm, plain=1; round_probes_owned.prg:
// 3 F64 sites only, 0 generic; round_probes_fixes.prg: field=4 from
// hb_CStr int paths, plain=2 from the 2 Dyn hb_ntos sites' int
// branches; val_spec_adapted.prg: plain=3 = 2 generic + 1
// Dyn-branch, trim=15 = 14 F64 + 1 Dyn, runs rc 1 by design after 50
// passing cases, the documented "Limit: Val()..." line 383;
// strfmt.prg: field=2 = the 2 generic int 2-arg Str sites (round
// 125); accumulate.prg: field=1, one generic str site).
// Marker note (rounds 108/110/114/118/123 lesson):
// `hbc_str_int_field` is ALSO emitted by `cg_str_dyn` (Dyn str int
// path) and by `cg_hb_cstr` (hb_CStr int path), and
// `hbc_str_int_plain` is ALSO the int branch of `cg_ntos_dyn`, so
// neither call pins this arm on its own -- they pin it only in
// programs with no Dyn str/hb_ntos sites and no hb_CStr sites, which
// is the case for all probes here except the strdyn control (a Dyn
// site by design). Coverage re-verified identical on the after
// binary (cov-after/ byte-identical to cov-before/, including the
// .run files). The next inline arm after the splice is printed by
// move128.py.
use super::{cg_expr, expr_ty, is_builtin, str_origin_asm, CgLocal, Expr, Sig, Target, Ty};
/// True when `id` is the `str` or `hb_ntos` builtin -- exactly the
/// original guard, verbatim:
/// `is_builtin(id, "str") || is_builtin(id, "hb_ntos")`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `cg_hb_cstr` dispatcher, before the `cg_substr`
/// dispatcher, so a Dyn or F64 `str` / `hb_ntos` still hits the
/// earlier dispatchers first and a typed integer still falls
/// through to this generic arm).
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "str") || is_builtin(id, "hb_ntos")
}

/// Codegen for `str` / `hb_ntos` over a statically typed integer:
/// the moved arm, verbatim. `str` renders the integer field
/// (`hbc_str_int_field`, width from `str_origin_asm`, optional
/// explicit width in args[1]); `hb_ntos` renders the plain decimal
/// image (`hbc_str_int_plain`). A Dyn-typed first argument would
/// convert through the tag-0 guard -- inert in practice, see the
/// header note.
pub(crate) fn cg_str_hbntos_builtin(id: &str, args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    cg_expr(&args[0],env,sigs,strs,out,target);
    // ains piece 1b step (c): Dyn cell -> integer via the verified
    // tag-0 guard (both runtimes; other tags raise the clean
    // registered type error). `str` never sees Dyn (its checker
    // still requires I64); the conditional is inert for it.
    if expr_ty::expr_ty(&args[0],env,sigs)==Ty::Dyn { out.push_str("    call hbc_dyn_to_i64
"); }
    if is_builtin(id,"hb_ntos") {
        out.push_str("    mov %rax, %rdi\n    call hbc_str_int_plain\n");
    } else {
        out.push_str("    mov %rax, %rdi\n");
        if args.len()==2 {
            out.push_str("    sub $16, %rsp\n    mov %rdi, (%rsp)\n");
            cg_expr(&args[1],env,sigs,strs,out,target);
            out.push_str("    mov %rax, %rsi\n    mov (%rsp), %rdi\n    add $16, %rsp\n");
        } else {
            // BI1: the default width of Str(n) depends on the value's origin in Harbour: a literal
            // keeps its written width (max(10, digits+1)), an arithmetic result gets 10 when
            // -999999999 <= n <= 9999999999 and 20 otherwise (oracle tests/bi1). A direct arithmetic
            // argument is emulated; a variable/call has an unknown origin: loud stop outside
            // +-999999999 (where every origin gives width 10).
            out.push_str(&str_origin_asm::str_origin_asm(&args[0]));
        }
        out.push_str("    call hbc_str_int_field\n");
    }
}
