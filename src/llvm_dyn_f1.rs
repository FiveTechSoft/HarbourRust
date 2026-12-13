// SPDX-License-Identifier: MIT
//! Closed, opt-in LLVM experiment. Numeric cells have no heap ownership or
//! user-call ABI. Reuse the project's lexer/parser and Linux output sidecar.
use super::{parse_units, real_main_emit, stmt_line, tokenizer, Expr, Stmt, Target, Tok};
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
) -> Result<(), String> {
    // The full parser rewrites some constructs and folds constant subtrees.
    // Check the source token surface first so a rewrite cannot admit them.
    let mut header = false;
    let mut ended = false;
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
        if ended {
            return Err(reject(line, "statements after RETURN are outside F1"));
        }
        let rest = match &tokens[..] {
            [Tok::KwReturn] => {
                ended = true;
                continue;
            }
            [Tok::KwLocal | Tok::Question, rest @ ..] | [Tok::Ident(_), Tok::Assign, rest @ ..] => {
                rest
            }
            _ => {
                return Err(reject(
                    line,
                    "only numeric LOCAL, assignment, ?, and bare RETURN are supported",
                ))
            }
        };
        if !rest.iter().all(|t| {
            matches!(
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
                && (index == 1 || matches!(rest[index - 2], Tok::Assign | Tok::Plus | Tok::Minus));
            if !unary_minus || raw.parse::<u64>() != Ok(1u64 << 63) {
                return Err(reject(line, "integer outside signed 64-bit range"));
            }
        }
    }
    if !ended {
        return Err("expected a closing bare RETURN".into());
    }
    let prog = parse_units(src, true)?;
    let [main] = &prog.funcs[..] else {
        return Err("expected one Main".into());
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
    let ir = emit(&main.stmts, origins, traced)?;
    let mut runtime = real_main_emit::llvm_runtime(Target::Linux);
    runtime.push_str("\n.globl hbc_trace_top\n.text\nhbc_aclone_alloc:\n    jmp hbc_alloc\n");
    std::fs::write(format!("{output}.runtime.s"), runtime).map_err(|e| e.to_string())?;
    std::fs::write(output, ir).map_err(|e| e.to_string())
}

#[derive(Default)]
struct Emitter {
    next: usize,
    ir: String,
    text: String,
    slots: BTreeMap<String, String>,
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
        let s = format!("  at main ({file}:{original})\n");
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

fn emit(stmts: &[Stmt], origins: &[(String, usize)], traced: bool) -> Result<String, String> {
    let mut g = Emitter::default();
    g.ir.push_str("define i64 @ll_main() {\nentry:\n");
    if traced {
        g.ir.push_str("  %f1_frame = alloca [3 x i64], align 8\n  %f1_prev = load ptr, ptr @hbc_trace_top\n  %f1_trace_text = getelementptr [3 x i64], ptr %f1_frame, i64 0, i64 1\n  %f1_trace_len = getelementptr [3 x i64], ptr %f1_frame, i64 0, i64 2\n  store ptr %f1_prev, ptr %f1_frame\n  store ptr null, ptr %f1_trace_text\n  store i64 0, ptr %f1_trace_len\n  store volatile ptr %f1_frame, ptr @hbc_trace_top\n");
    }
    for s in stmts {
        let line = stmt_line(s);
        if traced {
            g.trace(line, origins);
        }
        match s {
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
            Stmt::Ret(_, None) => {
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
    Ok(format!(
        "{}\n{}\n{}}}\n",
        include_str!("llvm_dyn_f1.ll"),
        g.text,
        g.ir
    ))
}
