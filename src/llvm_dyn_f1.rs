// SPDX-License-Identifier: MIT
//! Closed, opt-in LLVM experiment. Numeric cells have no heap ownership or
//! user-call ABI. Reuse the project's lexer/parser and Linux output sidecar.
use super::{
    parse_units, real_main_emit, stmt_line, tokenizer, CmpOp, Expr, Func, Stmt, Target, Tok,
};
use std::collections::BTreeMap;
use std::fmt::Write as _;

fn reject(line: usize, reason: &str) -> String {
    format!("line {line}: {reason}")
}

pub(super) fn compile(
    src: &str,
    origins: &[(String, usize)],
    output: &str,
    traced: bool,
    loops: bool,
    branches: bool,
    calls: bool,
    leaf_flow: bool,
    for_driver: bool,
    recursive: bool,
) -> Result<(), String> {
    // The full parser rewrites some constructs and folds constant subtrees.
    // Check the source token surface first so a rewrite cannot admit them.
    let mut header = false;
    let mut ended = false;
    let mut leaf = false;
    for (i, raw) in src.lines().enumerate() {
        let line = i + 1;
        let tokens = tokenizer::tokenize(raw, line)?;
        if tokens.is_empty() {
            continue;
        }
        if !header {
            if !matches!(&tokens[..], [Tok::KwFunction, Tok::Ident(n), Tok::LParen, Tok::RParen] if n == "main")
            {
                return Err(reject(line, "expected a single parameterless Main"));
            }
            header = true;
            continue;
        }
        if ended
            && calls
            && !leaf
            && matches!(&tokens[..], [Tok::KwFunction, Tok::Ident(n), Tok::LParen, Tok::Ident(_), Tok::RParen] if n != "main")
        {
            leaf = true;
            ended = false;
            continue;
        }
        if ended {
            return Err(reject(line, "statements after RETURN are outside F1"));
        }
        let (rest, condition) = match &tokens[..] {
            [Tok::KwFor, Tok::Ident(_), Tok::Assign, bounds @ ..] if for_driver && !leaf => {
                fn signed_literal(ts: &[Tok]) -> bool {
                    matches!(ts, [Tok::Int(_)] | [Tok::Minus, Tok::Int(_)])
                }
                let split = bounds.iter().position(|t| *t == Tok::KwTo).ok_or_else(|| {
                    reject(
                        line,
                        "F6 requires literal integer FOR bounds and implicit STEP",
                    )
                })?;
                if !signed_literal(&bounds[..split]) || !signed_literal(&bounds[split + 1..]) {
                    return Err(reject(
                        line,
                        "F6 requires literal integer FOR bounds and implicit STEP",
                    ));
                }
                for (side, tokens) in [("lower", &bounds[..split]), ("upper", &bounds[split + 1..])]
                {
                    let signed_min = match tokens {
                        [Tok::Minus, Tok::Int(n)] => n.parse::<u64>() == Ok(1u64 << 63),
                        [Tok::Int(n)] => n.parse::<i64>() == Ok(i64::MIN),
                        _ => false,
                    };
                    if signed_min {
                        return Err(reject(
                            line,
                            &format!("F6 excludes i64::MIN as the {side} FOR bound"),
                        ));
                    }
                }
                continue;
            }
            [Tok::KwNext] if for_driver && !leaf => continue,
            [Tok::KwIf, rest @ ..] if branches => (rest, true),
            [Tok::KwElse | Tok::KwEndif] if branches => continue,
            [Tok::KwWhile, rest @ ..] if loops => (rest, true),
            [Tok::Ident(verb), Tok::KwWhile, rest @ ..] if loops && verb == "do" => (rest, true),
            [Tok::KwEnddo] if loops => continue,
            [Tok::IncTok, Tok::Ident(_)] if loops => continue,
            [Tok::Ident(_), Tok::Assign, Tok::Ident(_), Tok::LParen, Tok::Ident(_), Tok::Minus, Tok::Int(k), Tok::RParen]
                if recursive && leaf && matches!(k.as_str(), "1" | "2") =>
            {
                continue
            }
            [Tok::KwReturn, Tok::Ident(_)] if leaf => {
                ended = true;
                continue;
            }
            [Tok::Ident(_), Tok::Assign, Tok::Ident(_), Tok::LParen, Tok::Ident(_), Tok::RParen]
                if calls && !leaf =>
            {
                continue
            }
            [Tok::KwReturn] if !leaf => {
                ended = true;
                continue;
            }
            [Tok::KwLocal | Tok::Question, rest @ ..] | [Tok::Ident(_), Tok::Assign, rest @ ..] => {
                (rest, false)
            }
            _ => {
                return Err(reject(
                    line,
                    "only numeric LOCAL, assignment, ?, and bare RETURN are supported",
                ))
            }
        };
        if !rest.iter().all(|t| {
            (condition && matches!(t, Tok::Lt))
                || matches!(
                    t,
                    Tok::Ident(_) | Tok::Int(_) | Tok::Plus | Tok::Minus | Tok::Comma | Tok::Assign
                )
        }) {
            return Err(reject(
                line,
                "only decimal-free integers, local copies and + / - are supported",
            ));
        }
        for (index, token) in rest.iter().enumerate() {
            let Tok::Int(raw) = token else { continue };
            if raw.parse::<i64>().is_ok() {
                continue;
            }
            // The only oversized magnitude admitted by F1 is 2^63 as
            // the operand of a unary minus. The shared parser already
            // represents that signed source spelling as a dec-0 Float.
            let unary_minus = index > 0
                && rest[index - 1] == Tok::Minus
                && (index == 1
                    || matches!(rest[index - 2], Tok::Assign | Tok::Plus | Tok::Minus)
                    || (condition && rest[index - 2] == Tok::Lt));
            if !unary_minus || raw.parse::<u64>() != Ok(1u64 << 63) {
                return Err(reject(line, "integer outside signed 64-bit range"));
            }
        }
    }
    if !ended {
        return Err("expected a closing bare RETURN".into());
    }
    let prog = parse_units(src, true)?;
    let (main, helper) = match (&prog.funcs[..], calls) {
        ([main], false | true) if !leaf => (main, None),
        ([main, helper], true) if leaf && !helper.init && helper.params.len() == 1 => {
            (main, Some(helper))
        }
        _ => return Err("expected Main and, in F4 only, one optional numeric leaf".into()),
    };
    if main.init
        || main.name != "main"
        || !main.params.is_empty()
        || !prog.classes.is_empty()
        || !prog.methods.is_empty()
        || !prog.externs.is_empty()
    {
        return Err("expected a single parameterless Main with numeric locals".into());
    }
    if recursive {
        let f = helper.ok_or("F7 requires one recursive function")?;
        validate_binary_recursion(f)?;
    }
    let ir = emit(
        &main.stmts,
        origins,
        traced,
        loops,
        branches,
        helper,
        leaf_flow,
        for_driver,
        recursive,
    )?;
    let mut runtime = real_main_emit::llvm_runtime(Target::Linux);
    runtime.push_str("\n.globl hbc_trace_top\n.text\nhbc_aclone_alloc:\n    jmp hbc_alloc\n");
    if recursive {
        runtime.push_str("\n.section .rodata\n.Lf7_limit:\n    .ascii \"Limit: F7 requires an integer recursive argument no larger than 24\\n\"\n.Lf7_limit_end:\n.text\n.globl rt_f7_limit\nrt_f7_limit:\n    lea .Lf7_limit(%rip), %rax\n    mov $(.Lf7_limit_end-.Lf7_limit), %edx\n    sub $8, %rsp\n    call hbc_print_str\n    jmp hbc_panic_exit\n");
    }
    std::fs::write(format!("{output}.runtime.s"), runtime).map_err(|e| e.to_string())?;
    std::fs::write(output, ir).map_err(|e| e.to_string())
}

// Prove this cut has an unchanged parameter, a base case, and only two
// strictly decreasing self-calls. Do not infer termination for other ASTs.
fn validate_binary_recursion(f: &Func) -> Result<(), String> {
    let fail = || {
        "F7 requires an unchanged parameter, n < 2 base case, two decreasing self-calls, and a final local return".to_string()
    };
    let param = &f.params[0];
    let [decls @ .., Stmt::If(_, Expr::Cmp(CmpOp::Lt, p, two), yes, no), Stmt::Ret(_, Some(Expr::Var(ret)))] =
        &f.stmts[..]
    else {
        return Err(fail());
    };
    if !matches!(&**p, Expr::Var(p) if p == param)
        || !matches!(&**two, Expr::Int(n) if n == "2")
        || ret == param
    {
        return Err(fail());
    }
    if !decls
        .iter()
        .all(|s| matches!(s, Stmt::Local(_, id, Expr::Int(n)) if id != param && n == "0"))
    {
        return Err(fail());
    }
    if !matches!(&yes[..], [Stmt::Assign(_, dest, Expr::Var(src))] if dest == ret && src == param) {
        return Err(fail());
    }
    let [Stmt::Assign(_, a, Expr::Call(fa, aa)), Stmt::Assign(_, b, Expr::Call(fb, ab)), Stmt::Assign(_, dest, Expr::Bin('+', left, right))] =
        &no[..]
    else {
        return Err(fail());
    };
    let decreases_by = |args: &[Expr], by: &str| {
        matches!(args,
        [Expr::Bin('-', p, k)] if matches!(&**p, Expr::Var(p) if p == param) && matches!(&**k, Expr::Int(k) if k == by))
    };
    if a == b
        || a == param
        || b == param
        || a == ret
        || b == ret
        || dest != ret
        || fa != &f.name
        || fb != &f.name
        || !decreases_by(aa, "1")
        || !decreases_by(ab, "2")
        || !matches!(&**left, Expr::Var(n) if n == a)
        || !matches!(&**right, Expr::Var(n) if n == b)
    {
        return Err(fail());
    }
    Ok(())
}

#[derive(Default)]
struct Emitter {
    next: usize,
    ir: String,
    text: String,
    slots: BTreeMap<String, String>,
    callee: Option<String>,
    leaf_name: Option<String>,
    for_driver: bool,
    in_for: bool,
    recursive: bool,
}

impl Emitter {
    fn temp(&mut self, inst: impl std::fmt::Display) -> String {
        self.next += 1;
        let dest = format!("%f1_{}", self.next);
        writeln!(self.ir, "  {dest} = {inst}").unwrap();
        dest
    }

    fn value(&mut self, e: &Expr, line: usize) -> Result<String, String> {
        match e {
            Expr::Int(raw) => {
                let n = raw
                    .parse::<i64>()
                    .map_err(|_| reject(line, "integer outside signed 64-bit range"))?;
                let len = n.to_string().len();
                let width = if n < 0 {
                    if len <= 10 {
                        10
                    } else {
                        20
                    }
                } else {
                    10.max(len + 1)
                };
                Ok(format!("{{ i64 {n}, i8 {width}, i1 false }}"))
            }
            // Only integer tokens reach this lowering. The shared parser
            // folds integer + / - overflow into a dec-0 FloatV. Source
            // decimal literals and other operators failed the token gate.
            Expr::FloatV(bits, 0) if f64::from_bits(*bits).is_finite() => {
                Ok(format!("{{ i64 {bits}, i8 0, i1 true }}"))
            }
            Expr::Float(raw, 0) if raw.parse::<i64>() == Ok(i64::MIN) => {
                let bits = (i64::MIN as f64).to_bits();
                Ok(format!("{{ i64 {bits}, i8 0, i1 true }}"))
            }
            Expr::Var(name) => {
                let slot = self
                    .slots
                    .get(name)
                    .ok_or_else(|| reject(line, "read of an unknown or uninitialized local"))?
                    .clone();
                Ok(self.temp(format_args!("load %f1_cell, ptr {slot}")))
            }
            Expr::Bin(op @ ('+' | '-'), lhs, rhs) => {
                let lhs = self.value(lhs, line)?;
                let rhs = self.value(rhs, line)?;
                let subtract = *op == '-';
                Ok(self.temp(format_args!(
                    "call %f1_cell @f1_addsub(%f1_cell {lhs}, %f1_cell {rhs}, i1 {subtract})"
                )))
            }
            _ => Err(reject(
                line,
                "expression outside the measured integer/copy/add/subtract subset",
            )),
        }
    }

    fn trace(&mut self, line: usize, origins: &[(String, usize)]) {
        let (file, original) = origins
            .get(line.saturating_sub(1))
            .map(|(f, n)| (f.as_str(), *n))
            .unwrap_or(("<unknown>", line));
        let function = self.leaf_name.as_deref().unwrap_or("main");
        let s = format!("  at {function} ({file}:{original})\n");
        let label = format!("@f1_at{}", self.next);
        self.next += 1;
        let hex: String = s.bytes().map(|b| format!("\\{b:02X}")).collect();
        writeln!(
            self.text,
            "{label} = private constant [{} x i8] c\"{hex}\"",
            s.len()
        )
        .unwrap();
        writeln!(self.ir, "  store volatile ptr {label}, ptr %f1_trace_text\n  store volatile i64 {}, ptr %f1_trace_len", s.len()).unwrap();
    }
}

fn emit(
    stmts: &[Stmt],
    origins: &[(String, usize)],
    traced: bool,
    loops: bool,
    branches: bool,
    helper: Option<&Func>,
    leaf_flow: bool,
    for_driver: bool,
    recursive: bool,
) -> Result<String, String> {
    let mut g = Emitter {
        callee: helper.map(|f| f.name.clone()),
        for_driver,
        recursive,
        ..Emitter::default()
    };
    g.ir.push_str("define i64 @ll_main() {\nentry:\n");
    trace_prologue(&mut g, traced);
    emit_stmts(
        &mut g, stmts, origins, traced, loops, branches, false, false,
    )?;
    if let Some(f) = helper {
        g.ir.push_str("}\ndefine internal %f1_cell @f4_leaf(%f1_cell %arg) {\nentry:\n");
        g.slots.clear();
        g.leaf_name = Some(f.name.clone());
        trace_prologue(&mut g, traced);
        let slot = g.temp("alloca %f1_cell, align 8");
        writeln!(g.ir, "  store %f1_cell %arg, ptr {slot}").unwrap();
        g.slots.insert(f.params[0].clone(), slot);
        if recursive {
            if traced {
                g.trace(stmt_line(&f.stmts[0]), origins);
            }
            g.ir.push_str("  %f7_tag = extractvalue %f1_cell %arg, 2\n  %f7_payload = extractvalue %f1_cell %arg, 0\n  %f7_large = icmp sgt i64 %f7_payload, 24\n  %f7_outside = or i1 %f7_tag, %f7_large\n  br i1 %f7_outside, label %f7_error, label %f7_body\nf7_error:\n  call void @rt_f7_limit()\n  unreachable\nf7_body:\n");
        }
        emit_stmts(
            &mut g, &f.stmts, origins, traced, leaf_flow, leaf_flow, false, false,
        )?;
    }
    Ok(format!(
        "{}\n{}{}\n{}}}\n",
        include_str!("llvm_dyn_f1.ll"),
        if recursive {
            "declare void @rt_f7_limit() noreturn\n"
        } else {
            ""
        },
        if loops {
            format!("{}\n{}", include_str!("llvm_dyn_f2.ll"), g.text)
        } else {
            g.text
        },
        g.ir
    ))
}

fn trace_prologue(g: &mut Emitter, traced: bool) {
    if traced {
        g.ir.push_str("  %f1_frame = alloca [3 x i64], align 8\n  %f1_prev = load ptr, ptr @hbc_trace_top\n  %f1_trace_text = getelementptr [3 x i64], ptr %f1_frame, i64 0, i64 1\n  %f1_trace_len = getelementptr [3 x i64], ptr %f1_frame, i64 0, i64 2\n  store ptr %f1_prev, ptr %f1_frame\n  store ptr null, ptr %f1_trace_text\n  store i64 0, ptr %f1_trace_len\n  store volatile ptr %f1_frame, ptr @hbc_trace_top\n");
    }
}

fn emit_stmts(
    g: &mut Emitter,
    stmts: &[Stmt],
    origins: &[(String, usize)],
    traced: bool,
    loops: bool,
    branches: bool,
    in_loop: bool,
    in_arm: bool,
) -> Result<(), String> {
    for s in stmts {
        let line = stmt_line(s);
        if traced && !matches!(s, Stmt::While(..)) {
            g.trace(line, origins);
        }
        match s {
            Stmt::Local(..) if in_arm => {
                return Err(reject(line, "declare numeric locals outside IF arms"))
            }
            Stmt::Local(..) if in_loop => {
                return Err(reject(line, "declare numeric locals before the loop"))
            }
            Stmt::Assign(_, n, Expr::Call(f, args))
                if g.recursive && in_arm && !in_loop && g.leaf_name.as_ref() == Some(f) =>
            {
                // validate_binary_recursion proved the sole argument and call shape.
                let arg = g.value(&args[0], line)?;
                let slot = g
                    .slots
                    .get(n)
                    .ok_or_else(|| reject(line, "recursive result needs a declared local"))?
                    .clone();
                let result = g.temp(format_args!("call %f1_cell @f4_leaf(%f1_cell {arg})"));
                writeln!(g.ir, "  store %f1_cell {result}, ptr {slot}").unwrap();
            }
            Stmt::Assign(_, n, Expr::Call(f, args))
                if (!in_loop || g.in_for)
                    && !in_arm
                    && g.leaf_name.is_none()
                    && g.callee.as_ref() == Some(f) =>
            {
                let [arg @ Expr::Var(_)] = &args[..] else {
                    return Err(reject(line, "F4 requires one numeric local argument"));
                };
                let arg = g.value(arg, line)?;
                let slot = g
                    .slots
                    .get(n)
                    .ok_or_else(|| reject(line, "call result needs a declared local"))?
                    .clone();
                let result = g.temp(format_args!("call %f1_cell @f4_leaf(%f1_cell {arg})"));
                writeln!(g.ir, "  store %f1_cell {result}, ptr {slot}").unwrap();
            }
            Stmt::Local(_, n, e) | Stmt::Assign(_, n, e) => {
                let v = g.value(e, line)?;
                let slot = if matches!(s, Stmt::Local(..)) {
                    if g.slots.contains_key(n) {
                        return Err(reject(line, "duplicate local"));
                    }
                    let slot = g.temp("alloca %f1_cell, align 8");
                    g.slots.insert(n.clone(), slot.clone());
                    slot
                } else {
                    g.slots
                        .get(n)
                        .ok_or_else(|| reject(line, "assignment requires a declared local"))?
                        .clone()
                };
                writeln!(g.ir, "  store %f1_cell {v}, ptr {slot}").unwrap();
            }
            Stmt::Print(_, es, false) if es.len() == 1 => {
                let v = g.value(&es[0], line)?;
                writeln!(g.ir, "  call void @rt_console_begin()\n  call void @rt_nl()\n  call void @f1_print(%f1_cell {v})\n  call void @rt_console_end()").unwrap();
            }
            Stmt::If(_, Expr::Cmp(CmpOp::Lt, lhs, rhs), yes, no)
                if branches && !in_loop && !in_arm =>
            {
                let tag = g.next;
                g.next += 1;
                let lhs = g.value(lhs, line)?;
                let rhs = g.value(rhs, line)?;
                let condition = g.temp(format_args!(
                    "call i1 @f2_lt(%f1_cell {lhs}, %f1_cell {rhs})"
                ));
                writeln!(
                    g.ir,
                    "  br i1 {condition}, label %f3_yes{tag}, label %f3_no{tag}\nf3_yes{tag}:"
                )
                .unwrap();
                emit_stmts(g, yes, origins, traced, loops, branches, false, true)?;
                writeln!(g.ir, "  br label %f3_join{tag}\nf3_no{tag}:").unwrap();
                emit_stmts(g, no, origins, traced, loops, branches, false, true)?;
                writeln!(g.ir, "  br label %f3_join{tag}\nf3_join{tag}:").unwrap();
            }
            Stmt::If(..) if branches => {
                return Err(reject(line, "F3 requires top-level IF with numeric <"))
            }
            Stmt::For(_, counter, start, end, step, body)
                if g.for_driver && !in_loop && !in_arm && g.leaf_name.is_none() =>
            {
                let (Expr::Int(first), Expr::Int(last), Expr::Int(one)) = (start, end, step) else {
                    return Err(reject(line, "F6 FOR bounds must be signed integers"));
                };
                let first = first
                    .parse::<i64>()
                    .map_err(|_| reject(line, "F6 FOR bounds must be signed integers"))?;
                let last = last
                    .parse::<i64>()
                    .map_err(|_| reject(line, "F6 FOR bounds must be signed integers"))?;
                if first == i64::MIN || last == i64::MIN {
                    let side = if first == i64::MIN { "lower" } else { "upper" };
                    return Err(reject(
                        line,
                        &format!("F6 excludes i64::MIN as the {side} FOR bound"),
                    ));
                }
                if last == i64::MAX {
                    return Err(reject(line, "F6 excludes i64::MAX as the upper FOR bound: final increment would overflow"));
                }
                if one != "1" {
                    return Err(reject(line, "F6 requires implicit STEP"));
                }
                if !body.iter().all(|st| match st {
                    Stmt::Assign(_, n, _) => n != counter,
                    Stmt::Print(..) => true,
                    _ => false,
                }) {
                    return Err(reject(
                        line,
                        "F6 FOR body allows only assignments to other locals and output",
                    ));
                }
                let slot = g
                    .slots
                    .get(counter)
                    .ok_or_else(|| reject(line, "declare the FOR counter first"))?
                    .clone();
                let init = g.value(start, line)?;
                let tag = g.next;
                g.next += 1;
                writeln!(
                    g.ir,
                    "  store %f1_cell {init}, ptr {slot}\n  br label %f6_test{tag}\nf6_test{tag}:"
                )
                .unwrap();
                if traced {
                    g.trace(line, origins);
                }
                let cell = g.temp(format_args!("load %f1_cell, ptr {slot}"));
                let value = g.temp(format_args!("extractvalue %f1_cell {cell}, 0"));
                let within = g.temp(format_args!("icmp sle i64 {value}, {last}"));
                writeln!(
                    g.ir,
                    "  br i1 {within}, label %f6_body{tag}, label %f6_done{tag}\nf6_body{tag}:"
                )
                .unwrap();
                g.in_for = true;
                emit_stmts(g, body, origins, traced, loops, branches, true, false)?;
                g.in_for = false;
                let next = g.temp(format_args!("call %f1_cell @f1_addsub(%f1_cell {cell}, %f1_cell {{i64 1, i8 10, i1 false}}, i1 false)"));
                writeln!(
                    g.ir,
                    "  store %f1_cell {next}, ptr {slot}\n  br label %f6_test{tag}\nf6_done{tag}:"
                )
                .unwrap();
            }
            Stmt::While(_, Expr::Cmp(CmpOp::Lt, lhs, rhs), body) if loops && !in_loop => {
                let tag = g.next;
                g.next += 1;
                writeln!(g.ir, "  br label %f2_test{tag}\nf2_test{tag}:").unwrap();
                if traced {
                    g.trace(line, origins);
                }
                let lhs = g.value(lhs, line)?;
                let rhs = g.value(rhs, line)?;
                let condition = g.temp(format_args!(
                    "call i1 @f2_lt(%f1_cell {lhs}, %f1_cell {rhs})"
                ));
                writeln!(
                    g.ir,
                    "  br i1 {condition}, label %f2_body{tag}, label %f2_done{tag}\nf2_body{tag}:"
                )
                .unwrap();
                emit_stmts(g, body, origins, traced, loops, branches, true, in_arm)?;
                writeln!(g.ir, "  br label %f2_test{tag}\nf2_done{tag}:").unwrap();
            }
            Stmt::While(..) if loops => {
                return Err(reject(
                    line,
                    "F2 requires one non-nested loop level and a numeric < condition",
                ))
            }
            Stmt::Ret(_, Some(e @ Expr::Var(_)))
                if g.leaf_name.is_some() && !in_loop && !in_arm =>
            {
                let result = g.value(e, line)?;
                if traced {
                    g.ir.push_str("  store volatile ptr %f1_prev, ptr @hbc_trace_top\n");
                }
                writeln!(g.ir, "  ret %f1_cell {result}").unwrap();
            }
            Stmt::Ret(_, None) if !in_loop && !in_arm && g.leaf_name.is_none() => {
                if traced {
                    g.ir.push_str("  store volatile ptr %f1_prev, ptr @hbc_trace_top\n");
                }
                g.ir.push_str("  ret i64 0\n");
            }
            _ => {
                return Err(reject(
                    line,
                    "only single-item ? and straight-line numeric locals are supported",
                ))
            }
        }
    }
    Ok(())
}
