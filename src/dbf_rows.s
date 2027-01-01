# rdi = DArr2 data, rsi = live count, rdx = caller's 3235-byte buffer.
# Returns image size, or zero. Never opens files or takes ownership.
.text
hrdbf_build_rows:
    xor %ecx, %ecx
# rcx = 0 default, 1 DBFCDX (FPT), 2 DBFNTX (DBT).
hrdbf_build_rows_mode:
    push %r12
    mov %rcx, %r12
    test %rdi, %rdi
    jz .Ldbr_bad
    test %rsi, %rsi
    jz .Ldbr_bad
    cmp $100, %rsi
    ja .Ldbr_bad
    mov %rdi, %r8
    mov %rdx, %rdi
    mov $3235, %ecx
    xor %eax, %eax
    rep stosb
    movb $3, (%rdx)
    lea 32(%rdx), %rdi
    mov $1, %r9d
.Ldbr_loop:
    cmpq $4, 8(%r8)
    jne .Ldbr_bad
    mov (%r8), %r10
    test %r10, %r10
    jz .Ldbr_bad
    cmpq $2, (%r10)
    je .Ldbr_name_tag_ok
    cmpq $4, (%r10)
    jne .Ldbr_bad
.Ldbr_name_tag_ok:
    cmpq $2, 16(%r10)
    je .Ldbr_type_tag_ok
    cmpq $4, 16(%r10)
    jne .Ldbr_bad
.Ldbr_type_tag_ok:
    mov 8(%r10), %r11
    test %r11, %r11
    jz .Ldbr_bad
    cmpq $1, -8(%r11)
    jb .Ldbr_bad
    cmpq $10, -8(%r11)
    ja .Ldbr_bad
    xor %ecx, %ecx
.Ldbr_name:
    movzbl (%r11,%rcx), %eax
    cmp $95, %eax
    je .Ldbr_save
    cmp $48, %eax
    jb .Ldbr_bad
    cmp $57, %eax
    ja .Ldbr_letter
    test %ecx, %ecx
    jz .Ldbr_bad
    jmp .Ldbr_save
.Ldbr_letter:
    and $223, %eax
    cmp $65, %eax
    jb .Ldbr_bad
    cmp $90, %eax
    ja .Ldbr_bad
.Ldbr_save:
    movb %al, (%rdi,%rcx)
    inc %rcx
    cmp -8(%r11), %rcx
    jb .Ldbr_name
    lea 32(%rdx), %r11
.Ldbr_dup:
    cmp %rdi, %r11
    je .Ldbr_type
    mov (%rdi), %rax
    cmp (%r11), %rax
    jne .Ldbr_more
    mov 8(%rdi), %eax
    and $65535, %eax
    mov 8(%r11), %ecx
    and $65535, %ecx
    cmp %ecx, %eax
    je .Ldbr_bad
.Ldbr_more:
    add $32, %r11
    jmp .Ldbr_dup
.Ldbr_type:
    mov 24(%r10), %r11
    test %r11, %r11
    jz .Ldbr_bad
    cmpq $1, -8(%r11)
    jne .Ldbr_bad
    movzbl (%r11), %eax
    cmp $61, %eax
    je .Ldbr_type_store
    and $223, %eax
.Ldbr_type_store:
    movb %al, 11(%rdi)
    mov 32(%r10), %rcx
    test %rcx, %rcx
    jz .Ldbr_dec
    cmp $9, %rcx
    jne .Ldbr_bad
.Ldbr_dec:
    mov 48(%r10), %rcx
    test %rcx, %rcx
    jz .Ldbr_width
    cmp $9, %rcx
    jne .Ldbr_bad
.Ldbr_width:
    mov 40(%r10), %rcx
    mov 56(%r10), %r11
    cmp $255, %rcx
    ja .Ldbr_bad
    cmp $15, %r11
    ja .Ldbr_bad
    cmp $78, %eax
    je .Ldbr_number
    cmp $70, %eax
    je .Ldbr_number
    cmp $73, %eax
    je .Ldbr_integer
    cmp $66, %eax
    je .Ldbr_double
    test %r11, %r11
    jne .Ldbr_bad
    cmp $67, %eax
    je .Ldbr_char
    cmp $68, %eax
    je .Ldbr_date
    cmp $64, %eax
    je .Ldbr_timestamp
    cmp $84, %eax
    je .Ldbr_timestamp
    cmp $61, %eax
    je .Ldbr_stamp
    cmp $77, %eax
    je .Ldbr_memo
    cmp $76, %eax
    jne .Ldbr_bad
    mov $1, %ecx
    jmp .Ldbr_char
.Ldbr_memo:
    cmp $1, %r12
    je .Ldbr_fpt
    cmp $10, %rcx
    jne .Ldbr_bad
    movb $131, (%rdx)
    mov $10, %ecx
    jmp .Ldbr_char
.Ldbr_fpt:
    cmp $4, %rcx
    jne .Ldbr_bad
    movb $245, (%rdx)
    jmp .Ldbr_char
.Ldbr_timestamp:
    cmp $8, %rcx
    jne .Ldbr_bad
    jmp .Ldbr_char
.Ldbr_stamp:
    movb $4, 18(%rdi)
.Ldbr_date:
    mov $8, %ecx
.Ldbr_char:
    test %rcx, %rcx
    jz .Ldbr_bad
    movw %cx, 16(%rdi)
    jmp .Ldbr_next
.Ldbr_integer:
    cmp $4, %rcx
    je .Ldbr_numok
.Ldbr_double:
    cmp $8, %rcx
    jne .Ldbr_bad
    jmp .Ldbr_numok
.Ldbr_number:
    cmp $20, %rcx
    ja .Ldbr_bad
    test %rcx, %rcx
    jz .Ldbr_bad
    test %r11, %r11
    jz .Ldbr_numok
    lea 1(%r11), %rax
    cmp %rax, %rcx
    jbe .Ldbr_bad
.Ldbr_numok:
    movb %cl, 16(%rdi)
    movb %r11b, 17(%rdi)
.Ldbr_next:
    add %rcx, %r9
    cmp $65535, %r9
    ja .Ldbr_bad
    add $16, %r8
    add $32, %rdi
    dec %rsi
    jnz .Ldbr_loop
    movb $13, (%rdi)
    movb $26, 2(%rdi)
    lea 2(%rdi), %rax
    sub %rdx, %rax
    movw %ax, 8(%rdx)
    movw %r9w, 10(%rdx)
    inc %rax
    pop %r12
    ret
.Ldbr_bad:
    xor %eax, %eax
    pop %r12
    ret

# Dyn matrix adapter: tag/payload in rdi/rsi, output rdx, RDD mode rcx.
# Tag 8 = owned tagged cells with length prefix; tag 16 = registry array.
# Borrow and normalize up to 100 child pairs. No mutation or allocation.
hrdbf_build_dyn_rows:
    sub $1640, %rsp
    mov %rdx, 1600(%rsp)
    mov %rcx, 1608(%rsp)
    call .Ldbr_unpack
    test %rax, %rax
    jz .Ldbr_dyn_bad
    test %rdx, %rdx
    jz .Ldbr_dyn_bad
    cmp $100, %rdx
    ja .Ldbr_dyn_bad
    mov %rax, 1616(%rsp)
    mov %rdx, 1624(%rsp)
    movq $0, 1632(%rsp)
.Ldbr_dyn_next:
    mov 1632(%rsp), %r9
    shl $4, %r9
    mov 1616(%rsp), %r10
    mov (%r10,%r9), %rdi
    mov 8(%r10,%r9), %rsi
    call .Ldbr_unpack
    test %rax, %rax
    jz .Ldbr_dyn_bad
    cmp $4, %rdx
    jne .Ldbr_dyn_bad
    mov 1632(%rsp), %r9
    shl $4, %r9
    mov %rax, (%rsp,%r9)
    mov %rdx, 8(%rsp,%r9)
    incq 1632(%rsp)
    mov 1632(%rsp), %rax
    cmp 1624(%rsp), %rax
    jb .Ldbr_dyn_next
    mov %rsp, %rdi
    mov 1624(%rsp), %rsi
    mov 1600(%rsp), %rdx
    mov 1608(%rsp), %rcx
    call hrdbf_build_rows_mode
    add $1640, %rsp
    ret
.Ldbr_dyn_bad:
    xor %eax, %eax
    add $1640, %rsp
    ret
.Ldbr_unpack:
    test %rsi, %rsi
    jz .Ldbr_unpack_bad
    cmp $8, %rdi
    je .Ldbr_unpack_owned
    cmp $16, %rdi
    jne .Ldbr_unpack_bad
    mov (%rsi), %rdx
    cmp 8(%rsi), %rdx
    ja .Ldbr_unpack_bad
    mov 24(%rsi), %rax
    ret
.Ldbr_unpack_owned:
    mov -8(%rsi), %rdx
    mov %rsi, %rax
    ret
.Ldbr_unpack_bad:
    xor %eax, %eax
    xor %edx, %edx
    ret
