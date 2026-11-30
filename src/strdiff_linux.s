# Original MIT weighted edit distance (replace, delete, insert costs) between
# two byte strings. Safe range: texts of 1..4096 bytes, weights 0..65535, so every
# cost stays below 2^29 (the reference wraps in 32-bit arithmetic and keeps a full
# matrix, so larger inputs are not comparable). rdi=frame: 0 text1 ptr,8 len,
# 16 text2 ptr,24 len,32 replace,
# 40 delete,48 insert -> integer rax. Anything outside that range stops the
# program with a message (not modelled).
.text
hbc_strdiff_linux:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $24, %rsp
    mov %rdi, %r12
    cmpq $0, 8(%r12)
    je .Lsd_fatal
    cmpq $0, 24(%r12)
    je .Lsd_fatal
    cmpq $4096, 8(%r12)
    ja .Lsd_fatal
    cmpq $4096, 24(%r12)
    ja .Lsd_fatal
    cmpq $65535, 32(%r12)
    ja .Lsd_fatal
    cmpq $65535, 40(%r12)
    ja .Lsd_fatal
    cmpq $65535, 48(%r12)
    ja .Lsd_fatal
    mov 24(%r12), %rsi
    inc %rsi
    shl $4, %rsi
    call hbc_stralloc
    mov %rax, 0(%rsp)
    mov %rax, %r13
    mov 24(%r12), %rcx
    inc %rcx
    lea (%rax,%rcx,8), %r14
    xor %ecx, %ecx
.Lsd_init:
    mov %rcx, %rax
    imul 48(%r12), %rax
    mov %rax, (%r13,%rcx,8)
    inc %rcx
    cmp 24(%r12), %rcx
    jbe .Lsd_init
    xor %r15d, %r15d
.Lsd_row:
    cmp 8(%r12), %r15
    jae .Lsd_done
    inc %r15
    mov %r15, %rax
    imul 40(%r12), %rax
    mov %rax, (%r14)
    mov 0(%r12), %rax
    movzbl -1(%rax,%r15), %r8d
    mov 16(%r12), %r9
    mov $1, %ecx
.Lsd_col:
    cmp 24(%r12), %rcx
    ja .Lsd_swap
    mov -8(%r13,%rcx,8), %rax
    movzbl -1(%r9,%rcx), %edx
    cmp %r8d, %edx
    je .Lsd_same
    add 32(%r12), %rax
.Lsd_same:
    mov (%r13,%rcx,8), %rdx
    add 40(%r12), %rdx
    cmp %rax, %rdx
    jge .Lsd_n1
    mov %rdx, %rax
.Lsd_n1:
    mov -8(%r14,%rcx,8), %rdx
    add 48(%r12), %rdx
    cmp %rax, %rdx
    jge .Lsd_n2
    mov %rdx, %rax
.Lsd_n2:
    mov %rax, (%r14,%rcx,8)
    inc %rcx
    jmp .Lsd_col
.Lsd_swap:
    mov %r13, %rax
    mov %r14, %r13
    mov %rax, %r14
    jmp .Lsd_row
.Lsd_done:
    mov 24(%r12), %rcx
    mov (%r13,%rcx,8), %rbx
    mov 0(%rsp), %rdi
    call hbc_freestr
    mov %rbx, %rax
    add $24, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret
.Lsd_fatal:
    mov $1, %eax
    mov $2, %edi
    lea .Lsd_msg(%rip), %rsi
    mov $85, %edx
    syscall
    mov $231, %eax
    mov $1, %edi
    syscall
.Lsd_msg:
    .ascii "StrDiff: empty text, text over 4096 bytes or weight outside 0..65535 is not modelled"
    .byte 10
