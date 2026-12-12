// type_expr_call_dbfresult, extracted from hbc.rs
// in round 259 (2026-12-12). Split of src/hbc.rs, same
// method as rounds 14-258: the code moved verbatim,
// modulo a uniform twelve-space dedent (the span sat
// inside the `if let Some(ty) = dbf_result(id)` block
// at the head of the Expr::Call arm of the type_expr
// match, three levels shallower here); the span has no
// blank lines and no multiline-string continuations
// (every line indents at least sixteen spaces, no line
// ends with a backslash, and no line has an odd quote
// count), so the dedent cannot touch string content.
// The inverse check in move259.py re-indents and
// compares 0 lines different, before writing hbc.rs.
// Re-measured after round 258: type_expr is 820 lines
// and almost all of it is the single Expr::Call arm
// (784 lines). This round takes the dbf_result block
// at the head of the arm (124 lines, between the
// method_results Dyn-consumer guard and the
// mixed-numeric-LOCAL guard): the typing and shape
// checks for every DBF work-area call dbf_result
// recognises (dbUseArea, dbSeek, OrdListAdd, the memo
// and index internals, dbSkip/FieldGet/FieldPut and
// the field-store internal, OrdCreate/OrdSetFocus
// rejection on the native path, dbDelete/dbRecall,
// dbCommit, the select/alias/used internals, dbGoTo,
// dbSetOrder, and the no-argument tail), plus the
// IndexKey native-adapter gate and the --harbour-rdd
// sub-branch.
// DESIGN (handled signal): the caller keeps the
// verbatim condition and passes the already-resolved
// result type in:
//   if let Some(ty) = dbf_result(id) {
//       return type_expr_call_dbfresult::
//           type_expr_call_dbfresult(ty, id, args,
//               env, sigs, n);
//   }
// Only the block's interior (122 lines) moves; the
// if-let line and its closing brace stay in the
// caller in this three-line form. This is cleaner
// than the dispatcher-guard shape of rounds 254-258
// for a single conditional block: dbf_result is
// called exactly once, at its original position
// (after the INTERNAL_CELL_INC block and the
// method_results guard, before the mixed-numeric-
// LOCAL guard), so no purity argument for a duplicated
// test is needed and no trailing unreachable! is
// needed either (the helper body is unconditional and
// its last statement is the original `return Ok(ty);`).
// For the record, dbf_result is in fact pure: it only
// reads is_builtin(id, "indexkey") (a borrow+contains
// on the USER_FUNC_NAMES thread-local plus a name
// comparison), a borrow+contains on the EXTERNS
// thread-local, and hb_rdd() (a Cell get on HB_RDD),
// then matches on id; it mutates nothing. The design
// simply does not rely on that.
// EQUIVALENCE: handled vs fall-through is the
// Option itself. Some(ty) means the helper runs and
// the caller returns its Result directly; every path
// through the interior returns (44 return statements,
// including the --harbour-rdd `return Ok(ty);` and the
// tail `return Ok(ty);`, plus the `?` propagations
// from the recursive type_expr calls on arguments),
// so a handled call never falls through to the
// mixed-numeric-LOCAL guard or the dispatcher guards
// below, exactly as the original block never fell
// out. None means the guard is not taken and control
// falls to the mixed-numeric-LOCAL guard exactly as
// before: in particular a user-defined IndexKey (the
// is_builtin test inside dbf_result fails) and an
// EXTERNAL-declared IndexKey (the EXTERNS test fails)
// both fall past the span, probed live (the user form
// compiles to the user function; the EXTERNAL form to
// the extern call hbc_fn_indexkey, failing at link,
// both modes, before and after). Side effects inside
// the block (INDEXKEY_INTRINSIC and DBF_USED set,
// DBF_ALIASES pushes, the recursive type_expr calls
// on arguments in their original order) run exactly
// once, inside the helper, as before: the guard only
// evaluates dbf_result, as the original condition did.
// The span never reads the whole call expression, so
// it is not passed; id keeps the caller's &String
// type (the interior calls id.as_str()), args the
// &Vec<Expr> type and env the &mut [Local] slice; ty
// is Copy. Returns and `?` propagations are equivalent
// because the helper returns the same
// Result<Ty, String> and the caller returns its value
// directly. No break, no continue. Match/arm order is
// untouched.
// FREE NAMES: types Expr, Local, Sig, Ty; fns
// dbf_windows_literal_path, hb_rdd, type_expr;
// thread-locals DBF_ALIASES, DBF_NATIVE, DBF_USED,
// DBF_WINDOWS, DYN_SEND_LINUX, INDEXKEY_INTRINSIC.
// All resolve via super::. The scalar/lit closures in
// the --harbour-rdd sub-branch capture nothing (their
// parameters only); the DBF_ALIASES closures capture
// the local alias binding by reference.
// NAME SHARING: module and fn share the name, so the
// caller qualifies to the module path (round-200
// precedent).

use super::{
    dbf_windows_literal_path, hb_rdd, type_expr, Expr,
    Local, Sig, Ty, DBF_ALIASES, DBF_NATIVE, DBF_USED,
    DBF_WINDOWS, DYN_SEND_LINUX, INDEXKEY_INTRINSIC,
};

pub(crate) fn type_expr_call_dbfresult(ty: Ty, id: &String, args: &Vec<Expr>, env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) -> Result<Ty, String> {
    if id=="indexkey" {
        INDEXKEY_INTRINSIC.with(|used|used.set(true));
        if !DYN_SEND_LINUX.with(|v|v.get()) || hb_rdd() {
            return Err(format!("line {}: IndexKey() requires the native Linux DBF adapter",n));
        }
        if !args.is_empty() { return Err(format!("line {}: IndexKey() supports no arguments in this increment",n)); }
    }
    if !DBF_NATIVE.with(|v|v.get()) {return Err(format!("line {}: DBF file adapter requires the Linux/Windows x86-64 ordinary native backend",n));}
    DBF_USED.with(|v|v.set(true));
    if DBF_WINDOWS.with(|v|v.get()) {
        let path=if id=="dbusearea" {args.get(2)} else if id=="ordlistadd" {args.first()} else {None};
        if let Some(Expr::Str(p))=path {if !dbf_windows_literal_path(p) {return Err(format!("line {}: Windows DBF path requires bounded ASCII ordinary relative/drive-absolute form; NUL, devices, UNC, namespaces and long paths are unsupported",n));}}
    }
    if hb_rdd() && matches!(id.as_str(), "dbusearea"|"dbappend"|"dbcommit"|"dbdelete"|"dbrecall"|"dbgoto"|"fieldput"|"ordcreate"|"ordsetfocus"|"dbsetorder"|"dbffieldput") {
        let scalar = |t: Ty| matches!(t, Ty::I64|Ty::F64|Ty::Str|Ty::StrOwn|Ty::Bool|Ty::Date|Ty::Dyn);
        let lit = |e: &Expr| matches!(e, Expr::Str(_));
        let why: Option<&str> = match id.as_str() {
            "dbusearea" => {
                if args.len()!=6 || !matches!(&args[0],Expr::Log(_)) || !matches!(&args[1],Expr::Str(v) if v.eq_ignore_ascii_case("DBFNTX")||v.eq_ignore_ascii_case("DBFCDX")) || !lit(&args[3]) || !matches!(&args[4],Expr::Log(_)) || !matches!(&args[5],Expr::Log(_)) {
                    Some("dbUseArea(lNew, \"DBFCDX\"|\"DBFNTX\", cFile, \"ALIAS\", lShared, lReadonly) with literal flags, driver and alias")
                } else if !matches!(type_expr(&args[2],env,sigs,n)?,Ty::Str|Ty::StrOwn) { Some("a string filename") } else {
                    if let Expr::Str(a)=&args[3] {DBF_ALIASES.with(|v|{let mut v=v.borrow_mut();let a=a.to_ascii_uppercase();if !a.is_empty()&&!v.contains(&a){v.push(a);}});}
                    None
                }
            }
            "dbappend"|"dbcommit"|"dbdelete"|"dbrecall" => if args.is_empty() {None} else {Some("no arguments")},
            "dbgoto" => if args.len()==1 && matches!(type_expr(&args[0],env,sigs,n)?,Ty::I64) {None} else {Some("one integer record number")},
            "dbsetorder" => if args.len()==1 && matches!(type_expr(&args[0],env,sigs,n)?,Ty::I64) {None} else {Some("one integer order position")},
            "fieldput" => if args.len()==2 && matches!(type_expr(&args[0],env,sigs,n)?,Ty::I64) && scalar(type_expr(&args[1],env,sigs,n)?) {None} else {Some("FieldPut(nField, value) with an integer position and a C/N/D/L value")},
            "ordcreate" => if args.len()==3 && args.iter().all(lit) {None} else {Some("ordCreate(cBag, cTag, cKeyExpr) with literal strings")},
            "ordsetfocus" => if args.len()==1 && lit(&args[0]) {None} else {Some("ordSetFocus(cTag) with a literal tag name")},
            _ => {
                if matches!(&args[1], Expr::Str(m) if m=="\u{1}bare") {
                    let f=match &args[0] {Expr::Str(f)=>f.to_ascii_uppercase(),_=>String::new()};
                    return Err(format!("line {}: --harbour-rdd: `{} := ...` assigns an undeclared name; Harbour 3.2 stores that in a memvar, not in the field (measured), and hbc does not create memvars implicitly: write FIELD->{} := ... or ALIAS->{} := ... to store the field",n,f,f,f));
                }
                if args.len()==3 && lit(&args[0]) && lit(&args[1]) && scalar(type_expr(&args[2],env,sigs,n)?) {None} else {Some("a C/N/D/L value")}
            }
        };
        if let Some(w)=why {return Err(format!("line {}: --harbour-rdd: {} expects {}",n,id,w));}
        return Ok(ty);
    }
    if id=="dbusearea" {
        if args.len()!=6 {return Err(format!("line {}: dbUseArea requires six explicit arguments: new, DBFNTX/DBFCDX, filename, alias, shared literal, readonly literal",n));}
        if !matches!(&args[0],Expr::Log(_)) || !matches!(&args[1],Expr::Str(v) if v.eq_ignore_ascii_case("DBFNTX")||v.eq_ignore_ascii_case("DBFCDX")) || !matches!(&args[3],Expr::Str(v) if !v.is_empty()) || !matches!(&args[4],Expr::Log(_)) || !matches!(&args[5],Expr::Log(_)) {
            return Err(format!("line {}: DBF supports one alias, literal DBFNTX/DBFCDX and literal shared and readonly flags; other drivers are not supported",n));
        }
        // shared=.T. is admitted read-only: the table is snapshotted at
        // open beside other processes; shared writes need the RDD record
        // and file lock protocol (RLock/FLock), outside this increment.
        if matches!((&args[4],&args[5]),(Expr::Log(true),Expr::Log(false))) {
            return Err(format!("line {}: dbUseArea shared=.T. requires readonly=.T.; shared writes (record and file locks) are outside this increment",n));
        }
        if !matches!(type_expr(&args[2],env,sigs,n)?,Ty::Str|Ty::StrOwn){return Err(format!("line {}: DBF filename must be a string",n));}
        if let Expr::Str(a)=&args[3] {DBF_ALIASES.with(|v|{let mut v=v.borrow_mut();let a=a.to_ascii_uppercase();if !v.contains(&a){v.push(a);}});}
    } else if id=="ordlistadd" || id=="dbseek" {
        if (id=="ordlistadd"&&args.len()!=1)||(id=="dbseek"&&(args.is_empty()||args.len()>3)){return Err(format!("line {}: {} expects {}",n,id,if id=="ordlistadd"{"one filename string"}else{"one key string and up to two logical flags"}));}
        if id=="dbseek" {
            if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn|Ty::Dyn|Ty::I64|Ty::F64|Ty::Bool|Ty::Date){return Err(format!("line {}: NTX dbseek expects a statically typed string or a scalar Dyn value",n));}
        } else if !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn){return Err(format!("line {}: NTX {} expects a statically typed string (Dyn queries are outside this increment)",n,id));}
        for a in &args[1..]{if type_expr(a,env,sigs,n)?!=Ty::Bool{return Err(format!("line {}: NTX seek flags must be logical",n));}}
    } else if id=="dbfcreatememo" {
        if DBF_WINDOWS.with(|v|v.get()) || hb_rdd() {return Err(format!("line {}: dbCreate M(4,0) requires ordinary Linux", n));}
        if args.len()!=2 {return Err(format!("line {}: internal memo creation expects a path and header", n));}
        for a in args {if !matches!(type_expr(a,env,sigs,n)?,Ty::Str|Ty::StrOwn){return Err(format!("line {}: memo creation requires a typed string path and header", n));}}
    } else if id=="dbfindextag" {
        if DBF_WINDOWS.with(|v|v.get()) || hb_rdd() {return Err(format!("line {}: structural INDEX ON TAG requires ordinary Linux", n));}
        if !matches!(args.as_slice(), [Expr::Str(_), Expr::Str(_), Expr::Log(false)]) {return Err(format!("line {}: INDEX ON TAG expects a literal field and tag", n));}
    } else if id=="dbfindexon" {
        // TYPES-10: desugared INDEX ON target; a hand-written call follows the same shape.
        if args.len()!=3 || !matches!(&args[0],Expr::Str(_)) || !matches!(&args[1],Expr::Str(_)) || !matches!(&args[2],Expr::Log(_)) {return Err(format!("line {}: internal index creation expects a literal field name, filename and descending flag",n));}
    } else if id=="dbskip" || id=="fieldget" {
        if args.len()>1 || (id=="fieldget"&&args.is_empty()) {return Err(format!("line {}: {} expects {} integer argument",n,id,if id=="dbskip" {"zero or one"} else {"one"}));}
        for a in args {if !matches!(type_expr(a,env,sigs,n)?,Ty::I64|Ty::Dyn){return Err(format!("line {}: {} expects integer position",n,id));}}
    } else if id=="dbffieldref" {
        if args.is_empty() || args.len()>2 || !args.iter().all(|a|matches!(a,Expr::Str(_))) {return Err(format!("line {}: internal field reference expects a literal field name and optional alias",n));}
    } else if id=="fieldput" {
        if args.len()!=2 || !matches!(type_expr(&args[0],env,sigs,n)?,Ty::I64) {return Err(format!("line {}: FieldPut expects an integer field position and a C/N/D/L value",n));}
        if !matches!(type_expr(&args[1],env,sigs,n)?,Ty::I64|Ty::F64|Ty::Str|Ty::StrOwn|Ty::Bool|Ty::Date|Ty::Dyn) {return Err(format!("line {}: FieldPut value must be a C/N/D/L scalar",n));}
    } else if id=="dbffieldput" {
        if args.len()!=3 || !matches!(&args[0],Expr::Str(_)) || !matches!(&args[1],Expr::Str(_)) {return Err(format!("line {}: internal field store expects a literal field name, alias and value",n));}
        if matches!(&args[1], Expr::Str(m) if m=="\u{1}bare") {
            let f=match &args[0] {Expr::Str(f)=>f.to_ascii_uppercase(),_=>String::new()};
            return Err(format!("line {}: `{} := ...` assigns an undeclared name; Harbour 3.2 stores that in a memvar, not in the field (measured), and hbc does not create memvars implicitly: write FIELD->{} := ... or ALIAS->{} := ... to store the field",n,f,f,f));
        }
        if !matches!(type_expr(&args[2],env,sigs,n)?,Ty::I64|Ty::F64|Ty::Str|Ty::StrOwn|Ty::Bool|Ty::Date|Ty::Dyn) {return Err(format!("line {}: DBF field store expects a C/N/D/L value",n));}
    } else if id=="ordcreate" || id=="ordsetfocus" {
        return Err(format!("line {}: {} is outside this DBF increment",n,id));
    } else if id=="dbdelete" || id=="dbrecall" {
        // D6 (oracle-measured 2026-11-24): marks/unmarks the current
        // record's delete flag with the immediate-commit contract;
        // silent no-op at EOF (d6_eof), named rejection on a
        // readonly open (oracle 1025 at a positioned record).
        if !args.is_empty() {return Err(format!("line {}: {} takes no arguments",n,id));}
    } else if id=="dbcommit" {
        // D6 (oracle-measured 2026-11-24): named no-op. The oracle
        // accepts dbCommit() and dbCommit(1) on a writable
        // exclusive open (d6_sem/d6_commit); the optional integer
        // workarea argument is admitted and ignored (one
        // workarea adapter).
        if args.len()>1 || (args.len()==1 && type_expr(&args[0],env,sigs,n)?!=Ty::I64) {return Err(format!("line {}: dbCommit takes an optional integer workarea argument",n));}
    } else if id=="dbsetfound" {
        if args.len()!=1 || !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Bool) {return Err(format!("line {}: internal dbSetFound expects a logical",n));}
    } else if id=="dbaliasexpr" {
        if args.len()!=2 || !matches!(&args[0],Expr::Str(_)) {return Err(format!("line {}: internal alias->(expr) expects an alias and an expression",n));}
        type_expr(&args[1],env,sigs,n)?;
    } else if matches!(id.as_str(),"dbselect"|"dbselectalias"|"dbselectfn"|"dbaliasfn"|"dbusedfn"|"dbcloseall") {
        // D6a: work-area table in the Linux and Windows runtime blobs.
        match id.as_str() {
            "dbselect" => if args.len()!=1 || !matches!(type_expr(&args[0],env,sigs,n)?,Ty::I64) {return Err(format!("line {}: SELECT expects an integer area number, an alias name or a parenthesized integer expression",n));},
            "dbselectalias" => if args.len()!=1 || !matches!(&args[0],Expr::Str(_)) {return Err(format!("line {}: internal SELECT alias expects a literal alias",n));},
            "dbselectfn" => if args.len()>1 || (args.len()==1 && !matches!(type_expr(&args[0],env,sigs,n)?,Ty::Str|Ty::StrOwn)) {return Err(format!("line {}: Select() takes no argument or one alias string",n));},
            "dbaliasfn" => if args.len()>1 || (args.len()==1 && type_expr(&args[0],env,sigs,n)?!=Ty::I64) {return Err(format!("line {}: Alias() takes no argument or one integer area number",n));},
            "dbcloseall" => if !args.is_empty() {return Err(format!("line {}: CLOSE DATABASES takes no arguments",n));},
            _ => if !args.is_empty() {return Err(format!("line {}: Used() without an alias argument is the only form in this increment",n));},
        }
    } else if id=="dbgoto" {
        if args.len()!=1 || !matches!(type_expr(&args[0],env,sigs,n)?,Ty::I64) {return Err(format!("line {}: dbGoto expects one integer record number",n));}
    } else if id=="dbsetorder" {
        if args.len()!=1 || !matches!(type_expr(&args[0],env,sigs,n)?,Ty::I64) {return Err(format!("line {}: dbSetOrder expects one integer order position",n));}
    } else if !args.is_empty(){return Err(format!("line {}: {} takes no arguments",n,id));}
    return Ok(ty);
}
