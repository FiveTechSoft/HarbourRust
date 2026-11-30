# Own MIT hb_FNameExt/Name/Dir, measured Linux oracle path limit263.
# rdi/rsi=counted path, edx=0 ext /1 name /2 dir /3 nameext -> owned copy.
.text
hbc_fname_linux:
    cmp $263, %rsi
    jbe .Lfn_cap
    mov $263, %esi
.Lfn_cap:
    xor %eax, %eax
    xor %r8d, %r8d
    mov $-1, %r9
.Lfn_scan:
    cmp %rsi, %rax
    jae .Lfn_done
    movzbl (%rdi,%rax), %ecx
    test %cl, %cl
    jz .Lfn_done
    cmp $47, %cl
    jne .Lfn_dot
    lea 1(%rax), %r8
    mov $-1, %r9
    jmp .Lfn_next
.Lfn_dot:
    cmp $46, %cl
    jne .Lfn_next
    cmp %r8, %rax
    je .Lfn_next
    mov %rax, %r9
.Lfn_next:
    inc %rax
    jmp .Lfn_scan
.Lfn_done:
    cmp $3, %edx
    je .Lfn_nameext
    cmp $2, %edx
    je .Lfn_dir
    test %edx, %edx
    jnz .Lfn_name
    cmp $-1, %r9
    cmove %rax, %r9
    lea (%rdi,%r9), %rdi
    sub %r9, %rax
    mov %rax, %rsi
    jmp hbc_strcpy
.Lfn_name:
    cmp $-1, %r9
    cmovne %r9, %rax
    add %r8, %rdi
    sub %r8, %rax
    mov %rax, %rsi
    jmp hbc_strcpy
.Lfn_dir:
    mov %r8, %rsi
    jmp hbc_strcpy
.Lfn_nameext:
    add %r8, %rdi
    sub %r8, %rax
    cmp $262, %rax
    jbe .Lfn_nameext_copy
    mov $262, %eax
.Lfn_nameext_copy:
    mov %rax, %rsi
    jmp hbc_strcpy

# Own MIT hb_FNameSplit, measured Linux oracle (probes p1-p4): the input
# path is capped at 263 bytes, the scan stops at a NUL byte, backslash is
# not a separator and the drive output is always empty. The extension
# starts at the LAST dot of the remainder when that dot is not the
# remainder's first byte; ext keeps its dot and may be a bare ".".
# rdi/rsi = counted path; rdx/rcx/r8/r9 = Dyn casilla addresses for
# dir/name/ext/drive (0 = absent). Every present slot is overwritten
# with a tag-4 owned copy; the caller released old payloads already.
.text
hbc_fnamesplit_linux:
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $32, %rsp
    mov %rdx, %r12
    mov %rcx, %r13
    mov %r8, %r14
    mov %r9, %r15
    mov %rdi, %rbx
    cmp $263, %rsi
    jbe .Lfns_cap
    mov $263, %esi
.Lfns_cap:
    xor %eax, %eax
    xor %r10d, %r10d
    mov $-1, %r11
.Lfns_scan:
    cmp %rsi, %rax
    jae .Lfns_done
    movzbl (%rbx,%rax), %ecx
    test %cl, %cl
    jz .Lfns_done
    cmp $47, %cl
    jne .Lfns_dot
    lea 1(%rax), %r10
    mov $-1, %r11
    jmp .Lfns_next
.Lfns_dot:
    cmp $46, %cl
    jne .Lfns_next
    cmp %r10, %rax
    je .Lfns_next
    mov %rax, %r11
.Lfns_next:
    inc %rax
    jmp .Lfns_scan
.Lfns_done:
    mov %rax, (%rsp)
    mov %r11, 8(%rsp)
    mov %r10, 16(%rsp)
    test %r12, %r12
    jz .Lfns_nodir
    mov %rbx, %rdi
    mov %r10, %rsi
    call hbc_strcpy
    movq $4, (%r12)
    mov %rax, 8(%r12)
.Lfns_nodir:
    mov 8(%rsp), %r11
    mov 16(%rsp), %r10
    cmp $-1, %r11
    je .Lfns_plainname
    test %r13, %r13
    jz .Lfns_noname1
    lea (%rbx,%r10), %rdi
    mov %r11, %rsi
    sub %r10, %rsi
    call hbc_strcpy
    movq $4, (%r13)
    mov %rax, 8(%r13)
.Lfns_noname1:
    test %r14, %r14
    jz .Lfns_drive
    mov 8(%rsp), %r11
    mov (%rsp), %rsi
    sub %r11, %rsi
    lea (%rbx,%r11), %rdi
    call hbc_strcpy
    movq $4, (%r14)
    mov %rax, 8(%r14)
    jmp .Lfns_drive
.Lfns_plainname:
    test %r13, %r13
    jz .Lfns_noname2
    mov (%rsp), %rsi
    sub %r10, %rsi
    lea (%rbx,%r10), %rdi
    call hbc_strcpy
    movq $4, (%r13)
    mov %rax, 8(%r13)
.Lfns_noname2:
    test %r14, %r14
    jz .Lfns_drive
    xor %esi, %esi
    mov %rbx, %rdi
    call hbc_strcpy
    movq $4, (%r14)
    mov %rax, 8(%r14)
.Lfns_drive:
    test %r15, %r15
    jz .Lfns_ret
    xor %esi, %esi
    mov %rbx, %rdi
    call hbc_strcpy
    movq $4, (%r15)
    mov %rax, 8(%r15)
.Lfns_ret:
    add $32, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    ret
