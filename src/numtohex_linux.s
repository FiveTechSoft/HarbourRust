# Own MIT hb_NumToHex, measured Linux oracle (probes nth, nth2, nth3).
# Natural form: zero renders "0", a non-negative value renders with its
# minimal nibble count, a negative value renders as 16 two's-complement
# digits. Width form: w = max(digits, 1); w <= 16 masks the value to
# w*4 bits and renders exactly w digits; w > 16 renders the 16 digits
# zero-padded left to w; the oracle clamps w to 32 (probe nthw:
# widths 100, 100000 and 1000000000 all yield a 32-byte string).
# Uppercase alphabet.
# rdi = value, rsi = digits, rdx = width-present flag -> rax/rdx owned.
.text
hbc_numtohex_linux:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $24, %rsp
    mov %rdi, %rbx
    test %rdx, %rdx
    jz .Lnth_natural
    mov %rsi, %r12
    cmp $1, %r12
    jge .Lnth_wok
    mov $1, %r12d
.Lnth_wok:
    cmp $32, %r12
    jle .Lnth_capped
    mov $32, %r12d
.Lnth_capped:
    cmp $16, %r12
    ja .Lnth_wide
    mov %r12, %rcx
    shl $2, %ecx
    cmp $64, %ecx
    je .Lnth_masked
    mov $1, %rax
    shl %cl, %rax
    dec %rax
    and %rax, %rbx
.Lnth_masked:
    mov %r12, %r13
    jmp .Lnth_render
.Lnth_wide:
    mov $16, %r13d
    jmp .Lnth_render
.Lnth_natural:
    test %rbx, %rbx
    jns .Lnth_pos
    mov $16, %r13d
    mov %r13, %r12
    jmp .Lnth_render
.Lnth_pos:
    mov %rbx, %rax
    xor %r13d, %r13d
.Lnth_count:
    inc %r13d
    shr $4, %rax
    jnz .Lnth_count
    mov %r13, %r12
.Lnth_render:
    lea -40(%rbp), %rdi
    mov %r13, %rcx
.Lnth_digloop:
    mov %rbx, %rax
    and $15, %eax
    cmp $10, %eax
    jb .Lnth_dec
    add $7, %eax
.Lnth_dec:
    add $48, %eax
    dec %rdi
    mov %al, (%rdi)
    shr $4, %rbx
    dec %ecx
    jnz .Lnth_digloop
    mov %r12, %rsi
    call hbc_stralloc
    mov %rax, %r14
    mov %rax, %rdi
    mov %r12, %rcx
    sub %r13, %rcx
    mov $48, %al
    rep stosb
    lea -40(%rbp), %rsi
    sub %r13, %rsi
    mov %r13, %rcx
    rep movsb
    mov %r14, %rax
    mov %r12, %rdx
    add $24, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    leave
    ret
