# Typed file I/O, native Windows x64. Internal SysV, external Win64 ABI.
.text
# rdi=path bytes, rsi=length, edx=Linux-compatible mode selector.
hbc_fileio_open_mode:
    # Validate full-width Harbour mode before entering the native open path.
    cmp $66, %rdx
    ja .Lfiw_mode_invalid
    mov %edx, %eax
    and $15, %eax
    cmp $2, %eax
    ja .Lfiw_mode_invalid
    jmp hbc_fileio_open
.Lfiw_mode_invalid:
    movq $87, hbc_ferror_value(%rip)
    mov $-1, %rax
    xor %edx, %edx
    ret
hbc_fileio_open:
    push %rbp
    mov %rsp, %rbp
    sub $640, %rsp
    mov %edx, 64(%rsp)
    test %rsi, %rsi
    jz .Lfiw_open_fail
    cmp $259, %rsi
    ja .Lfiw_open_fail
    xor %eax, %eax
.Lfiw_path_check:
    cmpb $0, (%rdi,%rax)
    je .Lfiw_open_fail
    inc %rax
    cmp %rsi, %rax
    jb .Lfiw_path_check
    mov %rdi, %r8
    mov %esi, %r9d
    mov $65001, %ecx
    mov $8, %edx
    lea 80(%rsp), %rax
    mov %rax, 32(%rsp)
    movq $259, 40(%rsp)
    call MultiByteToWideChar
    test %eax, %eax
    jz .Lfiw_open_fail
    movw $0, 80(%rsp,%rax,2)
    lea 80(%rsp), %rcx
    mov $0x80000000, %edx
    mov $3, %r8d
    xor %r9d, %r9d
    movq $3, 32(%rsp)
    movq $128, 40(%rsp)
    movq $0, 48(%rsp)
    mov 64(%rsp), %eax
    cmp $578, %eax
    jne .Lfiw_open_mode
    mov $0xc0000000, %edx
    movq $2, 32(%rsp)
    jmp .Lfiw_open_call
.Lfiw_open_mode:
    and $15, %eax
    cmp $1, %eax
    jne .Lfiw_open_rw
    mov $0x40000000, %edx
    jmp .Lfiw_open_share
.Lfiw_open_rw:
    cmp $2, %eax
    jne .Lfiw_open_share
    mov $0xc0000000, %edx
.Lfiw_open_share:
    mov 64(%rsp), %eax
    and $112, %eax
    cmp $16, %eax
    jne .Lfiw_share_dw
    xor %r8d, %r8d
    jmp .Lfiw_open_call
.Lfiw_share_dw:
    cmp $32, %eax
    jne .Lfiw_share_dr
    mov $1, %r8d
    jmp .Lfiw_open_call
.Lfiw_share_dr:
    cmp $48, %eax
    jne .Lfiw_open_call
    mov $2, %r8d
.Lfiw_open_call:
    call CreateFileW
    cmp $-1,%rax
    je .Lfiw_open_osfail
    movq $0,hbc_ferror_value(%rip)
    xor %edx, %edx
    leave
    ret
.Lfiw_open_osfail:
    call .Lfiw_capture
    jmp .Lfiw_open_return_fail
.Lfiw_open_fail:
    movq $3,hbc_ferror_value(%rip)
.Lfiw_open_return_fail:
    mov $-1, %rax
    xor %edx, %edx
    leave
    ret
# rdi=handle, rsi=bytes, rdx=count. Zero-length write truncates.
hbc_fileio_write:
    push %rbp
    mov %rsp, %rbp
    sub $64, %rsp
    mov %rdi, %rcx
    cmp $-1, %rdi
    je .Lfiw_write_fail
    test %rdx, %rdx
    jz .Lfiw_truncate
    mov %edx, %r8d
    cmp %r8, %rdx
    jne .Lfiw_write_fail
    mov %rsi, %rdx
    lea 48(%rsp), %r9
    movl $0, 48(%rsp)
    movq $0, 32(%rsp)
    call WriteFile
    test %eax, %eax
    jz .Lfiw_write_osfail
    movq $0,hbc_ferror_value(%rip)
    mov 48(%rsp), %eax
    jmp .Lfiw_write_done
.Lfiw_truncate:
    call SetEndOfFile
    test %eax,%eax
    jz .Lfiw_write_osfail
    movq $0,hbc_ferror_value(%rip)
    jmp .Lfiw_write_zero
.Lfiw_write_osfail:
    call .Lfiw_capture
    jmp .Lfiw_write_zero
.Lfiw_write_fail:
    movq $6,hbc_ferror_value(%rip)
.Lfiw_write_zero:
    xor %eax, %eax
.Lfiw_write_done:
    xor %edx, %edx
    leave
    ret
# rdi=handle, return logical success.
hbc_fileio_close:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    xor %eax, %eax
    cmp $-1, %rdi
    je .Lfiw_close_invalid
    mov %rdi, %rcx
    call CloseHandle
    test %eax,%eax
    jz .Lfiw_close_osfail
    movq $0,hbc_ferror_value(%rip)
    test %eax, %eax
    setne %al
    movzbq %al, %rax
    jmp .Lfiw_close_done
.Lfiw_close_invalid:
    movq $6,hbc_ferror_value(%rip)
    jmp .Lfiw_close_done
.Lfiw_close_osfail:
    call .Lfiw_capture
    xor %eax,%eax
.Lfiw_close_done:
    xor %edx, %edx
    leave
    ret
# Read raw bytes: rdi handle, rsi destination, rdx count.
.Lfiw_raw_read:
    push %rbp
    mov %rsp, %rbp
    sub $64, %rsp
    xor %eax, %eax
    cmp $-1, %rdi
    je .Lfiw_raw_invalid
    mov %rdi, %rcx
    mov %edx, %r8d
    mov %rsi, %rdx
    lea 48(%rsp), %r9
    movl $0, 48(%rsp)
    movq $0, 32(%rsp)
    call ReadFile
    test %eax, %eax
    jz .Lfiw_raw_fail
    movq $0,hbc_ferror_value(%rip)
    mov 48(%rsp), %eax
    jmp .Lfiw_raw_done
.Lfiw_raw_invalid:
    movq $6,hbc_ferror_value(%rip)
    jmp .Lfiw_raw_zero
.Lfiw_raw_fail:
    call .Lfiw_capture
.Lfiw_raw_zero:
    xor %eax, %eax
.Lfiw_raw_done:
    xor %edx, %edx
    leave
    ret
# Owned buffer, preserve logical length and untouched suffix.
hbc_fileio_read:
    cmp %r8, %rdx
    jbe .Lfiw_raw_read
    lea 1(%r8), %rcx
    cmp %rcx, %rdx
    jne .Lfiw_read_zero
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    mov %rdi, -8(%rbp)
    mov %rsi, -16(%rbp)
    mov %r8, -24(%rbp)
    mov %rdx, -32(%rbp)
    mov %rdx, %rsi
    call hbc_stralloc
    mov %rax, -40(%rbp)
    mov %rax, %rsi
    mov -8(%rbp), %rdi
    mov -32(%rbp), %rdx
    call .Lfiw_raw_read
    mov %rax, -48(%rbp)
    cmp -24(%rbp), %rax
    cmova -24(%rbp), %rax
    mov %rax, %rcx
    mov -40(%rbp), %rsi
    mov -16(%rbp), %rdi
    rep movsb
    mov -40(%rbp), %rdi
    call hbc_freestr
    mov -48(%rbp), %rax
    xor %edx, %edx
    leave
    ret
.Lfiw_read_zero:
    movq $0,hbc_ferror_value(%rip)
    xor %eax, %eax
    xor %edx, %edx
    ret
# Owned counted string; NUL truncates result, not consumption.
hbc_fileio_readstr:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rdi, -8(%rbp)
    mov %rsi, -16(%rbp)
    call hbc_stralloc
    mov %rax, -24(%rbp)
    mov %rax, %rsi
    mov -8(%rbp), %rdi
    mov -16(%rbp), %rdx
    call .Lfiw_raw_read
    mov -24(%rbp), %rcx
    xor %edx, %edx
.Lfiw_readstr_scan:
    cmp %rax, %rdx
    jae .Lfiw_readstr_done
    cmpb $0, (%rcx,%rdx)
    je .Lfiw_readstr_done
    inc %rdx
    jmp .Lfiw_readstr_scan
.Lfiw_readstr_done:
    mov %rdx, -8(%rcx)
    mov %rcx, %rax
    leave
    ret

# rdi handle, rsi signed 64-bit offset, rdx origin (0/1/2).
hbc_fileio_seek:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    cmp $2, %rdx
    ja .Lfiw_seek_invalid
    mov %rdi, %rcx
    mov %edx, %r9d
    mov %rsi, %rdx
    lea 32(%rsp), %r8
    call SetFilePointerEx
    test %eax, %eax
    jz .Lfiw_seek_fail
    movq $0,hbc_ferror_value(%rip)
    mov 32(%rsp), %rax
    jmp .Lfiw_seek_done
.Lfiw_seek_invalid:
    movq $87,hbc_ferror_value(%rip)
    jmp .Lfiw_seek_return_fail
.Lfiw_seek_fail:
    call .Lfiw_capture
.Lfiw_seek_return_fail:
    mov $-1, %rax
.Lfiw_seek_done:
    xor %edx, %edx
    leave
    ret
hbc_fileio_commit:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rdi, %rcx
    call FlushFileBuffers
    test %eax,%eax
    jz .Lfiw_commit_fail
    movq $0,hbc_ferror_value(%rip)
    jmp .Lfiw_commit_done
.Lfiw_commit_fail:
    call .Lfiw_capture
.Lfiw_commit_done:
    xor %eax, %eax
    xor %edx, %edx
    leave
    ret

.data
.align 8
hbc_ferror_value: .quad 0
.text
hbc_fileio_error:
    mov hbc_ferror_value(%rip),%rax
    xor %edx,%edx
    ret
.Lfiw_capture:
    push %rbp
    mov %rsp,%rbp
    sub $32,%rsp
    call GetLastError
    mov %eax,%eax
    mov %rax,hbc_ferror_value(%rip)
    leave
    ret
# rdi bytes, rsi count, rdx destination (520 bytes).
.Lfiw_admin_path:
    push %rbp
    mov %rsp,%rbp
    sub $64,%rsp
    mov %rdx,48(%rsp)
    test %rsi,%rsi
    jz .Lfiw_admin_badpath
    cmp $259,%rsi
    ja .Lfiw_admin_badpath
    xor %eax,%eax
.Lfiw_admin_scan:
    cmpb $0,(%rdi,%rax)
    je .Lfiw_admin_badpath
    inc %rax
    cmp %rsi,%rax
    jb .Lfiw_admin_scan
    mov %rdi,%r8
    mov %esi,%r9d
    mov $65001,%ecx
    mov $8,%edx
    mov 48(%rsp),%rax
    mov %rax,32(%rsp)
    movq $259,40(%rsp)
    call MultiByteToWideChar
    test %eax,%eax
    jz .Lfiw_admin_conversion
    mov 48(%rsp),%rcx
    movw $0,(%rcx,%rax,2)
    mov $1,%eax
    leave
    ret
.Lfiw_admin_conversion:
    call .Lfiw_capture
    xor %eax,%eax
    leave
    ret
.Lfiw_admin_badpath:
    movq $3,hbc_ferror_value(%rip)
    xor %eax,%eax
    leave
    ret
hbc_fileio_erase:
    push %rbp
    mov %rsp,%rbp
    sub $576,%rsp
    lea 48(%rsp),%rdx
    call .Lfiw_admin_path
    test %eax,%eax
    jz .Lfiw_admin_fail
    lea 48(%rsp),%rcx
    call DeleteFileW
    jmp .Lfiw_admin_result
hbc_fileio_rename:
    push %rbp
    mov %rsp,%rbp
    sub $1120,%rsp
    mov %rdx,32(%rsp)
    mov %rcx,40(%rsp)
    lea 48(%rsp),%rdx
    call .Lfiw_admin_path
    test %eax,%eax
    jz .Lfiw_admin_fail
    mov 32(%rsp),%rdi
    mov 40(%rsp),%rsi
    lea 576(%rsp),%rdx
    call .Lfiw_admin_path
    test %eax,%eax
    jz .Lfiw_admin_fail
    lea 48(%rsp),%rcx
    lea 576(%rsp),%rdx
    call MoveFileW
.Lfiw_admin_result:
    test %eax,%eax
    jz .Lfiw_admin_osfail
    movq $0,hbc_ferror_value(%rip)
    xor %eax,%eax
    jmp .Lfiw_admin_done
.Lfiw_admin_osfail:
    call .Lfiw_capture
.Lfiw_admin_fail:
    mov $-1,%rax
.Lfiw_admin_done:
    xor %edx,%edx
    leave
    ret

# Whole-file binary read, bounded to 1 MiB, preserving prior FError.
hbc_fileio_memoread:
    push %rbp
    mov %rsp,%rbp
    sub $64,%rsp
    mov hbc_ferror_value(%rip),%rax
    mov %rax,-8(%rbp)
    xor %edx,%edx
    call hbc_fileio_open
    mov %rax,-16(%rbp)
    cmp $-1,%rax
    je .Lmw_empty
    mov %rax,%rdi
    xor %esi,%esi
    mov $2,%edx
    call hbc_fileio_seek
    test %rax,%rax
    js .Lmw_close_empty
    cmp $1048576,%rax
    ja .Lmw_close_empty
    mov %rax,-24(%rbp)
    mov -16(%rbp),%rdi
    xor %esi,%esi
    xor %edx,%edx
    call hbc_fileio_seek
    test %rax,%rax
    js .Lmw_close_empty
    mov -24(%rbp),%rsi
    call hbc_stralloc
    mov %rax,-32(%rbp)
    movq $0,-40(%rbp)
.Lmw_read_loop:
    mov -40(%rbp),%rax
    cmp -24(%rbp),%rax
    jae .Lmw_read_done
    mov -16(%rbp),%rdi
    mov -32(%rbp),%rsi
    add %rax,%rsi
    mov -24(%rbp),%rdx
    sub %rax,%rdx
    call .Lfiw_raw_read
    cmpq $0,hbc_ferror_value(%rip)
    jne .Lmw_read_error
    test %rax,%rax
    jz .Lmw_read_done
    add %rax,-40(%rbp)
    jmp .Lmw_read_loop
.Lmw_read_error:
    movq $0,-40(%rbp)
.Lmw_read_done:
    mov -16(%rbp),%rdi
    call hbc_fileio_close
    mov -32(%rbp),%rax
    mov -40(%rbp),%rdx
    mov %rdx,-8(%rax)
    jmp .Lmw_restore
.Lmw_close_empty:
    mov -16(%rbp),%rdi
    call hbc_fileio_close
.Lmw_empty:
    xor %esi,%esi
    call hbc_stralloc
.Lmw_restore:
    mov -8(%rbp),%rcx
    mov %rcx,hbc_ferror_value(%rip)
    leave
    ret
# path pointer/length, data pointer/length. Preserve FError like Linux HB_MEMOWRIT.
hbc_fileio_memowrite:
    push %rbp
    mov %rsp,%rbp
    sub $64,%rsp
    mov hbc_ferror_value(%rip),%rax
    mov %rax,-8(%rbp)
    mov %rdx,-16(%rbp)
    mov %rcx,-24(%rbp)
    mov $578,%edx
    call hbc_fileio_open
    mov %rax,-32(%rbp)
    movq $0,-40(%rbp)
    cmp $-1,%rax
    je .Lmw_write_done
    cmpq $0,-24(%rbp)
    je .Lmw_write_ok
.Lmw_write_loop:
    mov -40(%rbp),%rax
    mov -24(%rbp),%rdx
    sub %rax,%rdx
    cmp $1048576,%rdx
    jbe .Lmw_write_chunk
    mov $1048576,%edx
.Lmw_write_chunk:
    mov -16(%rbp),%rsi
    add %rax,%rsi
    mov -32(%rbp),%rdi
    call hbc_fileio_write
    test %rax,%rax
    jz .Lmw_write_fail
    add %rax,-40(%rbp)
    mov -40(%rbp),%rax
    cmp -24(%rbp),%rax
    jb .Lmw_write_loop
.Lmw_write_ok:
    mov -32(%rbp),%rdi
    call hbc_fileio_close
    jmp .Lmw_write_restore
.Lmw_write_fail:
    mov -32(%rbp),%rdi
    call hbc_fileio_close
.Lmw_write_done:
    xor %eax,%eax
.Lmw_write_restore:
    mov -8(%rbp),%rcx
    mov %rcx,hbc_ferror_value(%rip)
    xor %edx,%edx
    leave
    ret

hbc_fileio_dirremove:
    push %rbp
    mov %rsp,%rbp
    sub $576,%rsp
    lea 48(%rsp),%rdx
    call .Lfiw_admin_path
    test %eax,%eax
    jz .Lfiw_admin_fail
    lea 48(%rsp),%rcx
    call RemoveDirectoryW
    jmp .Lfiw_admin_result

hbc_fileio_dirchange:
    push %rbp
    mov %rsp,%rbp
    sub $576,%rsp
    lea 48(%rsp),%rdx
    call .Lfiw_admin_path
    test %eax,%eax
    jz .Lfiw_admin_fail
    lea 48(%rsp),%rcx
    call SetCurrentDirectoryW
    jmp .Lfiw_admin_result

hbc_fileio_curdir:
    push %rbp
    mov %rsp,%rbp
    sub $1664,%rsp
    mov $260,%ecx
    lea 64(%rsp),%rdx
    call GetCurrentDirectoryW
    test %eax,%eax
    jz .Lfiw_cwd_empty
    cmp $260,%eax
    jae .Lfiw_cwd_empty
    lea 64(%rsp),%r8
    mov %eax,%r9d
    cmpw $58,2(%r8)
    jne .Lfiw_cwd_convert
    cmpw $92,4(%r8)
    jne .Lfiw_cwd_convert
    add $6,%r8
    sub $3,%r9d
.Lfiw_cwd_convert:
    test %r9d,%r9d
    jz .Lfiw_cwd_empty
    mov $65001,%ecx
    xor %edx,%edx
    lea 592(%rsp),%rax
    mov %rax,32(%rsp)
    movq $1040,40(%rsp)
    movq $0,48(%rsp)
    movq $0,56(%rsp)
    call WideCharToMultiByte
    mov %eax,%esi
    jmp .Lfiw_cwd_copy
.Lfiw_cwd_empty:
    xor %esi,%esi
.Lfiw_cwd_copy:
    lea 592(%rsp),%rdi
    call hbc_strcpy
    leave
    ret

# B06B2: mask pointer/length in rdi/rsi, attributes pointer/length in rdx/rcx.
hbc_fileio_directory:
    push %rbp
    mov %rsp,%rbp
    sub $2400,%rsp
    movq $0,64(%rsp)
    movq $0,72(%rsp)
    movl $0,112(%rsp)
.Ldir_attr_scan:
    test %rcx,%rcx
    jz .Ldir_attr_done
    movzbl (%rdx),%eax
    and $223,%eax
    cmp $72,%eax
    jne .Ldir_attr_s
    orl $2,112(%rsp)
.Ldir_attr_s:
    cmp $83,%eax
    jne .Ldir_attr_d
    orl $4,112(%rsp)
.Ldir_attr_d:
    cmp $68,%eax
    jne .Ldir_attr_next
    orl $16,112(%rsp)
.Ldir_attr_next:
    inc %rdx
    dec %rcx
    jmp .Ldir_attr_scan
.Ldir_attr_done:
    lea 128(%rsp),%rdx
    call .Lfiw_admin_path
    test %eax,%eax
    jz .Ldir_finish
    lea 128(%rsp),%rcx
    lea 656(%rsp),%rdx
    call FindFirstFileW
    cmp $-1,%rax
    je .Ldir_finish
    mov %rax,80(%rsp)
.Ldir_entry:
    mov 112(%rsp),%eax
    not %eax
    and $22,%eax
    test %eax,656(%rsp)
    jnz .Ldir_next
    lea 700(%rsp),%r8
    xor %r9d,%r9d
.Ldir_len:
    cmpw $0,(%r8,%r9,2)
    je .Ldir_convert
    inc %r9d
    cmp $260,%r9d
    jb .Ldir_len
    jmp .Ldir_next
.Ldir_convert:
    mov $65001,%ecx
    xor %edx,%edx
    lea 1280(%rsp),%rax
    mov %rax,32(%rsp)
    movq $1040,40(%rsp)
    movq $0,48(%rsp)
    movq $0,56(%rsp)
    call WideCharToMultiByte
    test %eax,%eax
    jz .Ldir_next
    mov %eax,%esi
    lea 1280(%rsp),%rdi
    call hbc_strcpy
    mov %rax,88(%rsp)
    mov $88,%edi
    call hbc_alloc
    movq $5,(%rax)
    add $8,%rax
    movq $4,(%rax)
    mov 88(%rsp),%rcx
    mov %rcx,8(%rax)
    movq $9,16(%rax)
    mov 684(%rsp),%ecx
    shl $32,%rcx
    mov 688(%rsp),%edx
    or %rdx,%rcx
    mov %rcx,24(%rax)
    mov %rax,96(%rsp)
    movq $11,32(%rax)
    movq $0,40(%rax)
    lea 676(%rsp),%rcx
    lea 2320(%rsp),%rdx
    call FileTimeToLocalFileTime
    test %eax,%eax
    jz .Ldir_bad_time
    lea 2320(%rsp),%rcx
    lea 2328(%rsp),%rdx
    call FileTimeToSystemTime
    test %eax,%eax
    jz .Ldir_bad_time
    movzwl 2328(%rsp),%eax
    imul $10000,%eax,%eax
    movzwl 2330(%rsp),%ecx
    imul $100,%ecx,%ecx
    add %ecx,%eax
    movzwl 2334(%rsp),%ecx
    add %ecx,%eax
    mov 96(%rsp),%rcx
    mov %rax,40(%rcx)
    jmp .Ldir_time_format
.Ldir_bad_time:
    movq $0,2336(%rsp)
.Ldir_time_format:
    lea 2352(%rsp),%r8
    movzwl 2336(%rsp),%eax
    call .Ldir_two_digits
    movb $58,2(%r8)
    add $3,%r8
    movzwl 2338(%rsp),%eax
    call .Ldir_two_digits
    movb $58,2(%r8)
    add $3,%r8
    movzwl 2340(%rsp),%eax
    call .Ldir_two_digits
    lea 2352(%rsp),%rdi
    mov $8,%esi
    call hbc_strcpy
    mov 96(%rsp),%rcx
    movq $4,48(%rcx)
    mov %rax,56(%rcx)
    lea 2352(%rsp),%r8
    xor %esi,%esi
    mov 656(%rsp),%eax
    test $32,%eax
    jz .Ldir_no_A
    movb $65,(%r8,%rsi)
    inc %esi
.Ldir_no_A:
    test $16,%eax
    jz .Ldir_no_D
    movb $68,(%r8,%rsi)
    inc %esi
.Ldir_no_D:
    test $2,%eax
    jz .Ldir_no_H
    movb $72,(%r8,%rsi)
    inc %esi
.Ldir_no_H:
    test $1,%eax
    jz .Ldir_no_R
    movb $82,(%r8,%rsi)
    inc %esi
.Ldir_no_R:
    test $4,%eax
    jz .Ldir_no_S
    movb $83,(%r8,%rsi)
    inc %esi
.Ldir_no_S:
    mov %r8,%rdi
    call hbc_strcpy
    mov 96(%rsp),%rcx
    movq $4,64(%rcx)
    mov %rax,72(%rcx)
    movq $5,104(%rsp)
    lea 64(%rsp),%rdi
    mov $16,%esi
    lea 96(%rsp),%rdx
    call hbc_aadd
.Ldir_next:
    mov 80(%rsp),%rcx
    lea 656(%rsp),%rdx
    call FindNextFileW
    test %eax,%eax
    jnz .Ldir_entry
    mov 80(%rsp),%rcx
    call FindClose
.Ldir_finish:
    cmpq $0,64(%rsp)
    jne .Ldir_return
    mov $8,%edi
    call hbc_alloc
    movq $0,(%rax)
    add $8,%rax
    mov %rax,64(%rsp)
.Ldir_return:
    mov 64(%rsp),%rax
    mov 72(%rsp),%rdx
    leave
    ret

.Ldir_two_digits:
    xor %edx,%edx
    mov $10,%ecx
    div %ecx
    add $48,%al
    add $48,%dl
    mov %al,(%r8)
    mov %dl,1(%r8)
    ret

.text
# Exclusive nonblocking byte-range lock. Internal SysV handle/start/length.
hbc_fileio_lock:
    mov $1, %eax
    jmp .Lfiw_region
hbc_fileio_unlock:
    xor %eax, %eax
.Lfiw_region:
    push %rbp
    mov %rsp, %rbp
    sub $96, %rsp
    cmp $-1, %rdi
    je .Lfiw_region_bad
    test %rsi, %rsi
    js .Lfiw_region_bad
    test %rdx, %rdx
    jle .Lfiw_region_bad
    mov %rsi, %r10
    add %rdx, %r10
    jo .Lfiw_region_bad
    mov %rdi, %rcx
    mov %edx, %r9d
    shr $32, %rdx
    mov %rdx, 32(%rsp)
    movq $0, 48(%rsp)
    movq $0, 56(%rsp)
    mov %rsi, 64(%rsp)
    movq $0, 72(%rsp)
    lea 48(%rsp), %r10
    mov %r10, 40(%rsp)
    test %eax, %eax
    jz .Lfiw_region_unlock
    mov $3, %edx
    xor %r8d, %r8d
    call LockFileEx
    jmp .Lfiw_region_result
.Lfiw_region_unlock:
    # UnlockFileEx has five arguments: handle, reserved, low, high, overlapped.
    mov %r9d, %r8d
    mov 32(%rsp), %r9d
    mov %r10, 32(%rsp)
    xor %edx, %edx
    call UnlockFileEx
.Lfiw_region_result:
    test %eax, %eax
    jz .Lfiw_region_osfail
    movq $0, hbc_ferror_value(%rip)
    mov $1, %eax
    jmp .Lfiw_region_done
.Lfiw_region_osfail:
    call .Lfiw_capture
    xor %eax, %eax
    jmp .Lfiw_region_done
.Lfiw_region_bad:
    movq $87, hbc_ferror_value(%rip)
    xor %eax, %eax
.Lfiw_region_done:
    xor %edx, %edx
    leave
    ret
