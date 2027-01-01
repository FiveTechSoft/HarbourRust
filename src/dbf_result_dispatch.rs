// dbf_result_dispatch, extracted from
// hbc.rs in round 382 (2026-12-20).
// Split of src/hbc.rs, same method as
// rounds 14-381: the code moved verbatim,
// modulo a uniform four-space dedent (the
// span was the whole body of dbf_result,
// one level shallower here). The inverse
// check in move382.py re-indents and
// compares 0 lines different, before
// writing hbc.rs. No blank lines and no
// comment lines in the body, and no
// multi-line string literals (every
// string opens and closes on its own
// line), so no line is exempt from the
// dedent (the round-379 lesson checked
// before moving).
//
// SIXTH round of batch 377-386,
// accumulated uncommitted on c3b9df8e
// (batch 367-376; push confirmed in
// remote main as 6a4e48f over f5b9cdf,
// by ls-remote at the start of this
// round). Rounds accumulate locally in
// this batch; push preparation comes at
// batch close, after round 386:
// transplant onto the then-current
// remote HEAD plus full re-verification,
// then push in chunks. Nothing is
// rebased, merged or reverted here.
//
// Re-measured on that tree (hbc.rs
// 9,345 lines; census382.log in
// ~/workspace/hr-gate382/): below the
// pending giants emit_asm_inner 3,379,
// check_stmts 970 and real_main 628,
// compute_int_only stands alone at 27,
// above two bodies at 14 (dbf_result,
// cg_dyn_string_unary) and ten at 13.
// dbf_result goes next as the smaller
// blast radius of the 14 tie: it only
// reads, emits no asm, mints no labels
// and mutates nothing; its callers in
// eight modules keep the wrapper with
// name and signature exact, so no caller
// changes. compute_int_only writes four
// thread-locals the checker reads
// program-wide (FD1_OPEN, FD1_PENDING,
// FD2_DEPS, INT_ONLY_DATA) and
// dereferences raw store pointers under
// unsafe; cg_dyn_string_unary emits asm
// with fresh labels and calls
// cg_data_value, is_builtin and
// operr_enabled.
//
// What it does: the result type of a DBF
// work-area call, or None when the id is
// not one. IndexKey is StrOwn when it is
// the builtin (not shadowed by a user
// function) and not declared EXTERNAL;
// under --harbour-rdd ten ids are Dyn
// (every one is also Dyn in the final
// match, so hb_rdd changes no outcome);
// the final match gives Dyn for the
// select/alias/close family and the
// movement family, I64 for Select() and
// recno/lastrec/reccount/fcount, Bool
// for Used() and bof/eof/deleted/
// dbusearea/ordlistadd/dbseek/found/
// dbfindexon/dbfcreatememo/dbfindextag.
// Select()/Alias()/Used() reach it as
// dbselectfn/dbaliasfn/dbusedfn (the
// parser rename). Measured bounds, kept
// as they are: with no work area open
// most calls fail at run time (IndexKey
// with DBCMD/2001 ORDKEY), while
// Select/Used/Alias/DbCloseAll/DbCommit/
// DbCloseArea and Reccount (0) run; a
// user FUNCTION IndexKey shadows the
// builtin but a user FUNCTION RecNo does
// not (the match arm has no is_builtin
// guard, the DBF path is still taken);
// EXTERNAL INDEXKEY takes the bridge
// thunk instead; DbFieldRef is rejected
// as an unknown function despite
// Some(Dyn) here; Used(1) and
// Len(Alias()) are rejected.
//
// AUDIT: two early `return Some(..)`
// move whole with the body (same
// function); no break, continue,
// recursion, closure or unsafe. The
// thread-local EXTERNS stays declared in
// hbc.rs and is read here via super::,
// once; is_builtin, hb_rdd and Ty
// likewise. Nothing is written anywhere.
//
// DESIGN (whole body as one helper):
// the indexkey guard, the hb_rdd arm
// and the final table are one verdict
// over one id; splitting any arm out
// would publish a partial type table
// whose callers could no longer tell a
// shadowed or EXTERNAL indexkey from
// the builtin. The whole-body input is
// already exactly the callers': the id
// in, the Option type out.
//
// EQUIVALENCE: the same id yields the
// same type by the same tests in the
// same order, so the same checker
// verdicts and the same codegen arms
// are taken, exactly as before.

use super::{hb_rdd, is_builtin, Ty, EXTERNS};

pub(crate) fn dbf_result_dispatch(id: &str) -> Option<Ty> {
if is_builtin(id,"directory") && !EXTERNS.with(|names| names.borrow().contains(id)) { return Some(Ty::DArr2); }
if matches!(id, "fieldname" | "fieldtype" | "fieldlen" | "fielddec" |
                 "hb_fieldtype" | "hb_fieldlen" | "hb_fielddec")
    && is_builtin(id, id) && !EXTERNS.with(|names| names.borrow().contains(id))
{
    return Some(match id {
        "fieldname" | "fieldtype" | "hb_fieldtype" => Ty::StrOwn,
        _ => Ty::I64,
    });
}
if is_builtin(id,"hrdbcodepage") && !EXTERNS.with(|names| names.borrow().contains(id)) {return Some(Ty::I64);}
if is_builtin(id,"hrdbdisplay") && !EXTERNS.with(|names| names.borrow().contains(id)) {
    return Some(Ty::StrOwn);
}
if matches!(id,"ordcondset"|"ordkeyadd"|"ordkeydel")&&is_builtin(id,id)&&!EXTERNS.with(|names|names.borrow().contains(id)){return Some(Ty::Bool);}
if is_builtin(id,"orddestroy")&&!EXTERNS.with(|names| names.borrow().contains(id)) {return Some(Ty::Bool);}
if is_builtin(id,"ordskipunique")&&!EXTERNS.with(|names| names.borrow().contains(id)) {return Some(Ty::Bool);}
if matches!(id,"dbsetindex"|"dbclearindex"|"dbreindex"|"ordkey"|"ordfor"|"indexord"|"ordisunique"|"orddescend"|"ordkeyval")
    && is_builtin(id,id) && !EXTERNS.with(|names| names.borrow().contains(id)) {
    return Some(match id {"ordkey"|"ordfor"=>Ty::StrOwn,"indexord"=>Ty::I64,"ordisunique"|"orddescend"=>Ty::Bool,_=>Ty::Dyn});
}
if matches!(id,"indexkey"|"ordbagname"|"ordbagext"|"ordcount"|"dborderinfo"|"ordinfo")
    && is_builtin(id,id) && !EXTERNS.with(|names| names.borrow().contains(id)) {
    return Some(match id {"ordcount"=>Ty::I64,"dborderinfo"|"ordinfo"=>Ty::Dyn,_=>Ty::StrOwn});
}
if matches!(id,"dbrelation"|"dbrselect")
    && is_builtin(id,id) && !EXTERNS.with(|names| names.borrow().contains(id)) {
    return Some(if id=="dbrelation" {Ty::StrOwn} else {Ty::I64});
}
if matches!(id,"hrdbsortto"|"hrdbtotalto"|"__hrdbsortto"|"__hrdbtotalto") && is_builtin(id,id) && !EXTERNS.with(|names| names.borrow().contains(id)){return Some(Ty::Bool);}
if matches!(id,"__hrdbexporttextscope"|"__hrdbimporttextscope"|"hrdbcopystructure"|"hrdbexportsnapshot"|"hrdbappendfrom"|"__hrdbappendfrom"|"hrdbexportcsv"|"__hrdbexportcsv"|"hrdbexportsdf"|"__hrdbexportsdf"|"hrdbimportsdf"|"__hrdbimportsdf"|"hrdbimportcsv"|"__hrdbimportcsv") && is_builtin(id,id) && !EXTERNS.with(|names| names.borrow().contains(id)){return Some(Ty::Bool);}
if matches!(id,"header"|"lupdate"|"neterr"|"hrdbtryusearea"|"hrdbtryappend") && is_builtin(id,id) && !EXTERNS.with(|names|names.borrow().contains(id)){
    return Some(match id{"header"=>Ty::I64,"lupdate"=>Ty::Date,_=>Ty::Bool});
}
if matches!(id,"dbfieldinfo"|"dbrecordinfo"|"recsize") && is_builtin(id,id) && !EXTERNS.with(|names|names.borrow().contains(id)){
    return Some(if id=="recsize"{Ty::I64}else{Ty::Dyn});
}
if matches!(id,"dbstruct"|"dbinfo"|"dbfilter"|"rddname"|"rddlist"|"rddsetdefault"|"dbsetdriver"|"dbf"|"dbdriver"|"rddinfo")
    && is_builtin(id,id) && !EXTERNS.with(|names| names.borrow().contains(id)) {
    return Some(match id {"dbstruct"=>Ty::DArr2,"rddlist"=>Ty::DArrS,"dbinfo"|"rddinfo"=>Ty::Dyn,_=>Ty::StrOwn});
}
if hb_rdd() {
    match id {
        "dbappend" | "dbcommit" | "dbdelete" | "dbrecall" | "dbgoto" | "fieldput" | "ordcreate" | "ordsetfocus" | "dbsetorder" | "dbffieldput" => return Some(Ty::Dyn),
        _ => {}
    }
}
match id { "ordname" => Some(Ty::StrOwn), "ordscope" => Some(Ty::Dyn), "ordkeycount" | "ordkeyno" | "ordnumber" => Some(Ty::I64), "ordkeygoto" => Some(Ty::Bool), "dbrlocklist" => Some(Ty::DArr), "dbselectarea" | "dbselect" | "dbselectalias" | "dbaliasfn" | "dbcloseall" | "dbaliasexpr" | "dbsetfound" => Some(Ty::Dyn), "dbselectfn" => Some(Ty::I64), "dbusedfn" => Some(Ty::Bool),
    "dbpack" | "__dbpack" | "dbzap" | "__dbzap" | "ordlistrebuild" | "dbrunlock" | "dbcommitall" | "dbeval" | "dbunlock" | "dbunlockall" | "fieldget" | "dbcreateindex" | "dbclosearea" | "dbgotop" | "dbgobottom" | "ordlistclear" | "dbskip" | "dbffieldref" | "dbappend" | "fieldput" | "dbffieldput" | "dbcommit" | "dbdelete" | "dbrecall" | "dbgoto" | "ordcreate" | "ordsetfocus" | "dbsetorder" => Some(Ty::Dyn),
    "recno" | "lastrec" | "reccount" | "fcount" | "fieldpos" => Some(Ty::I64), "dbsetfilter" | "dbclearfilter" | "dbsetrelation" | "dbaddrelation" | "dbclearrelation" | "dbrefresh" | "dbrlock" | "rlock" | "flock" | "bof" | "eof" | "deleted" | "dbusearea" | "ordlistadd" | "dbseek" | "found" | "dbfindexon" | "dbfcreatememo" | "@dbcreate_rows" | "dbfcreatewin" | "dbfindextag" | "dbfindextagopts" | "dbfindexonopts" => Some(Ty::Bool), _ => None }
}
