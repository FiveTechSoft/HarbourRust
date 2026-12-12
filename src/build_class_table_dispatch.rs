// build_class_table_dispatch, extracted from
// hbc.rs in round 268 (2026-12-12). Split of
// src/hbc.rs, same method as rounds 14-267: the
// code moved verbatim, modulo a uniform
// four-space dedent (the span was the whole body
// of build_class_table, one level shallower
// here). No exempt lines: no blank lines, no
// column-0 lines, no line ending with a
// backslash (so no backslash continuation can
// be touched), no odd-quote lines and no raw
// or multiline string literals. The inverse
// check in move268.py re-indents and compares
// 0 lines different, before writing hbc.rs.
// Re-measured after round 267:
// build_class_table is 156 lines (body 154)
// with one call line, in real_main_prepare
// (which imports build_class_table via super::
// and keeps resolving to the wrapper below); no
// other callers and no recursion of
// build_class_table itself. The span is the
// whole flat-class-table build: stable-DFS
// declaration ordering (parent declared later
// allowed, cycles and unknown parents named),
// duplicate class/DATA rejection, flat DATA
// offsets from the parent's ndatas, inherited
// slots/virtuals/inline_methods/ctor cloning,
// scalar-only DATA INIT validation, declared-
// vs-defined method cross-checks, virtual-slot
// override patching, SETGET virtual merge with
// DATA-collision and route validation, and
// default/synthesized New (with the Init-chain
// rule) plus ctor binding.
// Alternatives studied and left: real_main
// (393) still needs a non-self-referential span
// (pos borrows args / default_output);
// check_stmts (935) still needs the
// enum-observe design for its post-match
// observe; cg_expr_inner (141, one call line in
// hbc.rs plus six in extracted modules) is a
// clean whole-body candidate but smaller.
// build_class_table goes now because it is the
// largest remaining clean whole-body
// candidate, like layout_locals (round 267)
// and the whole-body rounds before it.
// DESIGN (whole body as one helper): the flat
// layout indices, slot order and error order
// are one contract, so splitting the phases
// would scatter it across files. The whole
// body is 154 lines and its inputs and output
// are already exactly the caller's: decls and
// methods in, Result<Vec<ClassInfo>, String>
// out. The caller keeps the fn name and type
// the real_main_prepare call line uses and one
// delegating line. The nested order fn and its
// two recursive call lines move with the span
// unchanged, still resolving to the nested fn
// itself, exactly as before.
// EQUIVALENCE: every statement runs in the
// original order exactly once; nothing is
// evaluated in the caller beyond passing the
// same references. The 13 returns keep their
// destination (the helper's Result is the
// wrapper's Result, returned unchanged); the
// single break keeps its target (the
// ancestor-walk while for the virtual/DATA
// clash check); there is no continue. No
// thread-locals are read or written in the
// span; side effects are only the returned
// table or the named error. Closures in the
// span capture only locals of the span itself,
// as before.
// FREE NAMES: types ClassDecl, ClassInfo,
// Expr, MethodDef; fn class_init_scalar_ok.
// All resolve via super::. NAME SHARING:
// module and fn share the name, so the caller
// qualifies to the module path (round-200
// precedent).

use super::{
    class_init_scalar_ok, ClassDecl, ClassInfo,
    Expr, MethodDef,
};

pub(crate) fn build_class_table_dispatch(decls: &[ClassDecl], methods: &[MethodDef]) -> Result<Vec<ClassInfo>, String> {
// Resolve declarations before assigning flat layout indices. Stable DFS
// keeps ordinary source order while allowing a parent declared later.
fn order<'a>(i: usize, ds: &'a [ClassDecl], state: &mut [u8], out: &mut Vec<&'a ClassDecl>) -> Result<(), String> {
    if state[i] == 2 { return Ok(()); }
    if state[i] == 1 { return Err(format!("inheritance cycle involving class `{}`", ds[i].name)); }
    state[i] = 1;
    if let Some(p) = &ds[i].parent {
        let j = ds.iter().position(|d| d.name.eq_ignore_ascii_case(p))
            .ok_or_else(|| format!("class `{}` inherits from unknown class `{}` (declare the parent before the child in this increment)", ds[i].name, p))?;
        order(j, ds, state, out)?;
    }
    state[i] = 2;
    out.push(&ds[i]);
    Ok(())
}
let mut ordered = Vec::new();
let mut state = vec![0; decls.len()];
for i in 0..decls.len() {
    if decls[..i].iter().any(|d| d.name.eq_ignore_ascii_case(&decls[i].name)) {
        return Err(format!("duplicate class `{}`", decls[i].name));
    }
    order(i, decls, &mut state, &mut ordered)?;
}
let mut table: Vec<ClassInfo> = Vec::new();
for d in ordered {
    let key = d.name.to_lowercase();
    if table.iter().any(|c| c.name.to_lowercase() == key) {
        return Err(format!("duplicate class `{}`", d.name));
    }
    let (parent, own_start) = match &d.parent {
        None => (None, 0u32),
        Some(pn) => {
            let pl = pn.to_lowercase();
            match table.iter().position(|c| c.name.to_lowercase() == pl) {
                Some(pi) => (Some(pi as u32), table[pi].ndatas),
                None => return Err(format!("class `{}` inherits from unknown class `{}` (declare the parent before the child in this increment)", d.name, pn)),
            }
        }
    };
    let mut datas: Vec<(String, u32)> = Vec::new();
    let mut inits: Vec<(u32, Expr)> = Vec::new();
    let mut slots: Vec<(String, String)> = match parent {
        Some(pi) => table[pi as usize].slots.clone(),
        None => Vec::new(),
    };
    let mut virtuals: Vec<(String, Option<String>, Option<String>)> = match parent {
        Some(pi) => table[pi as usize].virtuals.clone(),
        None => Vec::new(),
    };
    let mut inline_methods: std::collections::HashSet<String> = match parent {
        Some(pi) => table[pi as usize].inline_methods.clone(),
        None => std::collections::HashSet::new(),
    };
    let mut ctor = match parent { Some(pi) => table[pi as usize].ctor.clone(), None => None };
    for (dn, init) in &d.datas {
        let dl = dn.to_lowercase();
        if datas.iter().any(|(x, _)| *x == dl) {
            return Err(format!("class `{}`: duplicate DATA `{}`", d.name, dn));
        }
        // A DATA may share a method's name (cl10: the method wins on
        // reads). Declaration allowed, like Harbour.
        if let Some(e) = init {
            if !class_init_scalar_ok(e) {
                return Err(format!("class `{}`: DATA `{}` INIT is scalar-only in this increment (no arrays, hashes, codeblocks or message sends)", d.name, dn));
            }
        }
        if let Some(e) = init {
            inits.push((own_start + datas.len() as u32, e.clone()));
        }
        datas.push((dl, own_start + datas.len() as u32));
    }
    for (mn, _params, is_ctor) in &d.methods {
        let ml = mn.to_lowercase();
        let fname = format!("{}__{}", d.name, mn);
        if !methods.iter().any(|m| m.class_name.eq_ignore_ascii_case(&d.name) && m.f.name.eq_ignore_ascii_case(&fname)) {
            return Err(format!("class `{}`: METHOD `{}` declared but never defined", d.name, mn));
        }
        if let Some(pos) = slots.iter().position(|(x, _)| *x == ml) {
            slots[pos].1 = fname.clone(); // virtual override (cl13): patch in place, slot unchanged
        } else {
            slots.push((ml, fname.clone()));
        }
        if *is_ctor { ctor = Some(fname); }
    }
    for m in methods.iter().filter(|m| m.class_name.eq_ignore_ascii_case(&d.name)) {
        let ml = m.f.name.splitn(2, "__").nth(1).unwrap_or("").to_lowercase();
        if !d.methods.iter().any(|(mn, _, _)| mn.to_lowercase() == ml) {
            return Err(format!("class `{}`: METHOD `{}` defined but never declared in the class", d.name, ml));
        }
    }
    inline_methods.extend(d.inline_methods.iter().cloned());
    // SETGET: validate and merge the own virtual members. A route must
    // resolve to a declared method of the hierarchy (an unresolved route
    // fails the Harbour build; oracle sg_meth is the METHOD-clause case
    // routing to an INLINE method, which Harbour cannot link).
    for (vn, g, s, _scope) in &d.virtuals {
        {
            let mut clash = datas.iter().any(|(dn, _)| dn == vn);
            let mut cur = parent;
            while let Some(pi) = cur {
                if table[pi as usize].datas.iter().any(|(dn, _)| dn == vn) { clash = true; break; }
                cur = table[pi as usize].parent;
            }
            if clash {
                return Err(format!("class `{}`: virtual member `{}` collides with a DATA of the same name (the oracle build accepts the redeclaration, probe sgb6; named rejection)", d.name, vn));
            }
        }
        for (routed, via_kw) in [g, s].into_iter().flatten() {
            if !slots.iter().any(|(sn, _)| sn == routed) {
                return Err(format!("class `{}`: virtual member `{}` routes to method `{}`, which is not declared in the hierarchy (Harbour fails the program at link time)", d.name, vn, routed));
            }
            if *via_kw && inline_methods.contains(routed) {
                return Err(format!("class `{}`: virtual member `{}` routes via METHOD to the INLINE method `{}`; Harbour cannot link it (oracle sg_meth: undefined reference) - not in this increment", d.name, vn, routed));
            }
        }
        let (g, s) = (g.clone().map(|(r, _)| r), s.clone().map(|(r, _)| r));
        match virtuals.iter_mut().find(|(n, _, _)| n == vn) {
            Some(v) => {
                if g.is_some() { v.1 = g; }
                if s.is_some() { v.2 = s; }
            }
            None => virtuals.push((vn.clone(), g, s)),
        }
    }
    // Default constructor (Harbour: every class answers New even
    // without a declared one): when neither this class nor its
    // ancestors carry a `new` slot, add one bound to a synthesized
    // `ClassName__new` whose body is `return Self`; main() materializes
    // the Func. An explicit CONSTRUCTOR under another name stays the
    // typing constructor.
    // C11: Harbour's default New calls Init with the same arguments (a user-defined New replaces
    // the default one and Init is then NOT called; oracle probes a1/a2). A class whose chain has an
    // Init gets its own synthesized New (static `Self:Init(...)`, so a child's override is honoured).
    let new_pos = slots.iter().position(|(x, _)| x == "new");
    let has_init = slots.iter().any(|(x, _)| x == "init");
    let user_new = match new_pos {
        Some(p) => methods.iter().any(|m| m.f.name.eq_ignore_ascii_case(&slots[p].1)),
        None => false,
    };
    if new_pos.is_none() || (has_init && !user_new) {
        let fname = format!("{}__new", d.name);
        match new_pos {
            Some(p) => {
                if ctor.as_deref() == Some(slots[p].1.as_str()) { ctor = Some(fname.clone()); }
                slots[p].1 = fname.clone();
            }
            None => slots.push(("new".to_string(), fname.clone())),
        }
        if ctor.is_none() { ctor = Some(fname); }
    }
    let ndatas = own_start + datas.len() as u32;
    table.push(ClassInfo { name: d.name.clone(), parent, own_start, ndatas, datas, slots, virtuals, inline_methods, ctor, inits });
}
Ok(table)
}
