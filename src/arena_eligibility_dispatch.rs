// arena_eligibility_dispatch, extracted from
// hbc.rs in round 279 (2026-12-12). Split of
// src/hbc.rs, same method as rounds 14-278: the
// code moved verbatim, modulo a uniform
// four-space dedent (the span was the whole body
// of arena_eligibility, one level shallower
// here). No exempt lines: no blank lines, no
// column-0 lines, no line ending with a
// backslash (so no backslash continuation can
// be touched), no odd-quote lines and no raw
// or multiline string literals. The inverse
// check in move279.py re-indents and compares
// 0 lines different, before writing hbc.rs.
// Re-measured after round 278: arena_eligibility
// is 63 lines (a six-line signature, a 56-line
// body and the closing brace) with one external
// call line, in real_main, passing the escape
// reports and the HBC_ARENA_DUMP flag; the
// wrapper keeps the multi-line signature, name
// and type that call uses. There is no
// recursion.
// The span is the arena eligibility decision:
// per function it groups the escape report's
// entries by union class and admits a class
// only when every member is a NoEsc, non-param,
// StrOwn, non-crossing local with no bad
// producer, no concat operand and no loop
// control variable. A class whose members are
// all declared in the same single loop and not
// mentioned after that loop routes to the
// per-iteration loop zone (members and loop
// head recorded); every other admitted class
// routes to the function zone. The EligW walk
// that collects bad producers, concat operands,
// mentions and loop declarations stays in
// hbc.rs; this span only consumes it.
// Alternatives studied and left: real_main
// (393) still needs a non-self-referential span
// (pos borrows args / default_output);
// check_stmts (935) still needs the
// enum-observe design for its post-match
// observe; emit_asm_inner is the large
// remaining span and would need a separable
// contiguous sub-span study.
// DESIGN (whole body as one helper): the
// decision is one loop over functions and
// classes sharing the type map, the EligW
// walker state and the arena record being
// built; splitting any guard out would thread
// those through a new signature for no gain.
// The whole body inputs are already exactly
// the caller's: funcs, sigs, reports and the
// dump flag in, the per-function arena map
// out.
// EQUIVALENCE: every statement runs in the
// original order exactly once; nothing is
// evaluated in the caller beyond passing the
// same references and flag. There is no early
// return and no break; the five continue
// statements all continue loops inside the
// moved body (four class guards and the
// loop-zone admission), so they keep their
// targets. The closures moved verbatim with
// the body and capture only body locals (the
// walker state, the class members, the loop
// end). The only side effect is the dump
// eprintln, in the same order and under the
// same flag. No thread-locals or statics are
// touched here: the caller stores the returned
// map. HashMap iteration order is unchanged:
// same maps, same insertion order, same code.
// Free names via super::: types Func, Sig,
// EscReport, ArenaFn, EscEntry, EscClass, Ty,
// CgLocal, EligW.
// NAME SHARING: module and fn share the name,
// so the caller qualifies to the module path
// (round-200 precedent).
// ROUND 281 (behaviour fix, not a split): the
// loop-zone admission accumulated loop_members
// by insert, so two eligible classes sharing
// one loop overwrote each other and only one
// class received the per-iteration NIL-clear,
// the winner following HashMap iteration order
// (round-279 finding). Members now accumulate
// per loop head and are reordered by
// escape-report position, so every class is
// cleared and the order is deterministic.

use super::{ArenaFn, CgLocal, EligW, EscClass, EscEntry, EscReport, Func, Sig, Ty};

pub(crate) fn arena_eligibility_dispatch(
    funcs: &[Func],
    sigs: &[Sig],
    reports: &[EscReport],
    dump: bool,
) -> std::collections::HashMap<String, ArenaFn> {
let mut out = std::collections::HashMap::new();
for (f, rep) in funcs.iter().zip(reports.iter()) {
    let tymap: std::collections::HashMap<String, Option<Ty>> =
        rep.entries.iter().map(|e| (e.name.clone(), e.ty)).collect();
    // Group members per union class; the class is eligible only when
    // EVERY member qualifies (the payload moves freely among them).
    let mut classes: std::collections::HashMap<String, Vec<&EscEntry>> = std::collections::HashMap::new();
    for e in &rep.entries { classes.entry(e.root.clone()).or_default().push(e); }
    let env: Vec<CgLocal> = rep.entries.iter()
        .map(|e| CgLocal { name: e.name.clone(), ty: e.ty.unwrap_or(Ty::Dyn), off: 0 }).collect();
    let mut w = EligW {
        tymap: &tymap, env, sigs,
        bad_producer: std::collections::HashSet::new(),
        concat_ops: std::collections::HashSet::new(),
        mentions: Vec::new(),
        loop_decls: std::collections::HashMap::new(),
        loop_vars: std::collections::HashSet::new(),
        declared: f.params.iter().cloned().collect(),
    };
    w.walk(&f.stmts, &mut Vec::new());
    let mut arena = ArenaFn::default();
    for (_root, members) in classes {
        if !members.iter().all(|m| m.class == EscClass::NoEsc && !m.is_param
            && m.ty == Some(Ty::StrOwn) && !m.crosses_scope) { continue; }
        if members.iter().any(|m| w.bad_producer.contains(&m.name)) { continue; }
        if members.iter().any(|m| w.concat_ops.contains(&m.name)) { continue; }
        if members.iter().any(|m| w.loop_vars.contains(&m.name)) { continue; }
        let loop_members: Vec<&&EscEntry> = members.iter().filter(|m| w.loop_decls.contains_key(&m.name)).collect();
        // Per-iteration routing is exact only when EVERY member is
        // declared inside the SAME single loop: Harbour re-initializes
        // a body-local on each iteration, which the rewind's NIL-clear
        // reproduces. A member declared outside the loop would keep
        // its Harbour value across iterations, so a mixed class takes
        // the function zone instead.
        let same_loop = !loop_members.is_empty() && loop_members.len() == members.len()
            && loop_members.iter().map(|m| w.loop_decls[&m.name])
                .collect::<std::collections::HashSet<_>>().len() == 1;
        if same_loop {
            let (head, end) = w.loop_decls[&loop_members[0].name];
            let used_after = members.iter().any(|m|
                w.mentions.iter().any(|(n, l)| *n == m.name && *l > end));
            if !used_after {
                for m in &members { arena.loop_zone.insert(m.name.clone()); }
                arena.loops.insert(head);
                // Accumulate across classes sharing this loop head
                // (round 281): inserting replaced the previous
                // class's members, so only one class got the
                // per-iteration NIL-clear and which one depended on
                // HashMap iteration order.
                arena.loop_members.entry(head).or_default()
                    .extend(members.iter().map(|m| m.name.clone()));
                continue;
            }
        }
        for m in members { arena.fn_zone.insert(m.name.clone()); }
    }
    // Deterministic NIL-clear order (round 281): classes are
    // visited in HashMap order, so accumulated members are
    // reordered by their escape-report position. For a single
    // class this is the order already stored (members were
    // grouped in report order), so only multi-class loops change.
    let order: std::collections::HashMap<&str, usize> =
        rep.entries.iter().enumerate().map(|(i, e)| (e.name.as_str(), i)).collect();
    for mems in arena.loop_members.values_mut() {
        mems.sort_by_key(|n| order[n.as_str()]);
    }
    if dump && arena.any() {
        eprintln!("arena {}: fn-zone {:?} loop-zone {:?} loops {:?}", f.name, arena.fn_zone, arena.loop_zone, arena.loops);
    }
    out.insert(f.name.clone(), arena);
}
out
}
