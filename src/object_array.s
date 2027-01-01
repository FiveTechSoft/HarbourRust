# Own MIT object-array runtime foundation (not yet emitted by HarbourRust).
# Internal register ABI is shared by x86-64 Linux and Windows emitters.
# Slot is {data pointer, live length}; at data-8 is hbc_aadd capacity.
# Each 16-byte cell is exclusively {13, non-null object pointer}.
# Slot must be initialized {0,0}; it is an owner, never copied by value.
# The caller owns a valid borrowed source pointer, and manages concurrency.
# No class checking here: a future compiler front end must enforce that.
.text
.globl hbc_oarr_append
hbc_oarr_append:
    # rdi slot, rsi borrowed object -> eax=1 appended, 0 if null.
    test %rdi, %rdi
    jz .Loarr_append_no
    test %rsi, %rsi
    jz .Loarr_append_no
    push %rbp
    mov %rsp, %rbp
    sub $16, %rsp
    movq $13, (%rsp)
    mov %rsi, 8(%rsp)
    mov %rsp, %rdx
    mov $16, %esi
    call hbc_aadd
    # Move/copy of cells in hbc_aadd changes no references. Each
    # successful insertion adds exactly ONE owned object reference.
    mov 8(%rsp), %rdi
    call hrobj_retain
    mov $1, %eax
    leave
    ret
.Loarr_append_no:
    xor %eax, %eax
    ret

.globl hbc_oarr_get
hbc_oarr_get:
    # rdi slot, rsi one-based index -> owned object pointer or 0.
    # The recipient must release its reference independently.
    test %rdi, %rdi
    jz .Loarr_get_no
    test %rsi, %rsi
    jle .Loarr_get_no
    cmp 8(%rdi), %rsi
    ja .Loarr_get_no
    mov (%rdi), %rax
    test %rax, %rax
    jz .Loarr_get_no
    dec %rsi
    shl $4, %rsi
    add %rsi, %rax
    cmpq $13, (%rax)
    jne .Loarr_get_no
    mov 8(%rax), %rax
    test %rax, %rax
    jz .Loarr_get_no
    push %rbp
    mov %rsp, %rbp
    sub $16, %rsp
    mov %rax, (%rsp)
    mov %rax, %rdi
    call hrobj_retain
    mov (%rsp), %rax
    leave
    ret
.Loarr_get_no:
    xor %eax, %eax
    ret

.globl hbc_oarr_clear
hbc_oarr_clear:
    # rdi slot. Detach first, then release each cell once and free the
    # existing hbc_aadd buffer. Repeated clear on a valid slot is a no-op.
    test %rdi, %rdi
    jz .Loarr_clear_no
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    sub $8, %rsp
    mov (%rdi), %rbx
    mov 8(%rdi), %r12
    movq $0, (%rdi)
    movq $0, 8(%rdi)
    test %rbx, %rbx
    jz .Loarr_clear_done
    mov %rbx, %r13
.Loarr_clear_loop:
    test %r12, %r12
    jz .Loarr_clear_free
    # Valid arrays always have this tag. Never pass a scalar payload
    # to hrobj_release if an invalid internal cell is encountered.
    cmpq $13, (%r13)
    jne .Loarr_clear_next
    mov 8(%r13), %rdi
    call hrobj_release
.Loarr_clear_next:
    add $16, %r13
    dec %r12
    jmp .Loarr_clear_loop
.Loarr_clear_free:
    mov %rbx, %rdi
    mov $16, %esi
    call hbc_free
.Loarr_clear_done:
    add $8, %rsp
    pop %r13
    pop %r12
    pop %rbx
    leave
.Loarr_clear_no:
    ret
