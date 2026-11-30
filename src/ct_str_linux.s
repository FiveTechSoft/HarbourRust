# Own MIT hbct-style string transforms.
# rdi/rsi=s ptr,len; rdx/rcx=set ptr,len; r8d=mode; r9d=flag.
# modes: 0 CharSwap 1 CharRem 2 CharOne(no set) 3 CharOne(set) 4 CharOnly
#        5 CharMirr (flag: keep trailing spaces) 6 WordSwap (flag: reverse inside words)
# Works on a private copy, compacts in place, returns an exact owned string.
.text
hbc_ctstr_linux:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $24, %rsp
    mov %rdx, %r13
    mov %rcx, %r14
    mov %r8d, %r15d
    mov %r9d, 0(%rsp)
    call hbc_strcpy
    mov %rax, %rbx
    mov %rdx, %r12
    mov %rax, 8(%rsp)
    mov %r12, %rcx
    cmp $0, %r15d
    je .Lcts_swap
    cmp $5, %r15d
    je .Lcts_mirr
    cmp $6, %r15d
    je .Lcts_wswap
    # compaction modes: rsi=read idx, rdi=write idx
    xor %esi, %esi
    xor %edi, %edi
.Lcts_cl:
    cmp %r12, %rsi
    jae .Lcts_done
    movzbl (%rbx,%rsi), %eax
    inc %rsi
    cmp $2, %r15d
    je .Lcts_one
    cmp $3, %r15d
    je .Lcts_one
    # rem / only: membership
    xor %ecx, %ecx
    xor %edx, %edx
.Lcts_find:
    cmp %r14, %rcx
    jae .Lcts_fnd
    cmp (%r13,%rcx), %al
    jne .Lcts_fn
    mov $1, %edx
    jmp .Lcts_fnd
.Lcts_fn:
    inc %rcx
    jmp .Lcts_find
.Lcts_fnd:
    cmp $4, %r15d
    je .Lcts_only
    test %edx, %edx
    jnz .Lcts_cl
    jmp .Lcts_keep
.Lcts_only:
    test %edx, %edx
    jz .Lcts_cl
    jmp .Lcts_keep
.Lcts_one:
    test %rdi, %rdi
    jz .Lcts_keep
    cmp -1(%rbx,%rdi), %al
    jne .Lcts_keep
    cmp $2, %r15d
    je .Lcts_cl
    xor %ecx, %ecx
.Lcts_o3:
    cmp %r14, %rcx
    jae .Lcts_keep
    cmp (%r13,%rcx), %al
    je .Lcts_cl
    inc %rcx
    jmp .Lcts_o3
.Lcts_keep:
    mov %al, (%rbx,%rdi)
    inc %rdi
    jmp .Lcts_cl
.Lcts_swap:
    xor %esi, %esi
.Lcts_sw1:
    lea 2(%rsi), %rax
    cmp %r12, %rax
    ja .Lcts_done
    movzbl (%rbx,%rsi), %eax
    movzbl 1(%rbx,%rsi), %edx
    mov %dl, (%rbx,%rsi)
    mov %al, 1(%rbx,%rsi)
    add $2, %rsi
    jmp .Lcts_sw1
.Lcts_mirr:
    mov %r12, %rcx
    cmpl $0, 0(%rsp)
    je .Lcts_mrev
.Lcts_mtrim:
    test %rcx, %rcx
    jz .Lcts_mrev
    cmpb $32, -1(%rbx,%rcx)
    jne .Lcts_mrev
    dec %rcx
    jmp .Lcts_mtrim
.Lcts_mrev:
    xor %esi, %esi
    lea -1(%rcx), %rdi
.Lcts_mr1:
    cmp %rdi, %rsi
    jge .Lcts_done
    movzbl (%rbx,%rsi), %eax
    movzbl (%rbx,%rdi), %edx
    mov %dl, (%rbx,%rsi)
    mov %al, (%rbx,%rdi)
    inc %rsi
    dec %rdi
    jmp .Lcts_mr1
.Lcts_wswap:
    xor %esi, %esi
.Lcts_ws1:
    lea 4(%rsi), %rax
    cmp %r12, %rax
    ja .Lcts_done
    movzbl (%rbx,%rsi), %eax
    movzbl 1(%rbx,%rsi), %edx
    movzbl 2(%rbx,%rsi), %ecx
    movzbl 3(%rbx,%rsi), %edi
    cmpl $0, 0(%rsp)
    jne .Lcts_wsr
    mov %cl, (%rbx,%rsi)
    mov %dil, 1(%rbx,%rsi)
    mov %al, 2(%rbx,%rsi)
    mov %dl, 3(%rbx,%rsi)
    jmp .Lcts_wsn
.Lcts_wsr:
    mov %dil, (%rbx,%rsi)
    mov %cl, 1(%rbx,%rsi)
    mov %dl, 2(%rbx,%rsi)
    mov %al, 3(%rbx,%rsi)
.Lcts_wsn:
    add $4, %rsi
    jmp .Lcts_ws1
.Lcts_done:
    # compaction modes leave the new length in rdi; others keep r12
    cmp $1, %r15d
    jb .Lcts_exact
    cmp $4, %r15d
    ja .Lcts_exact
    mov %rdi, %r12
.Lcts_exact:
    mov %rbx, %rdi
    mov %r12, %rsi
    call hbc_strcpy
    mov %rax, 16(%rsp)
    mov %rdx, %r12
    mov 8(%rsp), %rdi
    call hbc_freestr
    mov 16(%rsp), %rax
    mov %r12, %rdx
    add $24, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret
