// SPDX-License-Identifier: MIT
//! Split only an unaliased local's straight-line object-enumeration lifetimes.
use super::{class_find, class_is_a, collect_declared, expr_mentions, stmt_mentions, Expr, Func, Stmt};

fn constructor(e: &Expr) -> Option<u32> {
    if let Expr::Call(class, args) = e {
        if args.is_empty() { return class_find(class); }
    }
    if let Expr::Send(receiver, method, args) = e {
        if method.eq_ignore_ascii_case("new") && args.is_empty() {
            if let Expr::Call(class, args) = &**receiver {
                if args.is_empty() { return class_find(class); }
            }
        }
    }
    None
}

pub(super) fn lower(f: &mut Func) {
    let names: Vec<String> = f.stmts.iter().filter_map(|s| match s {
        Stmt::Local(_, id, e) if matches!(e, Expr::Nil) || constructor(e).is_some() => Some(id.clone()),
        _ => None,
    }).collect();
    let mut taken: std::collections::HashSet<String> = f.params.iter().cloned().collect();
    collect_declared(&f.stmts, &mut taken);
    let mut serial = 0;
    for name in names {
        let mut decl = false;
        let mut classes = Vec::new();
        let mut writes = Vec::new();
        let mut loops = Vec::new();
        let mut used = false;
        let mut blocked = f.params.contains(&name) || f.dyn_names.contains(&name);
        for (i, st) in f.stmts.iter().enumerate() {
            match st {
                Stmt::Local(_, id, e) if *id == name && !decl => {
                    decl = true;
                    if let Some(class) = constructor(e) { classes.push(class); }
                }
                Stmt::Assign(_, id, e) if *id == name && decl && !expr_mentions(e, &name) => {
                    if let Some(class) = constructor(e) {
                        if !classes.is_empty() && !used { blocked = true; break; }
                        writes.push((i, classes.len()));
                        classes.push(class);
                        used = false;
                    } else { blocked = true; break; }
                }
                Stmt::ForEach(_, val, Expr::Var(id), body, _) if *id == name && decl
                    && !classes.is_empty() && *val != name
                    && !body.iter().any(|s| stmt_mentions(s, &name)) => {
                    loops.push((i, classes.len()-1));
                    used = true;
                }
                _ if stmt_mentions(st, &name) => { blocked = true; break; }
                _ => {}
            }
        }
        if blocked || !used || !classes.iter().any(|&a| classes.iter().any(|&b|
            a != b && !class_is_a(a,b) && !class_is_a(b,a))) { continue; }

        let mut slots = vec![name.clone()];
        for _ in 1..classes.len() {
            loop {
                serial += 1;
                let slot = format!("__hbc_foreach_epoch_{serial}");
                if !f.stmts.iter().any(|s| stmt_mentions(s, &slot)) && taken.insert(slot.clone()) {
                    slots.push(slot);
                    break;
                }
            }
        }
        for (i, epoch) in loops {
            if let Stmt::ForEach(_, _, coll, _, _) = &mut f.stmts[i] {
                *coll = Expr::Var(slots[epoch].clone());
            }
        }
        for (i, epoch) in writes.into_iter().rev() {
            if epoch == 0 { continue; } // The first write to a bare LOCAL stays a write.
            if let Stmt::Assign(line, _, rhs) = &mut f.stmts[i] {
                let line = *line;
                let value = std::mem::replace(rhs, Expr::Nil);
                f.stmts[i] = Stmt::Local(line, slots[epoch].clone(), value);
                // Evaluate the new constructor before dropping the old owner,
                // as ordinary object assignment does. Epilogue sees a null slot.
                f.stmts.insert(i+1, Stmt::Assign(line, slots[epoch-1].clone(), Expr::Nil));
            }
        }
    }
}
