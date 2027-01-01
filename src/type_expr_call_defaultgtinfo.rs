// type_expr_call_defaultgtinfo, extracted from hbc.rs
// in round 258 (2026-12-12). Split of src/hbc.rs, same
// method as rounds 14-257: the code moved verbatim,
// modulo a uniform eight-space dedent (the span sat
// inside the Expr::Call arm of the type_expr match, two
// levels shallower here); the span has no blank lines
// and no multiline-string continuations (every line
// indents at least twelve spaces, no line ends with a
// backslash, and no line has an odd quote count), so
// the dedent cannot touch string content. The inverse
// check in move258.py re-indents and compares 0 lines
// different, before writing hbc.rs.
// Re-measured after round 257: type_expr is 970 lines
// and almost all of it is the single Expr::Call arm
// (934 lines). This round takes the combined
// __defaultnil..hb_gtInfo run (158 lines, between the
// mixed-numeric-LOCAL guard and the dispbox/strfile
// dispatcher guard): the __defaultnil..procname run
// (113 lines) plus the contiguous fread..hb_gtInfo run
// (45 lines; the dispbox dispatcher guard that follows
// was already extracted in an earlier round), 11
// if-blocks in all. Combining is clean because the
// audit below covers the EXTERNS mixed conditions the
// same way as is_bitindex/is_bitop.
// DESIGN: one dispatcher guard in the caller, at the
// span's old position, disjoining the 11 verbatim block
// conditions in their original order, each condition
// parenthesised (which also preserves the &&-over-||
// precedence inside the three EXTERNS conditions), then
// `return type_expr_call_defaultgtinfo::
// type_expr_call_defaultgtinfo(id, args, env, sigs, n);`
// (the span never reads the whole call expression, so
// it is not passed). args keeps the caller's
// &Vec<Expr> type and env the &mut [Local] slice. If no
// condition holds, control falls to the dispbox/strfile
// dispatcher guard exactly as before; if one holds,
// this fn re-tests the same conditions in the same
// order and the matching block runs.
// CONDITION PURITY, audited: eight conditions are
// is_builtin tests (two of them disjunctions of two);
// is_bitindex and is_bitop are any() of is_builtin over
// hb_bittest/hb_bitset/hb_bitreset and
// hb_bitand/hb_bitor/hb_bitxor/hb_bitnot respectively
// (builtin_names.rs). is_builtin only reads the
// USER_FUNC_NAMES thread-local (borrow + contains on
// the lowercased id) and compares names
// case-insensitively, plus the hb_bchar->chr and
// hb_bcode->asc aliases (neither alias name occurs in
// this span). The remaining three conditions are
// `id==INTERNAL_* || is_builtin(id,"hb_*") &&
// !EXTERNS.with(|v|v.borrow().contains(id))`: a string
// comparison against a constant, an is_builtin test,
// and a borrow+contains read of the EXTERNS thread-
// local set. None of these mutates id, args, env,
// USER_FUNC_NAMES or EXTERNS, and nothing between the
// guard and the re-test mutates them either, so the
// duplicated tests cannot change the outcome or any
// state and cannot panic (no outstanding borrow can
// exist across the call: both thread-locals are only
// ever borrowed inside short closures). No name
// repeats among the eleven conditions and the three
// INTERNAL_* ids are distinct NUL-prefixed constants
// that no is_builtin test matches, so no fall-through
// between blocks of the span is possible: either the
// guard matches the same first block the original
// chain would, or no block matches and control falls
// to the dispbox/strfile guard. In particular an
// EXTERNAL-declared hb_gtInfo/hb_cdpSelect/
// hb_setTermCP fails its condition in the guard
// exactly as in the original chain and falls past the
// span to the extern path. No block can fall out of
// the span: every block tail is an unconditional
// return, so whichever guard condition held, the
// matching block returns; the trailing unreachable!
// is therefore dead by construction, not a new failure
// mode, and no handled-signal design is needed.
// The span carries 51 return statements, no break and
// no continue; the returns are equivalent here because
// this fn returns the same Result<Ty, String> and the
// caller returns its value directly. The `?`
// propagations likewise return the same Err. Side
// effects inside blocks (RAW_TERMCP_USE,
// LITERAL_CDPSELECT_USED, record_literal_gt_use,
// apply_moves) run exactly once, in the matching
// block, as before: the guard only tests conditions.
// Match/arm order is untouched: the guard sits where
// __defaultnil stood, after the mixed-numeric-LOCAL
// guard and before the dispbox/strfile guard.
// The blocks type the scalar default setters
// (__defaultNIL/hb_default) and hb_defaultValue, the
// bit-index (hb_bitTest/hb_bitSet/hb_bitReset) and
// bit-op (hb_bitAnd/Or/Xor/Not) families, Min/Max,
// Empty, ProcName/ProcLine, FRead, and the literal-EN
// hb_setTermCP / hb_cdpSelect / hb_gtInfo forms.
// FREE NAMES: types Expr, Local, Sig, Ty; fns
// apply_moves, dyn_num_arg_ty, expr_mentions,
// is_bitindex, is_bitop, is_builtin, is_sarr,
// minmax_mixed_tys, record_literal_gt_use, static_dyn,
// type_expr; modules module_static, shared_local,
// timestamp; constants INTERNAL_CDPSELECT,
// INTERNAL_GTINFO, INTERNAL_SETTERMCP; thread-locals
// CURDIR_LINUX_NATIVE, DBF_USED,
// DECIMAL_LOCAL_PROFILE, DYN_SEND_LINUX, EXTERNS,
// LITERAL_CDPSELECT_USED, MACRO_CONTEXT,
// RAW_TERMCP_USE, SCALAR_DYN_EMPTY_LOCALS. All resolve
// via super::. Closures capture only pattern bindings /
// locals by reference, plus id in the EXTERNS readers
// and the thread-local readers.
// NAME SHARING: module and fn share the name, so the
// caller qualifies to the module path (round-200
// precedent).

use super::{
    apply_moves, dyn_num_arg_ty, expr_mentions,
    is_bitindex, is_bitop, is_builtin, is_sarr,
    minmax_mixed_tys, module_static,
    record_literal_gt_use, shared_local, static_dyn,
    timestamp, type_expr, Expr, Local, Sig, Ty,
    CURDIR_LINUX_NATIVE, DBF_USED,
    DECIMAL_LOCAL_PROFILE, DYN_SEND_LINUX, EXTERNS,
    INTERNAL_CDPSELECT, INTERNAL_GTINFO,
    INTERNAL_SETTERMCP, LITERAL_CDPSELECT_USED,
    MACRO_CONTEXT, RAW_TERMCP_USE,
    SCALAR_DYN_EMPTY_LOCALS,
};

pub(crate) fn type_expr_call_defaultgtinfo(id: &str, args: &Vec<Expr>, env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) -> Result<Ty, String> {
    if is_builtin(id,"__defaultnil") || is_builtin(id,"hb_default") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: scalar default setters require ordinary Linux without threads or macros in this increment",n));}
        if args.len()!=2 {return Err(format!("line {}: scalar default setters take exactly two arguments in this increment",n));}
        let vn=if let Expr::ByRef(v)=&args[0] {v} else {return Err(format!("line {}: scalar default setters require @ordinary_Dyn_local in this increment",n));};
        type_expr(&Expr::Var(vn.clone()),env,sigs,n)?;
        let v=env.iter().rev().find(|v|v.name==*vn).expect("checked");
        if v.ty!=Ty::Dyn || v.byref || v.ro || module_static::is_module_binding(vn) {return Err(format!("line {}: scalar default setters require @ordinary_Dyn_local; typed, caller-byref, static and read-only slots are outside this increment",n));}
        let a=&args[1];let t=type_expr(a,env,sigs,n)?;
        let dyn_shape=t==Ty::Dyn && (matches!(a,Expr::Nil|Expr::Var(_)) || matches!(a,Expr::Call(id,_) if is_builtin(id,"hb_defaultvalue")));
        if !matches!(t,Ty::I64|Ty::F64|Ty::Bool|Ty::Str|Ty::StrOwn) && !dyn_shape {return Err(format!("line {}: scalar default setters require typed scalar, NIL, Dyn variable or hb_defaultValue fallback",n));}
        apply_moves(a,env,sigs,false);return Ok(Ty::Dyn);
    }
    if is_builtin(id,"hb_defaultvalue") {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: hb_defaultValue requires ordinary Linux without threads or macros in this increment",n));}
        if args.len()!=2 {return Err(format!("line {}: hb_defaultValue takes exactly two arguments in this increment",n));}
        for a in args {
            let t=type_expr(a,env,sigs,n)?;
            let dyn_shape=t==Ty::Dyn && (matches!(a,Expr::Nil|Expr::Var(_)) || matches!(a,Expr::Call(id,_) if is_builtin(id,"hb_defaultvalue")));
            if !matches!(t,Ty::I64|Ty::F64|Ty::Bool|Ty::Str|Ty::StrOwn) && !dyn_shape {return Err(format!("line {}: hb_defaultValue admits typed scalar arguments, NIL, Dyn variables and nested hb_defaultValue only; Date, containers, references and other Dyn producers are outside this increment",n));}
            apply_moves(a,env,sigs,false);
        }
        return Ok(Ty::Dyn);
    }
    if is_bitindex(id) {
        if args.len() != 2 { return Err(format!("line {}: `{}` takes two arguments in this increment",n,id)); }
        let t0=type_expr(&args[0],env,sigs,n)?;
        // DYNSTR-2: a local Dyn variable value, extracted with the Int(Dyn) truncation (float toward zero, other tags type error).
        let dyn0=t0==Ty::Dyn && matches!(&args[0],Expr::Var(_)) && CURDIR_LINUX_NATIVE.with(|v|v.get()) && DECIMAL_LOCAL_PROFILE.with(|v|v.get()) && !MACRO_CONTEXT.with(|v|v.get());
        if t0 != Ty::I64 && !dyn0 {
            return Err(format!("line {}: `{}` value must be an integer in this increment",n,id));
        }
        match &args[1] {
            Expr::Int(v) if v.parse::<u32>().ok().map_or(false, |v| v < 64) => {}
            Expr::Var(v) => {
                let t=type_expr(&args[1],env,sigs,n)?;
                if t==Ty::Dyn {
                    if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) || static_dyn(v) || is_sarr(v) {return Err(format!("line {}: Dyn bit index requires ordinary Linux non-macro local storage; PRIVATE/PUBLIC, static, threads and macro contexts are outside this increment",n));}
                } else if t!=Ty::I64 {return Err(format!("line {}: bit index variable must be I64 or local Dyn containing an integer; no F64 coercion in this increment",n));}
            }
            _ => return Err(format!("line {}: `{}` bit index must be a literal from 0 to 63; dynamic/out-of-range semantics are not in this increment",n,id)),
        }
        return Ok(if is_builtin(id,"hb_bittest") {Ty::Bool} else {Ty::I64});
    }
    if is_bitop(id) {
        let unary = is_builtin(id, "hb_bitnot");
        if (unary && args.len() != 1) || (!unary && args.len() < 2) {
            return Err(format!("line {}: `{}` needs {} argument(s) in this increment", n,id, if unary {"exactly one"} else {"at least two"}));
        }
        let has_dyn=args.iter().any(|a|matches!(a,Expr::Var(v) if env.iter().rev().find(|l|l.name==*v).map_or(false,|l|l.ty==Ty::Dyn)));
        if has_dyn && !args.iter().all(|a|matches!(a,Expr::Int(_)|Expr::Var(_))){return Err(format!("line {}: Dyn bitops require leaf integer literals/variables in this increment",n));}
        for a in args {
            let t=type_expr(a,env,sigs,n)?;
            let dyn_leaf=t==Ty::Dyn && matches!(a,Expr::Var(_)) && args.iter().all(|a|matches!(a,Expr::Int(_)|Expr::Var(_))) && CURDIR_LINUX_NATIVE.with(|v|v.get()) && DECIMAL_LOCAL_PROFILE.with(|v|v.get()) && !MACRO_CONTEXT.with(|v|v.get()) && !shared_local::active();
            if t!=Ty::I64 && !dyn_leaf {
                return Err(format!("line {}: `{}` arguments must be integers in this increment; float/Dyn conversions are not covered", n,id));
            }
            apply_moves(a,env,sigs,false);
        }
        return Ok(Ty::I64);
    }
    if is_builtin(id, "min") || is_builtin(id, "max") {
        if args.len() != 2 { return Err(format!("line {}: `{}` takes two arguments in this increment", n, id)); }
        let a = dyn_num_arg_ty(&args[0], env, sigs, n)?;
        apply_moves(&args[0], env, sigs, false);
        let b = dyn_num_arg_ty(&args[1], env, sigs, n)?;
        // A numeric Dyn on either side: the comparison is by kind at run time and
        // the result is the chosen operand as a Dyn cell (Harbour keeps its type).
        if (a == Ty::Dyn || b == Ty::Dyn) && matches!(a, Ty::I64 | Ty::F64 | Ty::Dyn) && matches!(b, Ty::I64 | Ty::F64 | Ty::Dyn) {
            return Ok(Ty::Dyn);
        }
        if minmax_mixed_tys(a,b) { return Ok(Ty::Dyn); }
        if a != b || !matches!(a, Ty::I64 | Ty::F64 | Ty::Bool) {
            return Err(format!("line {}: `{}` needs matching integer, float or logical arguments; mixed numeric/Dyn/other types are not in this increment", n, id));
        }
        return Ok(a);
    }
    if is_builtin(id, "empty") {
        if args.len() != 1 { return Err(format!("line {}: `Empty` takes one argument in this increment", n)); }
        let t = type_expr(&args[0], env, sigs, n)?;
        // Object slots may be nullable (module STATIC). Empty has
        // no measured object lowering, so reject before codegen,
        // including ordinary objects rather than preserving a panic.
        if matches!(t, Ty::Obj(_)) {
            return Err(format!("line {}: `Empty` on an object is not in this increment", n));
        }
        let arr = matches!(t, Ty::Arr(_) | Ty::DArr | Ty::DArrU | Ty::DArr2 | Ty::DArr3 | Ty::DArr4 | Ty::DArrS | Ty::Hash);
        if arr && !matches!(&args[0], Expr::Var(_)) {
            return Err(format!("line {}: `Empty` on an array/hash needs a variable in this increment", n));
        }
        let readonly_dyn = CURDIR_LINUX_NATIVE.with(|v|v.get()) && DECIMAL_LOCAL_PROFILE.with(|v|v.get()) && !MACRO_CONTEXT.with(|v|v.get())
            && matches!(&args[0],Expr::Var(id) if env.iter().rev().any(|v|v.name==*id && v.ty==Ty::Dyn && v.ro));
        let ordinary_dyn=CURDIR_LINUX_NATIVE.with(|v|v.get())&&DECIMAL_LOCAL_PROFILE.with(|v|v.get())&&!MACRO_CONTEXT.with(|v|v.get())
            && matches!(&args[0],Expr::Var(id)if SCALAR_DYN_EMPTY_LOCALS.with(|v|v.borrow().contains(id))&&!static_dyn(id)&&!is_sarr(id)&&!module_static::is_module_binding(id)&&env.iter().any(|v|v.name==*id&&v.ty==Ty::Dyn&&!v.byref));
        if t == Ty::Dyn && !readonly_dyn && !ordinary_dyn && !matches!(&args[0], Expr::Nil) && !DBF_USED.with(|v|v.get()) && !timestamp::known(&args[0]) && !timestamp::scalar_empty() {
            return Err(format!("line {}: `Empty` on generic Dyn values is not in this increment", n));
        }
        if matches!(t, Ty::DArrRef | Ty::DArrRef2) {
            return Err(format!("line {}: `Empty` on borrowed nested arrays is not in this increment", n));
        }
        return Ok(Ty::Bool);
    }
    if is_builtin(id, "procname") || is_builtin(id, "procline") {
        if args.len() > 1 {
            return Err(format!("line {}: `{}` supports only no argument or one I64 level; current frame defaults to zero", n, id));
        }
        if let Some(a) = args.first() {
            if type_expr(a,env,sigs,n)? != Ty::I64 {
                return Err(format!("line {}: `{}` level must be I64 in this increment", n,id));
            }
            apply_moves(a,env,sigs,false);
        }
        return Ok(if is_builtin(id,"procname") { Ty::Str } else { Ty::I64 });
    }
    if is_builtin(id,"fread") {
        if !CURDIR_LINUX_NATIVE.with(|v|v.get()) && !super::DIRMAKE_WIN.with(|v|v.get()) {return Err(format!("line {}: typed FRead is measured only on ordinary Linux",n));}
        if args.len()!=3 {return Err(format!("line {}: FRead needs handle, @owned_local_string, literal_count",n));}
        let t=type_expr(&args[0],env,sigs,n)?;
        if t!=Ty::I64 && !(t==Ty::Dyn&&matches!(&args[0],Expr::Var(_))) {return Err(format!("line {}: FRead handle requires integer or integer Dyn variable",n));}
        apply_moves(&args[0],env,sigs,false);
        let vn=if let Expr::ByRef(v)=&args[1] {v} else {return Err(format!("line {}: FRead buffer must be @owned_local_string",n));};
        type_expr(&Expr::Var(vn.clone()),env,sigs,n)?;
        let v=env.iter().rev().find(|v|v.name==*vn).expect("checked");
        if v.ty!=Ty::StrOwn || v.byref || v.ro || module_static::is_module_binding(vn) {return Err(format!("line {}: FRead buffer must be @owned_local_string, not static/byref/borrowed",n));}
        if expr_mentions(&args[0],vn) {return Err(format!("line {}: FRead cannot alias its buffer in the handle expression",n));}
        if !matches!(&args[2],Expr::Int(v) if v.parse::<u64>().map_or(false,|v|v<=1048576)) {return Err(format!("line {}: FRead count must be a literal in 0..1048576",n));}
        return Ok(Ty::I64);
    }
    if id==INTERNAL_SETTERMCP || is_builtin(id,"hb_settermcp") && !EXTERNS.with(|v|v.borrow().contains(id)) {
        if !DYN_SEND_LINUX.with(|v|v.get()) {
            return Err(format!("line {}: hb_setTermCP requires native Linux raw output with fixed EN",n));
        }
        if id!=INTERNAL_SETTERMCP {
            return Err(format!("line {}: hb_setTermCP supports only a single literal EN argument; terminal conversion is not supported",n));
        }
        RAW_TERMCP_USE.with(|state| { if state.get().is_none() { state.set(Some(n)); } });
        return Ok(Ty::Dyn);
    }
    if id==INTERNAL_CDPSELECT || is_builtin(id,"hb_cdpselect") && !EXTERNS.with(|v|v.borrow().contains(id)) {
        if !DYN_SEND_LINUX.with(|v|v.get()) {
            return Err(format!("line {}: hb_cdpSelect requires the native Linux fixed-EN profile",n));
        }
        if id!=INTERNAL_CDPSELECT {
            return Err(format!("line {}: hb_cdpSelect supports only a single literal EN argument; a getter and codepage changes are not supported",n));
        }
        LITERAL_CDPSELECT_USED.with(|state| state.set(true));
        record_literal_gt_use(n, "hb_cdpSelect requires the native Linux fixed-EN profile");
        return Ok(Ty::Str);
    }
    if id==INTERNAL_GTINFO || is_builtin(id,"hb_gtinfo") && !EXTERNS.with(|v|v.borrow().contains(id)) {
        if !DYN_SEND_LINUX.with(|v|v.get()) {
            return Err(format!("line {}: hb_gtInfo literal GT calls require ordinary Linux",n));
        }
        if id!=INTERNAL_GTINFO {
            return Err(format!("line {}: hb_gtInfo supports only literal DESKTOPROWS/DESKTOPCOLS queries and CODEPAGE(255), FONTWIDTH(6), FONTSIZE(12) setters",n));
        }
        record_literal_gt_use(n, "hb_gtInfo literal GT calls require ordinary Linux");
        return Ok(Ty::Dyn);
    }
    unreachable!("defaultgtinfo builtin dispatcher guard")
}
