# Own MIT hbct-style byte combiner (CharAdd/CharAnd/CharOr/CharXor).
# rdi/rsi=s1 ptr,len; rdx/rcx=s2 ptr,len; r8d=op (0 add,1 and,2 or,3 xor,4 sub).
# Returns an owned copy of s1 in rax/rdx with s2 applied cyclically.
.text
hbc_ctbin_linux:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    mov %rdx, %r12
    mov %rcx, %r13
    mov %r8d, %r14d
    call hbc_strcpy
    mov %rax, %rbx
    test %rdx, %rdx
    jz .Lctbin_done
    test %r13, %r13
    jnz .Lctbin_go
    cmp $1, %r14d
    jne .Lctbin_done
    xor %ecx, %ecx
.Lctbin_zero:
    movb $0, (%rbx,%rcx)
    inc %rcx
    cmp %rdx, %rcx
    jb .Lctbin_zero
    jmp .Lctbin_done
.Lctbin_go:
    xor %ecx, %ecx
    xor %esi, %esi
.Lctbin_loop:
    movzbl (%r12,%rsi), %edi
    movzbl (%rbx,%rcx), %r8d
    cmp $1, %r14d
    je .Lctbin_and
    cmp $2, %r14d
    je .Lctbin_or
    cmp $3, %r14d
    je .Lctbin_xor
    cmp $4, %r14d
    je .Lctbin_sub
    add %edi, %r8d
    jmp .Lctbin_store
.Lctbin_sub:
    sub %edi, %r8d
    jmp .Lctbin_store
.Lctbin_and:
    and %edi, %r8d
    jmp .Lctbin_store
.Lctbin_or:
    or %edi, %r8d
    jmp .Lctbin_store
.Lctbin_xor:
    xor %edi, %r8d
.Lctbin_store:
    mov %r8b, (%rbx,%rcx)
    inc %rsi
    cmp %r13, %rsi
    jb .Lctbin_nowrap
    xor %esi, %esi
.Lctbin_nowrap:
    inc %rcx
    cmp %rdx, %rcx
    jb .Lctbin_loop
.Lctbin_done:
    mov %rbx, %rax
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret
