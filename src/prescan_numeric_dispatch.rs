// prescan_numeric_dispatch,
// extracted from hbc.rs in round
// 334 (2026-12-15). Split of
// src/hbc.rs, same method as
// rounds 14-333: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of
// prescan_numeric, one level
// shallower here). The inverse
// check in move334.py re-indents
// and compares 0 lines different,
// before writing hbc.rs. No blank
// or exempt lines in the body.
// Eighth round of batch
// 327-336, accumulated
// uncommitted on b6d86578 plus
// rounds 327-333 (push-prep10;
// rounds 317-326 plus the Blood
// roadmap section confirmed
// pushed as remote main 07d8b75,
// tree identical to b6d86578).
// Re-measured on that tree plus
// rounds 327-333 (hbc.rs 9,914
// lines; census334.log in
// ~/workspace/hr-gate334/): below
// the pending giants
// emit_asm_inner 3,379,
// check_stmts 970 and real_main
// 447, compute_int_only stands
// alone at 27 and two whole
// bodies tie at 26:
// prescan_numeric and
// expr_mentions.
// prescan_numeric goes first as
// the smaller blast radius:
// compute_int_only writes four
// thread-locals the checker
// reads program-wide and
// dereferences raw pointers
// under unsafe; expr_mentions
// is called from all over the
// checker and codegen.
// prescan_numeric is a pure
// syntactic scan with exactly
// one caller (set_numeric, in
// set_numeric_dispatch), which
// stores the returned set into
// NUM_LOCALS for the function
// being checked; the scan
// itself reads and writes no
// shared state.
// What it does: decide which
// declared LOCALs of one
// function are mixed numeric
// (NumLocal: sometimes integer,
// sometimes float). A nested
// collect gathers Local and
// Assign stores, recursing
// through If, While and For
// bodies only, and records the
// declared names; stores under
// any other statement kind are
// not seen. A nested bits
// classifies each store
// expression: integer 1, float
// 2, anything else 4, an
// unknown variable 0, a Round
// call 2, and a / % or ^
// binop of classified operands
// 2; other binops combine
// their operand bits, and a 0
// operand makes the binop 0.
// A fixpoint ORs the bits per
// name over all stores; a bare
// FOR counter's Nil declaration
// counts as integer 1 instead
// of 4. Names whose bits are
// exactly 3 (integer and float,
// nothing else) and that are
// declared are mixed; a second
// fixpoint then propagates
// mixedness backwards through
// plain variable copies: if a
// mixed name is stored from a
// declared non-counter variable
// whose bits are 1, 2 or 3,
// that variable is mixed too.
// AUDIT: the return type is
// HashSet<String> and the body
// ends with the mixed set, so
// the wrapper tail call returns
// exactly what the original
// returned on every path. No
// return or continue anywhere
// in the body; the two break
// statements sit inside the two
// fixpoint loops and move whole
// with them, as do the nested
// collect and bits functions
// and their self-recursion. No
// thread-local or static is
// read or written directly and
// no declaration moves:
// NUM_LOCALS and mixed_local
// stay in hbc.rs, and the one
// caller keeps storing the
// returned set into NUM_LOCALS
// exactly as before. The only
// shared-state reads are behind
// bare_local_is_for_counter
// (once per top-level Nil
// local, in statement order)
// and is_builtin (inside bits,
// per call expression), both
// called in the same order and
// number of times as before.
// Free names via super::: the
// types Func, Stmt and Expr,
// and the fns is_builtin and
// bare_local_is_for_counter;
// HashMap and HashSet come from
// the body's own use line. The
// one call site keeps calling
// the hbc.rs wrapper with name
// and signature exact, so the
// caller is unchanged.
// DESIGN (whole body as one
// helper): the store collect,
// the bits classification, the
// two fixpoints and the counter
// exception are one decision
// over one function's stores;
// splitting the propagation
// fixpoint from the bits
// fixpoint would publish half
// a classification for no gain.
// The whole-body input is
// already exactly the caller's:
// the function in, the mixed
// name set out.
// EQUIVALENCE: the same stores
// are collected in the same
// order, the same bits are
// ORed to the same fixpoint,
// the same names are declared
// mixed and propagated, and
// the same set is returned for
// NUM_LOCALS, exactly as
// before.

use super::{bare_local_is_for_counter, is_builtin, Expr, Func, Stmt};

pub(crate) fn prescan_numeric_dispatch(f: &Func) -> std::collections::HashSet<String> {
use std::collections::{HashMap,HashSet};
fn collect<'a>(ss: &'a [Stmt], out: &mut Vec<(&'a String,&'a Expr)>, decl: &mut HashSet<String>) {
    for s in ss { match s {
        Stmt::Local(_,id,e) => {decl.insert(id.clone());out.push((id,e));},
        Stmt::Assign(_,id,e) => out.push((id,e)),
        Stmt::If(_,_,a,b) => {collect(a,out,decl);collect(b,out,decl);},
        Stmt::While(_,_,b) | Stmt::For(_,_,_,_,_,b) => collect(b,out,decl),
        _ => {}
    }}
}
fn bits(e: &Expr,m: &HashMap<String,u8>) -> u8 {match e {
    Expr::Int(_) => 1, Expr::Float(..)|Expr::FloatV(..) => 2,
    Expr::Var(v) => *m.get(v).unwrap_or(&0),
    Expr::Bin(op,a,b) => {let a=bits(a,m);let b=bits(b,m);if a==0||b==0{0}else if (a|b)&4!=0{4}else if matches!(op,'/'|'%'|'^'){2}else{a|b}},
    Expr::Call(id,_) if is_builtin(id,"round") => 2,
    _ => 4,
}}
let mut stores=Vec::new();let mut declared=HashSet::new();collect(&f.stmts,&mut stores,&mut declared);
let counters:HashSet<String>=f.stmts.iter().enumerate().filter_map(|(si,s)|match s {Stmt::Local(_,id,Expr::Nil) if bare_local_is_for_counter(&f.stmts,si,id)=>Some(id.clone()),_=>None}).collect();
let mut m=HashMap::<String,u8>::new();
loop {let old=m.clone();for (id,e) in &stores {let b=if counters.contains(*id)&&matches!(e,Expr::Nil){1}else{bits(e,&m)};*m.entry((*id).clone()).or_default()|=b;}if old==m{break}}
let mut mixed:HashSet<String>=m.iter().filter(|(id,b)|**b==3 && declared.contains(*id)).map(|(id,_)|id.clone()).collect();
loop {let old=mixed.clone();for (id,e) in &stores {if mixed.contains(*id){if let Expr::Var(v)=e {if declared.contains(v)&&!counters.contains(v)&&matches!(m.get(v),Some(1|2|3)){mixed.insert(v.clone());}}}}if old==mixed{break}}
mixed
}
