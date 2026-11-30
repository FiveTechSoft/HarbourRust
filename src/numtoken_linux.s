# Original MIT NumToken: count tokens in a counted byte string.
# rdi=bytes,rsi=length,rdx=delims,rcx=delims length (0 = default set),
# r8=skip width (<=0 means unlimited) -> rax=token count.
# A token starts at each position reached after a terminator; a terminating
# delimiter is followed by up to <skip> delimiters that are consumed (so
# with skip 1 every delimiter separates and empty tokens are counted). At
# the very start up to skip-1 delimiters are consumed first. Unlimited
# skip collapses every delimiter run.
.text
hbc_numtoken_linux:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $256, %rsp
    mov %rdi, %r12
    mov %rsi, %r13
    # delimiter table
    mov %rdx, %r10
    mov %rcx, %r11
    mov %rsp, %rdi
    xor %eax, %eax
    mov $256, %ecx
    rep stosb
    test %r11, %r11
    jnz .Lnt_custom
    lea .Lnt_defaults(%rip), %r9
    mov $26, %ecx
.Lnt_defl:
    movzbl (%r9), %eax
    movb $1, (%rsp,%rax)
    inc %r9
    dec %ecx
    jnz .Lnt_defl
    jmp .Lnt_ready
.Lnt_custom:
    movzbl (%r10), %eax
    movb $1, (%rsp,%rax)
    inc %r10
    dec %r11
    jnz .Lnt_custom
.Lnt_ready:
    xor %ebx, %ebx
    xor %r15d, %r15d
    mov %r8, %r14
    test %r14, %r14
    jg .Lnt_skipok
    mov $-1, %r14
.Lnt_skipok:
    # leading: consume up to skip-1 delimiters
    mov %r14, %rcx
    dec %rcx
.Lnt_lead:
    test %rcx, %rcx
    jz .Lnt_loop
    cmp %r13, %r15
    jae .Lnt_loop
    movzbl (%r12,%r15), %eax
    cmpb $0, (%rsp,%rax)
    je .Lnt_loop
    inc %r15
    dec %rcx
    jmp .Lnt_lead
.Lnt_loop:
    cmp %r13, %r15
    jae .Lnt_done
    inc %rbx
.Lnt_scan:
    cmp %r13, %r15
    jae .Lnt_done
    movzbl (%r12,%r15), %eax
    cmpb $0, (%rsp,%rax)
    jne .Lnt_term
    inc %r15
    jmp .Lnt_scan
.Lnt_term:
    mov %r14, %rcx
.Lnt_cons:
    test %rcx, %rcx
    jz .Lnt_loop
    cmp %r13, %r15
    jae .Lnt_done
    movzbl (%r12,%r15), %eax
    cmpb $0, (%rsp,%rax)
    je .Lnt_loop
    inc %r15
    dec %rcx
    jmp .Lnt_cons
.Lnt_done:
    mov %rbx, %rax
    add $256, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret
.Lnt_defaults:
    .byte 0, 9, 10, 12, 26, 32, 33, 35, 37, 38, 40, 41, 42, 43, 44, 45, 46, 47, 58, 59, 60, 62, 63, 92, 138, 140
