// cg_print_items, extracted from hbc.rs in round 230
// (2026-12-11). Split of src/hbc.rs, same method as
// rounds 14-229: the code moved verbatim. This is the
// whole top-level fn cg_print_items (485 lines,
// L14676-L15160 pre-move), the smallest of the giants
// re-measured after round 229 (type_expr 3302,
// parse_stmts 2494, real_main 1420, cg_stmts 1282,
// cg_cond_jump 622, cg_print_items 485; check_stmts
// 935 has no clean contiguous run left). cg_cond_jump
// was studied and deferred: it is larger, recursive
// (8 self-calls) and imported by five sibling modules,
// against two call sites here. One-module-per-fn, as
// in rounds 166-200: pub(crate) fn, free names via
// super::, call sites qualified. The body keeps its
// original sixteen-space base indent verbatim (no
// dedent); the only changed line is the signature,
// which gains pub(crate). The span has no blank lines
// and no multiline-string continuations. The inverse
// check in move230.py compares 0 lines different,
// before writing hbc.rs. No fn-specific header
// comment moves with it (none exists above the fn;
// the CgFrame comment after it stays in hbc.rs).
// The fn renders a print item list for the Print
// statement (? / ??) and the QOut/QQOut/OutStd/OutErr
// builtins, selected by the (inline, raw, stderr)
// triple: every item is evaluated first and pushed as
// a {tag, payload} pair (raw-Dyn iif arms, DArr2 child
// and DArrS element cells, NumLocal/F64 pairs,
// renders-empty array/hash variables, object pointers,
// snapshot-cloned borrowed Dyn cells), with a landing
// pad releasing already-pushed owned pairs if a later
// item throws; then the render loop walks the pairs
// (separators, console space hold, per-type printers,
// date widths, Dyn date/timestamp dispatch, owned
// releases), and the fragment is post-processed for
// DBF, gtstd and stderr routing.
// Audit (audit230.py, before touching anything): 1
// return (inside the pend_kind closure), 17 continue
// and 1 break, all internal to this whole fn; braces
// 121/121; closures capture only parameters and
// locals. FREE NAMES: types CgLocal, Expr, Sig,
// Target, Ty; fns cg_expr, cg_f64_load, cg_num,
// expr_mentions, fresh_lbl, print_lbl; sibling
// modules cg_concat_drop, cg_dyn_clone_if_str,
// cg_dyn_stack_release, cg_iif_out_rawdyn, cg_value,
// dyn_expr_owned, expr_ty, hash_cell_borrow,
// method_results, timestamp (qualified at the use
// sites); thread-locals CLASSES, CURDIR_LINUX_NATIVE,
// DBF_USED, NUM_LOCALS, THREADS. All resolve via
// super::; the thread-locals stay defined in hbc.rs
// (shared with other fns, not moved with the cluster).
// NAME SHARING: module and fn share the name, so the
// two call sites qualify to the module path
// (round-200 precedent): the Print arm in cg_stmts
// and cg_is_output_call, whose super:: import of
// cg_print_items now names this module.

use super::{
    cg_concat_drop, cg_dyn_clone_if_str, cg_dyn_stack_release,
    cg_expr, cg_f64_load, cg_iif_out_rawdyn, cg_num, cg_value,
    dyn_expr_owned, expr_mentions, expr_ty, fresh_lbl,
    hash_cell_borrow, method_results, print_lbl, timestamp,
    CgLocal, Expr, Sig, Target, Ty, CLASSES,
    CURDIR_LINUX_NATIVE, DBF_USED, NUM_LOCALS, THREADS,
};

pub(crate) fn cg_print_items(es: &[Expr], inline: bool, raw: bool, stderr: bool, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
                // Harbour `?` is a QOut( <items> ) call (probes b51-b59,
                // t12 vs -gtstd binary): ALL items are evaluated FIRST
                // (side effects like prints inside calls happen before the
                // newline), then the newline, then the items joined by one
                // space; integers right-aligned in a 10-column field,
                // strings raw; no trailing newline.
                let darr2_child = |e: &Expr, env: &[CgLocal]| matches!(e, Expr::Index(v, _) if env.iter().any(|x| x.name == *v && x.ty == Ty::DArr2));
                let darrs_elem = |e: &Expr, env: &[CgLocal]| matches!(e, Expr::Index(v, _) if env.iter().any(|x| x.name == *v && x.ty == Ty::DArrS));
                // A whole array/hash VARIABLE renders empty
                // (hk16/hk20/hk24): only borrowed, never consumed.
                let renders_empty = |e: &Expr| matches!(expr_ty::expr_ty(e, env, sigs), Ty::Arr(_) | Ty::DArr | Ty::DArrU | Ty::DArr2 | Ty::DArr3 | Ty::DArr4 | Ty::DArrS | Ty::Hash | Ty::DArrRef | Ty::DArrRef2);
                // S4 review 3: a Dyn value BORROWED from its owner (a
                // variable slot, a hash cell, a dynamic-array cell) can be
                // invalidated by a LATER item of the same `?` statement
                // (oracle pR5: `? a[1], Change()` with two same-length
                // stores must still print the value as of evaluation).
                // Such items are snapshotted at push time (clone of a
                // tag-2/4 payload) and the clone is freed after printing;
                // owned temporaries keep their existing release path.
                let dyn_cell_borrow = |e: &Expr, env: &[CgLocal]| hash_cell_borrow::hash_cell_borrow(e,env) || matches!(e, Expr::Index(v, _) if env.iter().any(|x| x.name == *v && matches!(x.ty, Ty::DArrDyn | Ty::Dyn | Ty::RefDyn)));
                // PERF5 (measured, longstr2): the LAST item of a list has no
                // later item that could overwrite a borrowed payload, so a
                // bare Dyn VARIABLE is pushed as the slot's own {tag,
                // payload} pair: no snapshot copy and no release at render
                // time (the slot keeps ownership, as for any borrowed
                // read). Same bytes printed; a large string is no longer
                // copied in full to print it.
                // The predicate MUST stay PURE (no emission, no state, no
                // label allocation): the push phase and the render phase
                // call it independently and have to agree item by item.
                let slot_borrow_last = |e: &Expr, i: usize| i + 1 == es.len()
                    && matches!(e, Expr::Var(_))
                    && expr_ty::expr_ty(e, env, sigs) == Ty::Dyn
                    && !dyn_expr_owned::dyn_expr_owned(e);
                // Pending pairs vs a throw in a LATER item. Every owned pair already pushed
                // (Dyn float/string cells, owned string temporaries) is released by a landing
                // pad before the same error keeps unwinding; evaluation and output order are
                // unchanged. Pairs of other kinds keep their previous behaviour (not released).
                // pend_kind: 1 = Dyn pair (float cell / tag-4 string released like the render
                // does), 2 = owned string temporary (pointer in the tag slot), 0 = nothing.
                let pend_kind = |e: &Expr| -> u8 {
                    if cg_iif_out_rawdyn::cg_iif_out_rawdyn(e, env, sigs).is_some() || darr2_child(e, env) || darrs_elem(e, env) || renders_empty(e) { return 0; }
                    match expr_ty::expr_ty(e, env, sigs) {
                        Ty::Dyn => 1,
                        Ty::StrOwn if matches!(e, Expr::Call(..) | Expr::Bin(..) | Expr::Seq(..)) => 2,
                        _ => 0,
                    }
                };
                let pad_n = es.len();
                let pad_kinds: Vec<u8> = es.iter().map(|e| pend_kind(e)).collect();
                let pad = pad_n >= 2 && pad_kinds[..pad_n - 1].iter().any(|k| *k != 0);
                let pad_k = if pad { fresh_lbl() } else { 0 };
                if pad {
                    out.push_str(&format!("    sub $16, %rsp\n    movq $0, (%rsp)\n    movq $0, 8(%rsp)\n    cmpq $0, hbc_seq_edepth(%rip)\n    je .Lppev{k}\n    lea .Lppcatch{k}(%rip), %rdi\n    call hbc_seq_push\n    movq $1, 8(%rsp)\n.Lppev{k}:\n", k = pad_k));
                }
                for (item_idx, e) in es.iter().enumerate() {
                    if pad && item_idx > 0 {
                        out.push_str(&format!("    movq ${}, {}(%rsp)\n", item_idx, 16 * item_idx));
                    }
                    if let Some((cond, arm1, arm2, cell1)) = cg_iif_out_rawdyn::cg_iif_out_rawdyn(e, env, sigs) {
                        // Evaluate the condition ONCE, then only the chosen
                        // arm (iif laziness, hk321). Both arms push a
                        // uniform {tag, payload} pair: the owned string arm
                        // as marker tag 7 (freed after printing), the raw
                        // cell as its own borrowed tag (never freed -
                        // DArrDyn string cells are tag 4 owned by the
                        // array itself). ORIENTATION: the true branch is
                        // always arm1 and the false branch arm2; the arm
                        // KIND (owned vs raw cell), not its position,
                        // decides each branch's emission (verifier finding
                        // on c6b10774: a reversed iif printed the wrong
                        // side; t1498 pins both orientations).
                        let id = print_lbl();
                        cg_value::cg_value(cond, env, sigs, strs, out, target);
                        out.push_str(&format!("    test %rax, %rax\n    jz .Lprdraw{}\n", id));
                        if cell1 {
                            cg_expr(arm1, env, sigs, strs, out, target);
                            out.push_str("    push %rdx\n    push %rax\n");
                        } else {
                            cg_value::cg_value(arm1, env, sigs, strs, out, target);
                            out.push_str("    mov %rax, %rcx\n    mov $7, %eax\n    push %rcx\n    push %rax\n");
                        }
                        out.push_str(&format!("    jmp .Lprdone{}\n", id));
                        out.push_str(&format!(".Lprdraw{}:\n", id));
                        if !cell1 {
                            cg_expr(arm2, env, sigs, strs, out, target);
                            out.push_str("    push %rdx\n    push %rax\n");
                        } else {
                            cg_value::cg_value(arm2, env, sigs, strs, out, target);
                            out.push_str("    mov %rax, %rcx\n    mov $7, %eax\n    push %rcx\n    push %rax\n");
                        }
                        out.push_str(&format!(".Lprdone{}:\n", id));
                        continue;
                    }
                    if let Expr::Index(v, ie) = e {
                        if darr2_child(e, env) {
                            // Push the child pointer (0 marks a NIL
                            // casilla); bounds-checked like len(a[i]).
                            let var = env.iter().rev().find(|x| x.name == *v).expect("checked");
                            cg_expr(ie, env, sigs, strs, out, target);
                            out.push_str(&format!("    cmp $1, %rax\n    jl 93f\n    cmp -{}(%rbp), %rax\n    jg 93f\n", var.off - 8));
                            out.push_str(&format!("    mov -{}(%rbp), %r11\n", var.off));
                            out.push_str("    dec %rax\n    shl $4, %rax\n    mov 0(%r11,%rax), %rax\n    jmp 94f\n93:\n    call hbc_bound_error\n94:\n");
                            out.push_str("    xor %edx, %edx\n    push %rdx\n    push %rax\n");
                            continue;
                        }
                    }
                    if let Expr::Index(v, ie) = e {
                        if darrs_elem(e, env) {
                            // Push the raw element pair {payload, tag}
                            // (no copy): a grown NIL casilla prints NIL
                            // (hk13), a string element prints borrowed.
                            let var = env.iter().rev().find(|x| x.name == *v).expect("checked");
                            if expr_ty::expr_ty(ie, env, sigs) == Ty::Dyn {
                                cg_expr(ie, env, sigs, strs, out, target);
                                out.push_str("    call hbc_dyn_to_i64\n");
                            } else {
                                cg_expr(ie, env, sigs, strs, out, target);
                            }
                            out.push_str(&format!("    cmp $1, %rax\n    jl 93f\n    cmp -{}(%rbp), %rax\n    jg 93f\n", var.off - 8));
                            out.push_str(&format!("    mov -{}(%rbp), %r11\n", var.off));
                            out.push_str("    dec %rax\n    shl $4, %rax\n    add %r11, %rax\n    mov 8(%rax), %rcx\n    mov (%rax), %rax\n    jmp 94f\n93:\n    call hbc_bound_error\n94:\n");
                            out.push_str("    push %rax\n    push %rcx\n");
                            continue;
                        }
                    }
                    if expr_ty::expr_ty(e,env,sigs)==Ty::NumLocal {
                        cg_num(e,env,sigs,strs,out,target);out.push_str("    push %rdx\n    push %rax\n");continue;
                    }
                    if expr_ty::expr_ty(e, env, sigs) == Ty::F64 {
                        // Pair protocol: value bits at off, dec count at
                        // off+8 (read back with movsd/mov below).
                        cg_f64_load(e, env, sigs, strs, out, target);
                        out.push_str("    movq %xmm0, %rax\n    push %rdi\n    push %rax\n");
                        continue;
                    }
                    if renders_empty(e) {
                        // The pair is never consumed; the variable is
                        // only borrowed (hk23: alive after printing).
                        out.push_str("    xor %eax, %eax\n    push %rax\n    push %rax\n");
                        continue;
                    }
                    if matches!(expr_ty::expr_ty(e, env, sigs), Ty::Obj(_)) {
                        // Object item: the pointer rides the tag slot; the
                        // consumer prints NIL for null, nothing otherwise.
                        cg_value::cg_value(e, env, sigs, strs, out, target);
                        out.push_str("    push $0\n    push %rax\n");
                        continue;
                    }
                    if expr_ty::expr_ty(e, env, sigs) == Ty::Dyn && !(dyn_expr_owned::dyn_expr_owned(e) && !dyn_cell_borrow(e, env)) {
                        // S4 review 3: snapshot the borrowed/slot-owned Dyn
                        // string so a later item cannot overwrite the bytes
                        // this one prints (oracle pR5: `? a[1], Change()`).
                        cg_value::cg_value(e, env, sigs, strs, out, target);
                        if !slot_borrow_last(e, item_idx) { cg_dyn_clone_if_str::cg_dyn_clone_if_str(out); }
                        out.push_str("    push %rdx\n    push %rax\n");
                        continue;
                    }
                    cg_value::cg_value(e, env, sigs, strs, out, target);
                    out.push_str("    push %rdx\n    push %rax\n");
                }
                if pad {
                    let n = pad_n;
                    let k = pad_k;
                    // all items evaluated: drop the pad, then move the pairs up over the slot
                    out.push_str(&format!("    cmpq $0, {}(%rsp)\n    je .Lppnp{k}\n    call hbc_seq_pop\n.Lppnp{k}:\n", 16 * n + 8, k = k));
                    for w in (0..2 * n).rev() {
                        out.push_str(&format!("    mov {}(%rsp), %r11\n    mov %r11, {}(%rsp)\n", 8 * w, 8 * w + 16));
                    }
                    out.push_str(&format!("    add $16, %rsp\n    jmp .Lppdone{k}\n.Lppcatch{k}:\n    sub ${}, %rsp\n", 16 * n, k = k));
                    for i in 0..n - 1 {
                        if pad_kinds[i] == 0 { continue; }
                        let off = 16 * (n - 1 - i);
                        out.push_str(&format!("    cmpq ${}, {}(%rsp)\n    jle .Lppnx{k}_{i}\n", i, 16 * n, k = k, i = i));
                        if pad_kinds[i] == 1 {
                            cg_dyn_stack_release::cg_dyn_stack_release(out, off, false);
                        } else {
                            out.push_str(&format!("    mov {}(%rsp), %rdi\n    call hbc_freestr\n", off));
                        }
                        out.push_str(&format!(".Lppnx{k}_{i}:\n", k = k, i = i));
                    }
                    out.push_str(&format!("    add ${}, %rsp\n    jmp hbc_seq_unwind\n.Lppdone{k}:\n", 16 * n + 16, k = k));
                }
                // `??` skips ONLY the leading newline (hk274-hk276;
                // the comment's further claim of a per-statement `??`
                // right-trim had NO preserved probes and is falsified
                // by q3/q6/q7: trailing spaces are held until the line
                // flushes). Item evaluation order, separators and field
                // widths are identical to `?`.
                // Arguments (including nested output) have already evaluated.
                let render_start = out.len();
                let object_hold = target == Target::Windows && CLASSES.with(|c| !c.borrow().is_empty());
                if object_hold && !stderr && !raw && !inline {
                    out.push_str("    call hbc_obj_drop_pending\n");
                }
                if raw && !stderr && target == Target::Windows {
                    if object_hold {
                        // Empty OutStd does not consume an object's hold.
                        // A nonempty raw write drops it in hbc_obj_raw_write.
                        let id = print_lbl();
                        out.push_str(&format!("    cmpq $0, hbc_pending(%rip)\n    js .Lobj_raw{}\n    call hbc_pflush\n.Lobj_raw{}:\n", id, id));
                    } else { out.push_str("    call hbc_pflush\n"); }
                }
                // GTSTD presentation replaces NUL with '.', but raw output
                // verbs preserve it. Arguments (and their output effects)
                // have already completed, so this mode covers only rendering.
                out.push_str(if !stderr && !raw { "    movq $1, hbc_console_mode(%rip)\n" }
                    else { "    movq $0, hbc_console_mode(%rip)\n" });
                // Harbour QOut line flush (q1-q17): trailing spaces are
                // held (hbc_pending) and resolved at the NEXT output:
                // a `?` newline flushes the previous line and the held
                // spaces DROP (q4/q14); `??` continues the line, so its
                // first byte re-emits them (q6/q7); OutStd writes raw
                // and the hold DROPS (q11); OutErr is a separate
                // channel and leaves the hold untouched (q15). At
                // program exit an unresolved hold is simply never
                // emitted (q9/q10), which matches the EOF trim.
                if !inline {
                    // Windows (Harbour 3.2 GTCGI): every separator and
                    // trailing space reaches stdout, so the hold is written
                    // instead of dropped. Linux keeps the measured drop.
                    if !stderr { out.push_str(if target == Target::Windows { "    call hbc_pflush\n" } else { "    movq $0, hbc_pending(%rip)\n" }); }
                    out.push_str("    call hbc_print_nl\n");
                }
                // A `??` emits NOTHING at fragment start: the held spaces
                // are re-emitted by the first FORMATTED render site that
                // actually writes (q18/q21: an empty or bare `??` must
                // not flush; q22/q23: a Dyn/cell EMPTY STRING must not
                // flush either). Raw OutStd writes splice inline and
                // leave the hold untouched (q24/q26), exactly like
                // OutErr on its own channel (q15).
                // Harbour renders a whole dynamic array or hash as
                // NOTHING (oracles hk16/hk20/hk21/hk24) and QOut
                // space-trims the END of the line (hk22/hk24/hk25);
                // interior spacing is preserved exactly
                // (`? "ab  ", 5` keeps the string's trailing spaces).
                // Every formatted string holds its trailing spaces, not
                // just the last statically visible item: a later empty
                // or all-spaces item cannot prove the earlier spaces are
                // interior. A later visible byte flushes both the held
                // string spaces and the item separators. Raw writes do
                // not participate in this console hold.
                // An empty `??` does not flush it; a later newline drops
                // it, and a later visible fragment re-emits it.
                // OutStd preserves every separator and trailing byte.
                let last_vis = if raw { es.len().checked_sub(1) } else { es.iter().rposition(|e| !renders_empty(e)) };
                // Right-trim spaces (0x20) off %rdx bytes at %rax.
                let rtrim = "97:    cmp $0, %rdx\n    je 98f\n    cmpb $0x20, -1(%rax,%rdx)\n    jne 98f\n    dec %rdx\n    jmp 97b\n98:\n";
                for (i, e) in es.iter().enumerate() {
                    if last_vis.map_or(true, |lv| i > lv) { break; }
                    let t = expr_ty::expr_ty(e, env, sigs);
                    let off = 16 * (es.len() - 1 - i);
                    if i > 0 {
                        // A separator before a runtime-empty trailing string
                        // belongs to the same pending console line as spaces
                        // from the preceding item. Flush only when a later
                        // formatted item actually writes. Raw channels keep it.
                        if !stderr && !raw { out.push_str("    addq $1, hbc_pending(%rip)\n"); }
                        else { out.push_str("    call hbc_print_sep\n"); }
                    }
                    if renders_empty(e) { continue; }
                    if matches!(t, Ty::Obj(_)) {
                        // Live object: prints nothing (oracle p23/p_sep,
                        // the separator stays held). Null slot: NIL.
                        let id = print_lbl();
                        out.push_str(&format!("    mov {}(%rsp), %rax\n    test %rax, %rax\n    je .Lpn{}\n", off, id));
                        if object_hold && !stderr && !raw {
                            // Bit 63 annotates an invisible object's hold. It
                            // follows hbc_pending into TLS in threaded builds.
                            out.push_str("    btsq $63, hbc_pending(%rip)\n");
                        }
                        out.push_str(&format!("    jmp .Lpo{}\n.Lpn{}:\n", id, id));
                        if !stderr && !raw { out.push_str("    call hbc_pflush\n"); }
                        out.push_str(&format!("    mov $1, %eax\n    xor %edx, %edx\n    call hbc_print_dyn\n.Lpo{}:\n", id));
                        continue;
                    }
                    let is_last = !raw && last_vis == Some(i);
                    let hold_string = !stderr && !raw;
                    if cg_iif_out_rawdyn::cg_iif_out_rawdyn(e, env, sigs).is_some() {
                        // {tag, payload} from the eval step: tags 2/4 =
                        // raw borrowed string cell (never freed - the
                        // array owns the copy), tag 7 = owned string arm
                        // (freed after printing), anything else dispatches
                        // in hbc_print_dyncell (0 int, 1 NIL, 3 logical,
                        // 6/unknown = registered error).
                        let id = print_lbl();
                        out.push_str(&format!("    mov {}(%rsp), %rax\n    mov {}(%rsp), %rdx\n", off, off + 8));
                        out.push_str(&format!("    @HBC_TAG_KIND@cmp $2, %rax@HBC_TAG_END@\n    je .Lprs{}\n    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@\n    je .Lprs{}\n    @HBC_TAG_KIND@cmp $7, %rax@HBC_TAG_END@\n    je .Lprf{}\n", id, id, id));
                        if !stderr && !raw {
                            out.push_str("    @HBC_TAG_KIND@cmp $0, %rax@HBC_TAG_END@\n    je 87f\n    @HBC_TAG_KIND@cmp $9, %rax@HBC_TAG_END@\n    je 87f\n    @HBC_TAG_KIND@cmp $1, %rax@HBC_TAG_END@\n    je 87f\n    @HBC_TAG_KIND@cmp $3, %rax@HBC_TAG_END@\n    jne 88f\n87:\n    push %rdx\n    push %rax\n    call hbc_pflush\n    pop %rax\n    pop %rdx\n88:\n");
                        }
                        out.push_str(&format!("    call hbc_print_dyncell\n    jmp .Lpre{}\n", id));
                        out.push_str(&format!(".Lprs{}:\n    mov %rdx, %rax\n    mov -8(%rax), %rdx\n", id));
                        if hold_string {
                            out.push_str("    call hbc_pstrt\n");
                        } else {
                            if is_last { out.push_str(rtrim); }
                            if !stderr && !raw && !is_last {
                                out.push_str(&format!("    test %rdx, %rdx\n    jz 91f\n    call hbc_pflush\n    mov {}(%rsp), %rax\n    mov -8(%rax), %rdx\n91:\n", off + 8));
                            }
                            out.push_str("    call hbc_print_str\n");
                        }
                        out.push_str(&format!("    jmp .Lpre{}\n", id));
                        out.push_str(&format!(".Lprf{}:\n    mov %rdx, %rax\n    mov -8(%rax), %rdx\n", id));
                        if hold_string {
                            out.push_str("    call hbc_pstrt\n");
                        } else {
                            if is_last { out.push_str(rtrim); }
                            if !stderr && !raw && !is_last {
                                out.push_str(&format!("    test %rdx, %rdx\n    jz 91f\n    call hbc_pflush\n    mov {}(%rsp), %rax\n    mov -8(%rax), %rdx\n91:\n", off + 8));
                            }
                            out.push_str("    call hbc_print_str\n");
                        }
                        out.push_str(&format!("    mov {}(%rsp), %rdi\n    call hbc_freestr\n", off + 8));
                        out.push_str(&format!(".Lpre{}:\n", id));
                        continue;
                    }
                    if darrs_elem(e, env) {
                        // A grown NIL casilla prints NIL (hk13); a string
                        // element prints its bytes, borrowed (no copy).
                        // As the last visible item the string is trimmed
                        // at the line end like any other string (hk25).
                        out.push_str(&format!("    mov {}(%rsp), %rax\n    mov {}(%rsp), %rdx\n", off, off + 8));
                        if is_last || hold_string {
                            out.push_str("    @HBC_TAG_KIND@cmp $2, %rdx@HBC_TAG_END@\n    jne 95f\n    mov -8(%rax), %rdx\n");
                            if stderr {
                                out.push_str(rtrim);
                                out.push_str("    call hbc_print_str\n");
                            } else {
                                out.push_str("    call hbc_pstrt\n");
                            }
                            if !stderr && !raw {
                                out.push_str("    jmp 96f\n95:\n    call hbc_pflush\n    mov $1, %rax\n    xor %edx, %edx\n    call hbc_print_dyn\n96:\n");
                            } else {
                                out.push_str("    jmp 96f\n95:\n    mov $1, %rax\n    xor %edx, %edx\n    call hbc_print_dyn\n96:\n");
                            }
                        } else {
                            if !stderr && !raw {
                                out.push_str(&format!("    @HBC_TAG_KIND@cmp $2, %rdx@HBC_TAG_END@\n    jne 95f\n    mov -8(%rax), %rdx\n    test %rdx, %rdx\n    jz 91f\n    call hbc_pflush\n    mov {}(%rsp), %rax\n    mov -8(%rax), %rdx\n91:\n    call hbc_print_str\n    jmp 96f\n95:\n    call hbc_pflush\n    mov $1, %rax\n    xor %edx, %edx\n    call hbc_print_dyn\n96:\n", off));
                            } else {
                                out.push_str("    @HBC_TAG_KIND@cmp $2, %rdx@HBC_TAG_END@\n    jne 95f\n    mov -8(%rax), %rdx\n    call hbc_print_str\n    jmp 96f\n95:\n    mov $1, %rax\n    xor %edx, %edx\n    call hbc_print_dyn\n96:\n");
                            }
                        }
                        continue;
                    }
                    if darr2_child(e, env) {
                        // A NIL casilla prints NIL (n1); a live child
                        // prints nothing (n5).
                        out.push_str(&format!("    mov {}(%rsp), %rax\n", off));
                        if !stderr && !raw {
                            out.push_str("    test %rax, %rax\n    jz 95f\n    jmp 96f\n95:\n    call hbc_pflush\n    mov $1, %rax\n    xor %edx, %edx\n    call hbc_print_dyn\n96:\n");
                        } else {
                            out.push_str("    test %rax, %rax\n    jz 95f\n    jmp 96f\n95:\n    mov $1, %rax\n    xor %edx, %edx\n    call hbc_print_dyn\n96:\n");
                        }
                        continue;
                    }
                    if t == Ty::I64 {
                        // Harbour date parts print in their own field
                        // (oracle pdate): Year 5, Month/Day/DoW 3 — a
                        // direct call in a ? item keeps that width; any
                        // other expression follows the integer macro.
                        if let Expr::Call(id, _) = e {
                            let w = match id.as_str() { "year" => Some(5u32), "month" | "day" | "dow" => Some(3u32), _ => None };
                            if let Some(w) = w {
                                if !stderr && !raw { out.push_str("    call hbc_pflush\n"); }
                                out.push_str(&format!("    mov {}(%rsp), %rax\n    mov ${}, %edi\n    call hbc_print_i64w\n", off, w));
                                continue;
                            }
                        }
                    }
                    if t==Ty::NumLocal {
                        if !stderr && !raw {out.push_str("    call hbc_pflush\n");}
                        let l=fresh_lbl();let d=fresh_lbl();
                        out.push_str(&format!("    mov {}(%rsp), %rax\n    mov {}(%rsp), %rdi\n    cmp $1, %rdi\n    ja .Lnprfloat{}\n    je 991f\n    call hbc_print_i64c\n    jmp 992f\n991:\n    call hbc_print_i64\n992:\n    jmp .Lnprdone{}\n.Lnprfloat{}:\n    movq %rax, %xmm0\n    call hbc_print_num_f64\n.Lnprdone{}:\n",off,off+8,l,d,l,d));continue;
                    }
                    if t == Ty::F64 {
                        // Numbers never trail spaces: no line-end trim.
                        if !stderr && !raw { out.push_str("    call hbc_pflush\n"); }
                        let printer=if NUM_LOCALS.with(|ns|ns.borrow().iter().any(|v|expr_mentions(e,v))){"hbc_print_num_f64"}else{"hbc_print_f64"};
                        out.push_str(&format!("    movsd {}(%rsp), %xmm0\n    mov {}(%rsp), %rdi\n    call {}\n", off, off + 8,printer));
                        continue;
                    }
                    if !stderr && !raw && matches!(t, Ty::I64 | Ty::Bool) {
                        out.push_str("    call hbc_pflush\n");
                    }
                    out.push_str(&format!("    mov {}(%rsp), %rax\n    mov {}(%rsp), %rdx\n", off, off + 8));
                    match t {
                        Ty::RefI64 | Ty::RefDyn | Ty::RefStrOwn => unreachable!("expr_ty maps by-reference params to their pointee"),
                        Ty::AView | Ty::DArrObj(_) => unreachable!("whole array printing rejected in analysis"),
                        Ty::Obj(_) => unreachable!("class codegen pending (stage B)"),
                        Ty::NumLocal | Ty::F64 => unreachable!("handled above"),
                        // Literal (or compile-time foldable, hk326) keeps
                        // literal provenance; a runtime-computed integer
                        // follows the asymmetric 10/20 field (hk327/hk328).
                        Ty::I64 => out.push_str("    test %rdx, %rdx\n    jz 991f\n    call hbc_print_i64\n    jmp 992f\n991:\n    call hbc_print_i64c\n992:\n"),
                        Ty::Str | Ty::StrOwn => {
                            // Any string can be followed only by runtime
                            // empty/all-spaces items. Hold trailing spaces
                            // until a later visible byte proves them interior.
                            if hold_string {
                                out.push_str("    call hbc_pstrt\n");
                            } else {
                                if is_last { out.push_str(rtrim); }
                                if !stderr && !raw && !is_last {
                                    out.push_str(&format!("    test %rdx, %rdx\n    jz 91f\n    call hbc_pflush\n    mov {}(%rsp), %rax\n    mov {}(%rsp), %rdx\n91:\n", off, off + 8));
                                }
                                out.push_str("    call hbc_print_str\n");
                            }
                            if t == Ty::StrOwn && !matches!(e, Expr::Var(_)) {
                                // A temporary copy (e.g. `? keys[i]`): the
                                // item owns it and frees it right after
                                // printing; the array keeps its own copy.
                                out.push_str(&format!("    mov {}(%rsp), %rdi\n    call hbc_freestr\n", off));
                            }
                        }
                        Ty::Dyn => {
                            let ts_done=fresh_lbl();let ts_other=fresh_lbl();
                            let ts_mode=if stderr {2} else if raw {0} else {1};
                            // TYPES-5: a DBF timestamp field read yields a tag-17 Dyn cell even when the
                            // program never calls the timestamp family, so DBF-used programs get the
                            // dispatch too (type checking sets DBF_USED before any emission).
                            if timestamp::active()||DBF_USED.with(|v|v.get()){out.push_str(&format!("    cmp $17, %rax\n    jne .Lprint_not_ts{ts_other}\n    mov %rdx, %rdi\n    mov ${ts_mode}, %esi\n    call hbc_ts_print\n    jmp .Lprint_ts_done{ts_done}\n.Lprint_not_ts{ts_other}:\n"));}
                            // Inline dates use the same SET DATE/CENTURY renderer as
                            // static dates. No owned payload is created by rendering.
                            let date_done=fresh_lbl();let not_date=fresh_lbl();
                            let date_mode=if stderr {2} else if raw {0} else {1};
                            out.push_str(&format!("    cmpb $11, %al\n    jne .Lprint_not_date{not_date}\n    mov %rdx, %rax\n    mov ${date_mode}, %edx\n    call hbc_date_render\n    jmp .Lprint_date_done{date_done}\n.Lprint_not_date{not_date}:\n"));
                            // DArrDyn cell reads carry literal provenance
                            // Integer tags carry their own display provenance;
                            // the container's static type does not choose it.
                            if !stderr && !raw {
                                // String-tagged Dyn values use the same hold
                                // without changing their ownership/free path.
                                out.push_str(&format!("    @HBC_TAG_KIND@cmp $2, %rax@HBC_TAG_END@\n    je 89f\n    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@\n    jne 87f\n89:\n    mov %rdx, %rax\n    mov -8(%rax), %rdx\n    call hbc_pstrt\n    jmp 86f\n87:\n    @HBC_TAG_KIND@cmp $0, %rax@HBC_TAG_END@\n    je 85f\n    @HBC_TAG_KIND@cmp $9, %rax@HBC_TAG_END@\n    je 85f\n    @HBC_TAG_KIND@cmp $1, %rax@HBC_TAG_END@\n    je 85f\n    @HBC_TAG_KIND@cmp $3, %rax@HBC_TAG_END@\n    jne 88f\n85:\n    call hbc_pflush\n    mov {}(%rsp), %rax\n    mov {}(%rsp), %rdx\n88:\n    call hbc_print_dyn\n86:\n", off, off + 8));
                            } else {
                                out.push_str("    call hbc_print_dyn\n");
                            }
                            out.push_str(&format!(".Lprint_date_done{date_done}:\n"));
                            if timestamp::active()||DBF_USED.with(|v|v.get()){out.push_str(&format!(".Lprint_ts_done{ts_done}:\n"));}
                            // An owned temporary (a call result) releases a
                            // tag-4 payload right after printing; a Var stays
                            // owned by its slot, and a DArrDyn cell read stays
                            // owned by its CELL (ains piece 1a - the cell is
                            // borrowed, never moved out).
                            let cell_borrow = dyn_cell_borrow(e, env);
                            if dyn_expr_owned::dyn_expr_owned(e) && !cell_borrow {
                                if method_results::active(){cg_concat_drop::cg_concat_drop(out,off);}else{cg_dyn_stack_release::cg_dyn_stack_release(out,off,false);}
                            } else if slot_borrow_last(e, i) {
                                // PERF5: the pair is the slot's own borrowed
                                // {tag, payload}; nothing was cloned at push
                                // time, so nothing is released here.
                            } else {
                                if method_results::active(){
                                    let k=fresh_lbl();out.push_str(&format!("    cmpq $13, {}(%rsp)\n    jne .Lprintobj{k}\n    mov {}(%rsp), %rdi\n    call hrobj_release\n.Lprintobj{k}:\n",off,off+8));
                                }
                                // S4 review 3: the pushed pair is a snapshot
                                // clone; free a tag-4 clone (the cell/slot
                                // keeps its own payload). Mirrors
                                // cg_dyn_stack_release minus the owned case.
                                let k = fresh_lbl();
                                out.push_str(&format!("    mov {}(%rsp), %rax\n    mov {}(%rsp), %rdx\n    call hbc_float_release\n", off, off + 8));
                                out.push_str(&format!("    @HBC_TAG_KIND@cmpq $4, {}(%rsp)@HBC_TAG_END@\n    jne .Lprclone{}\n    mov {}(%rsp), %rdi\n    call hbc_freestr\n.Lprclone{}:\n", off, k, off + 8, k));
                            }
                        }
                        Ty::Date => {
                            if stderr { out.push_str("    mov $2, %edx\n"); }
                            else if !raw { out.push_str("    mov $1, %edx\n"); }
                            else { out.push_str("    xor %edx, %edx\n"); }
                            out.push_str("    call hbc_date_render\n");
                        }
                        Ty::Bool => {
                            // .T./.F. (hk197/hk198): the 0/1 payload picks
                            // the literal; plain 3-byte print, no trim.
                            let ti = { strs.push(".T.".to_string()); strs.len() - 1 };
                            let fi = { strs.push(".F.".to_string()); strs.len() - 1 };
                            out.push_str(&format!("    test %rax, %rax\n    jz 95f\n    lea .Lstr{}(%rip), %rax\n    jmp 96f\n95:\n    lea .Lstr{}(%rip), %rax\n96:\n    mov $3, %edx\n    call hbc_print_str\n", ti, fi));
                        }
                        Ty::Arr(_) => unreachable!("whole-array printing rejected in analysis"),
                        Ty::Block(..) => unreachable!("codeblock printing rejected in analysis"),
                        Ty::DArr | Ty::DArrU | Ty::DArr2 | Ty::DArr3 | Ty::DArr4 | Ty::DArrS | Ty::DArrRef | Ty::DArrRef2 | Ty::DArrDyn => unreachable!("whole-array printing rejected in analysis"),
                        Ty::Hash => unreachable!("whole-hash printing rejected in analysis"),
                    }
                }
                if !es.is_empty() {
                    out.push_str(&format!("    add ${}, %rsp\n", 16 * es.len()));
                }
                if target==Target::Linux && CURDIR_LINUX_NATIVE.with(|v|v.get()) && !THREADS.with(|v|v.get()) && !stderr && !raw {out.push_str("    call hbc_gtstd_finish\n");}
                out.push_str("    movq $0, hbc_console_mode(%rip)\n");
                if !stderr && !raw && DBF_USED.with(|v|v.get()) {
                    let fragment=out.split_off(render_start);
                    out.push_str(&fragment.replace("call hbc_print_dyn\n","call hbc_dbf_print_line\n"));
                }
                if target==Target::Linux && CURDIR_LINUX_NATIVE.with(|v|v.get()) && !THREADS.with(|v|v.get()) && !stderr && !raw {
                    let fragment=out.split_off(render_start);
                    out.push_str(&fragment.replace("    addq $1, hbc_pending(%rip)\n", "    call hbc_print_sep\n"));
                }
                if stderr {
                    // Route only the rendering fragment, never argument effects.
                    let fragment = out.split_off(render_start);
                    out.push_str(&fragment.replace("hbc_print_", "hbc_eprint_"));
                }
}
