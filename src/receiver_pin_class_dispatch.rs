// receiver_pin_class_dispatch,
// extracted from hbc.rs in round 371
// (2026-12-18). Split of src/hbc.rs,
// same method as rounds 14-370: the
// code moved verbatim, modulo a
// uniform four-space dedent (the span
// was the whole body of
// receiver_pin_class, one level
// shallower here). The inverse check
// in move371.py re-indents and
// compares 0 lines different, before
// writing hbc.rs. No blank or exempt
// lines in the body and no comment
// lines in it; the seven-line
// receiver-pinning comment above the
// signature stays in hbc.rs with the
// wrapper.
//
// FIFTH round of batch 367-376,
// accumulated uncommitted on
// ac29ab17 plus the rounds 367-370
// patch (batch 357-366; push
// confirmed in remote main as
// e825730 over 09467ea). Rounds
// accumulate locally in this batch;
// push preparation comes at batch
// close: transplant onto the
// then-current remote HEAD plus full
// re-verification, then push in
// chunks.
//
// Re-measured on that tree (hbc.rs
// 9,510 lines; census371.log in
// ~/workspace/hr-gate371/): below
// the pending giants emit_asm_inner
// 3,379, check_stmts 970 and
// real_main 628, compute_int_only
// stands alone at 27, data_store_
// check and alias_prepare tie at 25,
// finalize_threads and finalize_
// threads_windows tie at 24, and
// receiver_pin_class stands alone at
// 23, the smallest remaining span in
// this sweep.
//
// receiver_pin_class goes now as
// that smallest span and the
// smallest radius left: it only
// reads the CLASSES table (one
// borrow, held across the scan
// exactly as before) and returns a
// root index or the ambiguity error,
// while the 24 pair rewrites the
// whole emitted assembly (the
// Windows leg only reached on the
// Windows target) and the spans
// above write program-wide
// thread-locals (data_store_check
// writes DATA_OBJ, alias_prepare
// writes ALIAS_INFO, compute_int_
// only writes four of them plus
// unsafe raw pointers). Every call
// site keeps calling the hbc.rs
// wrapper with name and signature
// exact, so no caller changes: two
// in pin_params (send and send-set
// parameter pinning), one in
// type_expr_blocklit_hashlit and one
// in check_stmts (non-object Var
// receiver), and two in
// method_results (ambiguous
// parameter send registration).
//
// What it does: lowercase the
// member, scan every class in
// CLASSES order, and let each class
// owning the member as a method
// (method_lookup), DATA
// (data_lookup) or virtual
// ACCESS/ASSIGN (virtual_lookup)
// vote for its hierarchy root, the
// parent chain walked to the top.
// One root is Ok(Some(root)), no
// owner is Ok(None), and a second
// distinct root is the named
// ambiguity error, naming the member
// as passed (the parser has already
// lowered it) and the first two
// roots in table order; a third
// hierarchy is never named, the
// error returns at the second root.
// Measured bounds, kept as they are:
// a member owned only below the
// root (leaf method or DATA, or by
// two siblings) still pins to the
// root, and the checker then rejects
// it against the root class; an
// ambiguous method or
// virtual-vs-method send on a
// parameter is not this error at all
// in the measured programs, it
// dispatches dynamically through
// method_results and runs for both
// hierarchies, while an ambiguous
// DATA read rejects as a dynamic
// message with no method and an
// ambiguous DATA write rejects with
// this ambiguity error when the
// function only writes, or with the
// Dyn send-set error when it also
// reads the member back; a known or
// Dyn receiver of an ambiguous
// member runs untouched, the pin
// only judging parameter and
// non-object Var receivers; passing
// base and leaf instances to the
// same pinned parameter rejects at
// the callers as a dynamic value,
// separate parameters per class run
// and dispatch to the override.
//
// AUDIT: the return type is
// Result<Option<u32>, String>; the
// one early return (the ambiguity
// Err inside the CLASSES closure)
// returns from this dispatch exactly
// as it returned from
// receiver_pin_class, since the
// wrapper is a single tail call and
// the closure itself moves whole.
// There is one continue (a class not
// owning the member), no break, and
// the two loops (class scan, parent
// walk) move whole. No recursion:
// method_lookup, data_lookup and
// virtual_lookup are called in the
// same short-circuit order and
// number of times as before, each
// taking its own CLASSES borrow
// inside the outer one, exactly as
// before. The CLASSES declaration
// stays in hbc.rs; access is via
// super:: in the same order and
// number of times (once). No other
// thread-local or static is read or
// written and no declaration moves.
// Free names via super:: CLASSES,
// data_lookup, method_lookup and
// virtual_lookup.
//
// DESIGN (whole body as one
// helper): the owner scan, the root
// walk and the ambiguity judgement
// are one pinning contract;
// splitting them would publish a
// partial vote or a root without
// the error that bounds it. The
// whole-body input is already
// exactly the judgement's: a member
// name in, a root, none or the
// ambiguity out.
//
// EQUIVALENCE: the same classes
// vote for the same roots in the
// same order, the same root or none
// is returned, and the same
// ambiguity error with the same
// names leaves at the same second
// root, exactly as before.

use super::{data_lookup, method_lookup, virtual_lookup, CLASSES};

// B14A fix01: the root is a valid receiver only if it actually owns the
// member. For a single declaring branch, pin to its highest owning class;
// all of that class's descendants inherit the compatible member layout.
// Multiple independent branches of the same hierarchy retain the former
// root-based rejection (we cannot select a sibling from the member alone).
pub(crate) fn receiver_pin_class_dispatch(member: &str) -> Result<Option<u32>, String> {
    let lm = member.to_lowercase();
    CLASSES.with(|c| {
        let table = c.borrow();
        let owns = |ci: u32| {
            method_lookup(ci, &lm).is_some() || data_lookup(ci, &lm).is_some()
                || virtual_lookup(ci, &lm).is_some()
        };
        let mut root: Option<u32> = None;
        let mut declaring: Option<u32> = None;
        let mut independent_branches = false;
        for ci in 0..table.len() as u32 {
            if !owns(ci) { continue; }
            let mut r = ci;
            while let Some(p) = table[r as usize].parent { r = p; }
            match root {
                None => root = Some(r),
                Some(x) if x == r => {}
                Some(x) => {
                    return Err(format!(
                        "`:{}` is ambiguous in this increment: the hierarchies rooted at `{}` and `{}` both own it (Harbour resolves the member at runtime; pin the receiver to one hierarchy first)",
                        member, table[x as usize].name, table[r as usize].name
                    ));
                }
            }
            let mut owner = ci;
            while let Some(p) = table[owner as usize].parent {
                if !owns(p) { break; }
                owner = p;
            }
            match declaring {
                None => declaring = Some(owner),
                Some(x) if x == owner => {},
                Some(_) => independent_branches = true,
            }
        }
        // Qualified parser-internal sends preserve the old lexical rules.
        if independent_branches || lm.starts_with('@') { Ok(root) } else { Ok(declaring) }
    })
}

#[cfg(test)]
mod receiver_pin_tests {
    use super::*;
    use crate::ClassInfo;

    fn cls(name: &str, parent: Option<u32>, methods: &[&str], data: &[&str]) -> ClassInfo {
        ClassInfo {
            name: name.into(), parent, own_start: 0, ndatas: data.len() as u32,
            datas: data.iter().enumerate().map(|(i, n)| (n.to_string(), i as u32)).collect(),
            slots: methods.iter().map(|n| (n.to_string(), n.to_string())).collect(),
            virtuals: vec![], inline_methods: Default::default(), ctor: None, inits: vec![],
        }
    }

    #[test]
    fn highest_actual_owner_inherited_root_and_leaf() {
        CLASSES.with(|t| *t.borrow_mut() = vec![
            cls("Database", None, &["connected"], &[]),
            cls("Dbf", Some(0), &["connected", "enterarea"], &["alias"]),
            cls("DerivedDbf", Some(1), &["connected", "enterarea"], &[]),
            cls("Ado", Some(0), &["connected"], &[]),
        ]);
        assert_eq!(receiver_pin_class_dispatch("EnterArea"), Ok(Some(1)));
        assert_eq!(receiver_pin_class_dispatch("CONNECTED"), Ok(Some(0)));
        assert_eq!(receiver_pin_class_dispatch("alias"), Ok(Some(1)));
        assert_eq!(receiver_pin_class_dispatch("none"), Ok(None));
    }

    #[test]
    fn sibling_and_unrelated_ambiguity_remains_bounded() {
        CLASSES.with(|t| *t.borrow_mut() = vec![
            cls("Base", None, &[], &[]),
            cls("Left", Some(0), &["leaf"], &[]),
            cls("Right", Some(0), &["leaf"], &[]),
            cls("Other", None, &["unique"], &[]),
        ]);
        assert_eq!(receiver_pin_class_dispatch("leaf"), Ok(Some(0)));
        CLASSES.with(|t| t.borrow_mut()[3].slots.push(("leaf".into(), "leaf".into())));
        assert!(receiver_pin_class_dispatch("leaf").unwrap_err().contains("hierarchies rooted at `Base` and `Other`"));
    }
}
