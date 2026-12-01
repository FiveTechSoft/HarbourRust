# Own MIT shared-array comparison guard. Inputs follow hbc_dyn_eq.
# = and <> reject a registered array against any non-NIL value.
# The caller still owns the final inversion for <>.
.text
hbc_sarr_exact_guard:
    cmp $1, %rax
    je hbc_dynxeq_dd
    cmp $1, %rcx
    je hbc_dynxeq_dd
    cmp $16, %rax
    jne .Lsaex_right
    cmp $16, %rcx
    je hbc_dynxeq_dd
    jmp .Lsaex_error
.Lsaex_right:
    cmp $16, %rcx
    jne hbc_dynxeq_dd
.Lsaex_error:
    mov $2, %r9d
    jmp hbc_sarr_cmp_error
hbc_sarr_equal_guard:
    mov $0, %r9d
    jmp .Lsaeq_check
hbc_sarr_unequal_guard:
    mov $1, %r9d
.Lsaeq_check:
    cmp $1, %rax
    je hbc_dyn_eq
    cmp $1, %rcx
    je hbc_dyn_eq
    cmp $16, %rax
    je hbc_sarr_cmp_error
    cmp $16, %rcx
    jne hbc_dyn_eq
hbc_sarr_cmp_error:
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lsaeq_throw
    cmp $2, %r9d
    je hbc_dynxeq_error
    test %r9d, %r9d
    jnz hbc_dyncmp_ne_error
    jmp hbc_dyncmp_eq_error
.Lsaeq_throw:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error

# r9d order selector follows hbc_dynxcmp (1=<,2=>,3=<=,4=>=).
hbc_sarr_order_error:
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lsaeq_throw
    cmp $1, %r9d
    je hbc_dyncmp_lt_error
    cmp $2, %r9d
    je hbc_dyncmp_gt_error
    cmp $3, %r9d
    je hbc_dyncmp_le_error
    jmp hbc_dyncmp_ge_error
