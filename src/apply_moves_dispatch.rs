// apply_moves_dispatch, extracted from hbc.rs
// in round 262 (2026-12-12). Split of src/hbc.rs, same
// method as rounds 14-261: the code moved verbatim,
// modulo a uniform four-space dedent (the span was
// the whole body of apply_moves, one level shallower
// here). One blank line is exempt from the dedent
// and moves byte-exact as it is. No line ends with
// a backslash, so no multiline-string continuation
// can be touched, and no line has an odd quote count.
// The inverse check in move262.py re-indents and
// compares 0 lines different, before writing hbc.rs.
// Re-measured after round 261: apply_moves is 374
// lines: a single match on the expression, with
// Seq/ByRef/FuncRef/Var/Bin/Cmp arms, the long
// Call arm (an ordered guard chain of builtin
// families deciding borrow vs move per argument,
// then the sig/extern/class tail computing the
// per-parameter move flag), and ArrLit/Index/
// IdxCompound/Index2-4/BlockLit arms. cg_func
// (357 lines, two call sites) was studied as the
// alternative whole-body candidate and left for a
// later round: apply_moves goes first because its
// guard chain is the same ordered-dispatch shape
// as type_expr (round 261) and its wrapper keeps
// the far larger caller surface untouched.
// DESIGN (whole body as one helper): splitting
// the Call guard chain would scatter one ordered
// borrow/move decision across two files; the
// whole body is 372 lines and its inputs and
// output are already exactly the caller's: e, env,
// sigs, moving in, () out, with the moved flags
// written through env. The caller keeps the fn
// signature every existing caller uses (12 call
// sites in check_stmts, 112 call lines in the
// extracted modules resolving super::apply_moves,
// and the 109 recursive calls inside the span
// itself) and one line:
//   apply_moves_dispatch::apply_moves_dispatch(e,
//       env, sigs, moving)
// EQUIVALENCE: every guard, arm and recursive
// apply_moves call runs in the original order
// exactly once; the recursive calls still resolve
// to the hbc.rs wrapper, which delegates here, so
// the recursion shape is unchanged. The 107 return
// statements are unchanged; no break or continue.
// Side effects (moved-flag writes through env,
// thread-local EXTERNS read in the tail, builtin
// name checks reading USER_FUNC_NAMES) run exactly
// once, inside the helper, as before: nothing is
// evaluated in the caller beyond passing the same
// references. Match/arm and guard order untouched.
// FREE NAMES: types Expr, Local, Sig, Ty,
// ValtypeScalarCopy; fns
// apply_moves, class_find, dbf_result, is_bitindex,
// is_bitop, is_builtin, is_output_call,
// valtype_scalar_copy; module timestamp; constants
// INTERNAL_CDPSELECT, INTERNAL_CELL_INC,
// INTERNAL_GTINFO, INTERNAL_MEMVAR_READ,
// INTERNAL_SETTERMCP; thread-local EXTERNS. All
// resolve via super::. Closures in the span capture
// only locals of the span itself (id, env) by
// reference, as before. NAME SHARING: module and
// fn share the name, so the caller qualifies to
// the module path (round-200 precedent).

use super::{
    apply_moves, class_find, dbf_result, is_bitindex,
    is_bitop, is_builtin, is_output_call, timestamp,
    valtype_scalar_copy, gui_method_string_value, Expr, Local, Sig, Ty,
    ValtypeScalarCopy, EXTERNS,
    INTERNAL_CDPSELECT, INTERNAL_CELL_INC,
    INTERNAL_GTINFO, INTERNAL_MEMVAR_READ,
    INTERNAL_SETTERMCP,
};

pub(crate) fn apply_moves_dispatch(e: &Expr, env: &mut [Local], sigs: &[Sig], moving: bool) {
match e {
    Expr::Seq(es) => { for e in es { apply_moves(e, env, sigs, false); } }
    Expr::ByRef(_) => {} // `@x` borrows the slot for the call; the owner keeps it (hk216)
    Expr::FuncRef(_) => {} // `@f()` references no variable; hb_threadStart borrows its arguments
    Expr::Var(id) => {
        if moving {
            if let Some(v) = env.iter_mut().find(|v| v.name == *id && !v.byref && matches!(v.ty, Ty::Str | Ty::StrOwn | Ty::DArr | Ty::DArrU | Ty::DArr2 | Ty::DArr3 | Ty::DArr4 | Ty::DArrS | Ty::Hash | Ty::DArrDyn)) { v.moved = true; }
        }
    }
    Expr::Bin(_, a, b) => { apply_moves(a, env, sigs, false); apply_moves(b, env, sigs, false); }
    Expr::Cmp(_, a, b) => { apply_moves(a, env, sigs, false); apply_moves(b, env, sigs, false); }
    Expr::Call(id, args) => {
        if id==INTERNAL_CELL_INC {apply_moves(&args[0],env,sigs,false);return;}
        if dbf_result(id).is_some(){for a in args{apply_moves(a,env,sigs,false);}return;}

        if matches!(id.as_str(), INTERNAL_GTINFO | INTERNAL_CDPSELECT | INTERNAL_SETTERMCP) {return;} // checked literal operands only
        if is_builtin(id,"dispbox") {return;} // validated inert literal expressions
        if super::builtin_names::is_nwuid_fallback(id) || super::builtin_names::is_ft_setdate(id) || super::builtin_names::is_ft_settime(id) {
            for arg in args { apply_moves(arg, env, sigs, false); }
            return;
        }
        if super::builtin_names::is_posix_getpid(id) || is_builtin(id, "hb_memcheck") {
            return;
        }
        if is_builtin(id, "procline") || is_builtin(id, "hb_eol") || is_builtin(id, "procname") { for a in args { apply_moves(a,env,sigs,false); } return; }
        if is_builtin(id,"__defaultnil") || is_builtin(id,"hb_default") {for a in args {apply_moves(a,env,sigs,false);}return;}
        if is_builtin(id,"hb_defaultvalue") {for a in args {apply_moves(a,env,sigs,false);}return;}
        if is_bitindex(id) { apply_moves(&args[0],env,sigs,false); return; }
        if is_bitop(id) { for a in args { apply_moves(a, env, sigs, false); } return; }
        if is_builtin(id, "min") || is_builtin(id, "max") {
            for a in args { apply_moves(a, env, sigs, false); } return;
        }
        if is_builtin(id, "empty") { apply_moves(&args[0], env, sigs, false); return; }
        if is_builtin(id, "len") {
            apply_moves(&args[0], env, sigs, false);
            return;
        }
        if is_builtin(id, "hb_isstring") {
            if let Some(a) = args.first() { apply_moves(a, env, sigs, false); }
            return;
        }
        if is_builtin(id, "hb_isnumeric") || is_builtin(id, "hb_isarray") {
            // ains piece 1b: tag tests borrow their argument.
            apply_moves(&args[0], env, sigs, false);
            return;
        }
        if is_builtin(id, "valtype") {
            let _scalar_copy=ValtypeScalarCopy::enter();
            // ValType borrows its argument (hk88-hk92): nothing moves.
            apply_moves(&args[0], env, sigs, false);
            return;
        }
        if ["ltrim", "rtrim", "alltrim", "trim"].iter().any(|b| is_builtin(id,b)) {
            apply_moves(&args[0],env,sigs,false);
            return;
        }
        if is_builtin(id,"substr") {
            for a in args { apply_moves(a,env,sigs,false); }
            return;
        }
        if is_builtin(id,"hb_base64decode") {for a in args {apply_moves(a,env,sigs,false);}return;}
        if is_builtin(id,"hb_strformat") {
            for a in args {apply_moves(a,env,sigs,false);}return;
        }
        if ["upper", "lower", "left", "right"].iter().any(|b| is_builtin(id,b)) {
            for a in args { apply_moves(a,env,sigs,false); }
            return;
        }
        if is_builtin(id,"strdiff") {for a in args {apply_moves(a,env,sigs,false);}return;}
        if is_builtin(id,"atrepl") {for a in args {apply_moves(a,env,sigs,false);}return;}
        if is_builtin(id,"numtoken") {for a in args {apply_moves(a,env,sigs,false);}return;}
        if is_builtin(id,"hb_at") || super::builtin_names::is_hb_rat(id) {
            for a in args {apply_moves(a,env,sigs,false);}
            return;
        }
        if is_builtin(id,"at") {
            for a in args { apply_moves(a,env,sigs,false); }
            return;
        }
        if id==INTERNAL_MEMVAR_READ {return;}
        if id == super::builtin_names::INTERNAL_MEMVAR_WRITE {
            apply_moves(&args[1], env, sigs, false);
            return;
        }
        if id=="&" || ["padc","rat","stuff","isdigit","isalpha","isupper","islower","strzero"].iter().any(|b|is_builtin(id,b)) {
            for a in args { apply_moves(a,env,sigs,false); }
            return;
        }
        if is_builtin(id,"padl") || is_builtin(id,"val") {
            for a in args { apply_moves(a,env,sigs,false); }
            return;
        }
        if timestamp::family(id){for a in args {apply_moves(a,env,sigs,false);}return;}
        if super::builtin_names::is_workdays(id) || is_builtin(id,"dtos") || is_builtin(id,"stod") || is_builtin(id,"hb_stod") || is_builtin(id,"year") || ["day","month","dow","cdow","cmonth","dtoc"].iter().any(|b|is_builtin(id,b)) {
            for a in args { apply_moves(a,env,sigs,false); }
            return;
        }
        if is_builtin(id,"ascan") {
            apply_moves(&args[0],env,sigs,false);
            apply_moves(&args[1],env,sigs,false);
            return;
        }
        if is_builtin(id,"aclone") || is_builtin(id,"atail") {
            apply_moves(&args[0],env,sigs,false);
            return;
        }
        if is_builtin(id,"asort") {
            for a in args { apply_moves(a,env,sigs,false); }
            return;
        }
        if ["sqrt","exp","log","mod"].iter().any(|b|is_builtin(id,b)) {
            for a in args { apply_moves(a,env,sigs,false); }
            return;
        }
        if is_builtin(id,"int") || is_builtin(id,"abs") {
            apply_moves(&args[0],env,sigs,false);
            return;
        }
        if is_builtin(id,"padr") {
            for a in args { apply_moves(a,env,sigs,false); }
            return;
        }
        if is_builtin(id,"date") { return; }
        if is_builtin(id,"errorlevel") {for a in args {apply_moves(a,env,sigs,false);}return;}
        if is_builtin(id,"hb_milliseconds") { return; }
        if is_builtin(id,"hb_dirbase") {return;}
        if is_builtin(id,"hb_diskspace") {apply_moves(&args[0],env,sigs,false);return;}
        if is_builtin(id,"seconds") { return; }
        if is_builtin(id,"time") { return; }
        if is_builtin(id, "descend") {
            apply_moves(&args[0], env, sigs, false);
            return;
        }
        if is_builtin(id,"hb_atokens") {
            for a in args { apply_moves(a,env,sigs,false); }
            return;
        }
        if is_builtin(id,"hb_jsonencode") {
            apply_moves(&args[0],env,sigs,false);
            return;
        }
        if is_builtin(id,"hb_jsondecode") {
            apply_moves(&args[0],env,sigs,false);
            return;
        }
        if is_builtin(id,"ctod") { apply_moves(&args[0],env,sigs,false); return; }
        if is_builtin(id,"dirmake") {for a in args {apply_moves(a,env,sigs,false);}return;}
        if ["hb_flink","hb_flinksym","hb_flinkread","hb_memowrit","hb_dircreate","ferror"].iter().any(|b|is_builtin(id,b)) {for a in args {apply_moves(a,env,sigs,false);}return;}
        if is_builtin(id,"__setcentury") {return;}
        if is_builtin(id,"set") {return;}
        if is_builtin(id,"setcursor") {for a in args {apply_moves(a,env,sigs,false);}return;}
        if is_builtin(id,"transform") {for a in args {apply_moves(a,env,sigs,false);}return;}
        if is_builtin(id,"hb_sha1") || is_builtin(id,"hb_hmac_sha1") {for a in args {apply_moves(a,env,sigs,false);}return;}
        if id=="hrbase_wait" || id=="hbc_set_fixed" || id=="hbc_set_deleted" {return;}
        if id=="hbc_set_decimals" {return;}
        if id=="hbc_set_datefmt" || id=="hbc_set_century" || id=="hbc_set_epoch" || id=="hbc_quit" || id=="hbc_main_arg" || id=="hbc_blocknil" {return;}
        if is_builtin(id,"altd")||is_builtin(id,"ctinit")||is_builtin(id,"ctexit") {return;}
        if is_builtin(id,"inkey") {return;}
        if is_builtin(id,"file") || id=="hrfile_setdefault" || id=="hrfile_setpath" {
            for a in args {apply_moves(a,env,sigs,false);}return;
        }
        if is_builtin(id,"hb_memoread") {for a in args {apply_moves(a,env,sigs,false);}return;}
        if ["fread","fcreate","fopen","fwrite","fclose","freadstr","hb_flock","hb_funlock","fseek","fcommit","ferase","frename","dirremove","dirchange"].iter().any(|b|is_builtin(id,b)) {
            for a in args { apply_moves(a,env,sigs,false); }
            return;
        }
        if is_builtin(id,"wordrem")||is_builtin(id,"wordonly")||is_builtin(id,"wordone")||is_builtin(id,"charrepl") {for a in args {apply_moves(a,env,sigs,false);}return;}
        if is_builtin(id,"charodd")||is_builtin(id,"chareven")||is_builtin(id,"charmix")||is_builtin(id,"charshl")||is_builtin(id,"charshr")||is_builtin(id,"charrll")||is_builtin(id,"charrlr") {for a in args {apply_moves(a,env,sigs,false);}return;}
        if is_builtin(id,"charswap")||is_builtin(id,"charrem")||is_builtin(id,"charone")||is_builtin(id,"charonly")||is_builtin(id,"charmirr")||is_builtin(id,"wordswap") {for a in args {apply_moves(a,env,sigs,false);}return;}
        if is_builtin(id,"charadd")||is_builtin(id,"charand")||is_builtin(id,"charor")||is_builtin(id,"charxor")||is_builtin(id,"charsub")||is_builtin(id,"ascpos")||is_builtin(id,"valpos") {for a in args {apply_moves(a,env,sigs,false);}return;}
        if is_builtin(id,"hb_bat")||is_builtin(id,"hb_brat")||is_builtin(id,"hb_bsubstr")||is_builtin(id,"hb_bleft")||is_builtin(id,"hb_bright") {for a in args {apply_moves(a,env,sigs,false);}return;}
        if is_builtin(id,"hb_fileexists")||is_builtin(id,"hb_direxists")||is_builtin(id,"hb_strisutf8")||is_builtin(id,"hb_blen") {for a in args {apply_moves(a,env,sigs,false);}return;}
        if is_builtin(id,"hb_fnamesplit") { if !args.is_empty() {apply_moves(&args[0],env,sigs,false);} return; } // `@` outputs are overwritten, never moved
        if is_builtin(id,"asciisum") {for a in args {apply_moves(a,env,sigs,false);}return;}
        if is_builtin(id,"hb_numtohex") {for a in args {apply_moves(a,env,sigs,false);}return;}
        if is_builtin(id,"getenv") || is_builtin(id,"hb_dirsepadd") || is_builtin(id,"hb_dirsepdel") || is_builtin(id,"hb_dirseptoos") || is_builtin(id,"hb_hextostr") || is_builtin(id,"hb_fnameext") || is_builtin(id,"hb_fnameextset") || is_builtin(id,"hb_fnameextsetdef") || is_builtin(id,"hb_fnamenameext") || is_builtin(id,"hb_fnamename") || is_builtin(id,"hb_fnamedir") || is_builtin(id,"hb_strtohex") || is_builtin(id,"charnot") || is_builtin(id,"charlist") || is_builtin(id,"hb_asciiupper") || is_builtin(id,"hb_asciilower") || is_builtin(id,"hb_hextonum") || is_builtin(id,"hb_base64encode") {for a in args {apply_moves(a,env,sigs,false);}return;}
        if is_builtin(id,"hb_libname") {
            // The builtin borrows its results, but nested calls still
            // consume their own arguments under the usual contract.
            for a in args { apply_moves(a,env,sigs,false); }
            return;
        }
        if is_builtin(id,"hb_osfilemask") || is_builtin(id,"hb_osdriveseparator") || is_builtin(id,"hb_ps") || is_builtin(id,"os") || is_builtin(id,"curdir") { return; } // admitted args are inert literals only
        if is_builtin(id,"replicate") {
            for a in args { apply_moves(a,env,sigs,false); }
            return;
        }
        if is_builtin(id,"str") || is_builtin(id,"hb_ntos") || is_builtin(id,"hb_cstr") {
            for a in args { apply_moves(a,env,sigs,false); }
            return;
        }
        if is_output_call(id) {
            for a in args { apply_moves(a, env, sigs, false); }
            return;
        }
        if is_builtin(id, "asc") {
            apply_moves(&args[0], env, sigs, false);
            return;
        }
        if is_builtin(id,"strtran") {
            for a in args { apply_moves(a,env,sigs,false); }
            return;
        }
        if is_builtin(id,"space") {
            apply_moves(&args[0],env,sigs,false);
            return;
        }
        if is_builtin(id, "chr") {
            apply_moves(&args[0], env, sigs, false);
            return;
        }
        if is_builtin(id, "round") {
            // Round borrows its numeric arguments: nothing moves.
            // (Arity is runtime-checked in the clean-room increment, so
            // args may be shorter than two here.)
            for a in args { apply_moves(a, env, sigs, false); }
            return;
        }
        if is_builtin(id, "eval") {
            // Block values are Copy pointers; arguments are integers:
            // nothing moves (checked in analysis).
            for a in args { apply_moves(a, env, sigs, false); }
            return;
        }
        if id=="__mvexist" || id=="__mvput" {
            for a in args { apply_moves(a, env, sigs, false); }
            return;
        }
        if is_builtin(id, "afill") {
            // Fresh constructor and scalar constants cannot borrow or
            // move an existing owner. Only dimensions have effects.
            for a in args { apply_moves(a, env, sigs, false); }
            return;
        }
        if is_builtin(id, "array") {
            // Integer dimensions: borrowed, never moved.
            for a in args { apply_moves(a, env, sigs, false); }
            return;
        }
        if is_builtin(id, "hb_hkeys") {
            // The hash is BORROWED: hbc_hkeys copies every key, the
            // hash keeps owning its own copies.
            for a in args { apply_moves(a, env, sigs, false); }
            return;
        }
        if is_builtin(id, "hb_hvalues") {
            // The hash is BORROWED: hbc_hvalues copies every value
            // cell, the hash keeps owning its own cells.
            for a in args { apply_moves(a, env, sigs, false); }
            return;
        }
        if is_builtin(id, "hb_hclone") {
            // The source is BORROWED: hbc_hclone deep-copies every
            // entry, the source keeps owning its own copies.
            for a in args { apply_moves(a, env, sigs, false); }
            return;
        }
        if is_builtin(id, "hb_hhaskey") {
            // The hash and the lookup key are BORROWED: hbc_hhaskey
            // only reads them.
            for a in args { apply_moves(a, env, sigs, false); }
            return;
        }
        if is_builtin(id, "hb_hget") {
            // The hash and the lookup key are BORROWED: hbc_hget
            // only reads them. The optional default IS evaluated
            // and its value discarded (hk158f1/f2/f3); as an
            // integer in this increment it moves nothing either.
            for a in args { apply_moves(a, env, sigs, false); }
            return;
        }
        if is_builtin(id, "hb_hgetdef") {
            // The hash and the lookup key are BORROWED: hbc_hget
            // only reads them and a miss never mutates the hash
            // (hk194: no auto-add). The default is a tagged int/NIL
            // scalar; it moves nothing.
            for a in args { apply_moves(a, env, sigs, false); }
            return;
        }
        if is_builtin(id, "hb_hsetdef") {
            // The hash is BORROWED for the mutation (hbc_hsetdef
            // copies the key and the default cell), the key is
            // borrowed, and the default is a tagged int/NIL scalar:
            // nothing moves.
            for a in args { apply_moves(a, env, sigs, false); }
            return;
        }
        if is_builtin(id, "hb_hpos") {
            // The hash and the lookup key are BORROWED: hbc_hpos
            // only reads them.
            for a in args { apply_moves(a, env, sigs, false); }
            return;
        }
        if is_builtin(id, "hb_hscan") {
            // The hash and the value are BORROWED: hbc_hscan only
            // reads them (int/NIL scalars move nothing anyway).
            for a in args { apply_moves(a, env, sigs, false); }
            return;
        }
        if is_builtin(id, "hb_hkeyat") || is_builtin(id, "hb_hvalueat") {
            // The hash is BORROWED: hbc_hkeyat/hbc_hvalueat only
            // read it; the position is an integer.
            for a in args { apply_moves(a, env, sigs, false); }
            return;
        }
        if is_builtin(id, "hb_hcasematch") {
            // The hash is BORROWED: hbc_hcasematch only reads the
            // slot and the block header.
            for a in args { apply_moves(a, env, sigs, false); }
            return;
        }
        if is_builtin(id, "iif") {
            // Scalar branches only (checker-enforced). An owned-string
            // branch MOVES its source when its arm is taken (63zf) -
            // statically the source is moved on either outcome.
            for a in args { apply_moves(a, env, sigs, false); }
            for a in &args[1..] {
                if let Expr::Var(v) = a {
                    if env.iter().any(|x| x.name == *v && x.ty == Ty::StrOwn) { apply_moves(a, env, sigs, true); }
                }
            }
            return;
        }
        if is_builtin(id,"pcount") {return;}
        if is_builtin(id, "hb_pvalue") {
            // Read-only mention: the PValue index moves nothing
            // (multiarg).
            for a in args { apply_moves(a, env, sigs, false); }
            return;
        }
        if is_builtin(id, "hb_threadstart") || is_builtin(id, "hb_threadjoin") || is_builtin(id, "hb_threadwait") || is_builtin(id, "hb_threadself") || is_builtin(id, "hb_threaddetach") || is_builtin(id, "hb_threadwaitforall")
            || is_builtin(id, "hb_mutexcreate") || is_builtin(id, "hb_mutexlock") || is_builtin(id, "hb_mutexunlock") || is_builtin(id, "hb_mutexeval") || is_builtin(id, "hb_mutexnotify") || is_builtin(id, "hb_mutexnotifyall") || is_builtin(id, "hb_mutexsubscribe") || is_builtin(id, "hb_mutexsubscribenow") || is_builtin(id, "hb_mutexqueueinfo") || is_builtin(id, "hb_threadid") || is_builtin(id, "hb_threadismain") || is_builtin(id, "hb_threadonce") {
            // Thread builtins BORROW every argument: hb_threadStart's
            // marshal deep-copies strings and retains objects itself;
            // join's `@r` borrows the slot.
            for a in args { apply_moves(a, env, sigs, false); }
            return;
        }
        if is_builtin(id,"tone") {return;}
        if is_builtin(id, "hb_idlesleep") || super::builtin_names::is_ft_sleep(id) {
            // The numeric seconds argument is READ only; nothing moves.
            for a in args { apply_moves(a, env, sigs, false); }
            return;
        }
        let sig = match sigs.iter().find(|v| v.name == *id) {
            Some(s) => s,
            None => {
                // Extend-System C boundary (docs/EXTEND-BRIDGE.md):
                // arguments are READ, never moved - strings cross as
                // owned clones made at the boundary.
                if EXTERNS.with(|c| c.borrow().contains(id)) {
                    for a in args { apply_moves(a, env, sigs, false); }
                    return;
                }
                // Class instantiation `Animal()`: creates a tag-13
                // object; nothing moves.
                if class_find(id).is_some() {
                    for a in args { apply_moves(a, env, sigs, false); }
                    return;
                }
                panic!("checked");
            }
        };
        for (i, a) in args.iter().enumerate() {
            // A static array argument is COPIED at the boundary (33l):
            // the source variable keeps its value.
            let copy = matches!(a, Expr::Var(v) if env.iter().any(|x| x.name == *v && matches!(x.ty, Ty::Arr(_))));
            let m = !copy && !gui_method_string_value(id, i, sig.params.get(i).copied(), a)
                && !(matches!(sig.params.get(i),Some(Ty::Str|Ty::StrOwn)) && valtype_scalar_copy(id,a,sigs)) && !sig.string_iter_copy.get(i).copied().unwrap_or(false) && !sig.aview.get(i).copied().unwrap_or(false) && i < sig.params.len() && (sig.params[i] == Ty::Str || sig.params[i] == Ty::StrOwn || sig.params[i] == Ty::DArr || sig.params[i] == Ty::DArr2 || sig.params[i] == Ty::DArr3 || sig.params[i] == Ty::DArr4 || sig.params[i] == Ty::DArrS || sig.params[i] == Ty::Hash);
            apply_moves(a, env, sigs, m);
        }
    }
    Expr::ArrLit(es) => { for e in es { apply_moves(e, env, sigs, false); } }
    Expr::Index(_, ie) => apply_moves(ie, env, sigs, false),
    Expr::IdxCompound(_, ie, _, re) => { apply_moves(ie, env, sigs, false); apply_moves(re, env, sigs, false); }
    Expr::Index2(_, ie, ie2) => { apply_moves(ie, env, sigs, false); apply_moves(ie2, env, sigs, false); }
    Expr::Index3(_, ie, ie2, ie3) => { apply_moves(ie, env, sigs, false); apply_moves(ie2, env, sigs, false); apply_moves(ie3, env, sigs, false); }
    Expr::Index4(_, ie, ie2, ie3, ie4) => { apply_moves(ie, env, sigs, false); apply_moves(ie2, env, sigs, false); apply_moves(ie3, env, sigs, false); apply_moves(ie4, env, sigs, false); }
    Expr::BlockLit(_, _, _) => {}
    _ => {}
}
}
