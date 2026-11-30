# Original MIT counted-byte distinct-character list (first-appearance order).
# rdi=bytes,rsi=length -> independent owned string rax/rdx. The result is
# allocated with its exact length (owned strings are exact-capacity).
.text
hbc_charlist_linux:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    sub $256, %rsp
    mov %rdi, %r12
    mov %rsi, %r13
    # pass 1: count distinct bytes
    mov %rsp, %rdi
    xor %eax, %eax
    mov $256, %ecx
    rep stosb
    xor %r14d, %r14d
    mov %r12, %r8
    mov %r13, %rcx
    test %rcx, %rcx
    jz .Lcharlist_alloc
.Lcharlist_count:
    movzbl (%r8), %eax
    cmpb $0, (%rsp,%rax)
    jne .Lcharlist_cnext
    movb $1, (%rsp,%rax)
    inc %r14
.Lcharlist_cnext:
    inc %r8
    dec %rcx
    jnz .Lcharlist_count
.Lcharlist_alloc:
    mov %r14, %rsi
    call hbc_stralloc
    mov %rax, %rbx
    # pass 2: fill in first-appearance order
    mov %rsp, %rdi
    xor %eax, %eax
    mov $256, %ecx
    rep stosb
    mov %r12, %r8
    mov %rbx, %r9
    mov %r13, %rcx
    test %rcx, %rcx
    jz .Lcharlist_done
.Lcharlist_byte:
    movzbl (%r8), %eax
    cmpb $0, (%rsp,%rax)
    jne .Lcharlist_next
    movb $1, (%rsp,%rax)
    mov %al, (%r9)
    inc %r9
.Lcharlist_next:
    inc %r8
    dec %rcx
    jnz .Lcharlist_byte
.Lcharlist_done:
    mov %rbx, %rax
    mov %r14, %rdx
    add $256, %rsp
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret
