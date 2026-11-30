# Original MIT bridge: C SysV convention to existing raw byte writer.
.bss
.balign 8
hbc_console_mode: .quad 0
.text
hbc_print_str:
    cmpq $0, hbc_console_mode(%rip)
    je hbc_write_bytes
    push %rax
    push %rcx
    push %rdx
    push %rsi
    push %rdi
    push %r8
    push %r9
    push %r10
    push %r11
    mov %rax, %rdi
    mov %rdx, %rsi
    call hbc_gtstd_render
    pop %r11
    pop %r10
    pop %r9
    pop %r8
    pop %rdi
    pop %rsi
    pop %rdx
    pop %rcx
    pop %rax
    ret
hbc_gtstd_write:
    mov %rdi, %rax
    mov %rsi, %rdx
    jmp hbc_write_bytes

# Fatal raw writes can occur inside a render helper, with live arguments.
# Preserve every volatile register before closing previously deferred lines.
hbc_gtstd_before_fatal:
    push %rax
    push %rcx
    push %rdx
    push %rsi
    push %rdi
    push %r8
    push %r9
    push %r10
    push %r11
    call hbc_gtstd_close
    movq $0, hbc_console_mode(%rip)
    pop %r11
    pop %r10
    pop %r9
    pop %r8
    pop %rdi
    pop %rsi
    pop %rdx
    pop %rcx
    pop %rax
    ret

# Fatal-MESSAGE boundary (fatal helpers only, never the plain exit guard):
# like hbc_gtstd_before_fatal, and additionally terminates an open console
# line with LF. Harbour GTSTD materializes the open line's newline before
# its error dialog (own probes f_line/f_partial through the pinned oracle:
# `?` and `??` fragments both end with LF in the pre-dialog byte stream).
# hbc_gtstd_close leaves hrgtstd_local_printed_col > 0 exactly when the
# current line is open, 0 after a row advance or when nothing was printed,
# so fatal messages with no prior output are byte-unchanged. Normal exits
# keep the q9/q10 never-emit trim (they use the plain boundary above).
hbc_gtstd_before_fatal_line:
    push %rax
    push %rcx
    push %rdx
    push %rsi
    push %rdi
    push %r8
    push %r9
    push %r10
    push %r11
    call hbc_gtstd_before_fatal
    movl hrgtstd_local_printed_col(%rip), %ecx
    testl %ecx, %ecx
    je 1f
    lea .Lnl(%rip), %rdi
    mov $1, %esi
    call hbc_gtstd_write
    movl $0, hrgtstd_local_printed_col(%rip)
1:  pop %r11
    pop %r10
    pop %r9
    pop %r8
    pop %rdi
    pop %rsi
    pop %rdx
    pop %rcx
    pop %rax
    ret

# WAIT's counted prompt and printable-key echo are console writes too.
hbc_gtstd_wait_write:
    push %rax
    push %rcx
    push %rdx
    push %rsi
    push %rdi
    push %r8
    push %r9
    push %r10
    push %r11
    mov %rsi, %rdi
    mov %rdx, %rsi
    call hbc_gtstd_render
    call hbc_gtstd_finish
    pop %r11
    pop %r10
    pop %r9
    pop %r8
    pop %rdi
    pop %rsi
    pop %rdx
    pop %rcx
    pop %rax
    ret

# Called only around generated DBF syscalls, not user OutErr. A generated
# write to stderr is a terminal diagnostic. Preserve argument registers.
hbc_gtstd_before_dbf_system:
    cmp $1, %eax
    jne .Lgtstd_dbf_not_write
    cmp $2, %edi
    jne .Lgtstd_dbf_not_write
    sub $8, %rsp
    call hbc_gtstd_before_fatal
    add $8, %rsp
.Lgtstd_dbf_not_write:
    ret

# A formatted item separator is an observable refresh boundary; numeric
# writers may emit padding/digits in chunks and must not flush per chunk.
hbc_gtstd_separator:
    cmpq $0, hbc_console_mode(%rip)
    je hbc_print_str
    call hbc_print_str
    push %rax
    push %rcx
    push %rdx
    push %rsi
    push %rdi
    push %r8
    push %r9
    push %r10
    push %r11
    call hbc_gtstd_finish
    pop %r11
    pop %r10
    pop %r9
    pop %r8
    pop %rdi
    pop %rsi
    pop %rdx
    pop %rcx
    pop %rax
    ret
