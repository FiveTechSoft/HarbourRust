# Field-first bare-name resolution for macro text, embedded only in
# DBF-used macro-mode programs. Sister of memvar_shims.s; never referenced
# otherwise. HRMV_OK(0) and a compiler-owned cell on hit, HRMV_UNDEFINED(1)
# on a miss - the evaluator then falls through to the MEMVAR path.
.text
hrm_field_get:
    push %rbp
    mov %rsp,%rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    and $-16,%rsp
    sub $32,%rsp
    mov %rcx,(%rsp)
    mov %rsi,%rdi
    mov %rdx,%rsi
    call hrdbf_app_fieldpos
    test %eax,%eax
    je .Lfield_miss
    mov %eax,%edi
    lea hbc_strcpy(%rip),%rsi
    call hrdbf_app_get
    mov (%rsp),%rcx
    mov %eax,(%rcx)
    mov %rdx,8(%rcx)
    xor %eax,%eax
    lea -40(%rbp),%rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret
.Lfield_miss:
    mov $1,%eax
    lea -40(%rbp),%rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret
