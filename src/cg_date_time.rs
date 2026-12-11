// The date/time one-liner family of `cg_expr_inner`, extracted from
// hbc.rs in round 133 (2026-12-09). Split of src/hbc.rs, same method
// as rounds 14-132: the code moved verbatim (modulo the one extra
// nesting level of the if/else chain, see below).
// These are four single arms (3 lines each, 1 name each), confirmed by
// ~/workspace/hr-gate133/audit133.py -- the figures inherited from the
// round-132 note were exact:
//   date            old L15748-15750  `call hbc_date_today`
//   hb_milliseconds old L15752-15754  `call hbc_milliseconds`
//   seconds         old L15755-15757  `call hbc_seconds`
//   time            old L15758-15760  `call hbc_time_str`
// The four are NOT one contiguous run: the `errorlevel` dispatcher
// sits between `date` and `hb_milliseconds` (old L15751) and STAYS.
// The trio hb_milliseconds / seconds / time IS contiguous. Following
// the round-121 precedent (two adjacent one-liners moved together),
// the family is collapsed to ONE dispatch arm at the `date` position,
// and the other three arms are deleted. That reorders the three later
// arms before `errorlevel` -- provably output-identical, because the
// four guards are pairwise disjoint (`is_builtin` is exact
// case-insensitive equality; the four names are distinct strings)
// and `errorlevel`'s guard (`is_builtin(id, "errorlevel")`) is
// disjoint from all four. No call can match two of these guards, so
// no call changes which arm handles it. Verified empirically by the
// gate (106 programs including 8 errorlevel fixtures, 0 differences
// in both modes).
// Separability audit (before touching anything; audit133.py, 384
// checks, PASS): each guard string occurs exactly once in the
// `cg_expr_inner` match; 0 `return` / 0 `break` / 0 `continue`;
// 0 closures; braces 1/1 per arm. The body of each arm uses `id`
// ZERO times (only the guard does) and `out` exactly once;
// `args`/`env`/`sigs`/`strs`/`target` ZERO times -- so the dispatcher
// takes `id` ONLY to branch between the four calls (round-121
// precedent) plus `out`. The original guard pattern is
// `Expr::Call(id,_)`, and the dispatch arm keeps `Expr::Call(id, _)`.
// The only free name is `is_builtin`, imported by name via
// `use super::is_builtin;` (guard + branch conditions).
// No CODE mention of any of the four names exists in any other
// `src/cg_*.rs` dispatcher's `handles` (audit133.py check 4), so no
// overlap. Two apparent hits are consumers, not overlaps, verified by
// hand: (a) `cg_valtype.rs:212` mentions `"date"` inside
// `cg_valtype_builtin` -- the `ValType()` classifier emitting the "D"
// letter for a date expression, not a codegen arm for `Date()`;
// (b) the epilogue dependency closure at hbc.rs L27008-27028 detects
// the four `call` texts in the generated `.s` and appends the runtime
// helper implementations (DATE_TODAY_LINUX, TZ_LINUX,
// MILLISECONDS_LINUX, SECONDS_LINUX, TIME_LINUX, DATE_PORT_HELPERS).
// The move does not change the emitted text, so they trigger
// identically.
// The `cg_expr_inner` match DOES close as the last statement of the
// function -- moot here anyway, since the bodies have 0 returns.
// Forced deviations from the usual dispatcher shape:
// (a) `handles` is the union of the four original guards, verbatim
// (round-121 / cg_afill_array_builtins precedent).
// (b) the dispatcher branches on `id` with an if/else chain in the
// original match order (date, hb_milliseconds, seconds, time).
// (c) the four body lines move verbatim in CONTENT but re-indented by
// one level: 12 spaces in hbc.rs -> 8 spaces inside the if branches
// (the extra nesting level of the chain). The inverse check below
// verifies each line as the original minus exactly 4 spaces.
// Reachability note (verified against the checker before writing
// this, round-102 lesson): `type_expr` at hbc.rs L7800-7819 admits
// all four with zero arguments -- `date` -> Ty::Date, `hb_milliseconds`
// -> Ty::I64 (only under DECIMAL_LOCAL_PROFILE without threads/macros),
// `seconds` -> Ty::F64, `time` -> Ty::StrOwn -- with the named arity
// errors ("`date` takes no arguments", "`seconds` takes no arguments",
// "`time` takes no arguments", "hb_MilliSeconds currently supports no
// arguments; ..."). `expr_ty` at L16649-16651 mirrors the return
// types. `is_builtin` is case-insensitive, so `dAtE()` / `SeCoNdS()`
// hit the same arms (probe133-mixedcase).
// Semantics: `Date()` returns today's date (Ty::Date; `?` prints it
// as MM/DD/YY, 8 chars); `hb_MilliSeconds()` returns an I64 count;
// `Seconds()` returns seconds since midnight as F64 (field of 10,
// 2 decimals); `Time()` returns the local wall clock as an 8-char
// "HH:MM:SS" StrOwn.
// Coverage on the before binary BEFORE the move
// (~/workspace/hr-gate133/cov-before/, covcheck133.py, both modes):
// 5 probes -- date (`? Date()`, `ValType(Date())`, `Date() = Date()`,
// 4 `call hbc_date_today`), ms (`hb_MilliSeconds()`, ValType N, n>=0,
// 1 call), seconds (`Seconds()`, ValType N, range checks, 1 call),
// time (`? Time()` + `LOCAL t := Time()`, 2 calls, NO execution --
// see the pre-existing finding below), mixed-case (`dAtE()` +
// `SeCoNdS() >= 0`, 1 date + 1 seconds call) -- plus 4 compile
// rejections with the named errors (Date(1), Seconds(1), Time(1),
// hb_MilliSeconds(1)) -- plus fixtures: tests/t1662_date_today.prg
// and tests/t1093_date_today.prg (9 date calls each, deterministic
// run), tests/seconds/seconds.prg (4 calls; run checked structurally
// -- 4 lines, width-10 2-decimal format, values in [0,86400),
// non-decreasing with gaps < 5s, the seconds/check.py bracketing
// idea without an external oracle), tests/milliseconds/basic.prg
// (2 calls; wall-clock numbers pattern-checked),
// tests/time-func/programs/time_func.prg (1 Time() call, markers
// only -- its exe cannot link either, same pre-existing finding).
// `tests/fd1/builtins-probe/hb_milliseconds.prg` is NOT coverage: it
// does not compile standalone in this increment ("line 3: hash keys
// are strings"), so it never reaches the arm (round-118 lesson); it
// IS in the assembler gate, rejected identically on both sides.
// Marker note (rounds 108/110/114/118/123 lesson): the marker is
// exactly one `call hbc_<name>` per site -- the helpers emit no
// labels of their own for these arms, and the epilogue's helper
// appends are detected by the same call text (see above), so marker
// counts are taken on the main codegen only by construction: the
// probes and fixtures have no other call sites.
// PRE-EXISTING finding, NOT a regression and NOT in the moved arms:
// the builtin `Time()` cannot link on Linux in this checkout
// (verified on the BEFORE binary, both modes). The arm emits
// `call hbc_time_str` correctly, but no definition is emitted:
// for a Time()-only program neither TZ_LINUX nor TIME_LINUX is
// appended to the `.s` at all; with a Date()/Seconds() companion the
// helper text IS appended, but its `hbc_time_str:` label is glued to
// the end of a `#` comment line in asm_helpers.rs TIME_LINUX
// (L12492: "...formats 00:00:00.hbc_time_str:"), so no label is
// defined. The internal assembler reports "símbolo no definido:
// hbc_time_str" and GNU ld agrees ("undefined reference to
// `hbc_time_str'"). The defect is in the epilogue dependency closure
// / the helper text, untouched by this round; fixing the append or
// the label line is a separate change. No manifest pos2 program calls
// the builtin `Time()` -- the only one mentioning it,
// tests/user-overrides/internal_valtype.prg, defines its own user
// `Time()` returning "T" -- which is consistent with the manifest
// staying green despite this defect. Coverage for `time` is
// markers-only on the `.s` for exactly this reason.
// Coverage re-verified identical on the after binary (cov-after/
// byte-identical to cov-before/ for the .s files; the .run outputs
// are pattern-checked, not byte-compared, because Seconds()/Time()/
// hb_MilliSeconds() values are wall-clock dependent).
// The next inline arms after the splice are printed by move133.py.
use super::is_builtin;
/// True when `id` is one of the date/time builtins -- exactly the
/// union of the four original guards, verbatim:
/// `is_builtin(id, "date") || is_builtin(id, "hb_milliseconds") ||
///  is_builtin(id, "seconds") || is_builtin(id, "time")`.
/// Positional: the single dispatch arm must stay exactly where the
/// `date` arm stood (after the `cg_padr` dispatcher, before the
/// `cg_errorlevel` dispatcher). The three later arms are deleted;
/// their guards are disjoint from `errorlevel`'s, so no call changes
/// which arm handles it (see the header).
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "date") || is_builtin(id, "hb_milliseconds") || is_builtin(id, "seconds") || is_builtin(id, "time")
}

/// Codegen for the date/time builtins: the moved arms, verbatim in
/// content (re-indented one level for the if/else chain). `Date()`
/// calls `hbc_date_today`, `hb_MilliSeconds()` calls
/// `hbc_milliseconds`, `Seconds()` calls `hbc_seconds`, `Time()`
/// calls `hbc_time_str`.
pub(crate) fn cg_date_time_builtin(id: &str, out: &mut String) {
    if is_builtin(id, "date") {
        out.push_str("    call hbc_date_today\n");
    } else if is_builtin(id, "hb_milliseconds") {
        out.push_str("    call hbc_milliseconds\n");
    } else if is_builtin(id, "seconds") {
        out.push_str("    call hbc_seconds\n");
    } else if is_builtin(id, "time") {
        out.push_str("    call hbc_time_str\n");
    }
}
