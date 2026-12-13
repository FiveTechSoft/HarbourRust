# Original MIT: bounded typed synchronous file I/O, Linux x86-64.
.text
# rdi=path bytes, rsi=count, edx=open flags. Return fd or -1.
hbc_fileio_open:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    mov %rdi, %r12
    mov %rsi, %r13
    mov %edx, %r14d
    inc %rsi
    call hbc_stralloc
    mov %rax, %rbx
    mov %rax, %rdi
    mov %r12, %rsi
    mov %r13, %rcx
    rep movsb
    movb $0, (%rdi)
    mov $257, %eax
    mov $-100, %edi
    mov %rbx, %rsi
    mov %r14d, %edx
    mov $438, %r10d
    syscall
    call hbc_ferror_set_result
    test %rax, %rax
    mov $-1, %r12
    cmovns %rax, %r12
    mov %rbx, %rdi
    call hbc_freestr
    mov %r12, %rax
    xor %edx, %edx
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret
# rdi=fd, rsi=string, rdx=count. Return bytes written or zero.
hbc_fileio_write:
    test %rdx, %rdx
    jz .Lfileio_write_empty
    mov $1, %eax
    syscall
    call hbc_ferror_set_result
    xor %ecx, %ecx
    test %rax, %rax
    cmovs %rcx, %rax
    xor %edx, %edx
    ret
 .Lfileio_write_empty:
    # A zero-length write sets the file size to the current offset.
    # Convert a failed seek to the conventional -1 length, then report
    # the truncate result rather than translating the seek's errno.
    mov $8, %eax
    xor %esi, %esi
    mov $1, %edx
    syscall
    mov $-1, %rsi
    test %rax, %rax
    cmovns %rax, %rsi
    mov $77, %eax
    syscall
    cmp $-4, %rax
    je .Lfileio_write_empty
    call hbc_ferror_set_result
    xor %eax, %eax
    xor %edx, %edx
    ret
# Borrow the existing tagged path; neither branch takes ownership.
hbc_fileio_create_dyn_path:
    cmp $2, %al
    je .Lfileio_dyn_path_string
    cmp $4, %al
    jne .Lfileio_dyn_path_invalid
.Lfileio_dyn_path_string:
    test %rdx, %rdx
    je .Lfileio_dyn_path_invalid
    mov %rdx, %rdi
    mov -8(%rdx), %rsi
    mov $578, %edx
    jmp hbc_fileio_open
.Lfileio_dyn_path_invalid:
    movq $0, hbc_ferror_value(%rip)
    mov $-1, %rax
    xor %edx, %edx
    ret

# Current DATA snapshot stays alive in the caller until the write returns.
hbc_fileio_write_dyn_data:
    cmp $2, %al
    je .Lfileio_dyn_data_string
    cmp $4, %al
    jne .Lfileio_dyn_data_invalid
.Lfileio_dyn_data_string:
    test %rdx, %rdx
    je .Lfileio_dyn_data_invalid
    mov %rdx, %rsi
    mov -8(%rdx), %rdx
    jmp hbc_fileio_write
.Lfileio_dyn_data_invalid:
    movq $0, hbc_ferror_value(%rip)
    xor %eax, %eax
    xor %edx, %edx
    ret

# rdi=fd. Return logical.
hbc_fileio_close:
    mov $3, %eax
    syscall
    call hbc_ferror_set_result
    test %rax, %rax
    sete %al
    movzbq %al, %rax
    xor %edx, %edx
    ret
# rdi=fd, rsi=positive bounded count. Return owned counted string.
# A NUL ends the returned value, not the read operation's consumption.
hbc_fileio_readstr:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    sub $8, %rsp
    mov %rdi, %r12
    mov %rsi, %r13
    call hbc_stralloc
    mov %rax, %rbx
    mov %r12, %rdi
    mov %rbx, %rsi
    mov %r13, %rdx
    xor %eax, %eax
    syscall
    call hbc_ferror_set_result
    xor %edx, %edx
    test %rax, %rax
    jle .Lfileio_read_done
.Lfileio_nul:
    cmp %rax, %rdx
    jae .Lfileio_read_done
    cmpb $0, (%rbx,%rdx)
    je .Lfileio_read_done
    inc %rdx
    jmp .Lfileio_nul
.Lfileio_read_done:
    mov %rdx, -8(%rbx)
    mov %rbx, %rax
    add $8, %rsp
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret

# rdi=fd, rsi=owned mutable bytes, r8=buffer length, rdx=count.
# The logical length and any untouched suffix remain unchanged.
hbc_fileio_read:
    cmp %r8, %rdx
    ja .Lfileio_read_boundary
    xor %eax, %eax
    syscall
    call hbc_ferror_set_result
    xor %ecx, %ecx
    test %rax, %rax
    cmovs %rcx, %rax
    xor %edx, %edx
    ret
.Lfileio_read_zero:
    movq $0, hbc_ferror_value(%rip)
    xor %eax, %eax
    xor %edx, %edx
    ret

# Harbour permits count == logical length + 1, consuming an extra byte
# without extending the logical string. Our allocations have no implicit
# terminator cell: use one temporary for one read, then copy only valid cells.
.Lfileio_read_boundary:
    lea 1(%r8), %rcx
    cmp %rcx, %rdx
    jne .Lfileio_read_zero
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    sub $32, %rsp
    mov %rdi, %r12
    mov %rsi, %r13
    mov %r8, %r14
    mov %rdx, 8(%rsp)
    mov %rdx, %rsi
    call hbc_stralloc
    mov %rax, %rbx
    mov %r12, %rdi
    mov %rbx, %rsi
    mov 8(%rsp), %rdx
    xor %eax, %eax
    syscall
    call hbc_ferror_set_result
    xor %ecx, %ecx
    test %rax, %rax
    cmovs %rcx, %rax
    mov %rax, (%rsp)
    cmp %r14, %rax
    cmova %r14, %rax
    mov %rax, %rcx
    mov %rbx, %rsi
    mov %r13, %rdi
    rep movsb
    mov %rbx, %rdi
    call hbc_freestr
    mov (%rsp), %rax
    xor %edx, %edx
    add $32, %rsp
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret
