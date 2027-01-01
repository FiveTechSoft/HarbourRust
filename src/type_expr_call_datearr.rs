// type_expr_call_datearr, extracted from hbc.rs in
// round 253 (2026-12-11). Split of src/hbc.rs, same
// method as rounds 14-252: the code moved verbatim,
// modulo a uniform eight-space dedent (the span sat
// inside the Expr::Call arm of the type_expr match, two
// levels shallower here); the span has one blank line
// (kept blank) and no multiline-string continuations
// (every nonblank line indents at least twelve spaces
// and no line carries an odd number of double quotes),
// so the dedent cannot touch string content. The
// inverse check in move253.py re-indents and compares
// 0 lines different, before writing hbc.rs.
// Re-measured after round 252: type_expr is 1,999 lines
// and almost all of it is the single Expr::Call arm
// (1,963 lines). This round takes the dtos..ascan run
// (184 lines, between the timestamp::family dispatch
// and the sqrt/exp/log block), 9 is_builtin if-blocks
// covering 14 names (stod/hb_stod share one block;
// day/month/dow and cdow/cmonth/dtoc are array-any
// blocks), every block tail an unconditional return.
// The alternative was the eval..val run (294 lines)
// whose conditions are mixed (args.len/shape guards
// and repeated names), so this clean tramo goes first.
// DESIGN: one dispatcher guard in the caller, at the
// span's old position, disjoining the 9 verbatim block
// conditions in their original order (the two-name and
// array-any conditions kept verbatim), then `return
// type_expr_call_datearr::type_expr_call_datearr(id,
// args, env, sigs, n);`. No mixed conditions: every
// block condition is a pure is_builtin test or an
// array-any of pure is_builtin tests (the args.len /
// shape checks live inside the blocks), so the guard
// disjunction is exact. args keeps the caller's
// &Vec<Expr> type. If no condition holds, control
// falls to the sqrt/exp/log block exactly as before;
// if one holds, this fn re-tests the same conditions
// in the same order and the matching block runs.
// is_builtin is pure for a fixed id (it only reads the
// USER_FUNC_NAMES thread-local and compares names;
// nothing between the guard and the re-test mutates
// it, and the array-any closures only capture id by
// reference), so the duplicated tests cannot change
// the outcome or any state. The span carries 48 return
// statements, no break and one continue inside the
// asort argument loop (which moves with its loop); the
// returns are equivalent here because this fn returns
// the same Result<Ty, String> and the caller returns
// its value directly. The `?` propagations likewise
// return the same Err. Every block tail is an
// unconditional block-level return (aclone's is a
// `return match ...;`), so whichever guard condition
// held, the matching block returns; the trailing
// unreachable! is therefore dead by construction, not
// a new failure mode.
// Match/arm order is untouched: the guard sits where
// dtos stood, after the timestamp::family dispatch
// and before sqrt/exp/log.
// The blocks type DToS, SToD/hb_SToD, Year,
// Day/Month/DoW, CDoW/CMonth/DToC, AClone, ATail,
// ASort and AScan.
// FREE NAMES: types BRet, Expr, Local, Sig, Ty; fns
// is_builtin, is_sarr, type_expr; module shared_local;
// const INTERNAL_STOD; thread-locals CAPTURE_MODE,
// COMPARATOR_MODE, DECIMAL_LOCAL_PROFILE, MACRO_CONTEXT,
// SHARED_CALLBACK_IDS. All resolve via super::.
// Closures capture only pattern bindings / locals by
// reference (the array-any predicates, the shared
// ASort callback checks); the nested fn items safe/atom
// inside the asort block capture nothing.
// NAME SHARING: module and fn share the name, so the
// caller qualifies to the module path (round-200
// precedent).

use super::{
    is_builtin, is_sarr, shared_local, type_expr, BRet, Expr, Local,
    Sig, Ty, CAPTURE_MODE, COMPARATOR_MODE, DECIMAL_LOCAL_PROFILE,
    INTERNAL_STOD, MACRO_CONTEXT, SHARED_CALLBACK_IDS,
};

pub(crate) fn type_expr_call_datearr(id: &str, args: &Vec<Expr>, env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) -> Result<Ty, String> {
    if super::builtin_names::is_workdays(id) {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {
            return Err(format!("line {}: ft_Workdays requires ordinary Linux without threads or macros", n));
        }
        if args.len() != 2 {
            return Err(format!("line {}: ft_Workdays expects exactly two typed Date arguments", n));
        }
        for arg in args {
            if type_expr(arg, env, sigs, n)? != Ty::Date {
                return Err(format!("line {}: ft_Workdays expects exactly two typed Date arguments", n));
            }
        }
        return Ok(Ty::Dyn);
    }
    if is_builtin(id, "dtos") {
        // DToS(d) (issue #1): the packed date as yyyymmdd text; an
        // empty date renders 8 spaces (Harbour DToS(CToD(""))).
        if args.len()!=1 { return Err(format!("line {}: `DToS` takes exactly one argument in this increment",n)); }
        let t=type_expr(&args[0],env,sigs,n)?;
        // DBF date cells carry the same guarded tag-11 payload used by the
        // existing dynamic DToS codegen. Preserve full year when editing.
        if t!=Ty::Date && !((shared_local::active() || super::DBF_USED.with(|v|v.get()))&&t==Ty::Dyn) {
            return Err(format!("line {}: `DToS` expects a date",n));
        }
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id, "stod") || is_builtin(id,"hb_stod") {
        if id==INTERNAL_STOD && (!DECIMAL_LOCAL_PROFILE.with(|v|v.get())||MACRO_CONTEXT.with(|v|v.get())){return Err(format!("line {}: date literals require ordinary Linux without threads or macros",n));}
        if is_builtin(id,"hb_stod") && (!DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get())) {return Err(format!("line {}: hb_SToD requires ordinary Linux without threads or macros in this increment",n));}
        // SToD(s) (issue #1): strict yyyymmdd digit text -> date;
        // the pack helper validates ranges and answers 0
        // (empty date) for anything invalid, the same empty-date
        // condition as CToD.
        if args.len()!=1 { return Err(format!("line {}: `SToD` takes exactly one argument in this increment",n)); }
        let source_ty = type_expr(&args[0],env,sigs,n)?;
        if !matches!(source_ty,Ty::Str|Ty::StrOwn)
            && !(id == super::builtin_names::INTERNAL_STOD_ARGV && source_ty == Ty::Dyn) {
            return Err(format!("line {}: `SToD` expects a string",n));
        }
        return Ok(Ty::Date);
    }
    if is_builtin(id, "year") {
        // Year(d) (issue #1): the packed year half; an empty date
        // answers 0.
        if args.len()!=1 { return Err(format!("line {}: `Year` takes exactly one argument in this increment",n)); }
        if type_expr(&args[0],env,sigs,n)? != Ty::Date {
            return Err(format!("line {}: `Year` expects a date",n));
        }
        return Ok(Ty::I64);
    }
    if ["day","month","dow"].iter().any(|b|is_builtin(id,b)) {
        if args.len()!=1 { return Err(format!("line {}: `{}` takes exactly one date argument in this increment",n,id)); }
        if type_expr(&args[0],env,sigs,n)? != Ty::Date {
            return Err(format!("line {}: `{}` expects a date",n,id));
        }
        return Ok(Ty::I64);
    }
    if ["cdow","cmonth","dtoc"].iter().any(|b|is_builtin(id,b)) {
        if args.len()!=1 { return Err(format!("line {}: `{}` takes exactly one date argument in this increment",n,id)); }
        if type_expr(&args[0],env,sigs,n)? != Ty::Date {
            return Err(format!("line {}: `{}` expects a date",n,id));
        }
        return Ok(Ty::StrOwn);
    }
    if is_builtin(id, "aclone") {
        if args.len()==1&&shared_local::active()&&shared_local::literal(&args[0]){return Ok(Ty::Dyn);}
        if args.len()==1&&shared_local::active()&&matches!(&args[0],Expr::Var(v)if shared_local::current(v))&&type_expr(&args[0],env,sigs,n)?==Ty::Dyn{return Ok(Ty::Dyn);}
        if args.len()==1&&shared_local::active()&&matches!(&args[0],Expr::Index(v,_)|Expr::Index2(v,..)|Expr::Index3(v,..)|Expr::Index4(v,..)if shared_local::current(v))&&type_expr(&args[0],env,sigs,n)?==Ty::Dyn{return Ok(Ty::Dyn);}
        if args.len()!=1 { return Err(format!("line {}: `AClone` takes one argument in this increment",n)); }
        if !matches!(&args[0], Expr::Var(_)) {
            return Err(format!("line {}: `AClone` expects an array variable (the slot is passed by address)",n));
        }
        return match type_expr(&args[0],env,sigs,n)? {
            Ty::DArr => Ok(Ty::DArr),
            Ty::DArrS => Ok(Ty::DArrS),
            _ => Err(format!("line {}: `AClone` supports flat integer or string arrays in this increment",n)),
        };
    }
    if is_builtin(id, "atail") {
        if args.len()==1&&shared_local::active()&&matches!(&args[0],Expr::Index(v,_)|Expr::Index2(v,..)|Expr::Index3(v,..)|Expr::Index4(v,..)if shared_local::current(v))&&type_expr(&args[0],env,sigs,n)?==Ty::Dyn{return Ok(Ty::Dyn);}
        if args.len()!=1 { return Err(format!("line {}: `ATail` takes one argument in this increment",n)); }
        if !matches!(&args[0], Expr::Var(_)) {
            return Err(format!("line {}: `ATail` expects an array variable (the slot is passed by address)",n));
        }
        if shared_local::active()&&matches!(&args[0],Expr::Var(v)if shared_local::current(v))&&type_expr(&args[0],env,sigs,n)?==Ty::Dyn{return Ok(Ty::Dyn);}
        match type_expr(&args[0],env,sigs,n)? {
            Ty::DArr | Ty::DArrS => {}
            _ => return Err(format!("line {}: `ATail` supports flat integer or string arrays in this increment",n)),
        }
        return Ok(Ty::Dyn);
    }
    if is_builtin(id, "asort") {
        // ASort(a [, start [, count [, bOrder]]]): the array slot
        // passes by address like the other array builtins; start
        // and count stay 1-based integers (NIL in place works like
        // the oracle ASort(a, nil, nil, block)). A direct codeblock
        // literal as the fourth argument is the comparator: it gets
        // the two ELEMENTS (x, y) and TRUE places x before y
        // (oracle {3,1,2} with {x, y| x > y} -> 3 2 1). The element
        // family decides the comparator parameter typing, exactly
        // like AScan's block; captures resolve read-only in the
        // enclosing scope.
        if args.is_empty() || args.len()>4 {
            return Err(format!("line {}: `ASort` takes one to four arguments in this increment",n));
        }
        let ta = type_expr(&args[0],env,sigs,n)?;
        if DECIMAL_LOCAL_PROFILE.with(|v|v.get())&&!MACRO_CONTEXT.with(|v|v.get())&&(matches!(ta,Ty::I64|Ty::Bool|Ty::Str|Ty::StrOwn)||matches!(&args[0],Expr::Nil)) {
            for e in args.iter().skip(1){let t=type_expr(e,env,sigs,n)?;if !matches!(t,Ty::I64|Ty::Bool|Ty::Str|Ty::StrOwn)&&!matches!(e,Expr::Nil){return Err(format!("line {}: nonarray ASort extra arguments require scalar values in this increment",n));}}
            return Ok(Ty::Dyn);
        }
        if !matches!(&args[0], Expr::Var(_)) {return Err(format!("line {}: `ASort` expects an array variable (the slot is passed by address)",n));}

        if shared_local::active()&&ta==Ty::Dyn&&matches!(&args[0],Expr::Var(v) if is_sarr(v)){
            if let Some(e)=args.get(3){
                if let Expr::BlockLit(bid,ps,body)=e {
                    fn safe(e:&Expr,ps:&[String],env:&[Local])->bool{match e{
                        Expr::Var(v)=>ps.contains(v)||env.iter().any(|l|l.name==*v&&matches!(l.ty,Ty::I64|Ty::Bool)),
                        Expr::Int(_)|Expr::Str(_)|Expr::Log(_)|Expr::Nil=>true,
                        Expr::Index(v,i)=>ps.contains(v)&&safe(i,ps,env),
                        Expr::Cmp(_,a,b)|Expr::Bin('+',a,b)=>safe(a,ps,env)&&safe(b,ps,env),
                        Expr::Call(id,aa)if is_builtin(id,"iif")||shared_local::pure_helper(id)=>aa.iter().all(|e|safe(e,ps,env)),
                        _=>false,
                    }}
                    fn atom(e:&Expr,ps:&[String])->bool{matches!(e,Expr::Var(v)if ps.contains(v))||matches!(e,Expr::Int(_)|Expr::Str(_)|Expr::Log(_)|Expr::Nil)}
                    let helper=matches!(body.as_slice(),[Expr::Call(id,aa)]if shared_local::trace_helper(id)&&aa.len()==2&&aa.iter().all(|e|matches!(e,Expr::Var(v)if ps.contains(v))));
                    let throwing=matches!(body.as_slice(),[Expr::Call(id,aa)]if shared_local::throw_helper(id)&&aa.iter().all(|e|safe(e,ps,env)));
                    let tail=helper||throwing||matches!(body.last(),Some(Expr::Cmp(..)|Expr::Log(_)|Expr::Nil|Expr::Int(_)|Expr::Str(_))if safe(body.last().unwrap(),ps,env));
                    let prefix=body.iter().take(body.len().saturating_sub(1)).all(|e|matches!(e,Expr::Call(id,aa)if is_builtin(id,"qout")&&aa.iter().all(|a|atom(a,ps))));
                    if ps.len()>2 || (ps.len()!=2&&body.iter().any(|e|matches!(e,Expr::Cmp(..)))) || !tail || !prefix {return Err(format!("line {}: shared ASort callback requires bounded read-only expressions, checked pure helpers and optional QOut trace",n));}
                    SHARED_CALLBACK_IDS.with(|v|v.borrow_mut().insert(*bid));
                    COMPARATOR_MODE.set(true);CAPTURE_MODE.set(Some(2));
                    let t=type_expr(e,env,sigs,n);
                    CAPTURE_MODE.set(None);COMPARATOR_MODE.set(false);
                    t?;
                } else {let t=type_expr(e,env,sigs,n)?;if !matches!(t,Ty::I64|Ty::Bool|Ty::Str|Ty::StrOwn)&&!matches!(e,Expr::Nil){return Err(format!("line {}: shared ASort fourth argument requires direct callback or scalar",n));}}
            }
            for e in args.iter().skip(1).take(2){if !matches!(e,Expr::Nil)&&type_expr(e,env,sigs,n)?!=Ty::I64{return Err(format!("line {}: shared ASort start/count require integer or literal NIL",n));}}
            return Ok(Ty::Dyn);
        }
        match ta {
            Ty::DArr | Ty::DArrS => {}
            _ => return Err(format!("line {}: `ASort` supports flat integer or string arrays in this increment",n)),
        }
        let block_pos = if args.len()==4 { Some(3usize) } else { None };
        for (i, a) in args.iter().enumerate() {
            if i==0 || Some(i)==block_pos { continue; }
            if !matches!(type_expr(a,env,sigs,n)?, Ty::I64 | Ty::Dyn) {
                return Err(format!("line {}: `ASort` start/count are integers in this increment",n));
            }
        }
        if let Some(bi) = block_pos {
            let elem = if ta == Ty::DArrS { 1u8 } else { 0u8 };
            COMPARATOR_MODE.with(|c| c.set(true));
            CAPTURE_MODE.set(Some(elem));
            let tb = type_expr(&args[bi],env,sigs,n)?;
            CAPTURE_MODE.set(None);
            COMPARATOR_MODE.with(|c| c.set(false));
            match tb {
                Ty::Block(2, BRet::Bool) => {}
                _ => return Err(format!("line {}: `ASort` codeblock takes two parameters (element, element) and must return a logical in this increment",n)),
            }
        }
        return Ok(Ty::Dyn);
    }
    if is_builtin(id, "ascan") {
        // AScan(a, target) (issue #1): the 1-based first position
        // of target in a flat dynamic array, or 0. Bounded to the
        // two-argument form; the array must be a variable (the
        // slot borrows by address like hb_HKeys) and the element
        // family decides the comparison: integer arrays compare
        // integers, string arrays compare exact bytes.
        if args.len()!=2 { return Err(format!("line {}: `AScan` takes two arguments in this increment",n)); }
        if !matches!(&args[0], Expr::Var(_)) {
            return Err(format!("line {}: `AScan` expects an array variable (the slot is passed by address)",n));
        }
        let ta = type_expr(&args[0],env,sigs,n)?;
        // A direct codeblock literal gets the capture context: the
        // element type decides the block parameter typing (integer
        // arrays hand I64 elements, string arrays hand Str
        // elements) and free names resolve as captures in the
        // enclosing scope. Anything else keeps the no-capture rule.
        let elem = match ta { Ty::DArr => 0u8, Ty::DArrS => 1u8, _ => 0u8 };
        let block_direct = matches!(&args[1], Expr::BlockLit(..));
        CAPTURE_MODE.set(if block_direct { Some(elem) } else { None });
        let tb = type_expr(&args[1],env,sigs,n)?;
        CAPTURE_MODE.set(None);
        match (ta, tb) {
            (Ty::DArr, Ty::I64) | (Ty::DArrS, Ty::Str) | (Ty::DArrS, Ty::StrOwn) => {}
            // AScan(a, {|x[, i]| <logical>}) (issue #1 3.4): the block
            // gets each element (and its 1-based position); the
            // first .T. wins. Integer arrays deliver I64 elements
            // (a non-integer cell is a clean runtime type error);
            // string arrays deliver the element as a borrowed Str.
            (Ty::DArr, Ty::Block(1 | 2, BRet::Bool)) => {}
            (Ty::DArrS, Ty::Block(1 | 2, BRet::Bool)) if block_direct => {}
            (Ty::DArrS, Ty::Block(..)) => return Err(format!("line {}: `AScan` over a string array takes a direct codeblock literal in this increment (its parameters are typed by the element family)",n)),
            (Ty::DArr, Ty::Block(_, BRet::Bool)) => return Err(format!("line {}: `AScan` codeblock takes one or two parameters (element, position)",n)),
            (Ty::DArr, Ty::Block(..)) => return Err(format!("line {}: `AScan` codeblock must return a logical (a final comparison) in this increment",n)),
            _ => return Err(format!("line {}: `AScan` needs an integer array with an integer target or a string array with a string target in this increment",n)),
        }
        return Ok(Ty::I64);
    }
    unreachable!("datearr builtin dispatcher guard")
}
