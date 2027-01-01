// expr_ty, extracted from hbc.rs in round 168 (2026-12-10).
// Split of src/hbc.rs, same method as rounds 14-167: the
// code moved verbatim. This is the whole top-level function
// L15633-L15956 (324 lines by brace count) pre-move, the
// type-inference match over the whole Expr, confirmed by
// ~/workspace/hr-gate168/audit168.py (AUDIT168 OK, 67
// checks). No fn-specific header comment moves with it
// (none exists above the fn); the next fn, byref_names_in,
// keeps its own 3-line comment and its place directly
// after, separated by one blank line. This is by far the
// largest whole-fn move so far (previous max: cg_str_builtin,
// 64 lines, round 165) -- the scale is mechanical, not
// structural: 455 call-site qualifications in 67 files.
// NAME SHARING: none. No module named expr_ty exists and
// no same-named fn exists anywhere else, so no `_helper`
// suffix applies (rounds 159/161/166 precedent: the suffix
// is only for a same-named fn elsewhere); the fn keeps its
// name inside src/expr_ty.rs.
// Separability audit (before touching anything): the fn
// starts with two shared_local early exits returning
// Ty::Dyn, then matches on the whole expression: Seq/Set
// recurse, scalar arms return their Ty, Bin computes each
// operand's type ONCE (t770: 26M calls at 12 factors before
// this) and handles `/`-with-NumLocal, date arithmetic,
// NumLocal, Str/StrOwn, and the iif/minmax/mul mixed-type
// helpers; Call arms consult the builtin tables, the enum
// emitters, method_results, timestamp, module_static,
// optional_empty, block_ret and str_builtin_ty. It
// contains 140 `return`, ALL internal to this whole fn
// (every return returns from expr_ty itself -- the
// round-54-161 return hazard applies to moving a FRAGMENT
// of a fn, not to a whole top-level fn; rounds 163/165
// moved whole fns with internal returns), 0 break, 0
// continue. 41 closures (`|v|`x16, `|b|`x9, `|e|`x7,
// `|c|`x4, `|s|`x3, `|m|`x1, `|x|`x1), all single-param,
// capturing only params, pattern bindings and closure
// params -- they move verbatim (round-120 lesson); the
// global free-name check covers closure bodies too, since
// it is computed over the whole body including every
// closure body. Parameter use (signature + body): e 23 /
// env 35 / sigs 35. Free names exactly the 44-name set in
// the `use super` statement below (the fn's own name, the
// Expr::*/Ty::*/BRet::* variants, keywords, the `_`
// wildcard patterns and the `str` primitive are not free
// names, rounds 159/162/163/164 lessons): types and fns
// defined at the top level of hbc.rs, modules declared in
// hbc.rs, fns/consts re-exported via the `pub(crate) use
// builtin_names::{...}` at hbc.rs:176, and thread_local
// statics with precedent `use super` imports in
// already-moved modules (DBF_USED in cg_bin_expr.rs,
// CLASSES in cg_date_math_builtins.rs, DYN_SEND_LOWER in
// cg_dyn_send.rs, INTERNAL_CELL_INC in
// cg_cell_inc_builtins.rs, INTERNAL_MEMVAR_READ in
// cg_memvar_read.rs, BRet in pin_params.rs). The fn gains
// pub(crate): it is called from 66 modules and hbc.rs.
// Call sites, all qualified with the module path (round-160
// lesson (2)): 484 bare calls -- 29 recursive inside the
// fn (stay bare in this module), 455 qualified: 199 in
// hbc.rs + 256 in 66 modules. 64 files import it via
// `use super::{..., expr_ty, ...}` -- those lines stay
// TEXTUALLY identical and now bind the MODULE; 2 files
// call it under `use super::*;` (bin_concat.rs,
// timestamp.rs) -- no import change, calls still
// qualified (round-166 lesson (3)). The 25 comment-only
// occurrences of `expr_ty(` are untouched (code-only
// substitution). No prose update: the four line pointers
// mentioning expr_ty (cg_fread.rs:47, cg_asc_dyn.rs:16,
// cg_is_output_call.rs:99/:123) are all stale, verified by
// reading the current lines in audit168.py. `mod expr_ty;`
// sits at hbc.rs L148, right after `mod cg_array_value;`.
// Coverage note: probes in ~/workspace/hr-gate168/probes/,
// verified on the before binary (probe168.py, 0 failures):
// one probe per type family (i64 / f64 / str / dyn / bool /
// date / hash / iif / block / numdiv) with exact stdout in
// both modes and measured .s markers, plus the 4 round-167
// probes as controls. The fn emits no labels and no asm at
// all, so coverage is the probes + the assembler gate (540
// programs) + the full manifests in both modes.
use super::{block_ret, class_find, data_lookup, data_obj_get, dbf_result, dyn_live_cg, dynplus_marked, expr_shape, hash_case_logical_profile, hkeys_result_ty, iif_mixed, is_bitindex, is_bitop, is_builtin, is_output_call, method_lookup, method_results, minmax_mixed_tys, module_static, mul_mixed_tys, optional_empty, refeval_root, shared_local, str_builtin_ty, timestamp, virtual_lookup, CLASSES, CUR_METHOD_CLASS, DBF_USED, DYN_SEND_LOWER, ENUM_END_EMIT, ENUM_INDEX_EMIT, ENUM_KEY_EMIT, ENUM_OBJ_EMIT, ENUM_VALUE_EMIT, EXTERNS, INTERNAL_CELL_INC, INTERNAL_CDPSELECT, INTERNAL_GTINFO, INTERNAL_MEMVAR_READ, INTERNAL_SETTERMCP, INTERNAL_STR_ARRAY, BRet, CgLocal, Expr, Sig, Ty};

pub(crate) fn expr_ty(e: &Expr, env: &[CgLocal], sigs: &[Sig]) -> Ty {
    if shared_local::active() && (shared_local::literal(e)||shared_local::constructor(e).is_some()) {return Ty::Dyn;}
    if shared_local::optional(e).is_some() {return Ty::Dyn;}
    match e {
        Expr::Seq(es) => expr_ty(es.last().expect("nonempty"), env, sigs),
        Expr::Set(_, r) => expr_ty(r, env, sigs),
        Expr::Float(..) | Expr::FloatV(..) => Ty::F64,
        Expr::Int(_) | Expr::Inc(..) | Expr::IdxCompound(..) => Ty::I64,
        Expr::RefEval(_) => Ty::Dyn, // unreachable: `(@x)` sends type at the Send arm (S7)
        Expr::Bin(op, a, b) => {
            // Compute each operand's type ONCE: the previous arm called
            // expr_ty repeatedly per node, which is exponential on long
            // left-associative chains (t770: 26M calls at 12 factors).
            let ta = expr_ty(a, env, sigs);
            let tb = expr_ty(b, env, sigs);
            if *op=='/' && (ta==Ty::NumLocal || tb==Ty::NumLocal) {return Ty::F64;}

            // Mirror of type_expr: date arithmetic.
            if matches!(ta, Ty::Date) || matches!(tb, Ty::Date) {
                if *op=='-' && ta==Ty::Date && tb==Ty::Date { return Ty::I64; }
                if matches!(*op, '+' | '-') { return Ty::Date; }
                return Ty::I64;
            }

            if (ta==Ty::NumLocal || tb==Ty::NumLocal) && *op!='/' && ta!=Ty::F64 && tb!=Ty::F64 { return Ty::NumLocal; }

            if matches!(ta, Ty::Str | Ty::StrOwn) || matches!(tb, Ty::Str | Ty::StrOwn) {
                Ty::StrOwn
            } else if ((matches!(*op, '+' | '-' | '*') && ta == Ty::Dyn && tb == Ty::Dyn) || mul_mixed_tys(*op, ta, tb)) && !DBF_USED.with(|v| v.get()) && dynplus_marked(e) {
                // Mirror of type_expr: Dyn+Dyn runtime dispatch, Dyn cell.
                Ty::Dyn
            } else if matches!(*op, '+' | '-' | '*' | '/' | '%' | '^')
                && (ta == Ty::Dyn || tb == Ty::Dyn)
                && matches!(ta, Ty::I64 | Ty::F64 | Ty::Dyn)
                && matches!(tb, Ty::I64 | Ty::F64 | Ty::Dyn)
                && DBF_USED.with(|v| v.get()) {
                // Mirror of type_expr: D3/D5 DBF decimal arithmetic via
                // the runtime cell helper; the static result is a Dyn cell.
                Ty::Dyn
            } else if *op == '%' {
                // Mirror of type_expr: runtime modulus is always F64.
                Ty::F64
            } else if *op == '^' {
                // Mirror of type_expr: runtime power is always F64.
                Ty::F64
            } else if *op == '/' && ta == Ty::I64 && tb == Ty::I64 {
                // Mirror of type_expr: runtime int/int division is F64.
                Ty::F64
            } else if *op == '/' && (ta == Ty::Dyn || tb == Ty::Dyn) {
                // Mirror of type_expr: Dyn division unpacks each operand
                // by kind at runtime and is always F64 (D-I2). The DBF
                // route above keeps its own Dyn cell arithmetic.
                Ty::F64
            } else if ta == Ty::F64 || tb == Ty::F64 {
                // Mirror of type_expr: float arithmetic is F64.
                Ty::F64
            } else {
                Ty::I64
            }
        }
        Expr::Nil => Ty::Dyn,
        Expr::SelfObj => match CUR_METHOD_CLASS.with(|c| c.get()) {
            ci if ci >= 0 => Ty::Obj(ci as u32),
            _ => Ty::Dyn,
        },
        Expr::SelfGet(name) => {
            let ci = CUR_METHOD_CLASS.with(|c| c.get());
            if ci >= 0 {
                if let Some((Some(g), _)) = virtual_lookup(ci as u32, &name.to_lowercase()) {
                    if let Some((_, fname)) = method_lookup(ci as u32, &g) {
                        if let Some(s) = sigs.iter().find(|s| s.name == fname) {
                            if let Some(r) = s.ret { return r; }
                        }
                    }
                }
                if let Some(cj) = data_obj_get(ci as u32, &name.to_lowercase()) { return Ty::Obj(cj); }
            }
            Ty::Dyn // DATA casilla
        }
        Expr::Call(id, _) if id == "@dynchain_d" => Ty::I64,
        Expr::Call(id, a) if id == "@dynchain" => expr_ty(&a[2], env, sigs),
        Expr::Send(recv, name, _) if name.starts_with("&dyn#") => {
            match expr_ty(recv, env, sigs) {
                Ty::Obj(ci) => match DYN_SEND_LOWER.with(|m| m.borrow().get(&(name.clone(), ci)).cloned()) { Some(l) => expr_ty(&l, env, sigs), None => Ty::Dyn },
                _ => Ty::Dyn,
            }
        }
        Expr::Send(recv, name, _) => {
            if refeval_root(recv).is_some() { return Ty::Dyn; }
            if (name.eq_ignore_ascii_case("__enumisfirst")||name.eq_ignore_ascii_case("__enumislast")) && matches!(recv.as_ref(),Expr::Var(id) if ENUM_END_EMIT.with(|v|v.borrow().iter().any(|(n,_,_,_)|n==id))) && matches!(expr_ty(recv,env,sigs),Ty::Dyn|Ty::Str) {return Ty::Bool;}
            if name.eq_ignore_ascii_case("__enumkey") && matches!(recv.as_ref(),Expr::Var(id) if ENUM_KEY_EMIT.with(|v|v.borrow().iter().rev().find(|(n,_,_,_)|n==id).map_or(false,|(_,_,_,hash)|*hash))) && expr_ty(recv,env,sigs)==Ty::Dyn {return Ty::StrOwn;}
            if name.eq_ignore_ascii_case("__enumindex") && matches!(recv.as_ref(),Expr::Var(id) if ENUM_INDEX_EMIT.with(|v|v.borrow().iter().any(|(n,_)|n==id))) && matches!(expr_ty(recv,env,sigs),Ty::Dyn|Ty::Str) {return Ty::I64;}
            if (name.eq_ignore_ascii_case("__enumvalue") || name == "@fe_assign") && matches!(recv.as_ref(),Expr::Var(id) if ENUM_VALUE_EMIT.with(|v|v.borrow().iter().any(|(n,_,_,_)|n==id))) && matches!(expr_ty(recv,env,sigs),Ty::Dyn) {return Ty::Dyn;}
            // Object FOR EACH (S12a; own probe fe5): __enumindex reads
            // the hidden 0-based counter, __enumvalue() is the current
            // value (the loop variable itself).
            if name.eq_ignore_ascii_case("__enumindex") && matches!(recv.as_ref(),Expr::Var(id) if ENUM_OBJ_EMIT.with(|v|v.borrow().iter().any(|(n,_,_,_,_,_,_)|n==id))) && expr_ty(recv,env,sigs)==Ty::Dyn {return Ty::I64;}
            if (name.eq_ignore_ascii_case("__enumisfirst")||name.eq_ignore_ascii_case("__enumislast")) && matches!(recv.as_ref(),Expr::Var(id) if ENUM_OBJ_EMIT.with(|v|v.borrow().iter().any(|(n,_,_,_,_,_,_)|n==id))) && expr_ty(recv,env,sigs)==Ty::Dyn {return Ty::Bool;}
            if name.eq_ignore_ascii_case("__enumbase") && matches!(recv.as_ref(),Expr::Var(id) if ENUM_OBJ_EMIT.with(|v|v.borrow().iter().any(|(n,_,_,_,_,_,_)|n==id))) && expr_ty(recv,env,sigs)==Ty::Dyn {return Ty::Dyn;}
            if name.eq_ignore_ascii_case("__enumbase") && matches!(recv.as_ref(),Expr::Var(id) if ENUM_VALUE_EMIT.with(|v|v.borrow().iter().any(|(n,_,_,_)|n==id))) && expr_ty(recv,env,sigs)==Ty::Dyn {return Ty::Dyn;}
            if name.eq_ignore_ascii_case("__enumvalue") && matches!(recv.as_ref(),Expr::Var(id) if ENUM_OBJ_EMIT.with(|v|v.borrow().iter().any(|(n,_,_,_,_,_,_)|n==id))) && expr_ty(recv,env,sigs)==Ty::Dyn {return Ty::Dyn;}

            if method_results::send(e) && dyn_live_cg::dyn_live_cg(e, env){return Ty::Dyn;}
            if let Ty::Obj(ci) = expr_ty(recv, env, sigs) {
                let lname = name.to_lowercase();
                if let Some((_, fname)) = method_lookup(ci, &lname) {
                    // Constructor: the value is the receiver's instance.
                    if CLASSES.with(|c| c.borrow()[ci as usize].ctor.clone()) .as_deref() == Some(fname.as_str()) {
                        return Ty::Obj(ci);
                    }
                    if let Some(s) = sigs.iter().find(|s| s.name == fname) {
                        if let Some(r) = s.ret { return r; }
                    }
                }
            }
            if let Ty::Obj(ci) = expr_ty(recv, env, sigs) {
                if let Some((Some(g), _)) = virtual_lookup(ci, &name.to_lowercase()) {
                    if let Some((_, fname)) = method_lookup(ci, &g) {
                        if let Some(s) = sigs.iter().find(|s| s.name == fname) {
                            if let Some(r) = s.ret { return r; }
                        }
                    }
                }
            }
            if name.eq_ignore_ascii_case("classname") {
                if let Ty::Obj(ci) = expr_ty(recv, env, sigs) {
                    if data_lookup(ci, "classname").is_none() { return Ty::StrOwn; }
                }
            }
            if let Ty::Obj(ci) = expr_ty(recv, env, sigs) {
                if let Some(cj) = data_obj_get(ci, &name.to_lowercase()) { return Ty::Obj(cj); }
            }
            Ty::Dyn // DATA casilla
        }
        Expr::Str(_) => Ty::Str,
        Expr::Var(id) => match env.iter().find(|v| v.name == *id).expect("checked").ty {
            // A by-reference parameter reads as its pointee type (hk216).
            Ty::RefI64 => if module_static::current(id) == Some(Ty::Bool) {Ty::Bool}else{Ty::I64},
            Ty::RefDyn => Ty::Dyn,
            Ty::RefStrOwn => Ty::StrOwn,
            t => t,
        },
        Expr::ByRef(id) => match env.iter().find(|v| v.name == *id).expect("checked").ty {
            Ty::RefI64 => if module_static::current(id) == Some(Ty::Bool) {Ty::Bool}else{Ty::I64},
            Ty::RefDyn => Ty::Dyn,
            Ty::RefStrOwn => Ty::StrOwn,
            t => t,
        },
        Expr::Call(id, args) => {
            if id==INTERNAL_CELL_INC{return Ty::I64;}
            if let Some(ty)=dbf_result(id){return ty;}

            if is_builtin(id, "afill") {return Ty::DArr;}
            if id == INTERNAL_STR_ARRAY && args.len() == 1 { return Ty::DArrS; }
            if is_builtin(id, "array") { return match args.len() { 1 => Ty::DArr, 2 => Ty::DArr2, 3 => Ty::DArr3, _ => Ty::DArr4 }; }
            if is_builtin(id, "hb_hkeys") { return hkeys_result_ty(); }
            if is_builtin(id, "hb_hhaskey") { return Ty::Bool; }
            if is_builtin(id, "hb_hpos") { return Ty::I64; }
            if is_builtin(id, "hb_hscan") { return Ty::I64; }
            if is_builtin(id, "hb_hkeyat") { return Ty::StrOwn; }
            if is_builtin(id, "hb_hvalueat") { return Ty::Dyn; }
            if is_builtin(id, "hb_hcasematch") { return if hash_case_logical_profile() {Ty::Bool}else{Ty::I64}; }
            if is_builtin(id,"__defaultnil") || is_builtin(id,"hb_default") {return Ty::Dyn;}
            if is_builtin(id,"hb_defaultvalue") {return Ty::Dyn;}
            if is_builtin(id, "hb_hget") { return Ty::Dyn; }
            if is_builtin(id, "hb_hgetdef") { return Ty::Dyn; }
            if is_builtin(id, "hb_hsetdef") { return Ty::Dyn; }
            if is_builtin(id, "hb_hvalues") { return Ty::DArr; }
            if is_builtin(id, "hb_hclone") { return Ty::Hash; }
            if is_bitindex(id) { return if is_builtin(id,"hb_bittest") {Ty::Bool} else {Ty::I64}; }
            if is_bitop(id) { return Ty::I64; }
            if is_builtin(id, "min") || is_builtin(id, "max") {
                let ta = expr_ty(&args[0], env, sigs);
                if args.len() == 2 {
                    let tb=expr_ty(&args[1],env,sigs);
                    if ta==Ty::Dyn || tb==Ty::Dyn || minmax_mixed_tys(ta,tb) { return Ty::Dyn; }
                }
                return ta;
            }
            if is_builtin(id, "empty") || is_builtin(id, "hb_isnumeric") || is_builtin(id, "hb_isarray") || is_builtin(id, "hb_isstring") { return Ty::Bool; }
            if is_output_call(id) { return Ty::Dyn; }
            if is_builtin(id, "hb_pvalue") { return Ty::Dyn; }
            if is_builtin(id,"pcount") {return Ty::I64;}
            if is_builtin(id, "eval") { return match expr_ty(&args[0], env, sigs) { Ty::Block(_, BRet::Nil) => Ty::Dyn, Ty::Block(_, BRet::Bool) => Ty::Bool, Ty::Block(_, BRet::StrOwn) => Ty::StrOwn, _ => Ty::I64 }; }
            if super::builtin_names::is_posix_getpid(id) || is_builtin(id, "asc") || is_builtin(id, "len") || is_builtin(id, "hb_memcheck") || is_builtin(id, "procline") { return Ty::I64; }
            if is_builtin(id,"date") || is_builtin(id,"ctod") { return Ty::Date; }
            if super::builtin_names::is_ft_setdate(id) || super::builtin_names::is_ft_settime(id) { return Ty::Bool; }
            if is_builtin(id,"errorlevel") {return Ty::I64;}
            if is_builtin(id,"hb_milliseconds") {return Ty::I64;}
            if is_builtin(id,"hb_dirbase") {return Ty::StrOwn;}
            if is_builtin(id,"hb_diskspace") {return Ty::F64;}
            if is_builtin(id, "seconds") { return Ty::F64; }
            if is_builtin(id, "time") { return Ty::StrOwn; }
            if is_builtin(id, "descend") {
                return match expr_ty(&args[0],env,sigs) {
                    Ty::Str | Ty::StrOwn => Ty::StrOwn,
                    Ty::Date => Ty::I64,
                    Ty::Bool => Ty::Bool,
                    _ => Ty::F64,
                };
            }
            if is_builtin(id, "hb_atokens") { return Ty::DArrS; }
            if is_builtin(id, "hb_jsonencode") { return Ty::StrOwn; }
            if is_builtin(id, "hb_jsondecode") { return Ty::Dyn; }
            if super::builtin_names::is_nwuid_fallback(id) || is_builtin(id, "valtype") || is_builtin(id, "hb_eol") || is_builtin(id, "procname") { return Ty::Str; } // hk88-hk92
            if ["ltrim", "rtrim", "alltrim", "trim"].iter().any(|b| is_builtin(id,b)) { return Ty::StrOwn; }
            if is_builtin(id,"substr") { return Ty::StrOwn; }
            if is_builtin(id,"space") { return Ty::StrOwn; }
            if is_builtin(id,"strtran") { return Ty::StrOwn; }
            // ERP string batch (issue #1): mirror the checker's types.
            if ["upper", "lower"].iter().any(|b| is_builtin(id,b)) { return Ty::StrOwn; }
            if ["left", "right"].iter().any(|b| is_builtin(id,b)) { return Ty::StrOwn; }
            if is_builtin(id,"strdiff") { return Ty::I64; }
            if is_builtin(id,"atrepl") { return Ty::StrOwn; }
            if is_builtin(id,"numtoken") { return Ty::I64; }
            if is_builtin(id, "at") || is_builtin(id,"hb_at") || super::builtin_names::is_hb_rat(id) { return Ty::I64; }
            if id=="&" || id==INTERNAL_MEMVAR_READ { return Ty::Dyn; }
            if id=="__mvexist" || id=="__mvput" { return Ty::Bool; }
            if ["padc","rat","stuff","isdigit","isalpha","isupper","islower","strzero"].iter().any(|b|is_builtin(id,b)) { return str_builtin_ty::str_builtin_ty(id); }
            if is_builtin(id, "padl") { return Ty::StrOwn; }
            if is_builtin(id, "val") { return Ty::F64; }
            if let Some(t)=timestamp::result(id){return t;}
            if is_builtin(id, "dtos") { return Ty::StrOwn; }
            if is_builtin(id, "stod") || is_builtin(id,"hb_stod") { return Ty::Date; }
            if super::builtin_names::is_workdays(id) { return Ty::Dyn; }
            if is_builtin(id, "year") { return Ty::I64; }
            if ["day","month","dow"].iter().any(|b|is_builtin(id,b)) { return Ty::I64; }
            if ["cdow","cmonth","dtoc"].iter().any(|b|is_builtin(id,b)) { return Ty::StrOwn; }
            if is_builtin(id, "ascan") { return Ty::I64; }
            if is_builtin(id, "aclone") {
                if shared_local::active()&&(shared_local::literal(&args[0])||matches!(&args[0],Expr::Var(v)|Expr::Index(v,_)|Expr::Index2(v,..)|Expr::Index3(v,..)|Expr::Index4(v,..)if shared_local::current(v))){return Ty::Dyn;}
                return match expr_ty(&args[0],env,sigs) { Ty::DArrS => Ty::DArrS, _ => Ty::DArr };
            }
            if is_builtin(id, "atail") || is_builtin(id, "asort") { return Ty::Dyn; }
            if is_builtin(id, "int") { return Ty::I64; }
            if ["sqrt","exp","log","mod"].iter().any(|b|is_builtin(id,b)) { return Ty::F64; }
            if is_builtin(id, "abs") {
                // Type-preserving: i64/f64/NumLocal per the operand.
                let t = expr_ty(&args[0], env, sigs);
                return t;
            }
            if ["hb_flink","hb_flinksym","hb_flinkread","hb_memowrit","hb_dircreate","ferror"].iter().any(|b|is_builtin(id,b)) {return if is_builtin(id,"hb_flinkread"){Ty::StrOwn}else if is_builtin(id,"hb_memowrit"){Ty::Bool}else{Ty::I64};}
            if is_builtin(id,"transform") {return Ty::StrOwn;}
            if is_builtin(id,"hb_sha1") || is_builtin(id,"hb_hmac_sha1") {return Ty::StrOwn;}
            if id=="hrbase_wait" {return Ty::I64;}
            if id=="hbc_set_decimals" {return Ty::I64;}
            if id=="hbc_main_arg" {return Ty::Dyn;}
            if id=="hbc_blocknil" {return expr_ty(&args[0],env,sigs);}
            if id=="hbc_set_datefmt" || id=="hbc_set_century" || id=="hbc_set_epoch" || id=="hbc_quit" {return Ty::I64;}
            if is_builtin(id,"__setcentury") {return Ty::Bool;}
            if id=="hbc_set_fixed" {return Ty::Bool;}
            if id=="hbc_set_deleted" || is_builtin(id,"set") && matches!(args.first(),Some(Expr::Int(v))if v=="11") {return Ty::Bool;}
            if is_builtin(id,"set") {return if expr_shape::set_date_mask_call(args){Ty::StrOwn}else if matches!(args.first(),Some(Expr::Int(v))if v=="2"){Ty::Bool}else{Ty::I64};}
            if is_builtin(id,"altd")||is_builtin(id,"ctinit")||is_builtin(id,"ctexit") {return Ty::I64;}
            if is_builtin(id,"setcursor") || is_builtin(id,"dirmake") || is_builtin(id,"inkey") {return Ty::I64;}
            if is_builtin(id,"hb_bsubstr")||is_builtin(id,"hb_bleft")||is_builtin(id,"hb_bright") {return Ty::StrOwn;}
            if is_builtin(id,"wordrem")||is_builtin(id,"wordonly")||is_builtin(id,"wordone")||is_builtin(id,"charrepl") {return Ty::StrOwn;}
            if is_builtin(id,"charodd")||is_builtin(id,"chareven")||is_builtin(id,"charmix")||is_builtin(id,"charshl")||is_builtin(id,"charshr")||is_builtin(id,"charrll")||is_builtin(id,"charrlr") {return Ty::StrOwn;}
            if is_builtin(id,"charswap")||is_builtin(id,"charrem")||is_builtin(id,"charone")||is_builtin(id,"charonly")||is_builtin(id,"charmirr")||is_builtin(id,"wordswap") {return Ty::StrOwn;}
            if is_builtin(id,"ascpos")||is_builtin(id,"valpos") {return Ty::I64;}
            if is_builtin(id,"charadd")||is_builtin(id,"charand")||is_builtin(id,"charor")||is_builtin(id,"charxor")||is_builtin(id,"charsub") {return Ty::StrOwn;}
            if is_builtin(id,"hb_bat")||is_builtin(id,"hb_brat")||is_builtin(id,"hb_blen") {return Ty::I64;}
            if is_builtin(id,"hb_fileexists")||is_builtin(id,"hb_direxists")||is_builtin(id,"hb_strisutf8") {return Ty::Bool;}
            if is_builtin(id,"file") {return Ty::Bool;}
            if id=="hrfile_setdefault"||id=="hrfile_setpath" {return Ty::Dyn;}
            if id==INTERNAL_CDPSELECT {return Ty::Str;}
            if id==INTERNAL_GTINFO || id==INTERNAL_SETTERMCP || is_builtin(id,"dispbox") {return Ty::Dyn;}
            if is_builtin(id,"hb_memoread") {return Ty::StrOwn;}
            if is_builtin(id,"freadstr") {return Ty::StrOwn;}
            if is_builtin(id,"fcommit") {return Ty::Dyn;}
            if is_builtin(id,"ferase") || is_builtin(id,"frename") || is_builtin(id,"dirremove") || is_builtin(id,"dirchange") || is_builtin(id,"fseek") {return Ty::I64;}
            if ["fclose","hb_flock","hb_funlock"].iter().any(|b|is_builtin(id,b)) {return Ty::Bool;}
            if ["fread","fcreate","fopen","fwrite"].iter().any(|b|is_builtin(id,b)) {return Ty::I64;}
            if is_builtin(id,"hb_hextonum") {return Ty::I64;}
            if is_builtin(id,"hb_strformat") || is_builtin(id,"hb_base64decode") {return Ty::StrOwn;}
            if is_builtin(id,"hb_fnamesplit") { return Ty::Dyn; } // NIL
            if is_builtin(id,"asciisum") { return Ty::I64; }
            if is_builtin(id,"hb_osfilemask") || is_builtin(id,"hb_osdriveseparator") || is_builtin(id,"hb_base64encode") || is_builtin(id,"charnot") || is_builtin(id,"charlist") || is_builtin(id,"hb_asciiupper") || is_builtin(id,"hb_asciilower") || is_builtin(id,"hb_strtohex") || is_builtin(id,"hb_numtohex") || is_builtin(id,"hb_dirsepadd") || is_builtin(id,"hb_dirsepdel") || is_builtin(id,"hb_dirseptoos") || is_builtin(id,"hb_hextostr") || is_builtin(id,"hb_fnameext") || is_builtin(id,"hb_fnameextset") || is_builtin(id,"hb_fnameextsetdef") || is_builtin(id,"hb_fnamenameext") || is_builtin(id,"hb_fnamename") || is_builtin(id,"hb_fnamedir") || is_builtin(id,"getenv") || is_builtin(id,"hb_libname") || is_builtin(id,"hb_ps") || is_builtin(id, "os") || is_builtin(id, "curdir") || is_builtin(id, "chr") || is_builtin(id, "str") || is_builtin(id, "hb_ntos") || is_builtin(id, "hb_cstr") || is_builtin(id, "padr") || is_builtin(id, "replicate") { return Ty::StrOwn; }
            if is_builtin(id, "round") { return Ty::F64; } // hk384-hk386
            if is_builtin(id, "iif") {
                if optional_empty::active(e,env).is_some(){return Ty::AView;}
                // Branch unification mirrors the checker (oracle hk321).
                let ta = expr_ty(&args[1], env, sigs);
                let tb = expr_ty(&args[2], env, sigs);
                if iif_mixed::iif_mixed(&args[1], &args[2], ta, tb) { return Ty::Dyn; }
                return if ta == Ty::F64 || tb == Ty::F64 { Ty::F64 }
                    else if matches!(ta, Ty::StrOwn) || matches!(tb, Ty::StrOwn) { Ty::StrOwn } else { ta };
            }
            if let Some(ci) = class_find(id) {
                return Ty::Obj(ci); // instantiation `TClass()`
            }
            if is_builtin(id, "hb_threadstart") || is_builtin(id, "hb_threadself") || is_builtin(id, "hb_threadwaitforall") { return Ty::Dyn; }
            if is_builtin(id, "hb_threadjoin") || is_builtin(id, "hb_threaddetach") || is_builtin(id, "hb_threadismain") { return Ty::Bool; }
            if is_builtin(id, "hb_threadwait") || is_builtin(id, "hb_threadid") { return Ty::I64; }
            if is_builtin(id, "hb_mutexcreate") || is_builtin(id, "hb_mutexnotify") || is_builtin(id, "hb_mutexnotifyall") { return Ty::Dyn; }
            if is_builtin(id, "hb_mutexlock") || is_builtin(id, "hb_mutexunlock") || is_builtin(id, "hb_mutexsubscribe") || is_builtin(id, "hb_mutexsubscribenow") || is_builtin(id, "hb_mutexqueueinfo") || is_builtin(id, "hb_threadonce") { return Ty::Bool; }
            if is_builtin(id, "hb_mutexeval") { return Ty::I64; }
            if is_builtin(id,"tone") {return Ty::Dyn;}
                        if is_builtin(id, "hb_idlesleep") || super::builtin_names::is_ft_sleep(id) { return Ty::Dyn; }
            match sigs.iter().find(|v| v.name == *id) {
                Some(s) => s.ret.expect("checked"),
                // Extend-System C boundary: every EXTERNAL returns a Dyn
                // casilla (docs/EXTEND-BRIDGE.md).
                None if EXTERNS.with(|c| c.borrow().contains(id)) => Ty::Dyn,
                None => panic!("checked"),
            }
        }
        Expr::Log(_) | Expr::LNot(_) | Expr::LAnd(_, _) | Expr::LOr(_, _) | Expr::Cmp(..) => Ty::Bool,
        Expr::ArrLit(es) => {
            if es.iter().any(|e| matches!(e, Expr::ArrLit(inner) if inner.iter().any(|x| matches!(x, Expr::ArrLit(_) | Expr::DArrNew)))) { Ty::DArr3 }
            else if es.iter().any(|e| matches!(e, Expr::ArrLit(_) | Expr::DArrNew)) { Ty::DArr2 }
            else if es.iter().all(|e| matches!(e, Expr::Int(_) | Expr::Log(_))) && es.iter().any(|e| matches!(e, Expr::Log(_))) { Ty::DArr }
            else if !es.is_empty() && (es.iter().all(|e| matches!(e, Expr::Str(_))) || super::cg_value_all_strings::measured_repetitions(es)) { Ty::DArrS }
            else if !es.is_empty() && es.iter().all(|e| matches!(e, Expr::Int(_) | Expr::Str(_) | Expr::Nil | Expr::Log(_))) && es.iter().any(|e| matches!(e, Expr::Str(_) | Expr::Nil)) { Ty::DArrDyn }
            else { Ty::Arr(es.len()) }
        }
        Expr::Index(id, _) => match env.iter().find(|v| v.name == *id).map(|v| v.ty) {
            Some(Ty::Arr(_)) => Ty::I64,
            Some(Ty::DArrS) => Ty::StrOwn,
            Some(Ty::DArrObj(ci)) => Ty::Obj(ci),
            _ => Ty::Dyn,
        },
        Expr::Index2(_, _, _) => Ty::Dyn,
        Expr::Index3(_, _, _, _) => Ty::Dyn,
        Expr::Index4(_, _, _, _, _) => Ty::Dyn,
        Expr::BlockLit(id, ps, body) => Ty::Block(ps.len(), block_ret::block_body_kind(*id, body, sigs, is_output_call)),
        Expr::DArrNew => Ty::DArrU,
        Expr::HashLit(_) => Ty::Hash,
        Expr::FuncRef(_) => Ty::Dyn,
    }
}
