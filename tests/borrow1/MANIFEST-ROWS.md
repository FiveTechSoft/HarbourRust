# BORROW-1: the 43 manifest rows that changed

Verdict against a fresh oracle run (hbmk2, -gtstd, stdin /dev/null): stdout and exit code compared with the new hbc.

| row | old kind | new | verdict vs oracle |
|---|---|---|---|
| tests/t69_strparam_useaftermove.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t75_strparam_movetwice.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t123_qout_move_two_uses.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t124_qout_move_then_print.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t125_qout_move_in_expr.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t313_neg_hkeys_strparam_moved.prg | neg | removed; replaced by t313b (plain owned string, no hb_HKeys) pos2 | oracle REJECTS the original (LOCAL after a statement); t313b EQUAL |
| tests/t873_qout_move_neg.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t874_qout_move_after_neg.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t946_sequence_moved_again_neg.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t947_sequence_moved_later_neg.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t949_sequence_sibling_move_neg.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t950_sequence_print_move_neg.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t951_sequence_nested_move_neg.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t952_sequence_iif_cond_move_neg.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t953_sequence_iif_arm_move_neg.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t954_sequence_and_move_neg.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t955_sequence_or_move_neg.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t956_sequence_if_join_move_neg.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t957_sequence_loop_move_neg.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t958_sequence_lazy_arm_move_neg.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t959_sequence_lazy_and_move_neg.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t960_sequence_lazy_or_move_neg.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t962_sequence_double_consume_neg.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t964_qout_seq_sibling_move_neg.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t965_qout_seq_nested_move_neg.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t966_qout_seq_print_move_neg.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t967_qout_call_sibling_move_neg.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t968_clone_if_else_move_neg.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t969_clone_while_exit_move_neg.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t970_clone_for_exit_move_neg.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t971_clone_foreach_exit_move_neg.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t972_clone_nested_output_move_neg.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t973_clone_loop_continue_move_neg.prg | neg | removed from manifest (source kept) | both loop forever (timeout); no usable expectation |
| tests/t986_inline_if_move_neg.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t987_inline_if_qout_move_neg.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t1028_default_unused_moved_neg.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t1039_outstd_move_neg.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t1044_outerr_move_neg.prg | neg | streams2 | EQUAL (stdout+stderr+rc) |
| tests/t1050_empty_moved_neg.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t1706_nested_move_neg_same_call.prg | neg | pos2 | EQUAL (stdout+rc) - empty output (degenerate) |
| tests/t1707_nested_move_neg_after.prg | neg | pos2 | EQUAL (stdout+rc) |
| tests/t1708_nested_move_neg_twice.prg | neg | pos2 | EQUAL (stdout+rc) - empty output (degenerate) |
| tests/t1709_nested_move_neg_loop.prg | neg | pos2 | EQUAL (stdout+rc) - empty output (degenerate) |

t973_clone_loop_continue_move_neg.prg: `while .T.` with `loop` and no exit; the oracle and hbc both run until killed, so the program cannot be a pos2 row. Source kept.

t313_neg_hkeys_strparam_moved.prg: declares `local k` after an executable statement; the oracle's compiler refuses it, so the old negative only passed because of the move rule. Source kept; tests/t313b_strparam_borrow.prg keeps the borrow shape with a plain owned string and no hb_HKeys (the hb_HKeys form has a front-end limit under --target=windows --instrument, unrelated to this change); output equals the oracle.
