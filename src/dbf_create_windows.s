# Native Windows DBF creation. SysV internal entry: path, image, size.
# Windows calls use shadow space and aligned stack. Existing DBF path
# validation and fatal-error reporting are reused from the embedded adapter.
.text
hrdbf_app_createwin:
    push %rbp
    mov %rsp, %rbp
    sub $4000, %rsp
    mov %rsi, 48(%rsp)
    mov %rdx, 56(%rsp)
    cmp $67, %rdx
    jb .Ldbcw_fail
    cmp $3235, %rdx
    ja .Ldbcw_fail
    mov %rdi, %rcx
    lea 80(%rsp), %rdx
    call hrdbfw_path
    test %eax, %eax
    jz .Ldbcw_fail
    mov 48(%rsp), %r10
    mov 56(%rsp), %r11
    xor %eax, %eax
.Ldbcw_copy:
    movb (%r10,%rax), %cl
    movb %cl, 640(%rsp,%rax)
    inc %rax
    cmp %r11, %rax
    jb .Ldbcw_copy
    lea 608(%rsp), %rcx
    call GetSystemTime
    movzwl 608(%rsp), %eax
    sub $1900, %eax
    movb %al, 641(%rsp)
    movb 610(%rsp), %al
    movb %al, 642(%rsp)
    movb 614(%rsp), %al
    movb %al, 643(%rsp)
    cmpb $131, 640(%rsp)
    je .Ldbcw_memo
    cmpb $245, 640(%rsp)
    jne .Ldbcw_plain
.Ldbcw_memo:
    lea 80(%rsp), %rcx
    lea 640(%rsp), %rdx
    mov 56(%rsp), %r8
    call hrdbfw_create_memo_pair
    test %eax, %eax
    jz .Ldbcw_fail
    mov $1, %eax
    leave
    ret
.Ldbcw_plain:
    lea 80(%rsp), %rcx
    mov $0x40000000, %edx
    xor %r8d, %r8d
    xor %r9d, %r9d
    movq $2, 32(%rsp)
    movq $128, 40(%rsp)
    movq $0, 48(%rsp)
    call CreateFileW
    cmp $-1, %rax
    je .Ldbcw_fail
    mov %rax, 64(%rsp)
    mov %rax, %rcx
    lea 640(%rsp), %rdx
    mov 56(%rsp), %r8d
    lea 72(%rsp), %r9
    movl $0, 72(%rsp)
    movq $0, 32(%rsp)
    call WriteFile
    test %eax, %eax
    jz .Ldbcw_close_fail
    mov 72(%rsp), %eax
    cmp 56(%rsp), %eax
    jne .Ldbcw_close_fail
    mov 64(%rsp), %rcx
    call CloseHandle
    test %eax, %eax
    jz .Ldbcw_fail
    mov $1, %eax
    leave
    ret
.Ldbcw_close_fail:
    mov 64(%rsp), %rcx
    call CloseHandle
.Ldbcw_fail:
    lea .Ldbcw_error(%rip), %rcx
    call hrdbf_app_fail
    ud2
.Ldbcw_error:
    .ascii "dbCreate: Windows DBF creation failed"
    .byte 10, 0

# Typed path slice, header pointer, header size (internal SysV ABI).
# Borrow the source; copy into a bounded, NUL-terminated local buffer.
hrdbf_app_createwin_path:
    push %rbp
    mov %rsp, %rbp
    sub $320, %rsp
    test %rsi, %rsi
    jz .Ldbcw_fail
    cmp $259, %rsi
    ja .Ldbcw_fail
    test %rdi, %rdi
    jz .Ldbcw_fail
    mov %rdx, 32(%rsp)
    mov %rcx, 40(%rsp)
    xor %eax, %eax
    xor %r8d, %r8d
.Ldbcwp_copy:
    movb (%rdi,%rax), %cl
    test %cl, %cl
    jz .Ldbcw_fail
    movb %cl, 48(%rsp,%rax)
    cmp $47, %cl
    je .Ldbcwp_sep
    cmp $92, %cl
    je .Ldbcwp_sep
    cmp $46, %cl
    jne .Ldbcwp_next
    mov $1, %r8d
    jmp .Ldbcwp_next
.Ldbcwp_sep:
    xor %r8d, %r8d
.Ldbcwp_next:
    inc %rax
    cmp %rsi, %rax
    jb .Ldbcwp_copy
    cmp $47, %cl
    je .Ldbcw_fail
    cmp $92, %cl
    je .Ldbcw_fail
    test %r8d, %r8d
    jne .Ldbcwp_end
    cmp $255, %rax
    ja .Ldbcw_fail
    movb $46, 48(%rsp,%rax)
    movb $100, 49(%rsp,%rax)
    movb $98, 50(%rsp,%rax)
    movb $102, 51(%rsp,%rax)
    add $4, %rax
.Ldbcwp_end:
    movb $0, 48(%rsp,%rax)
    lea 48(%rsp), %rdi
    mov 32(%rsp), %rsi
    mov 40(%rsp), %rdx
    call hrdbf_app_createwin
    leave
    ret
