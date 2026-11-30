# Own MIT hbct-style WordRem/WordOnly/WordOne and CharRepl.
# rdi = pointer to a block of qwords [s ptr, s len, a ptr, a len, b ptr, b len, flag];
# esi = mode: 0 WordRem(a set), 1 WordOnly(a set), 2 WordOne(no set), 3 WordOne(a set),
#             4 CharRepl(a = search set, b = replace set, flag: single pass).
# Words are the 2-byte units at even offsets of s (an odd last byte is kept as is).
# Works on a private copy; returns an exact owned string in rax/rdx.
.text
hbc_ctword_linux:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $24, %rsp
    mov %rdi, %r13
    mov %esi, %r14d
    mov 0(%r13), %rdi
    mov 8(%r13), %rsi
    call hbc_strcpy
    mov %rax, %rbx
    mov %rdx, %r12
    mov %rax, 8(%rsp)
    mov 48(%r13), %rax
    mov %rax, %r15
    cmp $4, %r14d
    je .Lctw_repl
    # word modes: rsi = read index, rdi = write index
    xor %esi, %esi
    xor %edi, %edi
.Lctw_loop:
    lea 2(%rsi), %rax
    cmp %r12, %rax
    ja .Lctw_tail
    movzbl (%rbx,%rsi), %r8d
    movzbl 1(%rbx,%rsi), %r9d
    # membership of the pair in the set words
    xor %r10d, %r10d
    mov 24(%r13), %rcx
    shr $1, %rcx
    mov 16(%r13), %rdx
    xor %eax, %eax
.Lctw_mem:
    cmp %rcx, %rax
    jae .Lctw_memdone
    lea (%rdx,%rax,2), %r11
    movzbl (%r11), %ecx
    cmp %r8d, %ecx
    jne .Lctw_memn
    movzbl 1(%r11), %ecx
    cmp %r9d, %ecx
    jne .Lctw_memn
    mov $1, %r10d
    jmp .Lctw_memdone
.Lctw_memn:
    mov 24(%r13), %rcx
    shr $1, %rcx
    inc %rax
    jmp .Lctw_mem
.Lctw_memdone:
    add $2, %rsi
    cmp $0, %r14d
    je .Lctw_rem
    cmp $1, %r14d
    je .Lctw_only
    cmp $2, %r14d
    je .Lctw_one
    # mode 3: collapse only set words
    test %r10d, %r10d
    jz .Lctw_keep
    jmp .Lctw_dup
.Lctw_one:
.Lctw_dup:
    cmp $2, %rdi
    jb .Lctw_keep
    movzbl -2(%rbx,%rdi), %ecx
    cmp %r8d, %ecx
    jne .Lctw_keep
    movzbl -1(%rbx,%rdi), %ecx
    cmp %r9d, %ecx
    jne .Lctw_keep
    jmp .Lctw_loop
.Lctw_rem:
    test %r10d, %r10d
    jnz .Lctw_loop
    jmp .Lctw_keep
.Lctw_only:
    test %r10d, %r10d
    jz .Lctw_loop
.Lctw_keep:
    mov %r8b, (%rbx,%rdi)
    mov %r9b, 1(%rbx,%rdi)
    add $2, %rdi
    jmp .Lctw_loop
.Lctw_tail:
    cmp %r12, %rsi
    jae .Lctw_fin
    movzbl (%rbx,%rsi), %eax
    mov %al, (%rbx,%rdi)
    inc %rdi
.Lctw_fin:
    mov %rdi, %r12
    jmp .Lctw_exact
.Lctw_repl:
    cmpq $0, 24(%r13)
    je .Lctw_exact
    cmpq $0, 40(%r13)
    je .Lctw_exact
    mov 16(%r13), %r8
    mov 24(%r13), %r9
    mov 32(%r13), %r10
    mov 40(%r13), %r11
    test %r15d, %r15d
    jnz .Lctw_single
    xor %ecx, %ecx
.Lctw_ci:
    cmp %r9, %rcx
    jae .Lctw_exact
    movzbl (%r8,%rcx), %eax
    mov %rcx, %rdx
    cmp %r11, %rdx
    jb .Lctw_ri
    lea -1(%r11), %rdx
.Lctw_ri:
    movzbl (%r10,%rdx), %edx
    xor %esi, %esi
.Lctw_cs:
    cmp %r12, %rsi
    jae .Lctw_cn
    cmp (%rbx,%rsi), %al
    jne .Lctw_csn
    mov %dl, (%rbx,%rsi)
.Lctw_csn:
    inc %rsi
    jmp .Lctw_cs
.Lctw_cn:
    inc %rcx
    jmp .Lctw_ci
.Lctw_single:
    xor %esi, %esi
.Lctw_ss:
    cmp %r12, %rsi
    jae .Lctw_exact
    movzbl (%rbx,%rsi), %eax
    mov %r9, %rcx
.Lctw_sf:
    test %rcx, %rcx
    jz .Lctw_ssn
    dec %rcx
    cmp (%r8,%rcx), %al
    jne .Lctw_sf
    mov %rcx, %rdx
    cmp %r11, %rdx
    jb .Lctw_sr
    lea -1(%r11), %rdx
.Lctw_sr:
    movzbl (%r10,%rdx), %edx
    mov %dl, (%rbx,%rsi)
.Lctw_ssn:
    inc %rsi
    jmp .Lctw_ss
.Lctw_exact:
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
