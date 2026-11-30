#!/usr/bin/env python3
"""Linux classes/objects differential gate. Requires an external real Harbour hbmk2.
Every positive probe is compiled by real Harbour and by HarbourRust from the same
source; both executables run and their stdout/stderr are compared byte for byte.
Declared-limit probes must run under Harbour and be a named compile-time
rejection under HarbourRust. Named negatives must be named rejections, never
panics. No network, installed-runtime changes, or repository fixture mutation.
"""
from pathlib import Path
import argparse, subprocess, sys, tempfile

POSITIVE = ["p159b_new_object_arg_init_reads_int_member","p166_object_param_stored_in_data","p167_object_param_returned_and_stored","p168_object_param_put_loop_no_leak_300000","p169_new_object_arg_init_stores","p170_new_object_arg_loop_no_leak_300000","p171_object_param_self_cycle_leak_declared_300000","p154_init_inherited_new_loop_no_leak_300000","p155_init_string_arg_loop_no_leak_300000","p156_init_returns_self_loop_no_leak_300000","p157_init_stores_self_cycle_leak_declared_300000","p158_method_object_param_loop_no_leak_300000","p162_user_new_calls_init_explicitly","p163_data_named_init","p164_child_without_init_new_with_and_without_args","p165_data_and_method_both_named_init","p137_method_init_not_called_by_new","p138_inherited_method_init","p141_user_new_constructor_and_init","p145_init_called_by_new_with_args_and_inheritance","p146_init_args_nil_fill_and_return_ignored","p147_user_new_in_parent_child_init_not_called","p148_init_new_loop_no_leak_300000","p133_keyword_member_chains","p134_keyword_members_after_call_receivers","p132_method_function_two_word_and_keyword_named_methods","p128_keyword_words_as_data_names","p129_keyword_words_as_method_names","p130_keyword_method_names_statement_calls","p127_fresh_receiver_data_read_no_leak_300000","p123_object_data_owner_discard_chain_ops_200000","p124_compound_send_operand_reassigns_receiver_data","p125_expanded_send_operand_reassigns_receiver_data","p03_readwrite","p116_self_member_chain_assign_compound","p117_self_led_statements","p112_object_data_empty_copy_then_live_alias","p113_object_data_chain_10000_release","p115_object_data_error_in_store_sequence_with","p114_object_data_tree_two_slots_release","p102_object_data_empty_copy","p103_object_data_alias_reassign","p104_object_data_subclass_in_slot","p105_object_data_deep_release","p106_object_data_break_during_store","p107_object_data_nil_over_aliased","p97_object_data_loop_nil_store","p100_object_data_retained_discard_stmt_send","p101_object_data_chain_cycle","p90_override_return_none_discarded","p91_override_return_self_both","p92_override_return_leaf_receiver","p93_unrelated_classes_same_message","p94_override_none_return_stmt_send","p95_override_param_unused_body","p01_defaults","p02_nil_default","p04_method_ret","p05_method_over_data",
    "p09","p10_init_per_inst","p10b_init_rerun","p11_sharing_assign","p12_sharing_param",
    "p13_virtual","p14_inherit_data","p15_inherit_method","p16","p17_arity","p18_identity",
    "p22_nodata","p23_print_obj","p24_param_virtual","p25_stress","p_sep","neg4",
    "t1","t1b","t2","t3","t4","neg15_dyn_concat","p26_qual_base","p27_qual_grand","p28_qual_data","p29_qual_ctor","p30_qual_inline","p31_var_as_export","p32_var_as_init_mismatch","p34_var_list_as","p35_var_as_case","p36_qual_base_typed_data","p37_var_list_as_only"]
DECLARED_LIMITS = {
    "p159_new_object_arg_init_reads_member": "FD1: `o:m + 1` where DATA m is stored a Dyn parameter (`::m := a`) is a named rejection (the member may hold a float; Harbour prints 6 for integers); moved here from the differential list",
    "p108_object_data_two_classes_one_slot": "an object DATA assigned objects of two unrelated classes is a named rejection (one static class per slot, or its subclasses); Harbour prints 1 then 2",
    "p109_object_data_scalar_in_object_slot": "an object DATA that also receives a scalar is a named rejection; Harbour prints 1 then 42",
    "p110_object_data_threads_codeblock": "object DATA with hb_threadStart on a codeblock is a named rejection (non-atomic reference count); Harbour -mt prints 3",
    "p111_object_data_threads_mutex_only": "object DATA in a program that only creates and locks a mutex is a named rejection (non-atomic reference count); Harbour -mt prints 3",
    "p118_compound_through_chained_receiver": "`a:peer:n += e` through a chained receiver is a named rejection (the receiver would be evaluated twice); Harbour prints 15",
    "p119_object_data_store_through_chain_send": "storing an object into an object DATA through a chained send (`::peer:item := t`) is a named rejection; Harbour prints 200000",
    "p120_call_receiver_member_assign": "`f():n := 5` (a call result as the assignment receiver) is a named parse rejection; Harbour prints 0",
    "p121_index_receiver_member_assign": "`a[1]:n := 7` (an indexed element as the assignment receiver) is a named parse rejection; Harbour prints 7",
    "p135_class_var_keyword_name": "`CLASS VAR next INIT 5` (a class variable with a keyword name) is a named rejection; Harbour prints 5",
    "p136_access_assign_keyword_name": "`ACCESS loop INLINE ...` / `ASSIGN loop(x) INLINE ...` is a named rejection; Harbour prints 10",
    "p139_method_init_inline": "`METHOD Init() INLINE ...` is a named rejection; Harbour prints 10",
    "p140_destructor_declaration": "`DESTRUCTOR Bye()` with `PROCEDURE Bye() CLASS P` is a named rejection; Harbour prints made, bye, end",
    "p142_error_handler": "`ERROR HANDLER Handler` is a named rejection; Harbour prints handler, NOTHING, end",
    "p143_on_error": "`ON ERROR Fallback` is a named rejection; Harbour prints fallback, end",
    "p144_init_exit_procedure": "`INIT PROCEDURE` / `EXIT PROCEDURE` are named rejections (only FUNCTION/PROCEDURE with a name is parsed at top level); Harbour prints boot, main, fin",
    "p149_super_init_forward_limit": "`::Super:Init( a )` forwarding an argument-less-evidence parameter (also `::Super:M( a )` on main) is a named rejection; Harbour prints 2 3",
    "p150_new_extra_args_limit": "`P():New( 1, 2, 3 )` with more arguments than Init declares is a named rejection (arity); Harbour ignores the extras and prints 1",
    "p151_pcount_in_init_limit": "`PCount()` inside Init (or any method) is a named rejection; Harbour prints 0 NIL / 1 1",
    "p152_new_with_forwarded_param_limit": "`P():New( x )` where `x` is a parameter without literal evidence at any call is a named rejection (the receiver is an object argument to a parameter without type evidence); Harbour prints 5 / s",
    "p153_init_creates_object_limit": "an Init that stores a new object in object DATA is a named rejection (a method that creates an object while its parameter has no type evidence); Harbour prints 5 6",
    "p160_new_loop_variable_arg_limit": "`P():New( i )` with a loop variable (not a literal) is a named rejection (same family as p152: only literal arguments give a New parameter its type); Harbour prints 900000",
    "p161_super_new_in_user_new_limit": "`::Super:New( a )` inside a user-defined New whose parent has an Init is a named rejection (Harbour runs the parent's default New, which calls the parent's Init: `P init`, then 5 7)",
    "p175_body_pins_class_other_class_arg_limit": "a function whose body pins class D (a member only D has) called with an object of an unrelated class E is a named rejection at the call (never static dispatch of D on E); Harbour runs it and raises 'Message not found' inside the sequence (prints 11, no method). C16 does not change this: main 470def5a gives the same rejection",
    "p176_body_pins_class_setter_other_class_arg_limit": "same as p175 for a member assignment (`x:v := 5` pins D, an unrelated class E is passed): named rejection; Harbour raises 'Message not found' (prints no setter)",
    "p172_object_param_two_classes_limit": "one method parameter receiving objects of two unrelated classes at different calls and stored in one DATA is a named rejection (the parameter merges to a dynamic value); Harbour prints 1 2",
    "p173_object_param_subclass_and_base_limit": "one method parameter receiving a base-class object at one call and a subclass object at another is a named rejection (same merge); Harbour prints 1 2",
    "p174_object_param_fresh_object_then_nil_limit": "an object parameter that also receives a fresh `D():New()` argument and NIL is a named rejection; Harbour prints 5 .T.",
    "p131_len_of_string_data_member": "`Len(p:s)` where `s` is a string DATA is a named rejection (`len` expects an array); Harbour prints 3",
    "p126_self_peer_compound_assign": "`Self:peer:n += 5` (a compound assignment through a chained `Self:` receiver) is a named rejection; Harbour prints 30",
    "p122_compound_receiver_rebound_by_operand": "`a:n += f(@a)` where the operand rebinds the receiver is outside the subset (@ on an object); Harbour prints 7",
    "p98_object_data_threads": "object-valued DATA in a program that starts threads or uses mutexes is a named rejection (the object reference count is not atomic); Harbour needs -mt and prints 3",
    "p99_self_forwarder_override_param": "a Self forwarder (::Setup(k)) whose message is overridden with a different body is rejected by the parameter-without-type-evidence screen (its wording says object argument although k is a number); Harbour prints 7 1007 / 11 1011",
    "p96_override_param_int_vs_string_exact_receivers": "a message overridden with an integer and a string parameter is a named rejection even when each send has an exact receiver (the receiver class is static, a base-typed receiver could hold a subclass); Harbour prints 2 3",
    "p79_override_param_types_differ": "overrides of one message whose parameter representations differ (integer vs string) reached by one forwarding send are a named rejection; Harbour prints 101 sx",
    "p88_return_types_differ": "overrides of one message that return different representations (integer vs string) reached by one send are a named rejection; Harbour prints 7 text",
    "p07_self_chain":    "the T():New():Bump() send chain as a statement is outside the supported subset (the `::a += 10` member compound is accepted since the ::name op= e increment)",
    "p21_multi_inherit": "multiple inheritance is a named compile-time rejection",
    "p33_var_as_date":   "VAR ... AS DATE is a named compile-time rejection (only NUMERIC, CHARACTER, STRING, LOGICAL are supported)",
}
NEGATIVES = ["neg1","neg2","neg3","neg5","neg6","neg7","neg8","neg9","neg10",
    "neg11","neg12","neg13","neg14_ambig_member","neg16_qual_datacoll","neg17_qual_nonancestor","neg20_var_init_noexpr","neg21_exported_nocolon","neg22_self_outside_method","neg23_keyword_class_as_data_name","neg24_keyword_if_as_method_name","neg25_visibility_same_line_exported_data","neg26_visibility_same_line_hidden_protected","neg27_visibility_same_line_export_var","neg28_method_destructor_spelling","neg29_onerror_name_without_handler"]

def run(cmd, cwd, label, timeout=120):
    p = subprocess.run([str(v) for v in cmd], cwd=cwd, capture_output=True, timeout=timeout)
    for suffix, data in [("stdout", p.stdout), ("stderr", p.stderr),
                         ("rc", str(p.returncode).encode())]:
        (cwd / (label + "." + suffix)).write_bytes(data)
    return p

def hbc_compile(hbc, src, work, tag):
    asm = work / (tag + ".s")
    p = run([hbc, src, asm], work, tag + ".hbc")
    if p.returncode != 0:
        return None, p
    run(["as", "-o", work / (tag + ".o"), asm], work, tag + ".as")
    p2 = run(["ld", "-o", work / (tag + ".x"), work / (tag + ".o")], work, tag + ".ld")
    if p2.returncode != 0:
        return None, p2
    return work / (tag + ".x"), p

def harbour_compile(hbmk2, src, work, tag):
    out = work / (tag + "_hb")
    mt = ["-mt"] if "threads" in tag else []
    p = run([hbmk2, "-quiet"] + mt + ["-gtstd", "-w0", "-o" + str(out), src], work, tag + ".hbmk2", timeout=300)
    if p.returncode != 0 or not out.exists():
        return None
    return out

def named_rejection(p):
    err = p.stderr.decode("utf-8", "replace")
    if p.returncode == 0:
        return None
    if "panic" in err.lower() or "unwrap" in err.lower():
        return None
    return err

def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--compiler", required=True, help="HarbourRust hbc executable")
    ap.add_argument("--hbmk2", required=True, help="external official Harbour hbmk2")
    ap.add_argument("--output", help="new directory for full evidence; defaults to a temporary directory")
    args = ap.parse_args()
    hbc = Path(args.compiler).resolve()
    hbmk2 = Path(args.hbmk2).resolve()
    inputs = Path(__file__).resolve().parent / "programs"
    if args.output:
        output = Path(args.output).resolve()
        output.mkdir(parents=True, exist_ok=False)
    else:
        output = Path(tempfile.mkdtemp(prefix="harbourrust-classes-"))
    print("Evidence:", output, flush=True)

    passed, failed = [], []

    for name in POSITIVE:
        src = inputs / (name + ".prg")
        work = output / name
        work.mkdir()
        hb = harbour_compile(hbmk2, src, work, name)
        if hb is None:
            failed.append((name, "Harbour build failed")); continue
        mine, _ = hbc_compile(hbc, src, work, name)
        if mine is None:
            failed.append((name, "hbc compile/link failed")); continue
        rhb = run([hb], work, name + ".run-harbour")
        rme = run([mine], work, name + ".run-hbc")
        if rhb.stdout == rme.stdout and rhb.stderr == rme.stderr:
            passed.append(name)
        else:
            failed.append((name, "output differs from Harbour"))

    for name, why in DECLARED_LIMITS.items():
        src = inputs / (name + ".prg")
        work = output / name
        work.mkdir()
        hb = harbour_compile(hbmk2, src, work, name)
        if hb is None:
            failed.append((name, "Harbour build failed; limit probe must run under Harbour")); continue
        rhb = run([hb], work, name + ".run-harbour")
        if rhb.returncode != 0:
            failed.append((name, "Harbour run failed; limit probe must run under Harbour")); continue
        _, p = hbc_compile(hbc, src, work, name)
        err = named_rejection(p)
        if err is None:
            failed.append((name, "expected a named hbc rejection: " + why)); continue
        (work / (name + ".limit")).write_text("DECLARED LIMIT: " + why + "\n" + err)
        passed.append(name)

    for name in NEGATIVES:
        src = inputs / (name + ".prg")
        work = output / name
        work.mkdir()
        _, p = hbc_compile(hbc, src, work, name)
        if named_rejection(p) is None:
            failed.append((name, "expected a named hbc rejection, got success or panic"))
        else:
            passed.append(name)

    total = len(POSITIVE) + len(DECLARED_LIMITS) + len(NEGATIVES)
    print(f"classes gate: {len(passed)}/{total} pass "
          f"({len(POSITIVE)} differential, {len(DECLARED_LIMITS)} declared limits, "
          f"{len(NEGATIVES)} named negatives)")
    for name, why in failed:
        print("FAIL", name, "-", why)
    # Windows battery inventory (CI job classes-windows): every program needs a
    # runnable .out or a rejections.tsv row. Emit-only: no Wine/Windows needed.
    win = subprocess.run([sys.executable, str(Path(__file__).resolve().parent / "check_windows.py"),
                          str(hbc), "--emit-only"], capture_output=True, text=True)
    last = (win.stdout.strip().splitlines() or ["(no output)"])[-1]
    print("windows battery inventory (emit-only):", "PASS" if win.returncode == 0 else "FAIL", "-", last)
    if win.returncode:
        failed.append(("check_windows.py", win.stdout[-400:] + win.stderr[-400:]))
    if failed:
        sys.exit(1)

if __name__ == "__main__":
    main()
