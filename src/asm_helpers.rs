// Emitted assembler/C helper text, moved verbatim from src/hbc.rs in round 48
// (docs/HBC-SPLIT-ASM-HELPERS-2026-12-08.md). These are the `const NAME: &str`
// blobs that codegen pastes into the generated .s/.c output (hash, shared-array,
// float, date/time, arena, thread/mutex, macro, main-arg, ...). Pure data: no
// free variables, no thread-locals, no logic. They are `pub(crate)` here and
// re-exported from hbc.rs, so every use site (including `use super::*` in
// sibling modules) keeps working unchanged.
//
// LF note: like hbc.rs, these blobs are split on "\n" at compile time; keep
// this file LF (`.gitattributes`: `*.rs text eol=lf`). The HROBJ_BLOB*
// consts stay in hbc.rs: they are lf_str!/include_str! based and live with
// that macro.

// hbc_main_arg: rdi = argument index (1-based) -> rax tag, rdx payload: an
// owned copy of the argument (tag 4) or NIL (tag 1) past the last one.
// hbc_main_argcount: rax = number of arguments after the program name.
// Linux reads the argc/argv block _start recorded.
pub(crate) const MAIN_ARG_LINUX: &str = "    .data
    .align 8
hbc_main_argc: .quad 0
hbc_main_argv: .quad 0
    .text
hbc_main_arg:
    cmp hbc_main_argc(%rip), %rdi
    jae .Lmarg_nil
    mov hbc_main_argv(%rip), %rax
    mov (%rax,%rdi,8), %rdi
    xor %esi, %esi
.Lmarg_len:
    cmpb $0, (%rdi,%rsi)
    je .Lmarg_copy
    inc %rsi
    jmp .Lmarg_len
.Lmarg_copy:
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    call hbc_strcpy
    mov %rax, %rdx
    mov $4, %eax
    leave
    ret
.Lmarg_nil:
    mov $1, %eax
    xor %edx, %edx
    ret
hbc_main_argcount:
    mov hbc_main_argc(%rip), %rax
    dec %rax
    jns .Lmargc_ok
    xor %eax, %eax
.Lmargc_ok:
    ret
";

// Windows splits GetCommandLineA as Harbour 3.2 does (measured,
// tests/main-args): blanks and tabs separate arguments outside quotes; a
// double quote toggles quoting and is dropped (a quoted pair is an empty
// argument); backslashes are ordinary characters. Token 0 is the program.
// Past the last token rcx holds the token count; hbc_main_argcount asks for
// an index no token reaches and returns that count less the program.
pub(crate) const MAIN_ARG_WINDOWS: &str = "    .text
hbc_main_argcount:
    push %rbp
    mov %rsp, %rbp
    mov $-1, %rdi
    call hbc_main_arg
    lea -1(%rcx), %rax
    test %rax, %rax
    jns .Lwmargc_ok
    xor %eax, %eax
.Lwmargc_ok:
    pop %rbp
    ret
hbc_main_arg:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $40, %rsp
    mov %rdi, %r12
    call GetCommandLineA
    mov %rax, %rbx
    xor %r13d, %r13d
.Lwmarg_skip:
    movzbl (%rbx), %eax
    cmp $32, %eax
    je .Lwmarg_adv
    cmp $9, %eax
    je .Lwmarg_adv
    test %eax, %eax
    jz .Lwmarg_nil
    mov %rbx, %r14
    xor %r15d, %r15d
    xor %ecx, %ecx
.Lwmarg_tok:
    movzbl (%rbx), %eax
    test %eax, %eax
    jz .Lwmarg_end
    cmp $34, %eax
    jne .Lwmarg_ch
    xor $1, %ecx
    inc %rbx
    jmp .Lwmarg_tok
.Lwmarg_ch:
    test %ecx, %ecx
    jnz .Lwmarg_take
    cmp $32, %eax
    je .Lwmarg_end
    cmp $9, %eax
    je .Lwmarg_end
.Lwmarg_take:
    inc %r15
    inc %rbx
    jmp .Lwmarg_tok
.Lwmarg_end:
    cmp %r12, %r13
    je .Lwmarg_found
    inc %r13
    jmp .Lwmarg_skip
.Lwmarg_adv:
    inc %rbx
    jmp .Lwmarg_skip
.Lwmarg_found:
    mov %r15, %rsi
    call hbc_stralloc
    mov %rax, %rbx
    mov %rax, %rdi
    mov %r14, %rsi
    xor %ecx, %ecx
.Lwmarg_copy:
    movzbl (%rsi), %eax
    test %eax, %eax
    jz .Lwmarg_done
    cmp $34, %eax
    jne .Lwmarg_c2
    xor $1, %ecx
    inc %rsi
    jmp .Lwmarg_copy
.Lwmarg_c2:
    test %ecx, %ecx
    jnz .Lwmarg_put
    cmp $32, %eax
    je .Lwmarg_done
    cmp $9, %eax
    je .Lwmarg_done
.Lwmarg_put:
    mov %al, (%rdi)
    inc %rdi
    inc %rsi
    jmp .Lwmarg_copy
.Lwmarg_done:
    mov %rbx, %rdx
    mov $4, %eax
    jmp .Lwmarg_ret
.Lwmarg_nil:
    mov %r13, %rcx
    mov $1, %eax
    xor %edx, %edx
.Lwmarg_ret:
    add $40, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret
";

// Thread runtime (threads F1, own clone(2)+futex design, Linux only):
// hbc_tls_init seeds the main thread's %fs block; hbc_thread_start /
// _boot create and run workers; hbc_thread_join_grab consumes a finished
// handle; hbc_thread_wait polls with an optional timeout; _detach marks
// a handle fire-and-forget; _waitall drains the registry; hbc_thr_print /
// _eprint render a PTR handle (0x + uppercase hex) for `?`.
pub(crate) const THREAD_HELPERS_LINUX: &str = "
.text
# hbc_tls_init: allocate the main thread's TLS block and install %fs.
hbc_tls_init:
    sub $8, %rsp
    mov $256, %rdi
    call hbc_alloc
    mov %rax, %rbx
    add $128, %rax
    mov %rax, 48(%rbx)
    lea hbc_thr_main_block(%rip), %rax
    mov %rax, 120(%rbx)
    mov $158, %eax
    mov $4098, %rdi
    mov %rbx, %rsi
    xor %edx, %edx
    xor %r10d, %r10d
    xor %r8d, %r8d
    syscall
    add $8, %rsp
    ret

# hbc_thread_start(rdi=block) -> rax = block, or 0 on any failure.
# Stack (1 MiB) and TLS (256 B) are raw mmaps, released by the worker in
# hbc_thread_boot; the block itself is an hbc_alloc released by the
# joiner. A detached block that is never joined leaks until exit
# (declared F1 limit, documented in STATUS).
hbc_thread_start:
    push %rbx
    push %r12
    push %r13
    mov %rdi, %rbx
    # stack = mmap(0, 1MiB, RW, PRIVATE|ANON)
    mov $9, %eax
    xor %edi, %edi
    mov $1048576, %esi
    mov $3, %edx
    mov $34, %r10d
    mov $-1, %r8
    xor %r9d, %r9d
    syscall
    cmp $-4095, %rax
    jae .Lthrs_fail0
    mov %rax, %r12
    mov %rax, 40(%rbx)
    movq $1048576, 48(%rbx)
    # tls = mmap(0, 256, RW, PRIVATE|ANON)
    mov $9, %eax
    xor %edi, %edi
    mov $256, %esi
    mov $3, %edx
    mov $34, %r10d
    mov $-1, %r8
    xor %r9d, %r9d
    syscall
    cmp $-4095, %rax
    jae .Lthrs_fail1
    mov %rax, %r13
    mov %rax, 56(%rbx)
    lea 128(%rax), %r11
    mov %r11, 48(%r13)
    mov %rbx, 120(%r13)
    movq $0, 64(%rbx)
    movq $0, (%rbx)
    # register the block BEFORE the clone so waitall can't miss it
    mov %rbx, %rdi
    call hbc_thr_reg_add
    # clone(child_stack = stack top, flags = VM|FS|FILES|SIGHAND|THREAD|SYSVSEM)
    mov $56, %eax
    mov $0x50f00, %rdi
    lea 1048576(%r12), %rsi
    xor %edx, %edx
    xor %r10d, %r10d
    xor %r8d, %r8d
    syscall
    test %rax, %rax
    jz .Lthrs_child
    cmp $-4095, %rax
    jae .Lthrs_fail2
    mov %rbx, %rax
    jmp .Lthrs_out
.Lthrs_child:
    mov %rbx, %rdi
    call hbc_thread_boot
.Lthrs_fail2:
    mov %rbx, %rdi
    call hbc_thr_reg_del
    mov %r13, %rdi
    mov $256, %esi
    mov $11, %eax
    syscall
.Lthrs_fail1:
    mov %r12, %rdi
    mov $1048576, %esi
    mov $11, %eax
    syscall
.Lthrs_fail0:
    xor %eax, %eax
.Lthrs_out:
    pop %r13
    pop %r12
    pop %rbx
    ret

# hbc_thread_boot(rdi=block): worker entry, never returns.
hbc_thread_boot:
    mov %rdi, %rbx
    mov 56(%rbx), %rsi
    mov $158, %eax
    mov $4098, %rdi
    xor %edx, %edx
    xor %r10d, %r10d
    xor %r8d, %r8d
    syscall
    mov $186, %eax
    syscall
    mov %rax, 80(%rbx)
    # SysV call alignment for the thread function (C code, e.g. an
    # EXTERNAL bridge, may use aligned SSE stores); boot never returns.
    and $-16, %rsp
    mov %rbx, %rdi
    call *32(%rbx)
    mov %rax, 8(%rbx)
    mov %rdx, 16(%rbx)
    mov $1, %eax
    xchg %eax, (%rbx)
    mov %rbx, %rdi
    mov $1, %esi
    call hbc_thr_wake
    call hbc_str_cache_flush
    mov 56(%rbx), %rdi
    mov $256, %esi
    mov $11, %eax
    syscall
    mov 40(%rbx), %rdi
    mov $1048576, %esi
    mov $11, %eax
    syscall
    mov $60, %eax
    xor %edi, %edi
    syscall

# hbc_thr_wake(rdi=state addr, rsi=count): futex wake, errno swallowed.
hbc_thr_wake:
    mov $202, %eax
    xor %edx, %edx
    xor %r10d, %r10d
    xor %r8d, %r8d
    syscall
    ret

# hbc_thr_reg_add(rdi=block): prepend to the registry under the spinlock.
hbc_thr_reg_add:
    lea hbc_thr_reg_lock(%rip), %r8
.Lthraq:
    lock btsq $0, (%r8)
    jnc .Lthraq_ok
.Lthraq_sp:
    pause
    lock btsq $0, (%r8)
    jc .Lthraq_sp
.Lthraq_ok:
    lea hbc_thr_reg_head(%rip), %r9
    mov (%r9), %rax
    mov %rax, 72(%rdi)
    mov %rdi, (%r9)
    lock btrq $0, (%r8)
    ret

# hbc_thr_reg_del(rdi=block): remove from the registry (join, failed
# start, detach).
hbc_thr_reg_del:
    lea hbc_thr_reg_lock(%rip), %r8
.Lthrdq:
    lock btsq $0, (%r8)
    jnc .Lthrdq_ok
.Lthrdq_sp:
    pause
    lock btsq $0, (%r8)
    jc .Lthrdq_sp
.Lthrdq_ok:
    lea hbc_thr_reg_head(%rip), %r9
    mov %r9, %rax
.Lthrdw:
    mov (%rax), %r10
    test %r10, %r10
    jz .Lthrdd
    cmp %r10, %rdi
    jne .Lthrdn
    mov 72(%r10), %r11
    mov %r11, (%rax)
    jmp .Lthrdd
.Lthrdn:
    lea 72(%r10), %rax
    jmp .Lthrdw
.Lthrdd:
    lock btrq $0, (%r8)
    ret

# hbc_thread_join_grab(rdi=handle)
#   -> rax = ok (1/0), rdx = result tag, rcx = result payload.
# Blocks on the futex until the worker finishes, then consumes the handle
# (state: 0 running, 1 done, 2 consumed) and frees the block.
hbc_thread_join_grab:
    push %rbx
    mov %rdi, %rbx
    testq $1, 64(%rbx)
    jnz .Lthjg_bad
.Lthjg_spin:
    mov (%rbx), %eax
    test %eax, %eax
    jnz .Lthjg_ready
    mov $202, %eax
    mov %rbx, %rdi
    xor %esi, %esi
    xor %edx, %edx
    xor %r10d, %r10d
    xor %r8d, %r8d
    syscall
    jmp .Lthjg_spin
.Lthjg_ready:
    mov $2, %eax
    xchg %eax, (%rbx)
    cmp $1, %eax
    jne .Lthjg_bad
    mov 8(%rbx), %rdx
    mov 16(%rbx), %rcx
    mov %rbx, %rdi
    push %rdx
    push %rcx
    call hbc_thr_reg_del
    pop %rcx
    pop %rdx
    # The block STAYS MAPPED with state=2 (consumed): a second join on the
    # same handle must read state!=1 and return .F. + NIL (oracle th28),
    # not fault. hbc_alloc'd blocks are raw mmaps reclaimed at process
    # exit (declared F1 limit, STATUS.md).
    mov $1, %eax
    pop %rbx
    ret
.Lthjg_bad:
    xor %eax, %eax
    mov $1, %edx
    xor %ecx, %ecx
    pop %rbx
    ret

# hbc_thread_wait(rdi=handle, rsi=milliseconds or -1) -> rax = 1 finished,
# 0 otherwise (timeout, or EINTR recheck still running).
hbc_thread_wait:
    push %rbx
    mov %rdi, %rbx
    mov (%rbx), %eax
    test %eax, %eax
    jnz .Lthw_done
    cmp $-1, %rsi
    je .Lthw_forever
    mov %rsi, %rax
    xor %edx, %edx
    mov $1000, %rcx
    div %rcx
    sub $32, %rsp
    mov %rax, (%rsp)
    imul $1000000, %rdx, %rax
    mov %rax, 8(%rsp)
    mov $202, %eax
    mov %rbx, %rdi
    xor %esi, %esi
    xor %edx, %edx
    mov %rsp, %r10
    xor %r8d, %r8d
    syscall
    add $32, %rsp
    cmp $-4, %rax
    je .Lthw_rec
    cmp $-110, %rax
    je .Lthw_to
.Lthw_rec:
    mov (%rbx), %eax
    test %eax, %eax
    jz .Lthw_to
.Lthw_done:
    mov $1, %eax
    pop %rbx
    ret
.Lthw_to:
    xor %eax, %eax
    pop %rbx
    ret
.Lthw_forever:
    mov $202, %eax
    mov %rbx, %rdi
    xor %esi, %esi
    xor %edx, %edx
    xor %r10d, %r10d
    xor %r8d, %r8d
    syscall
    mov (%rbx), %eax
    test %eax, %eax
    jz .Lthw_forever
    mov $1, %eax
    pop %rbx
    ret

# hbc_thread_self -> rax = this thread's block.
hbc_thread_self:
    mov %fs:120, %rax
    ret

# hbc_thread_id -> rax = this thread's kernel tid (gettid(2); unique
# per thread, oracle th30b - hb_threadID is ValType N).
hbc_thread_id:
    mov $186, %eax
    syscall
    ret

# hbc_thread_id_of(rdi=block) -> rax = the worker block's stored tid
# (offset 80, written at boot; F3 header slot ahead of the casillas).
hbc_thread_id_of:
    mov 80(%rdi), %rax
    ret

# hbc_thread_is_main -> rax = 1 on the main thread, 0 on a worker
# (oracle th30b).
hbc_thread_is_main:
    mov %fs:120, %rax
    lea hbc_thr_main_block(%rip), %rdx
    cmp %rdx, %rax
    sete %al
    movzx %al, %eax
    ret

# hbc_thread_detach(rdi=handle) -> rax = 1.
hbc_thread_detach:
    push %rbx
    mov %rdi, %rbx
    movq $1, 64(%rbx)
    mov %rbx, %rdi
    call hbc_thr_reg_del
    mov $1, %eax
    pop %rbx
    ret

# hbc_thread_waitall: block until every registered worker has finished.
hbc_thread_waitall:
    push %rbx
.Lthwa_loop:
    lea hbc_thr_reg_lock(%rip), %r8
.Lthwa_aq:
    lock btsq $0, (%r8)
    jnc .Lthwa_ok
.Lthwa_sp:
    pause
    lock btsq $0, (%r8)
    jc .Lthwa_sp
.Lthwa_ok:
    lea hbc_thr_reg_head(%rip), %r9
    mov (%r9), %rbx
    xor %r10d, %r10d
.Lthwa_walk:
    test %rbx, %rbx
    jz .Lthwa_walked
    mov (%rbx), %eax
    test %eax, %eax
    jz .Lthwa_pending
    mov 72(%rbx), %rbx
    jmp .Lthwa_walk
.Lthwa_pending:
    mov $1, %r10d
.Lthwa_walked:
    lock btrq $0, (%r8)
    test %r10d, %r10d
    jz .Lthwa_out
    mov $202, %eax
    mov %rbx, %rdi
    xor %esi, %esi
    xor %edx, %edx
    xor %r10d, %r10d
    xor %r8d, %r8d
    syscall
    jmp .Lthwa_loop
.Lthwa_out:
    pop %rbx
    ret

# hbc_thr_print(rdx=ptr) / _eprint: '0x' + 16 uppercase hex digits.
hbc_thr_print:
    mov $1, %edi
    jmp hbc_thr_phex
hbc_thr_eprint:
    mov $2, %edi
hbc_thr_phex:
    sub $24, %rsp
    movb $48, (%rsp)
    movb $120, 1(%rsp)
    mov $60, %ecx
    xor %r9d, %r9d
.Lthphx:
    mov %rdx, %rax
    shr %cl, %rax
    and $15, %rax
    lea .Lhexdig(%rip), %rsi
    mov (%rsi,%rax,1), %al
    movb %al, 2(%rsp,%r9,1)
    inc %r9d
    sub $4, %ecx
    jns .Lthphx
    mov $1, %eax
    lea (%rsp), %rsi
    mov $18, %edx
    syscall
    add $24, %rsp
    ret

.section .rodata
.Lhexdig: .byte 48,49,50,51,52,53,54,55,56,57,65,66,67,68,69,70
.data
.align 8
hbc_thr_main_block: .zero 80
hbc_thr_reg_head: .quad 0
hbc_thr_reg_lock: .quad 0
.text

# Threads F4: hb_threadOnce (own futex design, same family; Harbour's
# GPL implementation never consulted - semantics measured by oracle
# probes ton01/ton02/ton03). The control is the caller's Dyn casilla:
# tag at 0(%rdi), payload at 8(%rdi). Payload states: 0 fresh (a NIL
# control - local NIL slots are {0,0}, static NIL slots are {1,0},
# both have payload 0), 2 in-progress, 1 done (the tag becomes 3,
# logical .T., BEFORE the payload store releases the waiters; x86 TSO
# keeps that store order).
#
# hbc_thread_once_enter(rdi=control) -> rax = 1 the caller must run
#   the block, 0 already done or waited. Losers sleep on the payload
#   futex while it reads 2.
hbc_thread_once_enter:
    push %rbx
    mov %rdi, %rbx
    xor %eax, %eax
    mov $2, %ecx
    lock cmpxchg %rcx, 8(%rbx)
    jne .Loce_lost
    mov $1, %eax
    pop %rbx
    ret
.Loce_lost:
    cmp $2, %rax
    jne .Loce_done
.Loce_wait:
    mov $202, %eax
    lea 8(%rbx), %rdi
    xor %esi, %esi
    mov $2, %edx
    xor %r10d, %r10d
    xor %r8d, %r8d
    syscall
    cmpq $2, 8(%rbx)
    je .Loce_wait
.Loce_done:
    xor %eax, %eax
    pop %rbx
    ret

# hbc_thread_once_done(rdi=control): the winner publishes logical .T.
# (tag 3, payload 1) and wakes every waiter on the payload futex.
hbc_thread_once_done:
    movq $3, (%rdi)
    movq $1, 8(%rdi)
    mov $202, %eax
    lea 8(%rdi), %rdi
    mov $1, %esi
    mov $0x7fffffff, %edx
    xor %r10d, %r10d
    xor %r8d, %r8d
    syscall
    ret

# hbc_thread_once_claim(rdi=control) -> rax = 1 claimed / 0 already
#   done or waited. The 1-arg form of hb_threadOnce: same state
#   machine, no block to evaluate (oracle ton03).
hbc_thread_once_claim:
    push %rbx
    mov %rdi, %rbx
    xor %eax, %eax
    mov $2, %ecx
    lock cmpxchg %rcx, 8(%rbx)
    jne .Locc_lost
    movq $3, (%rbx)
    movq $1, 8(%rbx)
    mov $202, %eax
    lea 8(%rbx), %rdi
    mov $1, %esi
    mov $0x7fffffff, %edx
    xor %r10d, %r10d
    xor %r8d, %r8d
    syscall
    mov $1, %eax
    pop %rbx
    ret
.Locc_lost:
    cmp $2, %rax
    jne .Locc_done
.Locc_wait:
    mov $202, %eax
    lea 8(%rbx), %rdi
    xor %esi, %esi
    mov $2, %edx
    xor %r10d, %r10d
    xor %r8d, %r8d
    syscall
    cmpq $2, 8(%rbx)
    je .Locc_wait
.Locc_done:
    xor %eax, %eax
    pop %rbx
    ret
";

pub(crate) const WIN_THREAD_EMU: &str = r#"
.text
hbc_wthr_entry:
    mov %rcx, %rdi
    jmp hbc_thread_boot

# hbc_wthr_zalloc(rdi=size) -> rax: hbc_alloc, zero-filled (the Linux
# runtime relies on mmap's zero pages; HeapAlloc does not zero).
hbc_wthr_zalloc:
    push %rdi
    call hbc_alloc
    pop %rcx
    mov %rax, %rdx
    mov %rax, %rdi
    xor %eax, %eax
    rep stosb
    mov %rdx, %rax
    ret

# hbc_wthr_setup: reserve TLS indices 48..63 and resolve WaitOnAddress,
# WakeByAddressSingle and WakeByAddressAll. Runs once, on the main
# thread, before any other thread exists. Preserves rsi and rdi.
hbc_wthr_setup:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %rsi
    push %rdi
    and $-16, %rsp
    sub $48, %rsp
    xor %r12d, %r12d
    mov $48, %ebx
.Lwts_alloc:
    call TlsAlloc
    cmp $48, %eax
    jae .Lwts_high
    mov %eax, %ecx
    mov $1, %edx
    shl %cl, %rdx
    or %rdx, %r12
    jmp .Lwts_alloc
.Lwts_high:
    cmp %ebx, %eax
    jne .Lwts_tls_fail
    inc %ebx
    cmp $64, %ebx
    jb .Lwts_alloc
    xor %ebx, %ebx
.Lwts_free:
    mov %r12, %rax
    mov %ebx, %ecx
    shr %cl, %rax
    test $1, %al
    jz .Lwts_free_next
    mov %ebx, %ecx
    call TlsFree
.Lwts_free_next:
    inc %ebx
    cmp $48, %ebx
    jb .Lwts_free
    lea .Lwts_dll(%rip), %rcx
    call LoadLibraryA
    test %rax, %rax
    jz .Lwts_sync_fail
    mov %rax, %rbx
    mov %rbx, %rcx
    lea .Lwts_n_wait(%rip), %rdx
    call GetProcAddress
    test %rax, %rax
    jz .Lwts_sync_fail
    mov %rax, hbc_wthr_wait(%rip)
    mov %rbx, %rcx
    lea .Lwts_n_wake1(%rip), %rdx
    call GetProcAddress
    test %rax, %rax
    jz .Lwts_sync_fail
    mov %rax, hbc_wthr_wake1(%rip)
    mov %rbx, %rcx
    lea .Lwts_n_wakeall(%rip), %rdx
    call GetProcAddress
    test %rax, %rax
    jz .Lwts_sync_fail
    mov %rax, hbc_wthr_wakeall(%rip)
    movb $1, hbc_wthr_ready(%rip)
    lea -32(%rbp), %rsp
    pop %rdi
    pop %rsi
    pop %r12
    pop %rbx
    pop %rbp
    ret
.Lwts_tls_fail:
    lea .Lwts_tls_msg(%rip), %rbx
    mov $(.Lwts_tls_msg_end - .Lwts_tls_msg), %r12d
    jmp .Lwts_die
.Lwts_sync_fail:
    lea .Lwts_sync_msg(%rip), %rbx
    mov $(.Lwts_sync_msg_end - .Lwts_sync_msg), %r12d
.Lwts_die:
    mov $-12, %ecx
    call GetStdHandle
    mov %rax, %rcx
    mov %rbx, %rdx
    mov %r12d, %r8d
    lea 40(%rsp), %r9
    movq $0, 32(%rsp)
    call WriteFile
    mov $1, %ecx
    call ExitProcess

# Syscall shims. Frame: rbp, then rdx r8 r9 r10 rsi rdi saved at
# -8..-48(%rbp), one local qword at -56(%rbp), 16-aligned rsp with
# shadow space (+16 for a 5th/6th argument).
hbc_wsys_9:
    push %rbp
    mov %rsp, %rbp
    push %rdx
    push %r8
    push %r9
    push %r10
    push %rsi
    push %rdi
    sub $8, %rsp
    and $-16, %rsp
    sub $48, %rsp
    xor %ecx, %ecx
    mov %rsi, %rdx
    mov $0x3000, %r8d
    mov $4, %r9d
    call VirtualAlloc
    test %rax, %rax
    jnz .Lwsys_out
    mov $-12, %rax
    jmp .Lwsys_out

hbc_wsys_11:
    push %rbp
    mov %rsp, %rbp
    push %rdx
    push %r8
    push %r9
    push %r10
    push %rsi
    push %rdi
    sub $8, %rsp
    and $-16, %rsp
    sub $48, %rsp
    mov %rdi, %rcx
    xor %edx, %edx
    mov $0x8000, %r8d
    call VirtualFree
    xor %eax, %eax
    jmp .Lwsys_out

hbc_wsys_56:
    push %rbp
    mov %rsp, %rbp
    push %rdx
    push %r8
    push %r9
    push %r10
    push %rsi
    push %rdi
    sub $8, %rsp
    and $-16, %rsp
    sub $48, %rsp
    xor %ecx, %ecx
    xor %edx, %edx
    lea hbc_wthr_entry(%rip), %r8
    mov %rbx, %r9
    movq $0, 32(%rsp)
    movq $0, 40(%rsp)
    call CreateThread
    test %rax, %rax
    jz .Lwsys56_fail
    mov %rax, %rcx
    call CloseHandle
    mov $1, %eax
    jmp .Lwsys_out
.Lwsys56_fail:
    mov $-11, %rax
    jmp .Lwsys_out

hbc_wsys_60:
    and $-16, %rsp
    sub $32, %rsp
    mov %edi, %ecx
    call ExitThread

hbc_wsys_158:
    push %rbp
    mov %rsp, %rbp
    push %rdx
    push %r8
    push %r9
    push %r10
    push %rsi
    push %rdi
    sub $8, %rsp
    and $-16, %rsp
    sub $48, %rsp
    cmpb $0, hbc_wthr_ready(%rip)
    jne .Lwsys158_copy
    call hbc_wthr_setup
.Lwsys158_copy:
@WTHR_COPY@    xor %eax, %eax
    jmp .Lwsys_out

hbc_wsys_186:
    push %rbp
    mov %rsp, %rbp
    push %rdx
    push %r8
    push %r9
    push %r10
    push %rsi
    push %rdi
    sub $8, %rsp
    and $-16, %rsp
    sub $48, %rsp
    call GetCurrentThreadId
    mov %eax, %eax
    jmp .Lwsys_out

# futex(rdi=addr, esi=op, edx=val, r10=relative timespec or 0):
# op 0 WAIT -> 0 woken/changed, -110 timeout; op 1 WAKE (edx=1 one waiter,
# otherwise all).
hbc_wsys_202:
    push %rbp
    mov %rsp, %rbp
    push %rdx
    push %r8
    push %r9
    push %r10
    push %rsi
    push %rdi
    sub $8, %rsp
    and $-16, %rsp
    sub $48, %rsp
    mov %esi, %eax
    and $127, %eax
    cmp $1, %eax
    je .Lwsys202_wake
    mov %edx, -56(%rbp)
    mov $-1, %r9d
    test %r10, %r10
    jz .Lwsys202_wait
    mov (%r10), %r9
    imul $1000, %r9, %r9
    mov 8(%r10), %rax
    add $999999, %rax
    xor %edx, %edx
    mov $1000000, %ecx
    div %rcx
    add %rax, %r9
    mov $0xfffffffe, %eax
    cmp %rax, %r9
    jbe .Lwsys202_wait
    mov %rax, %r9
.Lwsys202_wait:
    mov %rdi, %rcx
    lea -56(%rbp), %rdx
    mov $4, %r8d
    call *hbc_wthr_wait(%rip)
    test %eax, %eax
    jnz .Lwsys202_zero
    call GetLastError
    cmp $1460, %eax
    jne .Lwsys202_zero
    mov $-110, %rax
    jmp .Lwsys_out
.Lwsys202_wake:
    mov %rdi, %rcx
    cmp $1, %edx
    je .Lwsys202_one
    call *hbc_wthr_wakeall(%rip)
    jmp .Lwsys202_zero
.Lwsys202_one:
    call *hbc_wthr_wake1(%rip)
.Lwsys202_zero:
    xor %eax, %eax
    jmp .Lwsys_out

# write(edi=fd 1/2, rsi=buf, edx=len): stdout writes the held console
# spaces first (Windows console rule, docs/WINDOWS-CONSOLE-SPACES-*.md).
hbc_wsys_1:
    push %rbp
    mov %rsp, %rbp
    push %rdx
    push %r8
    push %r9
    push %r10
    push %rsi
    push %rdi
    sub $8, %rsp
    and $-16, %rsp
    sub $48, %rsp
    cmp $1, %edi
    jne .Lwsys1_err
    call hbc_pflush
    mov $-11, %ecx
    jmp .Lwsys1_h
.Lwsys1_err:
    mov $-12, %ecx
.Lwsys1_h:
    call GetStdHandle
    mov %rax, %rcx
    mov -40(%rbp), %rdx
    mov -8(%rbp), %r8
    lea -56(%rbp), %r9
    movq $0, 32(%rsp)
    call WriteFile
    mov -8(%rbp), %rax
.Lwsys_out:
    lea -48(%rbp), %rsp
    pop %rdi
    pop %rsi
    pop %r10
    pop %r9
    pop %r8
    pop %rdx
    pop %rbp
    ret

    .section .rdata,"r"
.Lwts_dll: .asciz "api-ms-win-core-synch-l1-2-0.dll"
.Lwts_n_wait: .asciz "WaitOnAddress"
.Lwts_n_wake1: .asciz "WakeByAddressSingle"
.Lwts_n_wakeall: .asciz "WakeByAddressAll"
.Lwts_tls_msg: .ascii "error: threads need TLS slots 48-63 free (TlsAlloc)"
    .byte 10
.Lwts_tls_msg_end:
.Lwts_sync_msg: .ascii "error: threads need Windows 8 or later (WaitOnAddress)"
    .byte 10
.Lwts_sync_msg_end:
.data
.align 8
hbc_wthr_wait: .quad 0
hbc_wthr_wake1: .quad 0
hbc_wthr_wakeall: .quad 0
hbc_wthr_ready: .quad 0
.text
"#;

// Threads F2: mutex runtime (own design, same clone(2)+futex family as F1;
// Harbour's GPL implementation never consulted). MutexBlock layout
// (hbc_alloc'd, zeroed at creation, lives until process exit - declared F2
// limit, docs/THREADS.md):
//    0 lock-word (futex): 0 free, 1 taken
//    8 owner ThreadBlock pointer (0 while free)
//   16 recursion count (same-thread relock, oracle mt03)
//   24 notify queue head | 32 notify queue tail (FIFO nodes, mt12)
//   40 event word (futex): bumped by notify AND notifyAll; subscribers
//      sleep on it
//   48 broadcast value tag | 56 broadcast value payload (notifyAll)
//   64 broadcast generation: distinguishes a real broadcast from a
//      consumed-by-another-subscriber notify (only notifyAll bumps it)
//   72 internal spinlock (queue, event word, broadcast store)
//   80 waiter count: subscribers inside the futex wait (F3, QueueInfo
//      nSub; only a race-window value, nSub>0 is not oracled)
// Notify nodes: 0 next | 8 tag | 16 payload (24 bytes, owned payload).
// Measured Harbour semantics implemented here: notify ENQUEUES its value
// even with zero subscribers, consumed once FIFO (mt06/mt12/mt14);
// notify wakes exactly ONE subscriber (mt07); notifyAll wakes ALL current
// subscribers and EACH gets the value, nothing queued for later (mt08/mt13).
pub(crate) const MUTEX_HELPERS_LINUX: &str = "
.text
# hbc_mutex_create -> rax = new zeroed MutexBlock (88 bytes).
hbc_mutex_create:
    sub $8, %rsp
    mov $88, %rdi
    call hbc_alloc
    add $8, %rsp
    ret

# hbc_mutex_lock(rdi=mutex, rsi=milliseconds or -1) -> rax = 1 acquired,
# 0 timeout (mt09). Recursive when the caller already owns it (mt03).
hbc_mutex_lock:
    push %rbx
    push %r12
    mov %rdi, %rbx
    mov %rsi, %r12
    mov %fs:120, %rax
    cmp 8(%rbx), %rax
    jne .Lmxl_try
    incq 16(%rbx)
    mov $1, %eax
    jmp .Lmxl_out
.Lmxl_try:
    xor %eax, %eax
    mov $1, %edx
    lock cmpxchg %edx, (%rbx)
    je .Lmxl_got
    cmp $-1, %r12
    je .Lmxl_inf
    mov %r12, %rax
    xor %edx, %edx
    mov $1000, %r9
    div %r9
    sub $32, %rsp
    mov %rax, (%rsp)
    imul $1000000, %rdx, %rax
    mov %rax, 8(%rsp)
    mov $202, %eax
    mov %rbx, %rdi
    xor %esi, %esi
    mov $1, %edx
    mov %rsp, %r10
    xor %r8d, %r8d
    syscall
    add $32, %rsp
    cmp $-110, %rax
    je .Lmxl_to
    jmp .Lmxl_try
.Lmxl_inf:
    mov $202, %eax
    mov %rbx, %rdi
    xor %esi, %esi
    mov $1, %edx
    xor %r10d, %r10d
    xor %r8d, %r8d
    syscall
    jmp .Lmxl_try
.Lmxl_got:
    mov %fs:120, %rax
    mov %rax, 8(%rbx)
    movq $1, 16(%rbx)
    mov $1, %eax
    jmp .Lmxl_out
.Lmxl_to:
    xor %eax, %eax
.Lmxl_out:
    pop %r12
    pop %rbx
    ret

# hbc_mutex_unlock(rdi=mutex) -> rax = 1 (mt02). Unlocking a mutex the
# calling thread does not own (or one with a zero count) is a runtime
# failure: stderr message, then the shared panic exit, which under threads
# kills only the offending worker with a NIL result for its joiner
# (declared F1/F2 divergence route).
hbc_mutex_unlock:
    mov %fs:120, %rax
    cmp 8(%rdi), %rax
    jne .Lmxu_err
    mov 16(%rdi), %rax
    test %rax, %rax
    jz .Lmxu_err
    decq 16(%rdi)
    jnz .Lmxu_ok
    movq $0, 8(%rdi)
    xor %eax, %eax
    xchg %eax, (%rdi)
    mov $202, %eax
    mov $1, %esi
    mov $1, %edx
    xor %r10d, %r10d
    xor %r8d, %r8d
    syscall
.Lmxu_ok:
    mov $1, %eax
    ret
.Lmxu_err:
    lea .Lmxerr(%rip), %rsi
    mov $(.Lmxerr_end - .Lmxerr), %edx
    mov $2, %edi
    mov $1, %eax
    syscall
    jmp hbc_panic_exit

# hbc_mutex_notify(rdi=mutex, rsi=tag, rdx=payload): enqueue the value
# (owned by the call site's marshal; consumed exactly once, FIFO) and wake
# ONE subscriber (mt07). The node and its payload are reclaimed only at
# process exit (declared F2 limit).
hbc_mutex_notify:
    push %rbx
    mov %rdi, %rbx
    sub $16, %rsp
    mov %rsi, (%rsp)
    mov %rdx, 8(%rsp)
    mov $24, %rdi
    call hbc_alloc
    mov (%rsp), %rsi
    mov 8(%rsp), %rdx
    add $16, %rsp
    mov %rsi, 8(%rax)
    mov %rdx, 16(%rax)
    lea 72(%rbx), %r8
.Lmxn_aq:
    lock btsq $0, (%r8)
    jnc .Lmxn_ok
.Lmxn_sp:
    pause
    lock btsq $0, (%r8)
    jc .Lmxn_sp
.Lmxn_ok:
    mov 32(%rbx), %rdx
    test %rdx, %rdx
    jz .Lmxn_empty
    mov %rax, (%rdx)
    jmp .Lmxn_link
.Lmxn_empty:
    mov %rax, 24(%rbx)
.Lmxn_link:
    mov %rax, 32(%rbx)
    lock incq 40(%rbx)
    lock btrq $0, (%r8)
    lea 40(%rbx), %rdi
    mov $202, %eax
    mov $1, %esi
    mov $1, %edx
    xor %r10d, %r10d
    xor %r8d, %r8d
    syscall
    pop %rbx
    ret

# hbc_mutex_notify_all(rdi=mutex, rsi=tag, rdx=payload): broadcast - the
# value goes to every subscriber waiting RIGHT NOW and each receives it
# (mt08); nothing is queued for later subscribers (mt13). The payload is
# owned by the call site's marshal and stays referenced by the block;
# each delivered copy is cloned at the subscribe call site.
hbc_mutex_notify_all:
    push %rbx
    mov %rdi, %rbx
    lea 72(%rbx), %r8
.Lmxa_aq:
    lock btsq $0, (%r8)
    jnc .Lmxa_ok
.Lmxa_sp:
    pause
    lock btsq $0, (%r8)
    jc .Lmxa_sp
.Lmxa_ok:
    sub $16, %rsp
    mov %rsi, (%rsp)
    mov %rdx, 8(%rsp)
    mov 48(%rbx), %rax
    mov 56(%rbx), %rdx
    call hbc_float_release
    mov (%rsp), %rsi
    mov 8(%rsp), %rdx
    add $16, %rsp
    lea 72(%rbx), %r8
    mov %rsi, 48(%rbx)
    mov %rdx, 56(%rbx)
    lock incq 64(%rbx)
    lock incq 40(%rbx)
    lock btrq $0, (%r8)
    lea 40(%rbx), %rdi
    mov $202, %eax
    mov $1, %esi
    mov $0x7fffffff, %edx
    xor %r10d, %r10d
    xor %r8d, %r8d
    syscall
    pop %rbx
    ret

# hbc_mutex_subscribe(rdi=mutex, rsi=milliseconds)
#   -> rax = 0 timeout / 1 queued value delivered / 2 broadcast delivered,
#      rdx = tag, rcx = payload. A queued payload's ownership moves with
#      the node; a broadcast payload stays owned by the MutexBlock (the
#      call site clones it before storing into the @variable). A timeout
#      leaves the @variable untouched (mt13/mt14).
hbc_mutex_subscribe:
    push %rbx
    push %r12
    push %r13
    push %r14
    mov %rdi, %rbx
    mov %rsi, %r12
.Lmxs_relock:
    lea 72(%rbx), %r8
.Lmxs_aq:
    lock btsq $0, (%r8)
    jnc .Lmxs_ok
.Lmxs_sp:
    pause
    lock btsq $0, (%r8)
    jc .Lmxs_sp
.Lmxs_ok:
    mov 24(%rbx), %rax
    test %rax, %rax
    jz .Lmxs_empty
    mov (%rax), %rdx
    mov %rdx, 24(%rbx)
    test %rdx, %rdx
    jnz .Lmxs_pop
    movq $0, 32(%rbx)
.Lmxs_pop:
    mov 8(%rax), %rdx
    mov 16(%rax), %rcx
    lock btrq $0, (%r8)
    mov $1, %eax
    jmp .Lmxs_out
.Lmxs_empty:
    incq 80(%rbx)
    mov 40(%rbx), %r13
    mov 64(%rbx), %r14
    lock btrq $0, (%r8)
    mov %r12, %rax
    xor %edx, %edx
    mov $1000, %r9
    div %r9
    sub $32, %rsp
    mov %rax, (%rsp)
    imul $1000000, %rdx, %rax
    mov %rax, 8(%rsp)
    mov $202, %eax
    lea 40(%rbx), %rdi
    xor %esi, %esi
    mov %r13, %rdx
    mov %rsp, %r10
    xor %r8d, %r8d
    syscall
    add $32, %rsp
    cmp $-110, %rax
    je .Lmxs_to
    lea 72(%rbx), %r8
.Lmxs_aq2:
    lock btsq $0, (%r8)
    jnc .Lmxs_ok2
.Lmxs_sp2:
    pause
    lock btsq $0, (%r8)
    jc .Lmxs_sp2
.Lmxs_ok2:
    decq 80(%rbx)
    mov 24(%rbx), %rax
    test %rax, %rax
    jnz .Lmxs_pop2
    cmp 64(%rbx), %r14
    jne .Lmxs_bcast
    lock btrq $0, (%r8)
    jmp .Lmxs_relock
.Lmxs_pop2:
    mov (%rax), %rdx
    mov %rdx, 24(%rbx)
    test %rdx, %rdx
    jnz .Lmxs_pop3
    movq $0, 32(%rbx)
.Lmxs_pop3:
    mov 8(%rax), %rdx
    mov 16(%rax), %rcx
    lock btrq $0, (%r8)
    mov $1, %eax
    jmp .Lmxs_out
.Lmxs_bcast:
    mov 48(%rbx), %rax
    cmp $5, %al
    jne .Lmxs_bcast_legacy
    test %rax, %rax
    jns .Lmxs_bcast_legacy
    mov 56(%rbx), %rdx
    call hbc_float_clone
    mov %rdx, %rcx
    mov %rax, %rdx
    lea 72(%rbx), %r8
    lock btrq $0, (%r8)
    mov $1, %eax
    jmp .Lmxs_out
.Lmxs_bcast_legacy:
    mov 48(%rbx), %rdx
    mov 56(%rbx), %rcx
    lock btrq $0, (%r8)
    mov $2, %eax
    jmp .Lmxs_out
.Lmxs_to:
    lea 72(%rbx), %r8
.Lmxs_taq:
    lock btsq $0, (%r8)
    jnc .Lmxs_tok
.Lmxs_tsp:
    pause
    lock btsq $0, (%r8)
    jc .Lmxs_tsp
.Lmxs_tok:
    decq 80(%rbx)
    lock btrq $0, (%r8)
    xor %eax, %eax
    xor %edx, %edx
    xor %ecx, %ecx
.Lmxs_out:
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    ret

# hbc_mutex_subscribenow(rdi=mutex, rsi=milliseconds): FLUSHES the
# pending notify queue, then waits exactly like hbc_mutex_subscribe for
# a FUTURE notification only (measured F4: sn_a/sn_d flush + disarm on
# timeout, sn_b future notify delivery, sn_c broadcast delivery). The
# dropped nodes leak with their payloads - the same lifecycle class as
# consumed nodes (MutexBlocks live until process exit, declared F2
# limit). The spinlock stays HELD across the jump: .Lmxs_empty takes
# over with the queue empty and the event/broadcast snapshot still
# inside the critical section, so a notify or notifyAll racing the
# flush is delivered as a future notification. Same returns as
# hbc_mutex_subscribe.
hbc_mutex_subscribenow:
    push %rbx
    push %r12
    push %r13
    push %r14
    mov %rdi, %rbx
    mov %rsi, %r12
    lea 72(%rbx), %r8
.Lmsn_aq:
    lock btsq $0, (%r8)
    jnc .Lmsn_ok
.Lmsn_sp:
    pause
    lock btsq $0, (%r8)
    jc .Lmsn_sp
.Lmsn_ok:
    movq $0, 24(%rbx)
    movq $0, 32(%rbx)
    jmp .Lmxs_empty

# hbc_mutex_queue_info(rdi=mutex) -> rax = waiter count (offset 80),
# rdx = queued values (walk of the FIFO under the spinlock). F3
# (oracle mt18).
hbc_mutex_queue_info:
    push %rbx
    mov %rdi, %rbx
    lea 72(%rbx), %r8
.Lmqi_aq:
    lock btsq $0, (%r8)
    jnc .Lmqi_ok
.Lmqi_sp:
    pause
    lock btsq $0, (%r8)
    jc .Lmqi_sp
.Lmqi_ok:
    mov 80(%rbx), %rax
    mov 24(%rbx), %rcx
    xor %edx, %edx
.Lmqi_walk:
    test %rcx, %rcx
    jz .Lmqi_done
    inc %rdx
    mov (%rcx), %rcx
    jmp .Lmqi_walk
.Lmqi_done:
    lock btrq $0, (%r8)
    pop %rbx
    ret

.section .rodata
.Lmxerr: .byte 69,114,114,111,114,58,32,104,98,95,109,117,116,101,120,85,110,108,111,99,107,32,111,110,32,97,110,32,117,110,111,119,110,101,100,32,109,117,116,101,120,10
.Lmxerr_end:
.text
";

pub(crate) const MACRO_SHIMS: &str = r"
    .text
hbc_macro_eval:
    # Restore the exact caller stack, including callers with odd temporaries.
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    call hrmacro_eval
    mov %rbp, %rsp
    pop %rbp
    ret
# hrm_powf: xmm0 = x > 0, xmm1 = y -> xmm0 = 2^(y*log2 x), the
# hbc_math_exp x87 core with the exponent product kept extended.
hrm_powf:
    push %rbp
    mov %rsp, %rbp
    sub $16, %rsp
    movsd %xmm1, (%rsp)
    movsd %xmm0, 8(%rsp)
    fldl (%rsp)
    fldl 8(%rsp)
    fyl2x
    fld %st(0)
    frndint
    fxch %st(1)
    fsub %st(1), %st(0)
    f2xm1
    fld1
    faddp %st(0), %st(1)
    fscale
    fstp %st(1)
    fstpl (%rsp)
    movsd (%rsp), %xmm0
    leave
    ret
# hrm_fmod: xmm0 = x, xmm1 = y -> xmm0 = C fmod (sign of x), exact via
# FPREM like hbc_math_mod, without Mod()'s divisor-sign adjustment.
hrm_fmod:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    movsd %xmm0, 8(%rsp)
    movsd %xmm1, (%rsp)
    fldl (%rsp)
    fldl 8(%rsp)
.Lhrm_fmod_loop:
    fprem
    fnstsw %ax
    test $4, %ah
    jnz .Lhrm_fmod_loop
    fstpl 8(%rsp)
    fstp %st(0)
    movsd 8(%rsp), %xmm0
    leave
    ret
hrm_alloc:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $8, %rsp
    mov %rdi, %rsi
    call hbc_stralloc
    add $8, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret
hrm_free:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $8, %rsp
    call hbc_freestr
    add $8, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret
hrm_float:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $8, %rsp
    call hbc_float_new
    add $8, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret
hrm_exp:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $8, %rsp
    call hbc_math_exp
    add $8, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret
hrm_log:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $8, %rsp
    call hbc_math_log
    add $8, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret
";

// Terminal diagnostic proposal only. Recoverable errors require the result API.
pub(crate) const MACRO_FAIL_LINUX: &str = r#"
    .text
    .globl hrm_fail
# Terminal-only proposal. This path does NOT implement recoverable raise.
# rdi/rsi: message bytes/length, may end in LF. Uses language trace metadata.
hrm_fail:
    and $-16, %rsp
    sub $128, %rsp
    mov %rdi, 64(%rsp)
.Lhrmf_trim:
    test %rsi, %rsi
    jz .Lhrmf_body
    mov -1(%rdi,%rsi), %al
    cmp $10, %al
    je .Lhrmf_cut
    cmp $13, %al
    jne .Lhrmf_body
.Lhrmf_cut:
    dec %rsi
    jmp .Lhrmf_trim
.Lhrmf_body:
    mov %rsi, 72(%rsp)
    lea .Lhrmf_eol(%rip), %rax
    mov $1, %edx
    call hrm_contract_write
    mov 64(%rsp), %rax
    mov 72(%rsp), %rdx
    call hrm_contract_write
    mov hbc_trace_top(%rip), %rax
    mov %rax, 80(%rsp)
.Lhrmf_frame:
    mov 80(%rsp), %rax
    test %rax, %rax
    jz hrm_contract_exit
    lea .Lhrmf_called(%rip), %rax
    mov $13, %edx
    call hrm_contract_write
    movq $0, 88(%rsp)
.Lhrmf_name:
    mov 80(%rsp), %rax
    mov 88(%rsp), %rcx
    cmp 40(%rax), %rcx
    jae .Lhrmf_line
    mov 32(%rax), %rax
    mov (%rax,%rcx), %al
    cmp $97, %al
    jb .Lhrmf_char
    cmp $122, %al
    ja .Lhrmf_char
    sub $32, %al
.Lhrmf_char:
    mov %al, 112(%rsp)
    lea 112(%rsp), %rax
    mov $1, %edx
    call hrm_contract_write
    incq 88(%rsp)
    jmp .Lhrmf_name
.Lhrmf_line:
    lea .Lhrmf_open(%rip), %rax
    mov $1, %edx
    call hrm_contract_write
    mov 80(%rsp), %rax
    mov 24(%rax), %rax
    lea 112(%rsp), %r8
    mov $10, %r9d
    xor %ecx, %ecx
.Lhrmf_digit:
    xor %edx, %edx
    div %r9
    add $48, %dl
    dec %r8
    mov %dl, (%r8)
    inc %ecx
    test %rax, %rax
    jnz .Lhrmf_digit
    mov %r8, %rax
    mov %ecx, %edx
    call hrm_contract_write
    lea .Lhrmf_close(%rip), %rax
    mov $3, %edx
    call hrm_contract_write
    mov 80(%rsp), %rax
    mov (%rax), %rax
    mov %rax, 80(%rsp)
    jmp .Lhrmf_frame
hrm_contract_write:
    mov %rax, %rsi
    mov $2, %edi
    mov $1, %eax
    syscall
    ret
hrm_contract_exit:
    mov $1, %edi
    mov $60, %eax
    syscall

.section .rodata
.Lhrmf_eol:
    .byte 10
.Lhrmf_called:
    .byte 10
    .ascii "Called from "
.Lhrmf_open:
    .ascii "("
.Lhrmf_close:
    .ascii ")  "
    .text
"#;

pub(crate) const MACRO_FAIL_WINDOWS: &str = r#"
    .text
    .globl hrm_fail
# Terminal-only proposal. This path does NOT implement recoverable raise.
# rdi/rsi: message bytes/length, may end in LF. Uses language trace metadata.
hrm_fail:
    and $-16, %rsp
    sub $128, %rsp
    mov %rdi, 64(%rsp)
.Lhrmf_trim:
    test %rsi, %rsi
    jz .Lhrmf_body
    mov -1(%rdi,%rsi), %al
    cmp $10, %al
    je .Lhrmf_cut
    cmp $13, %al
    jne .Lhrmf_body
.Lhrmf_cut:
    dec %rsi
    jmp .Lhrmf_trim
.Lhrmf_body:
    mov %rsi, 72(%rsp)
    lea .Lhrmf_eol(%rip), %rax
    mov $2, %edx
    call hrm_contract_write
    mov 64(%rsp), %rax
    mov 72(%rsp), %rdx
    call hrm_contract_write
    mov hbc_trace_top(%rip), %rax
    mov %rax, 80(%rsp)
.Lhrmf_frame:
    mov 80(%rsp), %rax
    test %rax, %rax
    jz hrm_contract_exit
    lea .Lhrmf_called(%rip), %rax
    mov $14, %edx
    call hrm_contract_write
    movq $0, 88(%rsp)
.Lhrmf_name:
    mov 80(%rsp), %rax
    mov 88(%rsp), %rcx
    cmp 40(%rax), %rcx
    jae .Lhrmf_line
    mov 32(%rax), %rax
    mov (%rax,%rcx), %al
    cmp $97, %al
    jb .Lhrmf_char
    cmp $122, %al
    ja .Lhrmf_char
    sub $32, %al
.Lhrmf_char:
    mov %al, 112(%rsp)
    lea 112(%rsp), %rax
    mov $1, %edx
    call hrm_contract_write
    incq 88(%rsp)
    jmp .Lhrmf_name
.Lhrmf_line:
    lea .Lhrmf_open(%rip), %rax
    mov $1, %edx
    call hrm_contract_write
    mov 80(%rsp), %rax
    mov 24(%rax), %rax
    lea 112(%rsp), %r8
    mov $10, %r9d
    xor %ecx, %ecx
.Lhrmf_digit:
    xor %edx, %edx
    div %r9
    add $48, %dl
    dec %r8
    mov %dl, (%r8)
    inc %ecx
    test %rax, %rax
    jnz .Lhrmf_digit
    mov %r8, %rax
    mov %ecx, %edx
    call hrm_contract_write
    lea .Lhrmf_close(%rip), %rax
    mov $3, %edx
    call hrm_contract_write
    mov 80(%rsp), %rax
    mov (%rax), %rax
    mov %rax, 80(%rsp)
    jmp .Lhrmf_frame
hrm_contract_write:
    push %rbp
    mov %rsp, %rbp
    sub $64, %rsp
    mov %rax, 48(%rsp)
    mov %rdx, 56(%rsp)
    mov $-12, %ecx
    call GetStdHandle
    mov %rax, %rcx
    mov 48(%rsp), %rdx
    mov 56(%rsp), %r8d
    lea 40(%rsp), %r9
    movq $0, 32(%rsp)
    call WriteFile
    leave
    ret
hrm_contract_exit:
    # Windows console: held trailing spaces still reach stdout.
    call hbc_pflush
    xor %ecx, %ecx
    inc %ecx
    call ExitProcess

.section .rdata,"r"
.Lhrmf_eol:
    .byte 13,10
.Lhrmf_called:
    .byte 13,10
    .ascii "Called from "
.Lhrmf_open:
    .ascii "("
.Lhrmf_close:
    .ascii ")  "
    .text
"#;

// The frame's line text is preformatted ("  at fn (file:LINE)"); read the
// trailing number from it (the numeric line slot is not maintained).
pub(crate) const OPERR_LINE_PARSE: &str = "    mov 16(%rax), %rcx\n    mov 8(%rax), %rsi\n    xor %eax, %eax\n    mov $1, %r10d\n.Lopfp_skip:\n    test %rcx, %rcx\n    jz .Lopfp_done\n    movzbl -1(%rsi,%rcx), %edx\n    sub $48, %edx\n    cmp $9, %edx\n    jbe .Lopfp_dig\n    dec %rcx\n    jmp .Lopfp_skip\n.Lopfp_dig:\n    test %rcx, %rcx\n    jz .Lopfp_done\n    movzbl -1(%rsi,%rcx), %edx\n    sub $48, %edx\n    cmp $9, %edx\n    ja .Lopfp_done\n    imul %r10, %rdx\n    add %rdx, %rax\n    imul $10, %r10\n    dec %rcx\n    jmp .Lopfp_dig\n.Lopfp_done:\n";

pub(crate) const REG_ALLOC_L: &str = r"    # harness registry (instrumented build): record (base, bytes) so
    # hbc_free can verify the exact unmap length, not just call balance.
    # Freed entries are reused (swap-with-last in hbc_free); the 16384
    # CONCURRENT-live limit exists only in this build and reports as OOM.
    mov hbc_reg_count(%rip), %rcx
    cmp $16384, %rcx
    jae hbc_oom
    lea hbc_reg_base(%rip), %r10
    mov %rax, (%r10,%rcx,8)
    lea hbc_reg_size(%rip), %r10
    mov %rsi, (%r10,%rcx,8)
    incq hbc_reg_count(%rip)
";

pub(crate) const REG_FREE_L: &str = r"    # harness registry: the computed unmap length must equal the recorded
    # allocation size, and the block must be live (double free = absent).
    # Callers keep loop state in r9/r10 (hbc_asize shrink) and possibly
    # rdx across this call: preserve them; r11 is syscall-clobbered anyway.
    push %rdx
    push %r9
    push %r10
    mov hbc_reg_count(%rip), %rcx
    lea hbc_reg_base(%rip), %r10
    lea hbc_reg_size(%rip), %r11
31: test %rcx, %rcx
    jz hbc_reg_bad
    dec %rcx
    cmp %rdi, (%r10,%rcx,8)
    jne 31b
    cmp %rsi, (%r11,%rcx,8)
    jne hbc_reg_bad
    mov hbc_reg_count(%rip), %rdx
    dec %rdx
    mov (%r10,%rdx,8), %r9
    mov %r9, (%r10,%rcx,8)
    mov (%r11,%rdx,8), %r9
    mov %r9, (%r11,%rcx,8)
    mov %rdx, hbc_reg_count(%rip)
    pop %r10
    pop %r9
    pop %rdx
";

pub(crate) const REG_BAD_L: &str = r"# hbc_reg_bad: registry mismatch or unknown/double free (noreturn).
hbc_reg_bad:
    lea .Lregbadmsg(%rip), %rsi
    mov $45, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall

";

pub(crate) const REG_ALLOC_W: &str = r"    # harness registry (instrumented build): record (base, bytes) so
    # hbc_free can verify the exact block size, not just call balance.
    # Freed entries are reused; the 16384 CONCURRENT-live limit exists
    # only in this build and reports as OOM.
    mov hbc_reg_count(%rip), %rcx
    cmp $16384, %rcx
    jae hbc_oom
    lea hbc_reg_base(%rip), %r10
    mov %rax, (%r10,%rcx,8)
    mov 32(%rsp), %rdx
    lea hbc_reg_size(%rip), %r10
    mov %rdx, (%r10,%rcx,8)
    incq hbc_reg_count(%rip)
";

pub(crate) const REG_FREE_W: &str = r"    # harness registry: computed 8 + cap*elemsize must equal the recorded
    # allocation size, and the block must be live (double free = absent).
    mov -8(%rdi), %rax
    imul %rsi, %rax
    add $8, %rax
    lea -8(%rdi), %r8
    mov hbc_reg_count(%rip), %rcx
    lea hbc_reg_base(%rip), %r10
    lea hbc_reg_size(%rip), %r11
31: test %rcx, %rcx
    jz hbc_reg_bad
    dec %rcx
    cmp %r8, (%r10,%rcx,8)
    jne 31b
    cmp %rax, (%r11,%rcx,8)
    jne hbc_reg_bad
    mov hbc_reg_count(%rip), %rdx
    dec %rdx
    mov (%r10,%rdx,8), %r9
    mov %r9, (%r10,%rcx,8)
    mov (%r11,%rdx,8), %r9
    mov %r9, (%r11,%rcx,8)
    mov %rdx, hbc_reg_count(%rip)
";

pub(crate) const REG_SFREE_W: &str = r"    # harness registry (string free): computed 16 + cap must equal the
    # recorded allocation size, and the block must be live (double free
    # = absent). Same swap-with-last removal as REG_FREE_W.
    mov -16(%rdi), %rax
    add $16, %rax
    lea -16(%rdi), %r8
    mov hbc_reg_count(%rip), %rcx
    lea hbc_reg_base(%rip), %r10
    lea hbc_reg_size(%rip), %r11
31: test %rcx, %rcx
    jz hbc_reg_bad
    dec %rcx
    cmp %r8, (%r10,%rcx,8)
    jne 31b
    cmp %rax, (%r11,%rcx,8)
    jne hbc_reg_bad
    mov hbc_reg_count(%rip), %rdx
    dec %rdx
    mov (%r10,%rdx,8), %r9
    mov %r9, (%r10,%rcx,8)
    mov (%r11,%rdx,8), %r9
    mov %r9, (%r11,%rcx,8)
    mov %rdx, hbc_reg_count(%rip)
";

pub(crate) const REG_HFREE_W: &str = r"    # harness registry (hash block: buckets cap*4B + next cap*4B +
    # 16-byte header + cap*32B entries): computed 16 + cap*40 must equal
    # the recorded allocation size, base is rdi-16-cap*8, and the block
    # must be live (double free = absent).
    mov -8(%rdi), %rax
    mov %rax, %r8
    shl $3, %r8
    shl $3, %rax
    lea 16(%rax,%rax,4), %rax
    lea -16(%rdi), %r9
    sub %r8, %r9
    mov %r9, %r8
    mov hbc_reg_count(%rip), %rcx
    lea hbc_reg_base(%rip), %r10
    lea hbc_reg_size(%rip), %r11
31: test %rcx, %rcx
    jz hbc_reg_bad
    dec %rcx
    cmp %r8, (%r10,%rcx,8)
    jne 31b
    cmp %rax, (%r11,%rcx,8)
    jne hbc_reg_bad
    mov hbc_reg_count(%rip), %rdx
    dec %rdx
    mov (%r10,%rdx,8), %r9
    mov %r9, (%r10,%rcx,8)
    mov (%r11,%rdx,8), %r9
    mov %r9, (%r11,%rcx,8)
    mov %rdx, hbc_reg_count(%rip)
";

pub(crate) const REG_BAD_W: &str = r"# hbc_reg_bad: registry mismatch or unknown/double free (noreturn).
# Entered via a conditional JUMP: force 16-byte alignment explicitly.
hbc_reg_bad:
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    sub $48, %rsp
    lea .Lregbadmsg(%rip), %rax
    mov $45, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess

";

pub(crate) const REG_DATA: &str = r"hbc_reg_count:  .quad 0
    .bss
    .align 8
hbc_reg_base:   .skip 131072
hbc_reg_size:   .skip 131072
";

pub(crate) const CTOR_HELPERS: &str = r"
# --- Array(n, m) constructor -------------------------------------------
# hbc_arraym: rdi = parent slot address (zeroed by the caller), rsi =
# rows, rdx = cols. Builds n children, each a Dyn-element array of m NIL
# slots (oracle m3), via hbc_asize + hbc_aadd. A negative dimension
# aborts via hbc_asize_neg (Harbour's BASE/1131 dialog hangs headless -
# registered failure mode); OOM aborts via hbc_oom with the entries
# already appended staying a valid shorter array. Target-independent
# logic: all OS contact goes through hbc_alloc/hbc_free inside the
# called helpers.
# State lives on the frame. (Internal helper ABI, audited in iteration
# 18: every helper preserves rbx/rbp/r12-r15 on both targets - the
# Windows hbc_free2/hbc_aadd/hbc_asize were fixed to save what they use;
# generated code holds live state on the stack and in volatile registers
# only. Frame-held state keeps this helper correct even if a future
# helper regresses.)
hbc_arraym:
    push %rbp
    mov %rsp, %rbp
    sub $64, %rsp
    mov %rdi, -8(%rbp)
    mov %rsi, -16(%rbp)
    mov %rdx, -24(%rbp)
    movq $0, -32(%rbp)
    test %rsi, %rsi
    js hbc_asize_neg
    test %rdx, %rdx
    js hbc_asize_neg
22: mov -32(%rbp), %rax
    cmp -16(%rbp), %rax
    jae 23f
    movq $0, -48(%rbp)
    movq $0, -40(%rbp)
    cmpq $0, -24(%rbp)
    jne 24f
    # Zero columns: the child is a real empty array (oracle az0b: len 0,
    # not NIL), so it owns a header-only block like `{}`.
    mov $8, %edi
    call hbc_alloc
    movq $0, (%rax)
    add $8, %rax
    mov %rax, -48(%rbp)
    jmp 25f
24: lea -48(%rbp), %rdi
    mov -24(%rbp), %rsi
    mov $16, %edx
    xor %ecx, %ecx
    call hbc_asize
25: nop
    mov -8(%rbp), %rdi
    mov $16, %esi
    lea -48(%rbp), %rdx
    call hbc_aadd
    incq -32(%rbp)
    jmp 22b
23: leave
    ret
";

pub(crate) const ARRAY3_HELPER: &str = r"
# --- Array(n, m, k) constructor ------------------------------------------
# hbc_array3m: rdi = parent slot address (zeroed by the caller), rsi =
# dim1, rdx = dim2, rcx = dim3. Builds dim1 children, each a full
# Array(dim2, dim3) built by hbc_arraym (oracle pr7: real child arrays,
# innermost slots NIL). A negative dimension aborts via hbc_asize_neg
# (same registered failure mode as the 2D form). Frame-held state only,
# 16-byte-aligned internal calls on both targets.
hbc_array3m:
    push %rbp
    mov %rsp, %rbp
    sub $64, %rsp
    mov %rdi, -8(%rbp)
    mov %rsi, -16(%rbp)
    mov %rdx, -24(%rbp)
    mov %rcx, -32(%rbp)
    movq $0, -40(%rbp)
    test %rsi, %rsi
    js hbc_asize_neg
    test %rdx, %rdx
    js hbc_asize_neg
    test %rcx, %rcx
    js hbc_asize_neg
22: mov -40(%rbp), %rax
    cmp -16(%rbp), %rax
    jae 23f
    movq $0, -56(%rbp)
    movq $0, -48(%rbp)
    lea -56(%rbp), %rdi
    mov -24(%rbp), %rsi
    mov -32(%rbp), %rdx
    call hbc_arraym
    # Zero rows: hbc_arraym leaves the slot null, but as a CHILD of the
    # 3D value Harbour materializes a real empty array (oracle pr7b:
    # len(b[1]) = 0 and b[1] = NIL is .F., not a NIL casilla).
    cmpq $0, -56(%rbp)
    jne 25f
    mov $8, %edi
    call hbc_alloc
    movq $0, (%rax)
    add $8, %rax
    mov %rax, -56(%rbp)
25: nop
    mov -8(%rbp), %rdi
    mov $16, %esi
    lea -56(%rbp), %rdx
    call hbc_aadd
    incq -40(%rbp)
    jmp 22b
23: leave
    ret

# hbc_array4m: rdi = parent slot address (zeroed by the caller), rsi =
# dim1, rdx = dim2, rcx = dim3, r8 = dim4. Builds dim1 children, each a
# full Array(dim2, dim3, dim4) built by hbc_array3m (hk103: real child
# arrays, innermost slots NIL). A negative dimension aborts via
# hbc_asize_neg (same registered failure mode). Frame-held state only,
# 16-byte-aligned internal calls on both targets.
hbc_array4m:
    push %rbp
    mov %rsp, %rbp
    sub $80, %rsp
    mov %rdi, -8(%rbp)
    mov %rsi, -16(%rbp)
    mov %rdx, -24(%rbp)
    mov %rcx, -32(%rbp)
    mov %r8, -40(%rbp)
    movq $0, -48(%rbp)
    test %rsi, %rsi
    js hbc_asize_neg
    test %rdx, %rdx
    js hbc_asize_neg
    test %rcx, %rcx
    js hbc_asize_neg
    test %r8, %r8
    js hbc_asize_neg
32: mov -48(%rbp), %rax
    cmp -16(%rbp), %rax
    jae 33f
    movq $0, -64(%rbp)
    movq $0, -56(%rbp)
    lea -64(%rbp), %rdi
    mov -24(%rbp), %rsi
    mov -32(%rbp), %rdx
    mov -40(%rbp), %rcx
    call hbc_array3m
    # Zero rows: materialize a real empty child array (same as the 3D
    # form, oracle pr7b).
    cmpq $0, -64(%rbp)
    jne 35f
    mov $8, %edi
    call hbc_alloc
    movq $0, (%rax)
    add $8, %rax
    mov %rax, -64(%rbp)
35: nop
    mov -8(%rbp), %rdi
    mov $16, %esi
    lea -64(%rbp), %rdx
    call hbc_aadd
    incq -48(%rbp)
    jmp 32b
33: leave
    ret
";

pub(crate) const HASH_CLEAR_KEEPCASE_HELPER: &str = r"# hbc_hclear_keepcase: ordinary Linux logical CaseMatch contract. The
# slot and mode survive freeing all live entries and their owned strings.
hbc_hclear_keepcase:
    push %rbx
    sub $16, %rsp
    mov %rdi, %rbx
    call hbc_hcasematch
    mov %rax, (%rsp)
    mov %rbx, %rdi
    call hbc_hclear
    cmpq $0, (%rsp)
    jne .Lhclear_keep_done
    mov %rbx, %rdi
    xor %esi, %esi
    call hbc_hsetcasematch
.Lhclear_keep_done:
    add $16, %rsp
    pop %rbx
    ret

";

pub(crate) const HASH_HELPERS: &str = r"
# Hash values have independent ownership. Snapshot before dropping an old
# entry, including h[k] := h[k] and hash clone/copy/merge paths.
hbc_hash_value_clone:
    cmp $2, %rax
    je .Lhashvc_string
    cmp $4, %rax
    je .Lhashvc_string
    jmp hbc_float_clone
.Lhashvc_string:
    mov %rdx, %rdi
    mov -8(%rdx), %rsi
    sub $8, %rsp
    call hbc_strcpy
    add $8, %rsp
    mov %rax, %rdx
    mov $4, %eax
    ret
hbc_hash_value_release:
    cmp $4, %rax
    je .Lhashvr_string
    jmp hbc_float_release
.Lhashvr_string:
    mov %rdx, %rdi
    jmp hbc_freestr

# --- hashes (v1): insertion-ordered, string-keyed maps -----------------
# The slot holds {data pointer, live pair count}; null/0 is the empty
# hash (probe h2). Block layout: capacity header (in pairs) at the base,
# then 32-byte entries {keyptr, keylen, tag, payload} from base+8, packed
# over [0, len). Keys are owned copies with an 8-byte length header, so
# hbc_free(keyptr, 1) releases exactly 8 + keylen bytes. Values are Dyn
# {tag, payload} pairs (i64 or NIL in v1). Target-independent logic: all
# OS contact goes through hbc_alloc/hbc_free.

# --- hash bucket index (v2) ---------------------------------------------
# Block layout: [buckets cap*4][next cap*4][flags][capacity][entries cap*32],
# with the data pointer at the entries, so -16(data)=flags and -8(data)=cap
# keep their v1 meaning and every entry-addressing path is unchanged.
# buckets hold index+1 (0 empty); next[i] links to the previous bucket head
# (index+1, 0 end). Chains are prepend-ordered, so the FIRST chain match is
# the LAST insertion-order match (hk171/hk174). Keys hash FNV-1a over
# ALWAYS-folded ASCII bytes, so toggling CaseMatch never invalidates the
# index (hk169-hk176): sensitive lookups filter exact bytes inside the
# bucket. A header-only block (capacity 0) is still 16 bytes, so hbc_hclone
# and hbc_hsetcasematch need no change. Block bytes: 16 + 40*cap.

# hbc_hhash: rdi = key bytes, rsi = length. Returns eax = FNV-1a 32 over
# ASCII-uppercase-folded physical bytes. The high length bit is the
# private literal-i64 kind, not part of byte count. Leaf: clobbers
# rax, rcx, r8 and rsi (its kind bit is cleared).
hbc_hhash:
    btr $63, %rsi
    mov $0x811c9dc5, %eax
    xor %ecx, %ecx
1: cmp %rsi, %rcx
    jae 2f
    movzbl (%rdi,%rcx), %r8d
    cmp $97, %r8b
    jb 3f
    cmp $122, %r8b
    ja 3f
    sub $32, %r8b
3: xor %r8d, %eax
    imul $0x01000193, %eax
    inc %rcx
    jmp 1b
2: ret

# hbc_hfind: rdi = slot address, rsi = key bytes, rdx = key length.
# Returns rax = the entry's 0-based index, or -1 on a miss. Matching is
# exactly the v1 behavior: flag -16(data)!=0 is byte exact; flag==0 folds
# ASCII letters and the first chain match is the LAST insertion-order
# match (hk171). A zero live count short-circuits before touching buckets
# (a capacity-0 header-only block has no bucket array). Read-only.
hbc_hfind:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $40, %rsp
    mov %rdi, %rbx
    mov %rsi, %r12
    mov %rdx, %r13
    mov (%rbx), %r14
    test %r14, %r14
    je 90f
    cmpq $0, 8(%rbx)
    je 90f
    mov %r12, %rdi
    mov %r13, %rsi
    call hbc_hhash
    mov -8(%r14), %rcx
    dec %rcx
    and %rcx, %rax
    mov -8(%r14), %rcx
    shl $3, %rcx
    lea -16(%r14), %r15
    sub %rcx, %r15
    mov (%r15,%rax,4), %eax
    mov %rax, -48(%rbp)
91: mov -48(%rbp), %rax
    test %rax, %rax
    je 90f
    dec %rax
    mov %rax, -56(%rbp)
    shl $5, %rax
    add %r14, %rax
    cmp 8(%rax), %r13
    jne 92f
    mov (%rax), %rdi
    xor %ecx, %ecx
93: mov %r13, %r11
    btr $63, %r11
    cmp %r11, %rcx
    jae 94f
    movzbl (%rdi,%rcx), %r8d
    movzbl (%r12,%rcx), %r9d
    test %r13, %r13
    js 95f
    cmpq $0, -16(%r14)
    jne 95f
    cmp $97, %r8b
    jb 96f
    cmp $122, %r8b
    ja 96f
    sub $32, %r8b
96: cmp $97, %r9b
    jb 95f
    cmp $122, %r9b
    ja 95f
    sub $32, %r9b
95: cmp %r9b, %r8b
    jne 92f
    inc %rcx
    jmp 93b
94: mov -56(%rbp), %rax
    jmp 97f
92: mov -8(%r14), %rcx
    shl $2, %rcx
    lea (%r15,%rcx), %rdx
    mov -56(%rbp), %rax
    mov (%rdx,%rax,4), %eax
    mov %rax, -48(%rbp)
    jmp 91b
90: movq $-1, %rax
97: add $40, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret

# hbc_hreindex: rdi = block data pointer, rsi = live pair count. Rebuilds
# buckets and next from the packed entries (used after a grow and after a
# delete's compaction shift).
hbc_hreindex:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $24, %rsp
    mov %rdi, %rbx
    mov %rsi, %r12
    mov -8(%rbx), %r13
    mov %r13, %rax
    shl $3, %rax
    lea -16(%rbx), %r14
    sub %rax, %r14
    xor %ecx, %ecx
1: cmp %r13, %rcx
    jae 2f
    movl $0, (%r14,%rcx,4)
    inc %rcx
    jmp 1b
2: lea (%r14,%r13,4), %r15
    movq $0, -48(%rbp)
3: mov -48(%rbp), %rcx
    cmp %r12, %rcx
    jae 4f
    mov %rcx, %rax
    shl $5, %rax
    add %rbx, %rax
    mov (%rax), %rdi
    mov 8(%rax), %rsi
    call hbc_hhash
    lea -1(%r13), %rdx
    and %rdx, %rax
    mov (%r14,%rax,4), %edx
    mov -48(%rbp), %rcx
    mov %edx, (%r15,%rcx,4)
    inc %ecx
    mov %ecx, (%r14,%rax,4)
    mov %rcx, -48(%rbp)
    jmp 3b
4: add $24, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret

# hbc_hget: rdi = slot address, rsi = key bytes, rdx = key length.
# Returns rax = pointer to the entry's {tag, payload} pair, or 0 on a
# miss. Read-only: a lookup never mutates the hash (probes h3/h3b/h3c).
# Matching honors the CaseMatch flag at -16(data) exactly as v1 did, via
# hbc_hfind (sensitive: byte exact; insensitive: LAST insertion-order
# match, hk171).
hbc_hget:
    push %rbp
    mov %rsp, %rbp
    sub $16, %rsp
    mov (%rdi), %r10
    test %r10, %r10
    je 41f
    call hbc_hfind
    test %rax, %rax
    js 41f
    shl $5, %rax
    add %r10, %rax
    add $16, %rax
    leave
    ret
41: xor %eax, %eax
    leave
    ret

# hbc_hsetdef: rdi = slot address, rsi = key bytes, rdx = key length,
# rcx = pointer to the default's 16-byte Dyn cell {tag, payload},
# r8 = has_def (1 when a default argument was given, 0 otherwise).
# Measured semantics (hk196/hk196b/hk196d): an ABSENT key is always
# added - with the default, or NIL when none was given - and the added
# value is returned. A PRESENT key returns its stored value; it is
# overwritten with the default ONLY when the stored Dyn tag differs
# from the default's tag (hk196b: stored NIL + integer default ->
# overwrite; hk196 same tag -> keep; hk196d: no default -> keep even
# though the stored tag differs from NIL). Returns rax = tag,
# rdx = payload of the resulting value.
hbc_hsetdef:
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    mov %rdi, %rbx
    mov %rsi, %r12
    mov %rdx, %r13
    mov %rcx, %r14
    mov %r8, %r15
    call hbc_hget
    test %rax, %rax
    jz 51f
    test %r15, %r15
    jz 52f
    mov (%rax), %rcx
    cmp (%r14), %rcx
    je 52f
    mov %rbx, %rdi
    mov %r12, %rsi
    mov %r13, %rdx
    mov %r14, %rcx
    call hbc_hput
    mov (%r14), %rax
    mov 8(%r14), %rdx
    jmp 53f
52: mov (%rax), %rcx
    mov 8(%rax), %rdx
    mov %rcx, %rax
    jmp 53f
51: mov %rbx, %rdi
    mov %r12, %rsi
    mov %r13, %rdx
    mov %r14, %rcx
    call hbc_hput
    mov (%r14), %rax
    mov 8(%r14), %rdx
53: pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    ret

# hbc_hcopy: rdi = src slot address, rsi = dst slot address,
# rdx = start (1-based, already normalized by the caller: 0 became 1),
# rcx = count (-1 = to the end). Upserts src[start..start+count) into
# dst through hbc_hput (hk195: new keys append, existing overwrite);
# start > len and count 0 are no-ops, a long count clips at len
# (hk195b/hk195c). Entries are 32 bytes {keyptr, keylen, tag, payload};
# the key bytes start AT keyptr (same convention as hbc_hget/hbc_hmerge).
hbc_hcopy:
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    mov (%rdi), %rbx
    test %rbx, %rbx
    jz 69f
    mov 8(%rdi), %r15
    cmp %r15, %rdx
    ja 69f
    test %rcx, %rcx
    jz 69f
    mov %rsi, %r14
    mov %rdx, %r12
    test %rcx, %rcx
    js 61f
    lea (%rdx,%rcx), %r13
    lea 1(%r15), %rax
    cmp %rax, %r13
    cmova %rax, %r13
    jmp 62f
61: lea 1(%r15), %r13
62: cmp %r13, %r12
    jae 69f
    mov %r12, %rax
    dec %rax
    shl $5, %rax
    add %rbx, %rax
    mov %r14, %rdi
    mov (%rax), %rsi
    mov 8(%rax), %rdx
    lea 16(%rax), %rcx
    call hbc_hput
    inc %r12
    jmp 62b
69: pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    ret

# hbc_hput: rdi = slot address, rsi = key bytes, rdx = key length,
# rcx = pointer to the 16-byte value {tag, payload}. A found key is
# overwritten in place (probe h8: len unchanged, last value wins; the
# stored key keeps its original casing, hk170). Matching honors the
# hash's CaseMatch flag in the block header (-16(data): 1 sensitive,
# 0 insensitive): sensitive mode matches byte for byte; insensitive
# mode folds ASCII letters and acts on the LAST insertion-order match
# (hk171/hk172). The data block carries a 16-byte header
# [flags @0][capacity @8]; entries start at the data pointer. On a miss
# the key bytes are copied into an owned allocation FIRST, so a failed
# grow leaves the hash untouched (hbc_alloc exits via hbc_oom with
# every temporary still owned by the caller). Growth doubles the
# capacity (first grow from zero capacity: 4 pairs, overflow is OOM),
# copies the flag forward, moves the entries, frees the OLD block
# through hbc_hfreeblock (the key copies moved with the entries) and
# commits {ptr, len} last.
hbc_hput:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $72, %rsp
    mov %rdi, %rbx
    mov %rsi, %r14
    mov %rdx, %r15
    mov (%rcx), %rax
    mov 8(%rcx), %rdx
    call hbc_hash_value_clone
    mov %rax, -112(%rbp)
    mov %rdx, -104(%rbp)
    lea -112(%rbp), %rcx
    mov %rcx, -48(%rbp)
    mov (%rbx), %r12
    mov 8(%rbx), %r13
    test %r12, %r12
    je 30f
    # bucket-indexed lookup (same matching as the v1 scan, via hbc_hfind)
    mov %rbx, %rdi
    mov %r14, %rsi
    mov %r15, %rdx
    call hbc_hfind
    test %rax, %rax
    js 30f
    mov %rax, %rcx
340: mov %rcx, %rax
    shl $5, %rax
    add %r12, %rax
    mov %rax, -96(%rbp)
    mov 16(%rax), %r10
    mov 24(%rax), %rdx
    mov %r10, %rax
    call hbc_hash_value_release
    mov -96(%rbp), %rax
    mov -48(%rbp), %rcx
    mov (%rcx), %r8
    mov %r8, 16(%rax)
    mov 8(%rcx), %r8
    mov %r8, 24(%rax)
    jmp 49f
30: mov %r14, %rdi
    mov %r15, %rsi
    btr $63, %rsi
    call hbc_strcpy
36: mov %rax, %r14
    test %r12, %r12
    je 37f
    mov -8(%r12), %rax
    cmp %rax, %r13
    jae 360f
    movq $0, -88(%rbp)
    jmp 40f
360:
    test %rax, %rax
    je 37f
    add %rax, %rax
    mov $0x80000000, %ecx
    cmp %rcx, %rax
    ja hbc_oom
    jmp 38f
37: mov $4, %eax
38: mov %rax, -56(%rbp)
    mov %rax, %rdi
    shl $3, %rdi
    lea 16(%rdi,%rdi,4), %rdi
    call hbc_alloc
    mov -56(%rbp), %rcx
    mov %rcx, %rdx
    shl $3, %rdx
    mov %rcx, 8(%rax,%rdx)
    movq $1, %rcx
    test %r12, %r12
    je 381f
    mov -16(%r12), %rcx
381: mov %rcx, (%rax,%rdx)
    lea 16(%rax,%rdx), %rax
    mov %rax, -64(%rbp)
    movq $1, -88(%rbp)
    mov %rax, %r9
    test %r12, %r12
    je 39f
    xor %ecx, %ecx
46: cmp %r13, %rcx
    jae 47f
    mov %rcx, %rax
    shl $5, %rax
    mov (%r12,%rax), %r8
    mov %r8, (%r9,%rax)
    mov 8(%r12,%rax), %r8
    mov %r8, 8(%r9,%rax)
    mov 16(%r12,%rax), %r8
    mov %r8, 16(%r9,%rax)
    mov 24(%r12,%rax), %r8
    mov %r8, 24(%r9,%rax)
    inc %rcx
    jmp 46b
47: mov %r12, %rdi
    call hbc_hfreeblock
39: mov -64(%rbp), %r12
40: mov %r13, %rax
    shl $5, %rax
    add %r12, %rax
    mov %r14, (%rax)
    mov %r15, 8(%rax)
    mov -48(%rbp), %rcx
    mov (%rcx), %r8
    mov %r8, 16(%rax)
    mov 8(%rcx), %r8
    mov %r8, 24(%rax)
    cmpq $0, -88(%rbp)
    je 45f
    mov %r12, %rdi
    lea 1(%r13), %rsi
    call hbc_hreindex
    jmp 48f
45: mov %r14, %rdi
    mov %r15, %rsi
    call hbc_hhash
    mov -8(%r12), %rcx
    lea -1(%rcx), %rdx
    and %rdx, %rax
    shl $3, %rcx
    lea -16(%r12), %rdx
    sub %rcx, %rdx
    mov (%rdx,%rax,4), %r8d
    mov -8(%r12), %rcx
    shl $2, %rcx
    lea (%rdx,%rcx), %r9
    mov %r8d, (%r9,%r13,4)
    lea 1(%r13), %r8d
    mov %r8d, (%rdx,%rax,4)
48: mov %r12, (%rbx)
    inc %r13
    mov %r13, 8(%rbx)
49: add $72, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret

# hbc_hfree: rdi = block data pointer (non-null), rsi = live pair count.
# Frees each live key copy, then the block (via hbc_hfreeblock, which
# accounts for the 16-byte [flags][capacity] header). Uses the LIVE
# length, never the capacity: after a grow the key copies live in the
# new block's [0, len) entries.
hbc_hfree:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    sub $8, %rsp
    mov %rdi, %rbx
    mov %rsi, %r12
    xor %r13d, %r13d
20: cmp %r12, %r13
    jae 21f
    mov %r13, %rax
    shl $5, %rax
    mov (%rbx,%rax), %rdi
    call hbc_freestr
    mov %r13, %rax
    shl $5, %rax
    lea (%rbx,%rax), %rcx
    mov 16(%rcx), %rax
    mov 24(%rcx), %rdx
    call hbc_hash_value_release
    inc %r13
    jmp 20b
21: mov %rbx, %rdi
    call hbc_hfreeblock
    add $8, %rsp
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret

# hbc_hdel: rdi = hash slot address, rsi = key bytes, rdx = key length.
# Removes the entry whose key matches (probes hk155/hk156; matching
# honors the CaseMatch flag: insensitive mode folds ASCII letters and
# removes the LAST insertion-order match - hk174):
# the hash-owned key copy is freed (hbc_free), the entries above it shift
# down one slot - insertion order is preserved, which is why a deleted
# key re-added later lands at the END (hk156) - and the live count drops
# by one. A missing key is a no-op (hk155); the capacity header is left
# alone. The lookup key is only read, never freed, so rodata and borrowed
# caller keys are both safe. Value payloads own no memory (strings are
# rejected at assignment), so nothing else needs releasing.
hbc_hdel:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $24, %rsp
    mov %rdi, %r15
    mov (%r15), %r12
    mov 8(%r15), %r13
    test %r12, %r12
    je 61f
    # bucket-indexed lookup (same matching as the v1 scan, via hbc_hfind;
    # insensitive mode removes the LAST insertion-order match, hk174)
    call hbc_hfind
    test %rax, %rax
    js 61f
    mov %rax, %r14
    shl $5, %rax
    lea (%r12,%rax), %rbx
620: mov (%rbx), %rdi
    call hbc_freestr
    mov 16(%rbx), %rax
    mov 24(%rbx), %rdx
    call hbc_hash_value_release
65: lea 1(%r14), %rax
    cmp %r13, %rax
    jae 66f
    mov %r14, %rax
    shl $5, %rax
    lea (%r12,%rax), %rcx
    lea 32(%rcx), %rdx
    mov (%rdx), %r8
    mov %r8, (%rcx)
    mov 8(%rdx), %r8
    mov %r8, 8(%rcx)
    mov 16(%rdx), %r8
    mov %r8, 16(%rcx)
    mov 24(%rdx), %r8
    mov %r8, 24(%rcx)
    inc %r14
    jmp 65b
66: dec %r13
    mov %r13, 8(%r15)
    # indices shifted with the compaction: rebuild the bucket index
    mov %r12, %rdi
    mov %r13, %rsi
    call hbc_hreindex
61: add $24, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret

# hbc_hhaskey: rdi = hash slot address, rsi = key bytes, rdx = key
# length. Returns rax = 1 when an entry's key matches byte for byte
# (case-sensitive, full length - probe hk157), 0 otherwise; an empty key is
# ordinary key. Leaf: caller-saved registers only, no allocation, the
# hash and the lookup key are only read.
hbc_hhaskey:
    sub $8, %rsp
    call hbc_hfind
    add $8, %rsp
    test %rax, %rax
    js 711f
    mov $1, %eax
    ret
711: xor %eax, %eax
    ret

# hbc_hpos: rdi = hash slot address, rsi = key bytes, rdx = key
# length. Returns rax = the entry's 1-based position among the LIVE
# entries in insertion order when the key matches byte for byte
# (case-sensitive, full length - probe hk162), 0 when absent; an empty
# key is an ordinary key. Positions COMPACT after a delete (hk163).
# Leaf: caller-saved registers only, no allocation, the hash and the
# lookup key are only read.
hbc_hpos:
    sub $8, %rsp
    call hbc_hfind
    add $8, %rsp
    test %rax, %rax
    js 711f
    inc %rax
    ret
711: xor %eax, %eax
    ret

# hbc_hmerge: rdi = dst hash slot address, rsi = src hash slot
# address. Every src entry, in insertion order, is upserted into dst
# through hbc_hput: key and value are COPIED (the source is only read
# and keeps owning its copies - hk165); an overlapping key is
# overwritten in place - the source WINS (hk164) - and new keys append
# at the end; an empty source is a no-op. Frame-based: hbc_hput
# allocates.
hbc_hmerge:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $8, %rsp
    mov %rdi, %r12
    mov (%rsi), %r13
    mov 8(%rsi), %r14
    xor %r15d, %r15d
50: cmp %r14, %r15
    jae 51f
    mov %r15, %rax
    shl $5, %rax
    lea (%r13,%rax), %rbx
    mov %r12, %rdi
    mov (%rbx), %rsi
    mov 8(%rbx), %rdx
    lea 16(%rbx), %rcx
    call hbc_hput
    inc %r15
    jmp 50b
51: add $8, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret

# hbc_hclone: rdi = hash slot address. Returns rax = data pointer of
# a NEW block whose entries are copies - every key is re-copied
# through hbc_hput and every value cell copied (hk166: the clone is
# independent of the original in both directions for string keys and
# scalar int/NIL values, the only value types of this increment),
# rdx = entry count; insertion order and NIL values are preserved
# (hk167). The clone inherits the CaseMatch flag (hk173), even for an
# empty flagged hash (hk176: a source WITH a data block clones to a
# header-only block; a source with NO block at all keeps cloning to
# the empty slot {0, 0} of hk167). The source is only read.
# Frame-based: hbc_alloc/hbc_hput allocate. A mid-copy hbc_oom exits
# the process with every temporary still owned by this helper (no
# unwinding in this PoC - documented).
hbc_hclone:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $24, %rsp
    mov (%rdi), %r13
    mov 8(%rdi), %r14
    movq $0, -56(%rbp)
    movq $0, -48(%rbp)
    # the clone inherits the CaseMatch flag (hk173), even with zero
    # entries (hk176): a source WITH a data block clones to a
    # header-only block (capacity 0) carrying the flag; a source with
    # no block at all (never assigned nor flagged) stays {0, 0}.
    test %r13, %r13
    je 52f
    mov $16, %edi
    call hbc_alloc
    mov -16(%r13), %rcx
    mov %rcx, (%rax)
    movq $0, 8(%rax)
    add $16, %rax
    mov %rax, -56(%rbp)
52: xor %r15d, %r15d
50: cmp %r14, %r15
    jae 51f
    mov %r15, %rax
    shl $5, %rax
    lea (%r13,%rax), %rbx
    lea -56(%rbp), %rdi
    mov (%rbx), %rsi
    mov 8(%rbx), %rdx
    lea 16(%rbx), %rcx
    call hbc_hput
    inc %r15
    jmp 50b
51: mov -56(%rbp), %rax
    mov -48(%rbp), %rdx
    add $24, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret

# hbc_hkeys: rdi = hash slot address. Returns rax = data pointer of a
# NEW array block holding one Dyn {tag 2, payload} element per live
# entry in insertion order (probes hk4/hk5/hk6), rdx = element count.
# Each key's bytes are COPIED into an own allocation with an 8-byte
# length header - the same layout as a hash key copy - so the returned
# array owns its strings independently of the hash (a later hbc_hfree
# of the hash cannot dangle them) and hbc_free(payload, 1) releases
# exactly one. Overflow of 8 + count*16 is OOM (the count is guarded
# before the shift), matching hbc_hput's rule; a mid-copy hbc_oom
# exits the process with every temporary still owned by this helper.
hbc_hkeys:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $8, %rsp
    mov (%rdi), %r12
    mov 8(%rdi), %r13
    mov $0x0FFFFFFFFFFFFFFF, %rax
    cmp %rax, %r13
    ja hbc_oom
    mov %r13, %rdi
    shl $4, %rdi
    add $8, %rdi
    call hbc_alloc
    mov %rax, %rbx
    mov %r13, (%rbx)
    xor %r14d, %r14d
50: cmp %r13, %r14
    jae 51f
    mov %r14, %rax
    shl $5, %rax
    lea (%r12,%rax), %r15
    mov (%r15), %rdi
    mov 8(%r15), %rsi
    call hbc_strcpy
    mov %r14, %rdx
    shl $4, %rdx
    lea 8(%rbx,%rdx), %r10
    mov %rax, 8(%r10)
    movq $2, (%r10)
53: inc %r14
    jmp 50b
51: lea 8(%rbx), %rax
    mov %r13, %rdx
    add $8, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret

# hbc_hkeys_dyn (HKEYS2): same contract as hbc_hkeys but the result cells
# are Dyn: a string key is {tag 4, owned copy}, a literal integer key (tag
# bit 63 of the stored length, 16 uppercase hex digits) is {tag 9, value}.
# The array is released with hbc_dfree(ptr, count).
hbc_hkeys_dyn:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $8, %rsp
    mov (%rdi), %r12
    mov 8(%rdi), %r13
    mov $0x0FFFFFFFFFFFFFFF, %rax
    cmp %rax, %r13
    ja hbc_oom
    mov %r13, %rdi
    shl $4, %rdi
    add $8, %rdi
    call hbc_alloc
    mov %rax, %rbx
    mov %r13, (%rbx)
    xor %r14d, %r14d
    # cells start as tag-1 NIL so a mid-copy failure leaves a walkable array
    lea 8(%rbx), %r10
50: cmp %r13, %r14
    jae 54f
    mov %r14, %rax
    shl $4, %rax
    movq $1, (%r10,%rax)
    movq $0, 8(%r10,%rax)
    inc %r14
    jmp 50b
54: xor %r14d, %r14d
55: cmp %r13, %r14
    jae 51f
    mov %r14, %rax
    shl $5, %rax
    lea (%r12,%rax), %r15
    mov 8(%r15), %rsi
    test %rsi, %rsi
    js 56f
    mov (%r15), %rdi
    call hbc_strcpy
    mov %r14, %rdx
    shl $4, %rdx
    lea 8(%rbx,%rdx), %r10
    mov %rax, 8(%r10)
    movq $4, (%r10)
    jmp 53f
56: mov (%r15), %rsi
    xor %eax, %eax
    xor %ecx, %ecx
57: cmp $16, %rcx
    jae 58f
    movzbl (%rsi,%rcx), %edx
    cmp $65, %edx
    jb 59f
    sub $55, %edx
    jmp 60f
59: sub $48, %edx
60: shl $4, %rax
    or %rdx, %rax
    inc %rcx
    jmp 57b
58: mov %r14, %rdx
    shl $4, %rdx
    lea 8(%rbx,%rdx), %r10
    mov %rax, 8(%r10)
    movq $9, (%r10)
53: inc %r14
    jmp 55b
51: lea 8(%rbx), %rax
    mov %r13, %rdx
    add $8, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret

# hbc_hvalues: rdi = hash slot address. Returns rax = data pointer of a
# NEW array block holding one Dyn {tag, payload} element per live entry
# in insertion order (oracles hk153/hk154, core hb_HValues), rdx =
# element count. Hash values are tagged int/NIL scalars in this dialect
# (string values are rejected at assignment), so the 16-byte cell copy
# is exact - there is no deep copy to skip. The caller owns the array
# (release with hbc_free(ptr, 16)); the hash is only borrowed. Same
# overflow rule as hbc_hkeys.
hbc_hvalues:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    sub $16, %rsp
    mov (%rdi), %r12
    mov 8(%rdi), %r13
    # Numeric-flat HValues cannot own string payloads. Reject before
    # allocating a result rather than return an alias or leak a copy.
    xor %ecx, %ecx
.Lhvalues_preflight:
    cmp %r13, %rcx
    jae .Lhvalues_numeric
    mov %rcx, %rax
    shl $5, %rax
    mov 16(%r12,%rax), %rax
    cmp $2, %rax
    je hbc_hvalues_string_error
    cmp $4, %rax
    je hbc_hvalues_string_error
    inc %rcx
    jmp .Lhvalues_preflight
.Lhvalues_numeric:
    mov $0x0FFFFFFFFFFFFFFF, %rax
    cmp %rax, %r13
    ja hbc_oom
    mov %r13, %rdi
    shl $4, %rdi
    add $8, %rdi
    call hbc_alloc
    mov %rax, %rbx
    mov %r13, (%rbx)
    xor %r14d, %r14d
50: cmp %r13, %r14
    jae 51f
    mov %r14, %rax
    shl $5, %rax
    lea (%r12,%rax), %rcx
    mov 16(%rcx), %rax
    mov 24(%rcx), %rdx
    call hbc_float_clone
    mov %r14, %r8
    shl $4, %r8
    lea 8(%rbx,%r8), %r9
    mov %rax, (%r9)
    mov %rdx, 8(%r9)
    inc %r14
    jmp 50b
51: lea 8(%rbx), %rax
    mov %r13, %rdx
    add $16, %rsp
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret

hbc_hvalues_string_error:
    and $-16, %rsp
    sub $32, %rsp
    # @HASH_FATAL_CLOSE@
    movq $0, hbc_pending(%rip)
    lea .Lhvalues_limit_msg(%rip), %rax
    mov $62, %edx
    call hbc_write_bytes
    jmp hbc_panic_exit
.Lhvalues_limit_msg:
    .byte 76,105,109,105,116,58,32,104,98,95,72,86,97,108,117,101,115,32,119,105,116,104,32,115,116,114,105,110,103,32,118,97,108,117,101,115,32,105,115,32,110,111,116,32,105,110,32,116,104,105,115,32,105,110,99,114,101,109,101,110,116,10

# hbc_hcasematch: rdi = hash slot address. Returns rax = the hash's
# CaseMatch flag: 1 = case-sensitive byte-exact key matching (the
# default, hk169), 0 = case-insensitive. An untouched empty hash
# (data pointer 0) reports the default 1. Leaf: the slot is only read.
hbc_hcasematch:
    mov (%rdi), %rax
    test %rax, %rax
    je 41f
    mov -16(%rax), %rax
    ret
41: mov $1, %eax
    ret

# hbc_hsetcasematch: rdi = hash slot address, rsi = flag (1 sensitive,
# 0 insensitive). The flag lives in the data block's 16-byte header at
# -16(data). A hash with no block yet (empty, data pointer 0) gets a
# header-only block (capacity 0) so the flag survives until the first
# insert; hbc_hput's grow path copies the flag forward and
# hbc_hfreeblock releases the block. Frame-based: hbc_alloc allocates.
hbc_hsetcasematch:
    mov (%rdi), %rax
    test %rax, %rax
    jne 41f
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    mov %rdi, %rbx
    mov %rsi, %r12
    mov $16, %edi
    call hbc_alloc
    mov %r12, (%rax)
    movq $0, 8(%rax)
    add $16, %rax
    mov %rax, (%rbx)
    pop %r12
    pop %rbx
    pop %rbp
    ret
41: mov %rsi, -16(%rax)
    ret

# hbc_hscan: rdi = hash slot address, rsi = value tag (0/9 = i64,
# 1 = NIL), rdx = value payload, rcx = start (1-based; 0 scans from
# the first live entry, negative finds nothing). Returns rax = the
# 1-based insertion-order position of the first entry whose stored
# numeric kind and payload equal the value, 0 when absent (hk178-hk180: first
# match wins, the start is inclusive, a stored NIL matches a NIL
# argument; hk179: start 0/negative/out-of-range and empty-hash
# edges). Leaf: caller-saved registers only, no allocation, the hash
# is only read.
hbc_hscan:
    @HBC_TAG_KIND@cmp $9, %rsi@HBC_TAG_END@
    jne 849f
    xor %esi, %esi
849: test %rcx, %rcx
    js 853f
    je 850f
    dec %rcx
850: mov (%rdi), %r8
    test %r8, %r8
    je 853f
    mov 8(%rdi), %r9
851: cmp %r9, %rcx
    jae 853f
    mov %rcx, %rax
    shl $5, %rax
    add %r8, %rax
    mov 16(%rax), %r10
    @HBC_TAG_KIND@cmp $9, %r10@HBC_TAG_END@
    jne 848f
    xor %r10d, %r10d
848: @HBC_TAG_KIND@cmp %r10, %rsi@HBC_TAG_END@
    jne 852f
    cmp 24(%rax), %rdx
    jne 852f
    lea 1(%rcx), %rax
    ret
852: inc %rcx
    jmp 851b
853: xor %eax, %eax
    ret

# hbc_hkeyat: rdi = hash slot address, rsi = 1-based position.
# Returns rax = the entry's key bytes and rdx = its length, or
# rax = 0 when the position is out of range - 0, past the end or
# negative all take the caller's registered clean bound-error exit
# (Harbour's BASE/1187 dialog hangs headless, hk184: the
# dialogo-sin-oraculo family). Positions are live and compact after
# a delete (hk186). Leaf: caller-saved registers only, no
# allocation, the hash is only read.
hbc_hkeyat:
    mov (%rdi), %r8
    test %r8, %r8
    je 854f
    mov 8(%rdi), %r9
    test %rsi, %rsi
    jle 854f
    cmp %r9, %rsi
    ja 854f
    lea -1(%rsi), %rax
    shl $5, %rax
    add %r8, %rax
    mov 8(%rax), %rdx
    mov (%rax), %rax
    ret
854: xor %eax, %eax
    ret

# hbc_hvalueat: rdi = hash slot address, rsi = 1-based position.
# Returns rax = a pointer to the entry's {tag, payload} pair, or
# rax = 0 out of range (same registered bound-error family, hk185).
# Leaf: caller-saved registers only, no allocation, the hash is only
# read.
hbc_hvalueat:
    mov (%rdi), %r8
    test %r8, %r8
    je 855f
    mov 8(%rdi), %r9
    test %rsi, %rsi
    jle 855f
    cmp %r9, %rsi
    ja 855f
    lea -1(%rsi), %rax
    shl $5, %rax
    add %r8, %rax
    add $16, %rax
    ret
855: xor %eax, %eax
    ret

# hbc_hdelat: rdi = hash slot address, rsi = 1-based position.
# Removes the entry AT that position (hk187: positions compact after
# the delete and insertion order is preserved; hk190: deleting the
# only entry empties the hash): the hash-owned key copy is freed, the
# entries above shift down one slot and the live count drops by one.
# Returns rax = 1 on a delete, 0 when the position is out of range -
# 0, past the end or negative all take the caller's registered clean
# bound-error exit (Harbour's BASE/1187 dialog hangs headless,
# hk189: the dialogo-sin-oraculo family). The CaseMatch flag is
# irrelevant: matching is positional. The capacity header is left
# alone. Frame-based: hbc_free.
hbc_hdelat:
    mov (%rdi), %r8
    test %r8, %r8
    je 856f
    mov 8(%rdi), %r9
    test %rsi, %rsi
    jle 856f
    cmp %r9, %rsi
    ja 856f
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    sub $8, %rsp
    mov %rdi, %rbx
    mov %r8, %r12
    lea -1(%rsi), %r13
    mov %r13, %rax
    shl $5, %rax
    mov (%r8,%rax), %rdi
    call hbc_freestr
    mov %r13, %rax
    shl $5, %rax
    add %r12, %rax
    mov 24(%rax), %rdx
    mov 16(%rax), %rax
    call hbc_hash_value_release
    mov 8(%rbx), %r9
857: lea 1(%r13), %rax
    cmp %r9, %rax
    jae 858f
    mov %r13, %rax
    shl $5, %rax
    lea (%r12,%rax), %rcx
    lea 32(%rcx), %rdx
    mov (%rdx), %r8
    mov %r8, (%rcx)
    mov 8(%rdx), %r8
    mov %r8, 8(%rcx)
    mov 16(%rdx), %r8
    mov %r8, 16(%rcx)
    mov 24(%rdx), %r8
    mov %r8, 24(%rcx)
    inc %r13
    jmp 857b
858: dec %r9
    mov %r9, 8(%rbx)
    add $8, %rsp
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    mov $1, %eax
    ret
856: xor %eax, %eax
    ret

# hbc_hfill: rdi = hash slot address, rsi = value tag, rdx = value
# payload. Writes the {tag, payload} pair into EVERY entry, keeping
# keys, positions and count (hk192: 7 over everything including a
# stored NIL; NIL over everything; an empty hash is a no-op). Uses a full
# frame and clones owned heap floats independently for each cell.
hbc_hfill:
    push %rbp
    mov %rsp,%rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $24,%rsp
    mov (%rdi),%rbx
    mov 8(%rdi),%r12
    mov %rsi,%rax
    call hbc_hash_value_clone
    mov %rax,-48(%rbp)
    mov %rdx,-56(%rbp)
    xor %r13d,%r13d
.Lhf_loop:
    cmp %r12,%r13
    jae .Lhf_done
    mov %r13,%r14
    shl $5,%r14
    add %rbx,%r14
    mov 16(%r14),%rax
    mov 24(%r14),%rdx
    call hbc_hash_value_release
    mov -48(%rbp),%rax
    mov -56(%rbp),%rdx
    call hbc_hash_value_clone
    mov %rax,16(%r14)
    mov %rdx,24(%r14)
    inc %r13
    jmp .Lhf_loop
.Lhf_done:
    mov -48(%rbp),%rax
    mov -56(%rbp),%rdx
    call hbc_hash_value_release
    add $24,%rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    leave
    ret

# hbc_hclear: rdi = hash slot address. Empties the hash: every
# hash-owned key copy is freed, the whole data block is released
# through hbc_hfreeblock and the slot goes back to (0, 0), so the
# hash is reusable and the CaseMatch flag is the default again on
# the next write (hk191/hk193: sensitive after a clear; clearing an
# empty or already-clear hash is a no-op). Frame-based: hbc_free and
# hbc_hfreeblock.
hbc_hclear:
    mov (%rdi), %r8
    test %r8, %r8
    je 861f
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    sub $8, %rsp
    mov %rdi, %rbx
    mov %r8, %r12
    xor %r13d, %r13d
862: cmp 8(%rbx), %r13
    jae 863f
    mov %r13, %rax
    shl $5, %rax
    add %r12, %rax
    mov (%rax), %rdi
    call hbc_freestr
    mov %r13, %rax
    shl $5, %rax
    add %r12, %rax
    mov 24(%rax), %rdx
    mov 16(%rax), %rax
    call hbc_hash_value_release
    inc %r13
    jmp 862b
863: mov %r12, %rdi
    call hbc_hfreeblock
    movq $0, (%rbx)
    movq $0, 8(%rbx)
    add $8, %rsp
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
861: ret

# hbc_substr: borrowed source rdi/rsi, signed start rdx, signed count rcx.
# Byte-oriented Harbour semantics: 1-based, zero starts at first byte;
# negative starts from end and clamps to first, nonpositive count is empty.
# Bounds checked before pointer arithmetic; every result is an owned copy.
hbc_substr:
    test %rcx, %rcx
    jle .Lsubstr_empty
    test %rdx, %rdx
    jg .Lsubstr_positive
    jz .Lsubstr_bound
    add %rsi, %rdx
    jns .Lsubstr_bound
    xor %edx, %edx
    jmp .Lsubstr_bound
.Lsubstr_positive:
    dec %rdx
.Lsubstr_bound:
    cmp %rsi, %rdx
    jae .Lsubstr_empty
    add %rdx, %rdi
    sub %rdx, %rsi
    cmp %rcx, %rsi
    jbe .Lsubstr_copy
    mov %rcx, %rsi
.Lsubstr_copy:
    jmp hbc_strcpy
.Lsubstr_empty:
    xor %esi, %esi
    jmp hbc_strcpy

# hbc_trim: rdi/ rsi bytes/len, edx mode1=left2=right3=both.
# Left whitespace: HT/LF/CR/space only (hk391/392, HB_ISSPACE).
# Right whitespace: space only. Always copy through owned-string path.
hbc_trim:
    test $2, %edx
    jz .Ltrim_left
.Ltrim_right:
    test %rsi, %rsi
    jz .Ltrim_copy
    cmpb $32, -1(%rdi,%rsi)
    jne .Ltrim_left
    dec %rsi
    jmp .Ltrim_right
.Ltrim_left:
    test $1, %edx
    jz .Ltrim_copy
.Ltrim_again:
    test %rsi, %rsi
    jz .Ltrim_copy
    movzbl (%rdi), %eax
    cmp $32, %eax
    je .Ltrim_drop
    cmp $9, %eax
    je .Ltrim_drop
    cmp $10, %eax
    je .Ltrim_drop
    cmp $13, %eax
    jne .Ltrim_copy
.Ltrim_drop:
    inc %rdi
    dec %rsi
    jmp .Ltrim_again
.Ltrim_copy:
    jmp hbc_strcpy

# hbc_aclone_i: rdi = cells, rsi = count -> rax = new cells, rdx = count
hbc_aclone_i:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    sub $8, %rsp
    mov %rdi, %rbx
    mov %rsi, %r12
    mov %r12, %rdi
    shl $4, %rdi
    add $8, %rdi
    jc hbc_oom
    call hbc_aclone_alloc
    mov %r12, (%rax)
    lea 8(%rax), %r13
    mov %r13, %rdi
    mov %rbx, %rsi
    mov %r12, %rcx
    shl $4, %rcx
    rep movsb
    # Flat DArr cells may own marked heap floats. Clone each copy;
    # legacy inline scalars still pass through without allocation.
    xor %ebx, %ebx
.Laclone_float_next:
    cmp %r12, %rbx
    jae .Laclone_float_done
    mov %rbx, %r10
    shl $4, %r10
    mov (%r13,%r10), %rax
    mov 8(%r13,%r10), %rdx
    call hbc_float_clone
    # An owned (tag-4) or borrowed (tag-2) string payload must not be
    # shared between source and clone: copy it, like aclone_s does; the
    # clone's cell owns the fresh copy under tag 4.
    cmp $2, %al
    je .Laclone_str
    cmp $4, %al
    jne .Laclone_cell_done
.Laclone_str:
    mov %rdx, %rdi
    mov -8(%rdx), %rsi
    call hbc_strcpy
    mov %rax, %rdx
    mov $4, %eax
.Laclone_cell_done:
    mov %rbx, %r10
    shl $4, %r10
    mov %rax, (%r13,%r10)
    mov %rdx, 8(%r13,%r10)
    inc %rbx
    jmp .Laclone_float_next
.Laclone_float_done:
    mov %r13, %rax
    mov %r12, %rdx
    add $8, %rsp
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret

# hbc_aclone_s: rdi = cells, rsi = count -> rax = new cells, rdx = count
hbc_aclone_s:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    sub $8, %rsp
    mov %rdi, %rbx
    mov %rsi, %r12
    mov %r12, %rdi
    shl $4, %rdi
    add $8, %rdi
    jc hbc_oom
    call hbc_aclone_alloc
    mov %r12, (%rax)
    lea 8(%rax), %r13
    xor %r14, %r14
1:  cmp %r12, %r14
    jae 4f
    mov %r14, %rax
    shl $4, %rax
    mov (%rbx,%rax), %rdx
    mov 8(%rbx,%rax), %rsi
    cmp $2, %rdx
    je 2f
    cmp $4, %rdx
    je 2f
    mov %rdx, (%r13,%rax)
    mov %rsi, 8(%r13,%rax)
    jmp 3f
2:  mov %rsi, %rdi
    mov -8(%rsi), %rsi
    call hbc_strcpy
    mov %r14, %r10
    shl $4, %r10
    movq $2, (%r13,%r10)
    mov %rax, 8(%r13,%r10)
3:  inc %r14
    jmp 1b
4:  mov %r13, %rax
    mov %r12, %rdx
    add $8, %rsp
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret

# Own MIT: bounded shared default ASort, no callback.
# Validate payload kinds before moving cells.
hbc_asort_flat_shared:
    test %rsi, %rsi
    jz .Lasfsdone
    test %rdx, %rdx
    js .Lasfsdone
    jnz .Lasfsstart
    mov $1, %edx
.Lasfsstart:
    cmp %rsi, %rdx
    jg .Lasfsdone
    xor %r8d, %r8d
.Lasfsloop:
    mov (%rdi,%r8), %r9
    cmp $5, %r9b
    je .Lasfstagok
    cmp $0, %r9
    je .Lasfstagok
    cmp $9, %r9
    je .Lasfstagok
    cmp $1, %r9
    je .Lasfstagok
    cmp $3, %r9
    je .Lasfstagok
    cmp $4, %r9
    je .Lasfstagok
    cmp $11, %r9
    je .Lasfstagok
    cmp $16, %r9
    jne hbc_type_error
.Lasfstagok:
    add $16, %r8
    mov %r8, %r9
    shr $4, %r9
    cmp %rsi, %r9
    jb .Lasfsloop
    # Clamp without adding an unchecked count to the starting offset.
    mov %rsi, %r8
    sub %rdx, %r8
    inc %r8
    test %rcx, %rcx
    jle .Lasfscount
    cmp %r8, %rcx
    jle .Lasfscall
.Lasfscount:
    mov %r8, %rcx
.Lasfscall:
    jmp hbc_asort_shared_cells
.Lasfsdone:
    ret

# hbc_asort_i: rdi = cells, rsi = len, rdx = start(1-based), rcx = count
hbc_asort_i:
    test %rsi, %rsi
    jz 9f
    cmp $1, %rdx
    jge 1f
    mov $1, %rdx
1:  cmp %rsi, %rdx
    jg 9f
    lea -1(%rdx), %r8
    test %rcx, %rcx
    jle 2f
    lea (%r8,%rcx), %r9
    cmp %rsi, %r9
    jle 3f
2:  mov %rsi, %r9
3:  lea 1(%r8), %r10
4:  cmp %r9, %r10
    jge 9f
    mov %r10, %r11
5:  cmp %r8, %r11
    jle 8f
    mov %r11, %rax
    shl $4, %rax
    lea (%rdi,%rax), %rcx
    mov (%rcx), %rdx
    cmp $0, %rdx
    je 6f
    cmp $9, %rdx
    jne hbc_type_error
6:  mov -16(%rcx), %rdx
    cmp $0, %rdx
    je 7f
    cmp $9, %rdx
    jne hbc_type_error
7:  mov 8(%rcx), %rdx
    cmp -8(%rcx), %rdx
    jge 8f
    sub $16, %rsp
    mov -16(%rcx), %rax
    mov -8(%rcx), %rdx
    mov %rax, (%rsp)
    mov %rdx, 8(%rsp)
    mov (%rcx), %rax
    mov 8(%rcx), %rdx
    mov %rax, -16(%rcx)
    mov %rdx, -8(%rcx)
    mov (%rsp), %rax
    mov 8(%rsp), %rdx
    mov %rax, (%rcx)
    mov %rdx, 8(%rcx)
    add $16, %rsp
    dec %r11
    jmp 5b
8:  inc %r10
    jmp 4b
9:  ret

# hbc_asort_s: rdi = cells, rsi = len, rdx = start(1-based), rcx = count
hbc_asort_s:
    test %rsi, %rsi
    jz 29f
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $8, %rsp
    mov %rdi, %rbx
    cmp $1, %rdx
    jge 21f
    mov $1, %rdx
21: cmp %rsi, %rdx
    jg 28f
    lea -1(%rdx), %r12
    test %rcx, %rcx
    jle 22f
    lea (%r12,%rcx), %r13
    cmp %rsi, %r13
    jle 23f
22: mov %rsi, %r13
23: lea 1(%r12), %r14
24: cmp %r13, %r14
    jge 28f
    mov %r14, %r15
25: cmp %r12, %r15
    jle 27f
    mov %r15, %rax
    shl $4, %rax
    lea (%rbx,%rax), %rcx
    mov (%rcx), %r10
    mov 8(%rcx), %r11
    mov -16(%rcx), %rax
    mov -8(%rcx), %rdx
    mov %r10, %rcx
    mov %r11, %r8
    mov $1, %r9d
    call hbc_dynxcmp
    test %rax, %rax
    jle 27f
    mov %r15, %rax
    shl $4, %rax
    lea (%rbx,%rax), %rcx
    sub $16, %rsp
    mov -16(%rcx), %rax
    mov -8(%rcx), %rdx
    mov %rax, (%rsp)
    mov %rdx, 8(%rsp)
    mov (%rcx), %rax
    mov 8(%rcx), %rdx
    mov %rax, -16(%rcx)
    mov %rdx, -8(%rcx)
    mov (%rsp), %rax
    mov 8(%rsp), %rdx
    mov %rax, (%rcx)
    mov %rdx, 8(%rcx)
    add $16, %rsp
    dec %r15
    jmp 25b
27: inc %r14
    jmp 24b
28: add $8, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
29: ret

hbc_asort_shared_cells:
    test %rsi, %rsi
    jz 29f
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $8, %rsp
    mov %rdi, %rbx
    cmp $1, %rdx
    jge 21f
    mov $1, %rdx
21: cmp %rsi, %rdx
    jg 28f
    lea -1(%rdx), %r12
    test %rcx, %rcx
    jle 22f
    lea (%r12,%rcx), %r13
    cmp %rsi, %r13
    jle 23f
22: mov %rsi, %r13
23: lea 1(%r12), %r14
24: cmp %r13, %r14
    jge 28f
    mov %r14, %r15
25: cmp %r12, %r15
    jle 27f
    mov %r15, %rax
    shl $4, %rax
    lea (%rbx,%rax), %rcx
    mov (%rcx), %r10
    mov 8(%rcx), %r11
    mov -16(%rcx), %rax
    mov -8(%rcx), %rdx
    mov %r10, %rcx
    mov %r11, %r8
    mov $1, %r9d
    call hbc_asort_flat_cmp
    test %rax, %rax
    jle 27f
    mov %r15, %rax
    shl $4, %rax
    lea (%rbx,%rax), %rcx
    sub $16, %rsp
    mov -16(%rcx), %rax
    mov -8(%rcx), %rdx
    mov %rax, (%rsp)
    mov %rdx, 8(%rsp)
    mov (%rcx), %rax
    mov 8(%rcx), %rdx
    mov %rax, -16(%rcx)
    mov %rdx, -8(%rcx)
    mov (%rsp), %rax
    mov 8(%rsp), %rdx
    mov %rax, (%rcx)
    mov %rdx, 8(%rcx)
    add $16, %rsp
    dec %r15
    jmp 25b
27: inc %r14
    jmp 24b
28: add $8, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
29: ret

# Full-length binary text order, independent of asymmetric expression '='
# semantics. Integer payloads use signed comparison. Input families were
# checked in the wrapper before the first cell was moved.
# Rank: array1,text3,logical4,date5,number6,NIL7.
hbc_asort_flat_cmp:
    mov $6, %r10d
    mov $6, %r11d
    cmp $4, %rax
    jne .Lasfcrankabool
    mov $3, %r10d
.Lasfcrankabool:
    cmp $3, %rax
    jne .Lasfcrankadate
    mov $4, %r10d
.Lasfcrankadate:
    cmp $11, %rax
    jne .Lasfcrankanil
    mov $5, %r10d
.Lasfcrankanil:
    cmp $1, %rax
    jne .Lasfcrankaarray
    mov $7, %r10d
.Lasfcrankaarray:
    cmp $16, %rax
    jne .Lasfcrankbtext
    mov $1, %r10d
.Lasfcrankbtext:
    cmp $4, %rcx
    jne .Lasfcrankbbool
    mov $3, %r11d
.Lasfcrankbbool:
    cmp $3, %rcx
    jne .Lasfcrankbdate
    mov $4, %r11d
.Lasfcrankbdate:
    cmp $11, %rcx
    jne .Lasfcrankbnil
    mov $5, %r11d
.Lasfcrankbnil:
    cmp $1, %rcx
    jne .Lasfcrankbarray
    mov $7, %r11d
.Lasfcrankbarray:
    cmp $16, %rcx
    jne .Lasfcranked
    mov $1, %r11d
.Lasfcranked:
    cmp %r11, %r10
    jl .Lasfcless
    jg .Lasfcgreater
    cmp $1, %r10d
    je .Lasfcequal
    cmp $7, %r10d
    je .Lasfcequal
    cmp $5, %al
    je .Lasfcnumeric
    cmp $5, %cl
    je .Lasfcnumeric
    cmp $4, %rax
    je .Lasfcstr
    xor %eax, %eax
    cmp %r8, %rdx
    je .Lasfcret
    jl .Lasfcless
    mov $1, %eax
    ret
.Lasfcnumeric:
    mov $1, %r9d
    jmp hbc_dynxcmp
.Lasfcstr:
    mov -8(%rdx), %r10
    mov -8(%r8), %r11
    xor %ecx, %ecx
.Lasfcbyte:
    cmp %r10, %rcx
    jae .Lasfcleftend
    cmp %r11, %rcx
    jae .Lasfcgreater
    movzbl (%rdx,%rcx), %eax
    movzbl (%r8,%rcx), %r9d
    cmp %r9d, %eax
    jb .Lasfcless
    ja .Lasfcgreater
    inc %rcx
    jmp .Lasfcbyte
.Lasfcleftend:
    cmp %r11, %rcx
    jb .Lasfcless
.Lasfcequal:
    xor %eax, %eax
.Lasfcret:
    ret
.Lasfcgreater:
    mov $1, %eax
    ret
.Lasfcless:
    mov $-1, %rax
    ret

# hbc_ascan: rdi = cells pointer, rsi = count, rdx = integer target ->
# rax = the 1-based first position whose cell is an integer (tag 0
# runtime or tag 9 literal-provenance) equal to the target, or 0
# (issue #1 AScan; two-argument form).
hbc_ascan:
    xor %r8, %r8
    test %rsi, %rsi
    jz .Lasc_zero
1:  cmp %rsi, %r8
    jae .Lasc_zero
    lea (%rdi,%r8,8), %r9
    lea (%r9,%r8,8), %r9
    cmpq $0, (%r9)
    je 2f
    cmpq $9, (%r9)
    jne .Lasc_next
2:  cmp %rdx, 8(%r9)
    jne .Lasc_next
    inc %r8
    mov %r8, %rax
    ret
.Lasc_next:
    inc %r8
    jmp 1b
.Lasc_zero:
    xor %eax, %eax
    ret

# hbc_ascan_s: rdi = cells pointer, rsi = count, rdx/rcx = exact string
# target -> rax = the 1-based first position whose cell is a tag-2/4
# string equal byte-exactly to the target, or 0.
hbc_ascan_s:
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    xor %r8, %r8
    test %rsi, %rsi
    jz .LascS_zero
1:  cmp %rsi, %r8
    jae .LascS_zero
    lea (%rdi,%r8,8), %r9
    lea (%r9,%r8,8), %r9
    movq $2, %r10
    cmp (%r9), %r10
    je .LascS_cell
    movq $4, %r10
    cmp (%r9), %r10
    jne .LascS_next
.LascS_cell:
    mov 8(%r9), %rax
    test %rax, %rax
    jz .LascS_next
    mov -8(%rax), %r11
    cmp %rcx, %r11
    jne .LascS_next
    xor %r12, %r12
3:  cmp %rcx, %r12
    jae .LascS_hit
    movzbl (%rax,%r12), %r13d
    movzbl (%rdx,%r12), %r14d
    cmp %r14d, %r13d
    jne .LascS_next
    inc %r12
    jmp 3b
.LascS_hit:
    inc %r8
    mov %r8, %rax
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    ret
.LascS_next:
    inc %r8
    jmp 1b
.LascS_zero:
    xor %eax, %eax
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    ret

# hbc_asc: borrowed rdi/length rsi -> unsigned first byte, empty ->0.
# Byte-codepage only (oracle hk387). Never dereference empty input.
hbc_asc:
    xor %eax, %eax
    test %rsi, %rsi
    jz .Lasc_done
    movzbl (%rdi), %eax
.Lasc_done:
    ret

# hbc_chr: rdi = signed integer -> owned one-byte string rax/rdx.
# Byte-codepage semantics (hk387/hk389): n &255, NUL is still len1.
# Reuse hbc_strcpy/header/free protocol; no new string representation.
hbc_chr:
    push %rbp
    mov %rsp, %rbp
    sub $16, %rsp
    mov %dil, -8(%rbp)
    lea -8(%rbp), %rdi
    mov $1, %esi
    call hbc_strcpy
    leave
    ret

# hbc_upper / hbc_lower: borrowed rdi/length rsi -> OWNED copy with the
# ASCII a-z (A-Z) range case-flipped while copying, 16 bounded bytes at a
# time and a bounded scalar tail. Non-letters pass through; no Unicode.
# Reuses hbc_stralloc ownership/cache/header protocol. The len pair convention:
# rax = bytes, rdx = length (same as hbc_strcpy's (ptr, len) pair).
hbc_upper:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    sub $8, %rsp
    mov %rdi, %r13
    mov %rsi, %r12
    call hbc_stralloc
    mov %rax, %rbx
    mov %r12, %rcx
    mov %r13, %rsi
    mov %rbx, %rdi
    cmp $16, %rcx
    jb .Lcase_upper_tail
    mov $1616928864, %eax
    movd %eax, %xmm0
    pshufd $0, %xmm0, %xmm0
    mov $2071690107, %eax
    movd %eax, %xmm1
    pshufd $0, %xmm1, %xmm1
    mov $538976288, %eax
    movd %eax, %xmm2
    pshufd $0, %xmm2, %xmm2
.Lcase_upper_vector:
    movdqu (%rsi), %xmm3
    movdqa %xmm3, %xmm4
    pcmpgtb %xmm0, %xmm4
    movdqa %xmm1, %xmm5
    pcmpgtb %xmm3, %xmm5
    pand %xmm5, %xmm4
    pand %xmm2, %xmm4
    pxor %xmm4, %xmm3
    movdqu %xmm3, (%rdi)
    add $16, %rsi
    add $16, %rdi
    sub $16, %rcx
    cmp $16, %rcx
    jae .Lcase_upper_vector
.Lcase_upper_tail:
    test %rcx, %rcx
    jz .Lcase_upper_done
.Lcase_upper_scalar:
    movzbl (%rsi), %eax
    cmp $97, %eax
    jb .Lcase_upper_store
    cmp $122, %eax
    ja .Lcase_upper_store
    sub $32, %eax
.Lcase_upper_store:
    mov %al, (%rdi)
    inc %rsi
    inc %rdi
    dec %rcx
    jnz .Lcase_upper_scalar
.Lcase_upper_done:
    mov %rbx, %rax
    mov %r12, %rdx
    add $8, %rsp
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret

hbc_lower:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    sub $8, %rsp
    mov %rdi, %r13
    mov %rsi, %r12
    call hbc_stralloc
    mov %rax, %rbx
    mov %r12, %rcx
    mov %r13, %rsi
    mov %rbx, %rdi
    cmp $16, %rcx
    jb .Lcase_lower_tail
    mov $1077952576, %eax
    movd %eax, %xmm0
    pshufd $0, %xmm0, %xmm0
    mov $1532713819, %eax
    movd %eax, %xmm1
    pshufd $0, %xmm1, %xmm1
    mov $538976288, %eax
    movd %eax, %xmm2
    pshufd $0, %xmm2, %xmm2
.Lcase_lower_vector:
    movdqu (%rsi), %xmm3
    movdqa %xmm3, %xmm4
    pcmpgtb %xmm0, %xmm4
    movdqa %xmm1, %xmm5
    pcmpgtb %xmm3, %xmm5
    pand %xmm5, %xmm4
    pand %xmm2, %xmm4
    pxor %xmm4, %xmm3
    movdqu %xmm3, (%rdi)
    add $16, %rsi
    add $16, %rdi
    sub $16, %rcx
    cmp $16, %rcx
    jae .Lcase_lower_vector
.Lcase_lower_tail:
    test %rcx, %rcx
    jz .Lcase_lower_done
.Lcase_lower_scalar:
    movzbl (%rsi), %eax
    cmp $65, %eax
    jb .Lcase_lower_store
    cmp $90, %eax
    ja .Lcase_lower_store
    add $32, %eax
.Lcase_lower_store:
    mov %al, (%rdi)
    inc %rsi
    inc %rdi
    dec %rcx
    jnz .Lcase_lower_scalar
.Lcase_lower_done:
    mov %rbx, %rax
    mov %r12, %rdx
    add $8, %rsp
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret

# hbc_left: rdi/rsi = borrowed string, rdx = length -> OWNED copy of the
# first rdx bytes (clamped; rdx <= 0 -> empty copy). Tail into hbc_strcpy.
hbc_left:
    test %rdx, %rdx
    jle .Lleft_zero
    cmp %rsi, %rdx
    jbe .Lleft_ok
    mov %rsi, %rdx
.Lleft_ok:
    mov %rdx, %rsi
    jmp hbc_strcpy
.Lleft_zero:
    xor %esi, %esi
    jmp hbc_strcpy

# hbc_right: rdi/rsi = borrowed string, rdx = length -> OWNED copy of the
# last rdx bytes (clamped; rdx <= 0 -> empty copy). Tail into hbc_strcpy.
hbc_right:
    test %rdx, %rdx
    jle .Lright_zero
    cmp %rsi, %rdx
    jbe .Lright_ok
    mov %rsi, %rdx
    jmp hbc_strcpy
.Lright_ok:
    sub %rdx, %rsi
    add %rsi, %rdi
    mov %rdx, %rsi
    jmp hbc_strcpy
.Lright_zero:
    xor %esi, %esi
    jmp hbc_strcpy

# hbc_at: rdi/rsi = borrowed search string, rdx/rcx = borrowed text ->
# rax = 1-based position or 0. Case-sensitive byte comparison; an empty
# search or empty text finds 0 (Harbour returns 0 for an empty search).
hbc_at:
    cmp $1, %rsi
    jne .Lat_original
    movzbl (%rdi), %r8d
    movd %r8d, %xmm0
    punpcklbw %xmm0, %xmm0
    punpcklwd %xmm0, %xmm0
    pshufd $0, %xmm0, %xmm0
    xor %eax, %eax
.Lat_vscan:
    cmp $16, %rcx
    jb .Lat_vtail
    movdqu (%rdx), %xmm1
    pcmpeqb %xmm0, %xmm1
    pmovmskb %xmm1, %r8d
    test %r8d, %r8d
    jnz .Lat_vfound
    add $16, %rdx
    add $16, %rax
    sub $16, %rcx
    jmp .Lat_vscan
.Lat_vfound:
    bsf %r8d, %r8d
    add %r8, %rax
    inc %rax
    ret
.Lat_vtail:
    test %rcx, %rcx
    jz .Lat_vmiss
    mov (%rdi), %r8b
    cmp %r8b, (%rdx)
    je .Lat_vone
    inc %rdx
    inc %rax
    dec %rcx
    jmp .Lat_vtail
.Lat_vone:
    inc %rax
    ret
.Lat_vmiss:
    xor %eax, %eax
    ret
.Lat_original:
    push %rbx
    push %r12
    push %r13
    xor %ebx, %ebx
    test %rsi, %rsi
    jz .Lat_miss
    cmp %rsi, %rcx
    jb .Lat_miss
    mov %rcx, %r13
    sub %rsi, %r13
    inc %r13
    xor %r12, %r12
.Lat_scan:
    cmp %r13, %r12
    jae .Lat_miss
    xor %eax, %eax
.Lat_cmp:
    cmp %rsi, %rax
    jae .Lat_found
    lea (%rdx,%r12), %r9
    mov (%r9,%rax), %r8b
    cmp %r8b, (%rdi,%rax)
    jne .Lat_next
    inc %rax
    jmp .Lat_cmp
.Lat_found:
    mov %r12, %rbx
    inc %rbx
.Lat_done:
    mov %rbx, %rax
    pop %r13
    pop %r12
    pop %rbx
    ret
.Lat_next:
    inc %r12
    jmp .Lat_scan
.Lat_miss:
    xor %eax, %eax
    pop %r13
    pop %r12
    pop %rbx
    ret

# hbc_padl: rdi/rsi = borrowed source, rdx = width, rcx/r8 = borrowed
# fill (rcx == 0: no fill argument, pad spaces; an explicit empty fill
# pads NUL bytes like Harbour 3.2.0) -> OWNED result.
# width <= 0 -> empty copy; len >= width -> the LEFTMOST width bytes (measured against the oracle binary);
# len < width -> (width - len) fill bytes then the source bytes.
hbc_padl:
    test %rdx, %rdx
    jle .Lpl_empty
    cmp %rdx, %rsi
    jge .Lpl_wide
    # pad path: alloc width, fill, copy source at the end
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    sub $8, %rsp
    mov %rdi, %r12
    mov %rsi, %r13
    mov %rdx, %rbx
    mov %rcx, %r14
    test %r14, %r14
    jz .Lpl_spaces
    test %r8, %r8
    jz .Lpl_nul
    movzbl (%r14), %r14d
    jmp .Lpl_alloc
.Lpl_nul:
    xor %r14d, %r14d
    jmp .Lpl_alloc
.Lpl_spaces:
    mov $32, %r14d
.Lpl_alloc:
    mov %rbx, %rsi
    call hbc_stralloc
    mov %rax, %r10
    # fill the pad zone: fill byte repeated (width - len) times
    mov %rbx, %rcx
    sub %r13, %rcx
    mov %r14d, %r9d
    mov %r9d, %eax
    movabs $0x0101010101010101, %r8
    imul %r8, %rax
    mov %r10, %rdi
    call hbc_strfill
    # copy the source after the pad
    lea (%r10,%rbx), %rdi
    sub %r13, %rdi
    mov %r12, %rsi
    mov %r13, %rcx
    rep movsb
    mov %r10, %rax
    mov %rbx, %rdx
    add $8, %rsp
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret
.Lpl_wide:
    mov %rdx, %rsi
    jmp hbc_strcpy
.Lpl_empty:
    xor %esi, %esi
    jmp hbc_strcpy

# hbc_padc: rdi/rsi = borrowed source, rdx = width, rcx/r8 = borrowed
# fill (rcx == 0: no fill argument, pad spaces; an explicit empty fill
# pads NUL bytes, as Harbour reads the terminator) -> OWNED result.
# width <= 0 -> empty; len >= width -> the LEFTMOST width bytes;
# otherwise (width - len) / 2 fill bytes on the left, the rest on the
# right (Harbour 3.2.0 oracle: PadC of ab in 6 is 2+2, abc in 6 is 1+2).
hbc_padc:
    test %rdx, %rdx
    jle .Lpc_empty
    cmp %rdx, %rsi
    jge .Lpc_trunc
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    mov %rdi, %r12
    mov %rsi, %r13
    mov %rdx, %rbx
    mov $32, %r14d
    test %rcx, %rcx
    jz .Lpc_alloc
    xor %r14d, %r14d
    test %r8, %r8
    jz .Lpc_alloc
    movzbl (%rcx), %r14d
.Lpc_alloc:
    mov %rbx, %rsi
    call hbc_stralloc
    mov %rax, %r10
    xor %ecx, %ecx
.Lpc_fill:
    cmp %rbx, %rcx
    jae .Lpc_copy
    mov %r14b, (%r10,%rcx)
    inc %rcx
    jmp .Lpc_fill
.Lpc_copy:
    mov %rbx, %rcx
    sub %r13, %rcx
    shr $1, %rcx
    lea (%r10,%rcx), %rdi
    mov %r12, %rsi
    mov %r13, %rcx
    rep movsb
    mov %r10, %rax
    mov %rbx, %rdx
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret
.Lpc_trunc:
    mov %rdx, %rsi
    jmp hbc_strcpy
.Lpc_empty:
    xor %esi, %esi
    jmp hbc_strcpy

# hbc_rat: rdi/rsi = borrowed search, rdx/rcx = borrowed text ->
# rax = 1-based position of the LAST occurrence or 0. An empty search,
# or a search longer than the text, finds 0 (Harbour oracle).
hbc_rat:
    xor %eax, %eax
    test %rsi, %rsi
    jz .Lrat_ret
    cmp %rsi, %rcx
    jb .Lrat_ret
    mov %rcx, %r8
    sub %rsi, %r8
.Lrat_scan:
    xor %r9d, %r9d
    lea (%rdx,%r8), %r10
.Lrat_cmp:
    cmp %rsi, %r9
    jae .Lrat_found
    mov (%r10,%r9), %r11b
    cmp %r11b, (%rdi,%r9)
    jne .Lrat_next
    inc %r9
    jmp .Lrat_cmp
.Lrat_found:
    lea 1(%r8), %rax
    ret
.Lrat_next:
    test %r8, %r8
    jz .Lrat_ret
    dec %r8
    jmp .Lrat_scan
.Lrat_ret:
    ret

# hbc_stuff: rdi/rsi = borrowed text, rdx = start, rcx = delete count,
# r8/r9 = borrowed insert -> OWNED result. Harbour's unsigned clamps:
# start 0 stays 0; start < 1 or > len becomes len (append); otherwise
# start - 1. Delete 0 stays 0; delete < 1 or > len - start becomes
# len - start (delete the rest).
hbc_stuff:
    test %rdx, %rdx
    jz .Lst_posok
    cmp $1, %rdx
    jl .Lst_posend
    cmp %rsi, %rdx
    jg .Lst_posend
    dec %rdx
    jmp .Lst_posok
.Lst_posend:
    mov %rsi, %rdx
.Lst_posok:
    mov %rsi, %rax
    sub %rdx, %rax
    test %rcx, %rcx
    jz .Lst_delok
    cmp $1, %rcx
    jl .Lst_delend
    cmp %rax, %rcx
    jle .Lst_delok
.Lst_delend:
    mov %rax, %rcx
.Lst_delok:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $24, %rsp
    mov %rdi, %r12
    mov %rsi, %r13
    mov %rdx, %r14
    mov %rcx, %r15
    mov %r8, %rbx
    mov %r9, -48(%rbp)
    mov %r13, %rsi
    sub %r15, %rsi
    add %r9, %rsi
    mov %rsi, -56(%rbp)
    call hbc_stralloc
    mov %rax, %r10
    mov %rax, %rdi
    mov %r12, %rsi
    mov %r14, %rcx
    rep movsb
    mov %rbx, %rsi
    mov -48(%rbp), %rcx
    rep movsb
    lea (%r12,%r14), %rsi
    add %r15, %rsi
    mov %r13, %rcx
    sub %r14, %rcx
    sub %r15, %rcx
    rep movsb
    mov %r10, %rax
    mov -56(%rbp), %rdx
    add $24, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret

# hbc_ischar: rdi/rsi = borrowed text, edx = low byte, ecx = high byte,
# r8d = 1 to fold ASCII case first -> rax = 1 when the FIRST byte is in
# [low, high], else 0 (empty text is 0). IsDigit/IsUpper/IsLower use a
# plain range; IsAlpha folds to lower case and tests a-z. ASCII only:
# Harbour 3.2.0 answers .F. for IsAlpha(Chr(233)) in the default codepage.
hbc_ischar:
    xor %eax, %eax
    test %rsi, %rsi
    jz .Lisc_done
    movzbl (%rdi), %r9d
    test %r8d, %r8d
    jz .Lisc_cmp
    or $32, %r9d
.Lisc_cmp:
    cmp %edx, %r9d
    jb .Lisc_done
    cmp %ecx, %r9d
    ja .Lisc_done
    mov $1, %eax
.Lisc_done:
    ret

# hbc_strzero_fix: rax/rdx = fresh OWNED Str(n[,w]) result -> the same
# pair, rewritten in place: leading spaces (and a minus sign among them)
# become zeros and a negative value gets its sign in byte 0. A field of
# asterisks (overflow) is left untouched (Harbour oracle sz3/sz8).
hbc_strzero_fix:
    test %rdx, %rdx
    jz .Lszf_ret
    cmpb $42, (%rax)
    je .Lszf_ret
    xor %ecx, %ecx
    xor %r8d, %r8d
.Lszf_loop:
    cmp %rdx, %rcx
    jae .Lszf_sign
    movzbl (%rax,%rcx), %r9d
    cmp $32, %r9d
    je .Lszf_zero
    cmp $45, %r9d
    jne .Lszf_sign
    mov $1, %r8d
.Lszf_zero:
    movb $48, (%rax,%rcx)
    inc %rcx
    jmp .Lszf_loop
.Lszf_sign:
    test %r8d, %r8d
    jz .Lszf_ret
    movb $45, (%rax)
.Lszf_ret:
    ret

hbc_val_limit:
    and $-16, %rsp
    sub $32, %rsp
    # @HASH_FATAL_CLOSE@
    movq $0, hbc_pending(%rip)
    lea .Lval_limit_msg(%rip), %rax
    mov $90, %edx
    call hbc_write_bytes
    jmp hbc_panic_exit
.Lval_limit_msg:
    .byte 76,105,109,105,116,58,32,86,97,108,40,41,32,111,102,32,97,32,110,117,109,98,101,114,32,119,105,116,104,32,97,110,32,105,110,116,101,103,101,114,32,112,97,114,116,32,97,98,111,118,101,32,50,94,53,51,32,40,72,97,114,98,111,117,114,32,107,101,101,112,115,32,97,110,32,101,120,97,99,116,32,105,110,116,101,103,101,114,41,10

# hbc_val: clean-room Val(cString) runtime, fitted from the black-box
# oracle spec only (val-oracle-spec; model + evidence in the val package
# README). rdi/rsi = borrowed text -> the f64 pair convention:
# xmm0 = value, rdi = packed metadata (dec | length<<16). No calls.
# Parse: skip leading bytes in {32,9,10,11,12,13} (9/10/13/32 pinned by
# oracle A_0097-A_0100; 11/12 are a C-locale choice, UNVERIFIED), one
# optional sign, digits with at most one '.'; stop at the first other
# byte (no exponent: A_0071 '1e5' -> 1; no hex: A_0121 '0x1F' -> 0).
# Digits accumulate in i64 while acc*10+d fits; past that they continue
# in a double accumulator seeded from the exact i64 (A_0053/A_0054); the
# total divides ONCE by the correctly-rounded double 10^ndec (A_0069
# pins the table over iterated multiplication). Harbour keeps an exact
# integer ITEM for integral i64-fitting text (A_0049/A_0051/A_0052);
# this helper returns a float like the rest of this compiler's numerics,
# so those rows are recorded deviations of the chosen model.
# Metadata: a '.' ANYWHERE in the text sets dec = strlen-dot-1 (trailing
# junk counts: A_0118 '1.5abc' -> 4) and length = dot (strlen when the
# dot ends the text: A_0019 '5.' -> 2); the length grows to the integer
# digits plus sign the value needs (A_0016 '.5' -> 1, A_0017 '-.5' -> 2;
# a rounding carry that adds an integer digit is UNVERIFIED). Without a
# dot: length = strlen (10 for the empty string, A_0095; more than 19
# digit bytes -> 20 when v >= 1e10 or v <= -1e9, else 10: C_0319-C_0321).
# A value > 9999999999 or < -999999999 bumps the length to 20
# (A_0042/A_0045/A_0057-A_0061).
hbc_val:
    push %rbx
    mov %rdi, %r8            # cursor
    lea (%rdi,%rsi), %r9     # end
    xor %ebx, %ebx           # acc
    xor %ecx, %ecx           # ndec
    xor %edx, %edx           # flags: 1 seen dot, 2 double mode, 4 neg
    xor %r10d, %r10d         # digit bytes consumed
    pxor %xmm1, %xmm1        # dacc
    movsd .Lval_ten(%rip), %xmm2
.Lvalc_ws:
    cmp %r9, %r8
    jae .Lvalc_value
    movzbl (%r8), %eax
    cmp $32, %eax
    je .Lvalc_wsinc
    cmp $9, %eax
    jb .Lvalc_sign
    cmp $13, %eax
    ja .Lvalc_sign
.Lvalc_wsinc:
    inc %r8
    jmp .Lvalc_ws
.Lvalc_sign:
    cmp $43, %eax
    je .Lvalc_signinc
    cmp $45, %eax
    jne .Lvalc_scan
    or $4, %dl
.Lvalc_signinc:
    inc %r8
.Lvalc_scan:
    cmp %r9, %r8
    jae .Lvalc_value
    movzbl (%r8), %eax
    sub $48, %eax
    cmp $9, %eax
    ja .Lvalc_notdigit
    test $2, %dl
    jnz .Lvalc_dbldigit
    movabs $922337203685477579, %r11
    cmp %r11, %rbx
    jg .Lvalc_switch
    imul $10, %rbx, %rbx
    add %rax, %rbx
    jmp .Lvalc_digdone
.Lvalc_switch:
    or $2, %dl
    cvtsi2sd %rbx, %xmm1
.Lvalc_dbldigit:
    mulsd %xmm2, %xmm1
    cvtsi2sd %rax, %xmm3
    addsd %xmm3, %xmm1
.Lvalc_digdone:
    inc %r10
    test $1, %dl
    jz .Lvalc_nodec
    inc %rcx
.Lvalc_nodec:
    inc %r8
    jmp .Lvalc_scan
.Lvalc_notdigit:
    cmp $-2, %eax
    jne .Lvalc_value
    test $1, %dl
    jnz .Lvalc_value
    or $1, %dl
    inc %r8
    jmp .Lvalc_scan
.Lvalc_value:
    test $1, %dl
    jnz .Lvalc_vchk
    test $2, %dl
    jnz .Lvalc_vdbl
    movabs $9007199254740992, %r11
    cmp %r11, %rbx
    jg hbc_val_limit
    jmp .Lvalc_vchk
.Lvalc_vdbl:
    cmp $19, %r10
    jbe hbc_val_limit
.Lvalc_vchk:
    test $2, %dl
    jnz .Lvalc_dblval
    cvtsi2sd %rbx, %xmm0
    jmp .Lvalc_scale
.Lvalc_dblval:
    movaps %xmm1, %xmm0
.Lvalc_scale:
    test %rcx, %rcx
    jz .Lvalc_neg
    lea .Lval_pow10(%rip), %rax
.Lvalc_divloop:
    cmp $308, %rcx
    jbe .Lvalc_div1
    divsd 2464(%rax), %xmm0
    sub $308, %rcx
    jmp .Lvalc_divloop
.Lvalc_div1:
    divsd (%rax,%rcx,8), %xmm0
.Lvalc_neg:
    test $4, %dl
    jz .Lvalc_meta
    xorpd .Lround_signmask(%rip), %xmm0
.Lvalc_meta:
    xor %r8d, %r8d
.Lvalc_finddot:
    cmp %rsi, %r8
    jae .Lvalc_nodot
    cmpb $46, (%rdi,%r8)
    je .Lvalc_dot
    inc %r8
    jmp .Lvalc_finddot
.Lvalc_dot:
    mov %rsi, %rcx
    sub %r8, %rcx
    dec %rcx
    test %rcx, %rcx
    jz .Lvalc_lenstrlen
    mov %r8, %rax
    jmp .Lvalc_growth
.Lvalc_lenstrlen:
    mov %rsi, %rax
    jmp .Lvalc_growth
.Lvalc_nodot:
    xor %ecx, %ecx
    test %rsi, %rsi
    jnz .Lvalc_nonempty
    mov $10, %eax
    jmp .Lvalc_bump
.Lvalc_nonempty:
    cmp $19, %r10
    jbe .Lvalc_lenstrlen2
    movsd .Lval_e10(%rip), %xmm3
    ucomisd %xmm3, %xmm0
    jae .Lvalc_l20
    movsd .Lval_mn9(%rip), %xmm3
    ucomisd %xmm0, %xmm3
    ja .Lvalc_l20
    mov $10, %eax
    jmp .Lvalc_bump
.Lvalc_l20:
    mov $20, %eax
    jmp .Lvalc_bump
.Lvalc_lenstrlen2:
    mov %rsi, %rax
    jmp .Lvalc_bump
.Lvalc_growth:
    movaps %xmm0, %xmm3
    pxor %xmm4, %xmm4
    ucomisd %xmm4, %xmm3
    jae .Lvalc_absok
    xorpd .Lround_signmask(%rip), %xmm3
.Lvalc_absok:
    lea .Lval_pow10(%rip), %r11
    mov $1, %r9d
.Lvalc_kloop:
    cmp $22, %r9d
    jae .Lvalc_kdone
    ucomisd (%r11,%r9,8), %xmm3
    jb .Lvalc_kdone
    inc %r9d
    jmp .Lvalc_kloop
.Lvalc_kdone:
    pxor %xmm4, %xmm4
    ucomisd %xmm4, %xmm0
    jae .Lvalc_nosign
    inc %r9d
.Lvalc_nosign:
    cmp %r9, %rax
    jae .Lvalc_bump
    mov %r9, %rax
.Lvalc_bump:
    movsd .Lval_bmax(%rip), %xmm3
    ucomisd %xmm3, %xmm0
    ja .Lvalc_do20
    movsd .Lval_bmin(%rip), %xmm3
    ucomisd %xmm0, %xmm3
    ja .Lvalc_do20
    jmp .Lvalc_pack
.Lvalc_do20:
    cmp $20, %rax
    jae .Lvalc_pack
    mov $20, %eax
.Lvalc_pack:
    cmp $65535, %rcx
    jbe .Lvalc_pkdec
    mov $65535, %ecx
.Lvalc_pkdec:
    cmp $65535, %rax
    jbe .Lvalc_pklen
    mov $65535, %eax
.Lvalc_pklen:
    mov %rax, %rdi
    shl $16, %rdi
    or %rcx, %rdi
    pop %rbx
    ret
# hbc_strcpy: rdi = source bytes, rsi = length. Returns rax = pointer to
# the bytes of a NEW owned allocation with a 16-byte header: capacity at
# -16(%rax), length at -8(%rax) (fresh copies have cap == len; only
# hbc_strgrow leaves spare capacity). Freed with hbc_freestr.
# Used when a tag-2 array element is read out of its array: the reader
# owns an independent copy, so freeing or moving the array afterwards
# cannot dangle it.
# hbc_stralloc: rsi=length -> rax=data pointer, rdx=length.
# Bytes are uninitialized until the owning caller fills every byte.
# Same bounded cache, headers and logical registry as hbc_strcpy.
hbc_stralloc:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    mov %rsi, %r12
    # Sixteen small slots retain eight-bucket/two-way associativity.
    # Two exact-capacity large slots share the SAME1048832-byte allocation
    # budget, headers included. Cache metadata is private to each thread.
    # Unlink before reuse: every live allocation still has one owner.
    cmp $65536, %rsi
    ja .Lstr_cache_large
    mov %rsi, %rcx
    and $7, %ecx
    shl $4, %rcx
    lea hbc_str_cache(%rip), %r10
    add %rcx, %r10
    mov (%r10), %rax
    test %rax, %rax
    jz .Lstr_cache_second
    cmp %rsi, (%rax)
    jne .Lstr_cache_second
    movq $0, (%r10)
    jmp .Lstr_cache_take
.Lstr_cache_second:
    mov 8(%r10), %rax
    test %rax, %rax
    jz .Lstr_cache_miss
    cmp %rsi, (%rax)
    jne .Lstr_cache_miss
    movq $0, 8(%r10)
.Lstr_cache_take:
    lea hbc_str_cache(%rip), %r11
    add $16, %rsi
    sub %rsi, -64(%r11)
@REG_CACHE_ALLOC@    incq hbc_mem_allocs(%rip)
    jmp .Lstr_cache_got
.Lstr_cache_large:
    cmp $1048576, %rsi
    ja .Lstr_cache_miss
    lea hbc_str_cache(%rip), %r10
    mov -56(%r10), %rax
    test %rax, %rax
    jz .Lstr_cache_large_second
    cmp %rsi, (%rax)
    jne .Lstr_cache_large_second
    movq $0, -56(%r10)
    jmp .Lstr_cache_take
.Lstr_cache_large_second:
    mov -48(%r10), %rax
    test %rax, %rax
    jz .Lstr_cache_miss
    cmp %rsi, (%rax)
    jne .Lstr_cache_miss
    movq $0, -48(%r10)
    jmp .Lstr_cache_take
.Lstr_cache_miss:
    lea 16(%rsi), %rdi
    call hbc_alloc
.Lstr_cache_got:
    mov %rax, %rbx
    mov %r12, (%rbx)
    mov %r12, 8(%rbx)
    lea 16(%rbx), %rax
    mov %r12, %rdx
    pop %r12
    pop %rbx
    pop %rbp
    ret

hbc_strcpy:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    sub $8, %rsp
    mov %rdi, %r13
    mov %rsi, %r12
    call hbc_stralloc
    mov %rax, %rbx
    cmp $128, %r12
    jb .Lstr_copy_small
    mov %r13, %rsi
    mov %rbx, %rdi
    mov %r12, %rcx
    rep movsb
    jmp 71f
.Lstr_copy_small:
    xor %ecx, %ecx
70: cmp %r12, %rcx
    jae 71f
    movzbl (%r13,%rcx), %r9d
    mov %r9b, (%rbx,%rcx)
    inc %rcx
    jmp 70b
71: mov %rbx, %rax
    mov %r12, %rdx
    add $8, %rsp
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret

# hbc_strcat: rdi=p1, rsi=len1, rdx=p2, rcx=len2 -> rax/rdx fresh owned
# string (length at -8(%rax), like hbc_strcpy). Copies both operands;
# neither is consumed. Results of 16+ bytes use cache-backed hbc_stralloc
# (every result byte is filled below before exposure; capacity == length, so
# hbc_freestr is unchanged); shorter results keep the direct hbc_alloc shape.
hbc_strcat:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    mov %rdi, %r12
    mov %rsi, %r13
    mov %rdx, %r14
    mov %rcx, %rbx
    lea (%r13,%rbx), %rsi
    cmp $16, %rsi
    jb 76f
    call hbc_stralloc
    mov %rax, %r10
    jmp 77f
76: lea 16(%r13,%rbx), %rdi
    call hbc_alloc
    mov %r13, %r10
    add %rbx, %r10
    mov %r10, (%rax)
    mov %r10, 8(%rax)
    lea 16(%rax), %r10
77: mov %r10, %rdi
    # Counted byte copies; operands may alias each other, but fresh output
    # does not alias either. Like other counted copies, ABI direction is clear.
    mov %r12, %rsi
    mov %r13, %rcx
    rep movsb
    mov %r14, %rsi
    mov %rbx, %rcx
    rep movsb
    mov %r13, %rdx
    add %rbx, %rdx
    mov %r10, %rax
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret

# hbc_strgrow: rdi = owned string data pointer (non-null), rsi = bytes to
# append, rdx = append length. Appends IN PLACE when the capacity header
# allows; otherwise reallocates with doubling (amortized O(1),
# measured by the peak-RSS gate). Returns rax = data pointer (possibly a
# new one), rdx = new length. On reallocation the OLD mapping is released
# here; the caller stores rax/rdx and frees nothing itself. Codegen picks
# this path only when the appended bytes cannot alias the destination
# buffer (expr_mentions guard at the `s := s + rhs` site).
hbc_strgrow:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $24, %rsp
    mov %rdi, %rbx
    mov %rsi, %r13
    mov %rdx, %r14
    mov -8(%rbx), %r12
    lea (%r12,%r14), %rax
    mov %rax, (%rsp)
    cmp -16(%rbx), %rax
    ja 80f
    cmp $32, %r14
    jb 72f
    lea (%rbx,%r12), %rdi
    mov %r13, %rsi
    mov %r14, %rcx
    rep movsb
    jmp 73f
72: lea (%rbx,%r12), %r11
    xor %ecx, %ecx
74: cmp %r14, %rcx
    jae 73f
    movzbl (%r13,%rcx), %r9d
    mov %r9b, (%r11,%rcx)
    inc %rcx
    jmp 74b
73: mov (%rsp), %rdx
    mov %rdx, -8(%rbx)
    mov %rbx, %rax
    jmp 90f
80: mov -16(%rbx), %rdi
    add %rdi, %rdi
    cmp %rax, %rdi
    jae 81f
    mov %rax, %rdi
81: mov %rdi, 8(%rsp)
    lea 16(%rdi), %rdi
    call hbc_alloc
    mov %rax, %r15
    mov 8(%rsp), %rcx
    mov %rcx, (%r15)
    mov (%rsp), %rcx
    mov %rcx, 8(%r15)
    lea 16(%r15), %rdi
    mov %rbx, %rsi
    mov %r12, %rcx
    rep movsb
    lea 16(%r15,%r12), %rdi
    mov %r13, %rsi
    mov %r14, %rcx
    rep movsb
    mov %rbx, %rdi
    call hbc_freestr
    lea 16(%r15), %rax
    mov (%rsp), %rdx
90: add $24, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret

# hbc_sfree: rdi = array data pointer (non-null), rsi = live element
# count. Frees each tag-2 string payload, then the block. Uses the
# LIVE count, never capacity, like hbc_hfree; a non-2 tag is skipped,
# so a NIL casilla would be harmless.
hbc_sfree:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    sub $8, %rsp
    mov %rdi, %rbx
    mov %rsi, %r12
    xor %r13d, %r13d
60: cmp %r12, %r13
    jae 61f
    mov %r13, %rax
    shl $4, %rax
    @HBC_TAG_KIND@cmpq $2, (%rbx,%rax)@HBC_TAG_END@
    jne 62f
    mov 8(%rbx,%rax), %rdi
    call hbc_freestr
62: inc %r13
    jmp 60b
61: mov %rbx, %rdi
    mov $16, %esi
    call hbc_free
    add $8, %rsp
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret
# hbc_itoa_buf: rdi = signed i64, rsi = dest scratch (>= 25 bytes).
# Writes the decimal representation (optional '-' + digits) at dest.
# Returns rdx = byte length. Clobbers rax, rcx, r8-r11 only.
# i64 MIN works: neg keeps 2^63 as unsigned and div handles it.
hbc_itoa_buf:
    mov %rdi, %rax
    xor %r9d, %r9d
    test %rax, %rax
    jns 1f
    mov $1, %r9d
    neg %rax
1:  lea 24(%rsi), %r11
    mov %r11, %r10
    mov $10, %r8
2:  xor %edx, %edx
    div %r8
    add $48, %dl
    dec %r10
    mov %dl, (%r10)
    test %rax, %rax
    jnz 2b
    test %r9d, %r9d
    jz 3f
    dec %r10
    movb $45, (%r10)
3:  mov %r11, %rdx
    sub %r10, %rdx
    xor %ecx, %ecx
4:  cmp %rdx, %rcx
    jae 5f
    movzbl (%r10,%rcx), %eax
    mov %al, (%rsi,%rcx)
    inc %rcx
    jmp 4b
5:  ret

# hbc_str_int_plain: rdi = i64 -> rax/rdx owned string of plain decimal
# digits (hb_ntos; oracle str-probes s4: LTrim(Str(n)) shape).
hbc_str_int_plain:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    lea -32(%rbp), %rsi
    call hbc_itoa_buf
    lea -32(%rbp), %rdi
    mov %rdx, %rsi
    call hbc_strcpy
    leave
    ret

# hbc_str_int_field: rdi = i64 value, rsi = explicit width (<=0 means no
# explicit width) -> rax/rdx owned string, Harbour Str(n[,w]) integer
# semantics (oracles str-probes s1-s5):
#   explicit w>0: out is w bytes; digits right-aligned, space-padded;
#     when digits(+sign) exceed w the field is w asterisks.
#   no/invalid width (w<=0): non-negative -> max(10, digits+1);
#     negative -> 10 when digits+sign fit in 10, else 20.
# Decimals are out of scope (checker rejects non-integer arguments).
hbc_str_int_field:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    sub $40, %rsp
    mov %rdi, %r12
    mov %rsi, %r13
    lea -56(%rbp), %rsi
    call hbc_itoa_buf
    mov %rdx, %rbx
    cmp $-2, %r13
    jne .Lsif_notarith
    mov $10, %eax
    mov $9999999999, %rcx
    cmp %rcx, %r12
    jg .Lsif_arith20
    cmp $-999999999, %r12
    jge .Lsif_have
.Lsif_arith20:
    mov $20, %eax
    jmp .Lsif_have
.Lsif_notarith:
    test %r13, %r13
    jg .Lsif_explicit
    test %r12, %r12
    js .Lsif_negdef
    lea 1(%rbx), %rax
    cmp $10, %rax
    jge .Lsif_have
    mov $10, %eax
    jmp .Lsif_have
.Lsif_negdef:
    mov $10, %eax
    cmp $10, %rbx
    jle .Lsif_have
    mov $20, %eax
.Lsif_have:
    jmp .Lsif_havew
.Lsif_explicit:
    mov %r13, %rax
.Lsif_havew:
    mov %rax, -32(%rbp)
    test %r13, %r13
    jle .Lsif_norm
    cmp %r13, %rbx
    jle .Lsif_norm
    lea 16(%r13), %rdi
    call hbc_alloc
    mov %r13, (%rax)
    mov %r13, 8(%rax)
    lea 16(%rax), %rcx
    xor %r8d, %r8d
.Lsif_ast:
    cmp %r13, %r8
    jae .Lsif_astd
    movb $42, (%rcx,%r8)
    inc %r8
    jmp .Lsif_ast
.Lsif_astd:
    mov %rcx, %rax
    mov %r13, %rdx
    jmp .Lsif_done
.Lsif_norm:
    mov -32(%rbp), %rdi
    add $16, %rdi
    call hbc_alloc
    mov -32(%rbp), %r13
    mov %r13, (%rax)
    mov %r13, 8(%rax)
    lea 16(%rax), %rcx
    mov %r13, %r9
    sub %rbx, %r9
    xor %r8d, %r8d
.Lsif_sp:
    cmp %r9, %r8
    jae .Lsif_cp
    movb $32, (%rcx,%r8)
    inc %r8
    jmp .Lsif_sp
.Lsif_cp:
    lea (%rcx,%r9), %rdi
    xor %r8d, %r8d
.Lsif_cp1:
    cmp %rbx, %r8
    jae .Lsif_cpd
    movzbl -56(%rbp,%r8), %eax
    mov %al, (%rdi,%r8)
    inc %r8
    jmp .Lsif_cp1
.Lsif_cpd:
    mov %rcx, %rax
    mov %r13, %rdx
.Lsif_done:
    add $40, %rsp
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret

# Internal byte search: rdi/rsi text, rdx/rcx seek; rax=offset or -1.
# Caller admits nonempty seek. No ownership/callbacks; preserves r10/r11.
hbc_strfind:
    cmp %rcx, %rsi
    jb 5f
    cmp $2, %rcx
    je 7f
    sub %rcx, %rsi
    xor %eax, %eax
1:  cmp %rsi, %rax
    ja 5f
    # Bounded last-byte prefilter rejects long common-prefix misses early.
    # It is not a linear-general-search guarantee; r10/r11 stay preserved.
    movzbl -1(%rdx,%rcx), %r8d
    lea (%rax,%rcx), %r9
    cmp %r8b, -1(%rdi,%r9)
    jne 4f
    movzbl (%rdi,%rax), %r8d
    cmpb (%rdx), %r8b
    jne 4f
    mov $1, %r8d
2:  cmp %rcx, %r8
    jae 6f
    lea (%rdi,%rax), %r9
    movzbl (%r9,%r8), %r9d
    cmpb (%rdx,%r8), %r9b
    jne 4f
    inc %r8
    jmp 2b
4:  inc %rax
    jmp 1b
5:  mov $-1, %rax
6:  ret
7:  sub $2, %rsi
    movzbl (%rdx), %r8d
    movzbl 1(%rdx), %r9d
    xor %eax, %eax
8:  cmp %rsi, %rax
    ja 5b
    cmp %r8b, (%rdi,%rax)
    jne 9f
    cmp %r9b, 1(%rdi,%rax)
    je 6b
9:  inc %rax
    jmp 8b

# rdi/rsi text, rdx/rcx seek, r8/r9 replacement. Fresh owned result.
# Two passes count then fill nonoverlapping matches. No match copies text.
hbc_strtran:
    test %rcx, %rcx
    jz hbc_strcpy
    cmp %rcx, %rsi
    jb hbc_strcpy
    cmp $1, %rcx
    je hbc_strtran_one
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $72, %rsp
    mov %rdi, %r12
    mov %rsi, %r13
    mov %rdx, %r14
    mov %rcx, %r15
    mov %r8, %rbx
    mov %r9, (%rsp)
    movq $0, 8(%rsp)
    movq $0, 16(%rsp)
1:  mov 8(%rsp), %rax
    lea (%r12,%rax), %rdi
    mov %r13, %rsi
    sub %rax, %rsi
    mov %r14, %rdx
    mov %r15, %rcx
    call hbc_strfind
    test %rax, %rax
    js 2f
    add %r15, %rax
    add %rax, 8(%rsp)
    incq 16(%rsp)
    jmp 1b
2:  cmpq $0, 16(%rsp)
    je 8f
    mov (%rsp), %rax
    sub %r15, %rax
    imul 16(%rsp), %rax
    jo hbc_oom
    add %r13, %rax
    jo hbc_oom
    test %rax, %rax
    js hbc_oom
    mov %rax, 24(%rsp)
    mov %rax, %rsi
    call hbc_stralloc
    mov %rax, 32(%rsp)
    mov %rax, 40(%rsp)
    movq $0, 8(%rsp)
3:  mov 8(%rsp), %rax
    lea (%r12,%rax), %rdi
    mov %r13, %rsi
    sub %rax, %rsi
    mov %r14, %rdx
    mov %r15, %rcx
    call hbc_strfind
    test %rax, %rax
    js 7f
    mov %rax, 48(%rsp)
    mov %rax, %rcx
    mov 8(%rsp), %rax
    lea (%r12,%rax), %rsi
    mov 40(%rsp), %rdi
    test %rcx, %rcx
    jz 41f
    rep movsb
41: mov %rbx, %rsi
    mov (%rsp), %rcx
    cmp $3, %rcx
    je 46f
    cmp $2, %rcx
    je 47f
    cmp $1, %rcx
    je 48f
    cmp $128, %rcx
    jae 44f
42: test %rcx, %rcx
    jz 45f
    movzbl (%rsi), %eax
    mov %al, (%rdi)
    inc %rsi
    inc %rdi
    dec %rcx
    jmp 42b
44: rep movsb
    jmp 45f
46: movzbl 2(%rsi), %eax
    mov %al, 2(%rdi)
    movzbl (%rsi), %eax
    mov %al, (%rdi)
    movzbl 1(%rsi), %eax
    mov %al, 1(%rdi)
    add $3, %rdi
    jmp 45f
47: movzbl (%rsi), %eax
    mov %al, (%rdi)
    movzbl 1(%rsi), %eax
    mov %al, 1(%rdi)
    add $2, %rdi
    jmp 45f
48: movzbl (%rsi), %eax
    mov %al, (%rdi)
    inc %rdi
45: mov %rdi, 40(%rsp)
    mov 48(%rsp), %rax
    add %r15, %rax
    add %rax, 8(%rsp)
    jmp 3b
7:  mov 8(%rsp), %rax
    mov %r13, %rcx
    sub %rax, %rcx
    lea (%r12,%rax), %rsi
    mov 40(%rsp), %rdi
    rep movsb
    mov 32(%rsp), %rax
    mov 24(%rsp), %rdx
    jmp 9f
8:  mov %r12, %rdi
    mov %r13, %rsi
    call hbc_strcpy
9:  add $72, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret

# Extended typed I64 occurrence range. Same six string registers, signed
# start/count in r10/r11. Zero overrides empty seek/negative start. Negative
# start has no reachable occurrence; any negative count is unlimited.
# Preserve the original all-occurrences kernels for default-equivalent input.
hbc_strtran_limit:
    test %r10, %r10
    jz .Lstrtran_limit_empty
    test %r11, %r11
    jz .Lstrtran_limit_empty
    test %r10, %r10
    js hbc_strcpy
    cmp $1, %r10
    jne 1f
    test %r11, %r11
    js hbc_strtran
1:  test %rcx, %rcx
    jz hbc_strcpy
    cmp %rcx, %rsi
    jb hbc_strcpy
    cmp $1, %rcx
    jne 11f
    test %r11, %r11
    js hbc_strtran_limit_one
    cmp $16, %r11
    ja hbc_strtran_limit_one
11: push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $104, %rsp
    mov %rdi, %r12
    mov %rsi, %r13
    mov %rdx, %r14
    mov %rcx, %r15
    mov %r8, %rbx
    mov %r9, (%rsp)
    dec %r10
    mov %r10, 8(%rsp)
    mov %r11, 16(%rsp)
    movq $0, 24(%rsp)
# Find the input byte at which the selected occurrence interval begins.
2:  cmpq $0, 8(%rsp)
    je 3f
    mov 24(%rsp), %rax
    lea (%r12,%rax), %rdi
    mov %r13, %rsi
    sub %rax, %rsi
    mov %r14, %rdx
    mov %r15, %rcx
    call hbc_strfind
    test %rax, %rax
    js 8f
    add %r15, %rax
    add %rax, 24(%rsp)
    decq 8(%rsp)
    jmp 2b
3:  mov 24(%rsp), %rax
    mov %rax, 32(%rsp)
    movq $0, 40(%rsp)
# Count selected nonoverlapping matches only; negatives never decremented.
4:  mov 32(%rsp), %rax
    lea (%r12,%rax), %rdi
    mov %r13, %rsi
    sub %rax, %rsi
    mov %r14, %rdx
    mov %r15, %rcx
    call hbc_strfind
    test %rax, %rax
    js 5f
    add %r15, %rax
    add %rax, 32(%rsp)
    incq 40(%rsp)
    cmpq $0, 16(%rsp)
    jl 4b
    decq 16(%rsp)
    jnz 4b
5:  cmpq $0, 40(%rsp)
    je 8f
    mov (%rsp), %rax
    sub %r15, %rax
    imul 40(%rsp), %rax
    jo hbc_oom
    add %r13, %rax
    jo hbc_oom
    test %rax, %rax
    js hbc_oom
    mov %rax, 48(%rsp)
    mov %rax, %rsi
    call hbc_stralloc
    mov %rax, 56(%rsp)
    mov %rax, %rdi
# Prefix includes all skipped matches unchanged.
    mov %r12, %rsi
    mov 24(%rsp), %rcx
    rep movsb
    mov %rdi, 64(%rsp)
6:  mov 24(%rsp), %rax
    lea (%r12,%rax), %rdi
    mov %r13, %rsi
    sub %rax, %rsi
    mov %r14, %rdx
    mov %r15, %rcx
    call hbc_strfind
    mov %rax, 72(%rsp)
    mov %rax, %rcx
    mov 24(%rsp), %rax
    lea (%r12,%rax), %rsi
    mov 64(%rsp), %rdi
    test %rcx, %rcx
    jz 61f
    rep movsb
61: mov %rbx, %rsi
    mov (%rsp), %rcx
    cmp $1, %rcx
    je 62f
    cmp $2, %rcx
    je 64f
    cmp $3, %rcx
    je 65f
    test %rcx, %rcx
    jz 63f
    rep movsb
    jmp 63f
62: movzbl (%rsi), %eax
    mov %al, (%rdi)
    inc %rdi
    jmp 63f
64: movzbl (%rsi), %eax
    mov %al, (%rdi)
    movzbl 1(%rsi), %eax
    mov %al, 1(%rdi)
    add $2, %rdi
    jmp 63f
65: movzbl (%rsi), %eax
    mov %al, (%rdi)
    movzbl 1(%rsi), %eax
    mov %al, 1(%rdi)
    movzbl 2(%rsi), %eax
    mov %al, 2(%rdi)
    add $3, %rdi
63: mov %rdi, 64(%rsp)
    mov 72(%rsp), %rax
    add %r15, %rax
    add %rax, 24(%rsp)
    decq 40(%rsp)
    jnz 6b
    mov 24(%rsp), %rax
    lea (%r12,%rax), %rsi
    mov %r13, %rcx
    sub %rax, %rcx
    mov 64(%rsp), %rdi
    rep movsb
    mov 56(%rsp), %rax
    mov 48(%rsp), %rdx
    jmp 9f
8:  mov %r12, %rdi
    mov %r13, %rsi
    call hbc_strcpy
9:  add $104, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret
.Lstrtran_limit_empty:
    xor %esi, %esi
    jmp hbc_stralloc

# One-byte occurrence interval: bounded linear count/fill, no search call
# per match. r10/r11 retain their original start/count entry semantics.
hbc_strtran_limit_one:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $72, %rsp
    mov %rdi, %r12
    mov %rsi, %r13
    movzbl (%rdx), %r14d
    mov %r8, %rbx
    mov %r9, %r15
    dec %r10
    mov %r10, (%rsp)
    mov %r11, 8(%rsp)
    movq $0, 48(%rsp)
    xor %r8d, %r8d
    xor %r9d, %r9d
    xor %r10d, %r10d
    jmp .Lslo_skip_fast
1:  cmp %r13, %r8
    jae 3f
    movzbl (%r12,%r8), %eax
    inc %r8
    cmp %r14b, %al
    jne 1b
    cmp (%rsp), %r9
    jae 2f
    inc %r9
    mov %r8, 48(%rsp)
    jmp .Lslo_skip_fast
.Lslo_skip_fast:
    cmp (%rsp), %r9
    jae 1b
    lea 4(%r8), %rax
    cmp %r13, %rax
    ja 1b
    cmp %r14b, (%r12,%r8)
    je 1b
    cmp %r14b, 1(%r12,%r8)
    je 1b
    cmp %r14b, 2(%r12,%r8)
    je 1b
    cmp %r14b, 3(%r12,%r8)
    je 1b
    add $4, %r8
    jmp .Lslo_skip_fast
2:  inc %r10
    cmpq $0, 8(%rsp)
    jl 1b
    cmp 8(%rsp), %r10
    jb 1b
3:  test %r10, %r10
    jz 8f
    mov %r10, 16(%rsp)
    mov %r15, %rax
    dec %rax
    imul %r10, %rax
    jo hbc_oom
    add %r13, %rax
    jo hbc_oom
    test %rax, %rax
    js hbc_oom
    mov %rax, %rsi
    call hbc_stralloc
    mov %rax, 24(%rsp)
    mov %rdx, 32(%rsp)
    mov %rax, %rdi
    cmpq $0, 8(%rsp)
    jl .Lstrtran_one_all
    xor %r8d, %r8d
    mov (%rsp), %r9
    mov 16(%rsp), %r10
4:  cmp %r13, %r8
    jae 7f
    movzbl (%r12,%r8), %eax
    inc %r8
    cmp %r14b, %al
    jne 6f
    test %r9, %r9
    jz 41f
    dec %r9
    jmp 6f
41: test %r10, %r10
    jz 6f
    dec %r10
    test %r15, %r15
    jz 4b
    cmp $1, %r15
    je 42f
    cmp $2, %r15
    je 43f
    mov %rbx, %rsi
    mov %r15, %rcx
    rep movsb
    jmp 4b
42: movzbl (%rbx), %eax
    mov %al, (%rdi)
    inc %rdi
    jmp 4b
43: movzbl (%rbx), %eax
    mov %al, (%rdi)
    movzbl 1(%rbx), %eax
    mov %al, 1(%rdi)
    add $2, %rdi
    jmp 4b
6:  mov %al, (%rdi)
    inc %rdi
    jmp 4b
# Unlimited suffix after skipped occurrences: copy the skipped prefix in bulk,
# then use tight 0/1/2-byte replacement loops with no per-byte range counter.
.Lstrtran_one_all:
    mov 48(%rsp), %rcx
    mov %r12, %rsi
    rep movsb
    mov 48(%rsp), %r8
    cmp $1, %r15
    je .Lslo_one
    test %r15, %r15
    jz .Lslo_delete
    cmp $2, %r15
    je .Lslo_two
.Lslo_general:
    cmp %r13, %r8
    jae 7f
    movzbl (%r12,%r8), %eax
    inc %r8
    cmp %r14b, %al
    je .Lslo_repl
    mov %al, (%rdi)
    inc %rdi
    jmp .Lslo_general
.Lslo_repl:
    mov %rbx, %rsi
    mov %r15, %rcx
    rep movsb
    jmp .Lslo_general
.Lslo_one:
    movzbl (%rbx), %r9d
.Lslo_one_loop:
    cmp %r13, %r8
    jae 7f
    movzbl (%r12,%r8), %eax
    cmp %r14b, %al
    cmove %r9d, %eax
    mov %al, (%rdi)
    inc %rdi
    inc %r8
    jmp .Lslo_one_loop
.Lslo_delete:
    cmp %r13, %r8
    jae 7f
    movzbl (%r12,%r8), %eax
    inc %r8
    cmp %r14b, %al
    je .Lslo_delete
    mov %al, (%rdi)
    inc %rdi
    jmp .Lslo_delete
.Lslo_two:
    movzbl (%rbx), %r9d
    movzbl 1(%rbx), %r10d
.Lslo_two_loop:
    cmp %r13, %r8
    jae 7f
    movzbl (%r12,%r8), %eax
    inc %r8
    cmp %r14b, %al
    jne .Lslo_two_copy
    mov %r9b, (%rdi)
    mov %r10b, 1(%rdi)
    add $2, %rdi
    jmp .Lslo_two_loop
.Lslo_two_copy:
    mov %al, (%rdi)
    inc %rdi
    jmp .Lslo_two_loop
7:  mov 24(%rsp), %rax
    mov 32(%rsp), %rdx
    jmp 9f
8:  mov %r12, %rdi
    mov %r13, %rsi
    call hbc_strcpy
9:  add $72, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret

# Single-byte pattern: tight count and fill loops, no per-match calls.
hbc_strtran_one:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $40, %rsp
    mov %rdi, %r12
    mov %rsi, %r13
    movzbl (%rdx), %r14d
    mov %r8, %rbx
    mov %r9, %r15
    cmp $1, %r15
    je 3f
    xor %ecx, %ecx
    xor %eax, %eax
1:  cmp %r13, %rcx
    jae 2f
    cmp %r14b, (%r12,%rcx)
    jne 7f
    inc %rax
7:  inc %rcx
    jmp 1b
2:  mov %r15, %rcx
    dec %rcx
    imul %rcx, %rax
    jo hbc_oom
    add %r13, %rax
    jo hbc_oom
    test %rax, %rax
    js hbc_oom
    mov %rax, %rsi
    jmp 4f
3:  mov %r13, %rsi
4:  call hbc_stralloc
    mov %rax, (%rsp)
    mov %rdx, 8(%rsp)
    mov %rax, %rdi
    xor %r8d, %r8d
    test %rdx, %rdx
    jz 8f
    cmp $1, %r15
    je 9f
    test %r15, %r15
    jz 12f
    cmp $2, %r15
    je 14f
5:  cmp %r13, %r8
    jae 8f
    movzbl (%r12,%r8), %eax
    inc %r8
    cmp %r14b, %al
    je 6f
    mov %al, (%rdi)
    inc %rdi
    jmp 5b
6:  mov %rbx, %rsi
    mov %r15, %rcx
    rep movsb
    jmp 5b
9:  movzbl (%rbx), %r9d
10: cmp %r13, %r8
    jae 8f
    movzbl (%r12,%r8), %eax
    cmp %r14b, %al
    cmove %r9d, %eax
    mov %al, (%rdi,%r8)
    inc %r8
    jmp 10b
12: cmp %r13, %r8
    jae 8f
    movzbl (%r12,%r8), %eax
    inc %r8
    cmp %r14b, %al
    je 12b
    mov %al, (%rdi)
    inc %rdi
    jmp 12b
14: movzbl (%rbx), %r9d
    movzbl 1(%rbx), %r10d
15: cmp %r13, %r8
    jae 8f
    movzbl (%r12,%r8), %eax
    inc %r8
    cmp %r14b, %al
    jne 16f
    mov %r9b, (%rdi)
    mov %r10b, 1(%rdi)
    add $2, %rdi
    jmp 15b
16: mov %al, (%rdi)
    inc %rdi
    jmp 15b
8:  mov (%rsp), %rax
    mov 8(%rsp), %rdx
    add $40, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret

# Pure conversion gate: xmm0 -> signed I64 rax, truncation toward zero.
# Validate bits BEFORE CVTT: positive values must be <2^63; negative may
# equal -2^63. This rejects all NaNs/infinities without FP compare traps.
# No allocation, no metadata/ABI widening, no int-as-double substitution.
hbc_space_count_f64:
    movq %xmm0, %rax
    mov %rax, %rcx
    shr $63, %rcx
    movabs $0x7fffffffffffffff, %rdx
    and %rdx, %rax
    movabs $0x43e0000000000000, %rdx
    test %rcx, %rcx
    jnz .Lspace_f64_negative
    cmp %rdx, %rax
    jae hbc_space_range_error
    jmp .Lspace_f64_convert
.Lspace_f64_negative:
    cmp %rdx, %rax
    ja hbc_space_range_error
.Lspace_f64_convert:
    cvttsd2si %xmm0, %rax
    ret

# hbc_space: rdi=signed count -> owned space bytes in rax/rdx.
# Nonpositive counts return an independently owned empty string.
hbc_space:
    test %rdi, %rdi
    jg 1f
    xor %esi, %esi
    jmp hbc_stralloc
1:  push %rbp
    mov %rsp, %rbp
    push %rbx
    sub $8, %rsp
    mov %rdi, %rsi
    call hbc_stralloc
    mov %rax, %rbx
    mov %rax, %rdi
    mov %rdx, %rcx
    movabs $0x2020202020202020, %rax
    call hbc_strfill
    mov -8(%rbx), %rdx
    mov %rbx, %rax
    add $8, %rsp
    pop %rbx
    pop %rbp
    ret

# hbc_padr: rdi/rsi = source bytes/len, rdx = width -> rax/rdx owned.
# Harbour PadR (oracle str-probes s3): width<=0 -> empty string;
# len>width -> truncated to width; len<width -> space-padded on the
# right to width; len==width -> plain copy.
hbc_padr:
    test %rdx, %rdx
    jg 1f
    xor %esi, %esi
    jmp hbc_strcpy
1:  cmp %rdx, %rsi
    jl 2f
    mov %rdx, %rsi
    jmp hbc_strcpy
2:  push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    sub $8, %rsp
    mov %rdi, %r12
    mov %rsi, %r13
    mov %rdx, %rbx
    mov %rdx, %rsi
    call hbc_stralloc
    mov %rax, %r10
    mov %rax, %rdi
    mov %r12, %rsi
    mov %r13, %rcx
    rep movsb
    mov %rbx, %rcx
    sub %r13, %rcx
    movabs $0x2020202020202020, %rax
    call hbc_strfill
    mov %r10, %rax
    mov %rbx, %rdx
    add $8, %rsp
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret

# Leaf fill: rdi=destination, rcx=byte count, rax=repeated-byte word.
# Preserves r10 and all callee-saved registers; touches every byte once.
hbc_strfill:
    cmp $64, %rcx
    jb 2f
    cmp $2048, %rcx
    jb 1f
    # Large fills use the byte in AL; small fills retain the store loop.
    # Preserve r10 (the caller's retained result pointer).
    rep stosb
    ret
1:  cmp $64, %rcx
    jb 2f
    mov %rax, 0(%rdi)
    mov %rax, 8(%rdi)
    mov %rax, 16(%rdi)
    mov %rax, 24(%rdi)
    mov %rax, 32(%rdi)
    mov %rax, 40(%rdi)
    mov %rax, 48(%rdi)
    mov %rax, 56(%rdi)
    add $64, %rdi
    sub $64, %rcx
    jmp 1b
2:  cmp $8, %rcx
    jb 3f
    mov %rax, (%rdi)
    add $8, %rdi
    sub $8, %rcx
    jmp 2b
3:  test %rcx, %rcx
    jz 4f
    mov %al, (%rdi)
    inc %rdi
    dec %rcx
    jmp 3b
4:  ret

# hbc_replicate: rdi/rsi = source bytes/len, rdx = count -> rax/rdx owned.
# Harbour Replicate (oracle repl-probes r1): count<=0 or empty source ->
# empty string; otherwise the source bytes repeated count times
# (len*count total, copy-doubling after the first copy).
hbc_replicate:
    test %rdx, %rdx
    jle .Lrep_empty
    test %rsi, %rsi
    jnz 1f
.Lrep_empty:
    xor %esi, %esi
    jmp hbc_strcpy
1:  cmp $1, %rdx
    je hbc_strcpy
    mov %rsi, %rax
    imul %rdx, %rax
    jo hbc_oom
    test %rax, %rax
    js hbc_oom
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    sub $8, %rsp
    mov %rdi, %r12
    mov %rsi, %r13
    mov %rax, %rbx
    mov %rax, %rsi
    call hbc_stralloc
    mov %rax, %r10
    mov %rax, %rdi
    cmp $1, %r13
    jne 2f
    movzbl (%r12), %eax
    movabs $0x0101010101010101, %r11
    imul %r11, %rax
    mov %rbx, %rcx
    call hbc_strfill
    jmp 6f
2:  mov %r12, %rsi
    mov %r13, %rcx
    rep movsb
    mov %r13, %r8
4:  cmp %rbx, %r8
    jae 6f
    mov %r8, %rcx
    mov %rbx, %r9
    sub %r8, %r9
    cmp %r9, %rcx
    jbe 5f
    mov %r9, %rcx
5:  lea (%r10,%r8), %rdi
    mov %r10, %rsi
    mov %rcx, %r9
    rep movsb
    add %r9, %r8
    jmp 4b
6:  mov %r10, %rax
    mov %rbx, %rdx
    add $8, %rsp
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret

# hbc_hclear_keepcase: ordinary Linux logical CaseMatch contract. The
# slot and mode survive freeing all live entries and their owned strings.
hbc_strminus:
    # rdi=p1, rsi=len1, rdx=p2, rcx=len2 -> rax/rdx fresh owned string
    # (length at -8(%rax), like hbc_strcat). Harbour's string `-`:
    # concatenates moving the trailing spaces of the LEFT operand to the
    # end; the result length is len1+len2. Copies both operands; neither
    # is consumed. Same allocation shape as hbc_strcat (16+ bytes through
    # cache-backed hbc_stralloc, shorter through hbc_alloc). The comment
    # sits AFTER the label on purpose: the runtime extractor emits each
    # used helper up to the next label, so any text before this label
    # would leak into the previous helper's emitted region. The two
    # comment lines above the label reproduce exactly what the
    # concatenated runtime text carried there before (the head of the
    # following helper const), so unused-unit assembly stays
    # byte-identical.
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    mov %rdi, %r12
    mov %rsi, %r13
    mov %rdx, %r14
    mov %rcx, %rbx
    # %r15 = core length of p1 (without its trailing spaces)
    mov %r13, %r15
78: test %r15, %r15
    jz 79f
    cmpb $0x20, -1(%r12,%r15)
    jne 79f
    dec %r15
    jmp 78b
79: lea (%r13,%rbx), %rsi
    cmp $16, %rsi
    jb 76f
    call hbc_stralloc
    mov %rax, %r10
    jmp 77f
76: lea 16(%r13,%rbx), %rdi
    call hbc_alloc
    mov %r13, %r10
    add %rbx, %r10
    mov %r10, (%rax)
    mov %r10, 8(%rax)
    lea 16(%rax), %r10
77: mov %r10, %rdi
    # Counted byte copies; operands may alias each other, but fresh output
    # does not alias either. Like other counted copies, ABI direction is clear.
    mov %r12, %rsi
    mov %r15, %rcx
    rep movsb
    mov %r14, %rsi
    mov %rbx, %rcx
    rep movsb
    # the left operand's trailing spaces land at the end
    mov %r13, %rcx
    sub %r15, %rcx
    mov $0x20, %al
    rep stosb
    mov %r13, %rdx
    add %rbx, %rdx
    mov %r10, %rax
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret

";

// S12c amendment 2 (C2): named runtime backstop for the DEFAULT object
// enumerator's write-back - a container Dyn (tag 8/13/16) must never
// reach a DATA cell. Emitted only for programs with classes so class-free
// programs keep byte-identical asm; the use-site guard is in
// cg_expr_inner's object write-back arm.
pub(crate) const FEDATAWB_HELPER_LINUX: &str = r"
# hbc_fedatawb_error: container Dyn into a DEFAULT-enumerator DATA member
# (structural backstop; every construction path is screened earlier).
hbc_fedatawb_error:
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_fedatawb
    lea .Lfedatawbmsg(%rip), %rsi
    mov $46, %edx
    mov $1, %eax
    mov $1, %edi
    syscall
    mov $60, %eax
    mov $1, %edi
    syscall
.Lseqt_fedatawb:
    lea .LseqD_fedatawb(%rip), %rsi
    jmp hbc_seq_throw_error
";

pub(crate) const FEDATAWB_HELPER_WINDOWS: &str = r"
# hbc_fedatawb_error: container Dyn into a DEFAULT-enumerator DATA member
# (structural backstop; see the Linux helper).
hbc_fedatawb_error:
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_fedatawb
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    sub $48, %rsp
    lea .Lfedatawbmsg(%rip), %rax
    mov $46, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess
.Lseqt_fedatawb:
    lea .LseqD_fedatawb(%rip), %rsi
    jmp hbc_seq_throw_error
";

pub(crate) const SARR_HELPERS: &str = r"
.data
hbc_sarr_registry: .quad 0
.text
# hbc_sarr_build: rdi = descriptor -> rax = new registered object.
# Descriptor: .quad ncells, then ncells pairs {tag, payload}; tag-4 cells
# point at a {length, bytes} pair; tag-16 cells point at a child
# descriptor. Recursive over child descriptors.
hbc_sarr_build:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $8, %rsp
    mov %rdi, %rbx
    mov (%rbx), %r12
    add $8, %rbx
    mov $48, %edi
    call hbc_alloc
    movq $40, (%rax)
    add $8, %rax
    mov %rax, %r13
    movq $0, 32(%r13)
    mov %r12, (%r13)
    mov %r12, 8(%r13)
    mov hbc_sarr_registry(%rip), %r10
    mov %r10, 16(%r13)
    mov %r13, hbc_sarr_registry(%rip)
    test %r12, %r12
    jne 10f
    movq $0, 24(%r13)
    jmp 40f
10: mov %r12, %rdi
    shl $4, %rdi
    add $8, %rdi
    call hbc_alloc
    mov %r12, (%rax)
    add $8, %rax
    mov %rax, 24(%r13)
    xor %r14, %r14
20: cmp %r12, %r14
    jae 40f
    mov 24(%r13), %r15
    mov %r14, %rcx
    shl $4, %rcx
    add %rcx, %r15
    mov (%rbx), %rax
    mov 8(%rbx), %rdx
    cmp $106, %rax
    je 24f
    cmp $105, %rax
    je 23f
    cmp $4, %rax
    je 21f
    cmp $16, %rax
    je 22f
    mov %rax, (%r15)
    mov %rdx, 8(%r15)
    jmp 25f
21: mov (%rdx), %rsi
    mov 8(%rdx), %rdi
    call hbc_strcpy
    movq $4, (%r15)
    mov %rax, 8(%r15)
    jmp 25f
22: mov %rdx, %rdi
    call hbc_sarr_build
    movq $16, (%r15)
    mov %rax, 8(%r15)
    jmp 25f
23: mov (%rdx), %rdi
    mov 8(%rdx), %rsi
    call hbc_float_new
    mov %rax, (%r15)
    mov %rdx, 8(%r15)
    jmp 25f
24: mov (%rdx), %rsi
    mov 8(%rdx), %rdi
    call hbc_stod
    movq $11, (%r15)
    mov %rax, 8(%r15)
25: add $16, %rbx
    inc %r14
    jmp 20b
40: mov %r13, %rax
    add $8, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    leave
    ret

# hbc_sarr_cells_release: rdi = cells, rdx = count; frees tag-4 payloads.
hbc_sarr_cells_release:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    sub $8, %rsp
    mov %rdi, %rbx
    mov %rdx, %r12
70: test %r12, %r12
    jle 80f
    mov (%rbx), %rax
    mov 8(%rbx), %rdx
    call hbc_float_release
    cmpq $4, (%rbx)
    jne 75f
    mov 8(%rbx), %rdi
    test %rdi, %rdi
    jz 75f
    call hbc_freestr
75: add $16, %rbx
    dec %r12
    jmp 70b
80: add $8, %rsp
    pop %r12
    pop %rbx
    leave
    ret

# hbc_sarr_sweep: free every registered object (strings first, then cells
# buffers, then objects). Cycles need no mark phase: the registry holds
# every object exactly once and only strings are owned per object.
hbc_sarr_sweep:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    sub $8, %rsp
    mov hbc_sarr_registry(%rip), %rbx
    movq $0, hbc_sarr_registry(%rip)
50: test %rbx, %rbx
    jz 60f
    mov 16(%rbx), %r12
    mov 24(%rbx), %rax
    test %rax, %rax
    jz 55f
    mov %rax, %rdi
    mov (%rbx), %rdx
    call hbc_sarr_cells_release
    mov 24(%rbx), %rdi
    mov $16, %esi
    call hbc_free
55: mov %rbx, %rdi
    mov $1, %esi
    call hbc_free
    mov %r12, %rbx
    jmp 50b
60: add $8, %rsp
    pop %r12
    pop %rbx
    leave
    ret

# hbc_sarr_aadd: rdi = object, rax = value tag, rdx = value payload.
# Grows the cells buffer by one (a fresh buffer copies the live cells -
# the OBJECT identity never moves, so aliases and cycles stay valid),
# then appends the pair. Cells are 16 bytes {tag, payload}; the buffer
# header at data-8 is the element count for hbc_free.
hbc_sarr_aadd:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    sub $8, %rsp
    mov %rdi, %rbx
    mov %rax, %r12
    mov %rdx, %r13
    mov (%rbx), %r14
    cmp 8(%rbx), %r14
    jb 10f
    mov 8(%rbx), %rdi
    mov $0x0800000000000000, %rcx
    cmp %rcx, %rdi
    jae hbc_oom
    add %rdi, %rdi
    mov $8, %eax
    cmp %rax, %rdi
    jae 5f
    mov %rax, %rdi
5:  sub $16, %rsp
    mov %rdi, (%rsp)
    shl $4, %rdi
    add $8, %rdi
    call hbc_alloc
    mov (%rsp), %rcx
    mov %rcx, (%rax)
    add $8, %rax
    mov 24(%rbx), %rsi
    mov %r14, %rcx
    shl $4, %rcx
    mov %rax, %rdi
    mov %rax, 8(%rsp)
    rep movsb
    mov 24(%rbx), %rdi
    test %rdi, %rdi
    jz 8f
    mov $16, %esi
    call hbc_free
8:  mov 8(%rsp), %rax
    mov %rax, 24(%rbx)
    mov (%rsp), %rcx
    mov %rcx, 8(%rbx)
    add $16, %rsp
10: mov 24(%rbx), %rax
    mov %r14, %rcx
    shl $4, %rcx
    add %rcx, %rax
    mov %r12, (%rax)
    mov %r13, 8(%rax)
    incq (%rbx)
    add $8, %rsp
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    leave
    ret

# hbc_sarr_asize: rdi = object, rax = new size. A negative size empties
# (same clamp as the Dyn-held resize, oracle m3). Shrink releases each
# dropped cell's payload (float, then owned string; a tag-16 child
# belongs to the registry, never freed) and clears the pair to NIL so a
# later grow reads NIL, never a stale pointer (oracle p23). Grow fills
# the fresh cells with NIL {1, 0}; a realloc copies the live cells and
# keeps the object identity.
hbc_sarr_asize:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    sub $8, %rsp
    mov %rdi, %rbx
    xor %ecx, %ecx
    test %rax, %rax
    cmovs %rcx, %rax
    mov %rax, %r12
    mov $0x0800000000000000, %rcx
    cmp %rcx, %r12
    jae hbc_oom
    mov (%rbx), %r13
    cmp %r13, %r12
    jae 20f
    mov 24(%rbx), %r13
    mov %r12, %rax
    shl $4, %rax
    add %rax, %r13
    mov (%rbx), %rax
    shl $4, %rax
    add 24(%rbx), %rax
    mov %rax, (%rsp)
30: cmp (%rsp), %r13
    jae 40f
    mov (%r13), %rax
    mov 8(%r13), %rdx
    call hbc_float_release
    cmpq $4, (%r13)
    jne 35f
    mov 8(%r13), %rdi
    test %rdi, %rdi
    jz 35f
    call hbc_freestr
35: movq $1, (%r13)
    movq $0, 8(%r13)
    add $16, %r13
    jmp 30b
40: mov %r12, (%rbx)
    jmp 90f
20: cmp 8(%rbx), %r12
    jbe 50f
    mov 8(%rbx), %rdi
    add %rdi, %rdi
    cmp %r12, %rdi
    jae 45f
    mov %r12, %rdi
45: sub $16, %rsp
    mov %rdi, (%rsp)
    shl $4, %rdi
    add $8, %rdi
    call hbc_alloc
    mov (%rsp), %rcx
    mov %rcx, (%rax)
    add $8, %rax
    mov 24(%rbx), %rsi
    mov %r13, %rcx
    shl $4, %rcx
    mov %rax, %rdi
    mov %rax, 8(%rsp)
    rep movsb
    mov 24(%rbx), %rdi
    test %rdi, %rdi
    jz 48f
    mov $16, %esi
    call hbc_free
48: mov 8(%rsp), %rax
    mov %rax, 24(%rbx)
    mov (%rsp), %rcx
    mov %rcx, 8(%rbx)
    add $16, %rsp
50: mov 24(%rbx), %rax
    mov %r13, %rcx
    shl $4, %rcx
    add %rcx, %rax
55: cmp %r12, %r13
    jae 60f
    movq $1, (%rax)
    movq $0, 8(%rax)
    add $16, %rax
    inc %r13
    jmp 55b
60: mov %r12, (%rbx)
90: add $8, %rsp
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    leave
    ret
";

pub(crate) const SEQ_MACRO_MARK: &str = r"    test %rax, %rax
    jz .Lseqpm
    mov 48(%rax), %rdi
    test %rdi, %rdi
    jz .Lseqpm
    push %r11
    call hrmacro_frame_mark
    pop %r11
    mov %rax, 72(%r11)
.Lseqpm:
";

pub(crate) const SEQ_MACRO_UNWIND: &str = r"    mov 72(%r11), %rsi
    test %rsi, %rsi
    jz .Lsequm
    mov 48(%rax), %rdi
    test %rdi, %rdi
    jz .Lsequm
    push %r11
    call hrmacro_unwind_to
    pop %r11
.Lsequm:
";

// hbc_print_f64: %xmm0 = value, %rdi = written-decimal count. Standalone-
// validated against oracles hk278-hk284 (see design/f64/): sign by bit
// (-0.0 prints "0.0"), normalize to mantissa [1,10) tracking exponent e,
// N = round(m * 1e15) half-up (16 significant digits, carry N=1e16 -> e++),
// integer digits = e+1 (or "0" for e<0), fraction = (-e-1) leading zeros +
// remaining digits of N, zero-padded to the decimal count; field width
// 11 + decimals, growing when the integer part is longer; no newline.
// Uses only xmm0-xmm2 and volatile registers plus saved r12-r15; the only
// call is hbc_print_str (same internal contract on both targets). The
// "16 significant digits" rule is OBSERVED in the probes, not proven
// universal; the half-up tie at digit 16 has no direct oracle yet.
pub(crate) const STR_F64_HELPER: &str = r#"
    .text
# hbc_str_f64: xmm0 = value, rdi = packed item metadata (len << 16 | dec),
# rsi = width, rdx = dec, ecx = flags (1: width given, 2: dec given) ->
# OWNED Str() text. Harbour Str() sizing (oracle-pinned):
#   W, D = item len, dec; a width W' resets D = 0 and W = W' (or 10
#   when W' < 1); a dec D' <= 0 gives D = 0, otherwise D = D' and, when a
#   width was given, W -= D + 1. Size S = W + 1 + D when D > 0, else W.
# The digits come from hbc_fmt_f64 (the print_f64 image and its half-up
# rounding); a result longer than S becomes S asterisks.
hbc_str_f64:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    sub $16, %rsp
    mov %rdi, %r8
    shr $16, %r8
    movzwl %di, %r9d
    test $1, %ecx
    jz .Lsf_nowidth
    mov %rsi, %r8
    cmp $1, %r8
    jge .Lsf_width
    mov $10, %r8d
.Lsf_width:
    xor %r9d, %r9d
.Lsf_nowidth:
    test $2, %ecx
    jz .Lsf_size
    mov %rdx, %r9
    cmp $0, %r9
    jg .Lsf_decpos
    xor %r9d, %r9d
    jmp .Lsf_size
.Lsf_decpos:
    test $1, %ecx
    jz .Lsf_size
    # A given width of 1 leaves no room for a decimal point: the oracle
    # prints the rounded integer digit (Str(1.5,1,1) = "2"), STR1 grid.
    cmp $1, %rsi
    jne .Lsf_decsub
    xor %r9d, %r9d
    jmp .Lsf_size
.Lsf_decsub:
    sub %r9, %r8
    dec %r8
.Lsf_size:
    mov %r8, %rbx
    test %r9, %r9
    jz .Lsf_sized
    lea 1(%r8,%r9), %rbx
.Lsf_sized:
    mov %r8, %rax
    test %rax, %rax
    jns .Lsf_len
    xor %eax, %eax
.Lsf_len:
    shl $16, %rax
    or %r9, %rax
    mov %rax, %rdi
    test $2, %ecx
    jz .Lsf_call
    # explicit dec: t = |v| + 0.5/10^D as DOUBLE ops (the perturbation
    # decides boundary cases: 9.995 + 0.005 is exactly 10.0 in double,
    # oracle M_1226 Str(9.995,10,2) = "10.00"), sign restored after;
    # bit 32 asks fmt to truncate at D (oracle M_1235).
    movq %xmm0, %r10
    movabs $-9223372036854775808, %rax
    and %rax, %r10
    movq %xmm0, %r11
    movabs $9223372036854775807, %rax
    and %rax, %r11
    movq %r11, %xmm0
    mov %r9, %rax
    cmp $22, %rax
    jbe .Lsf_p10
    mov $22, %eax
.Lsf_p10:
    lea .Lstr_pow10(%rip), %r11
    movsd (%r11,%rax,8), %xmm1
    movsd .Lstr_half(%rip), %xmm2
    divsd %xmm1, %xmm2
    mov %r9, %rax
    sub $22, %rax
    jle .Lsf_hadd
    movsd .Lstr_ten(%rip), %xmm1
.Lsf_hdiv:
    divsd %xmm1, %xmm2
    dec %rax
    jne .Lsf_hdiv
.Lsf_hadd:
    # Integral |v|: the half-add only perturbs the exact image (oracle
    # E_0320 Str(5000,30,12) keeps "5000.000000000000"), so skip it.
    # |v| >= 2^52 is always integral; below, compare against its
    # truncation. r11 is scratch here (the sign lives in r10).
    movq %xmm0, %rax
    movabs $4890909195324358656, %r11
    cmp %r11, %rax
    jae .Lsf_nohalf
    cvttsd2si %xmm0, %rax
    cvtsi2sd %rax, %xmm3
    ucomisd %xmm3, %xmm0
    jp .Lsf_dohalf
    je .Lsf_nohalf
.Lsf_dohalf:
    addsd %xmm2, %xmm0
.Lsf_nohalf:
    movq %xmm0, %rax
    or %r10, %rax
    movq %rax, %xmm0
    movabs $4294967296, %r10
    or %r10, %rdi
.Lsf_call:
    call hbc_fmt_f64
    # A value that rounds to zero prints without its sign (Harbour
    # Str(-0.4, 5) is "    0"): no digit 1-9 -> the '-' becomes a space.
    xor %ecx, %ecx
    xor %r10d, %r10d
.Lsf_nz:
    cmp %rdx, %rcx
    jae .Lsf_nzend
    movzbl (%rax,%rcx), %r8d
    cmp $45, %r8d
    jne .Lsf_nzdigit
    lea 1(%rcx), %r10
    jmp .Lsf_nznext
.Lsf_nzdigit:
    cmp $49, %r8d
    jb .Lsf_nznext
    cmp $57, %r8d
    jbe .Lsf_fit
.Lsf_nznext:
    inc %rcx
    jmp .Lsf_nz
.Lsf_nzend:
    test %r10, %r10
    jz .Lsf_fit
    movb $32, -1(%rax,%r10)
.Lsf_fit:
    cmp %rbx, %rdx
    jle .Lsf_done
    # Longer than S: only leading spaces may be dropped; anything else
    # is an overflow and becomes S asterisks.
    mov %rdx, %rcx
    sub %rbx, %rcx
    xor %r8d, %r8d
.Lsf_lead:
    cmp %rcx, %r8
    jae .Lsf_trim
    cmpb $32, (%rax,%r8)
    jne .Lsf_over
    inc %r8
    jmp .Lsf_lead
.Lsf_trim:
    mov %rax, %r12
    lea (%rax,%rcx), %rdi
    mov %rbx, %rsi
    call hbc_strcpy
    mov %rax, -24(%rbp)
    mov %r12, %rdi
    call hbc_freestr
    mov -24(%rbp), %rax
    mov %rbx, %rdx
    jmp .Lsf_done
.Lsf_over:
    mov %rax, %rdi
    call hbc_freestr
    mov %rbx, %rsi
    call hbc_stralloc
    xor %ecx, %ecx
.Lsf_star:
    cmp %rbx, %rcx
    jae .Lsf_starred
    movb $42, (%rax,%rcx)
    inc %rcx
    jmp .Lsf_star
.Lsf_starred:
    mov %rbx, %rdx
.Lsf_done:
    add $16, %rsp
    pop %r12
    pop %rbx
    pop %rbp
    ret
    .balign 8
.Lstr_pow10:
    .quad 4607182418800017408, 4621819117588971520, 4636737291354636288, 4652007308841189376, 4666723172467343360, 4681608360884174848, 4696837146684686336, 4711630319722168320, 4726483295884279808, 4741671816366391296, 4756540486875873280, 4771362005757984768, 4786511204640096256, 4801453603149578240, 4816244402031689728, 4831355200913801216, 4846369599423283200, 4861130398305394688, 4876203697187506176, 4891288408196988160, 4906019910204099648, 4921056587992461136, 4936209963552724370
.Lstr_half:
    .quad 4602678819172646912
.Lstr_ten:
    .quad 4621819117588971520
"#;

pub(crate) const F64_HELPER: &str = r#"
# hbc_print_f64: %xmm0 = value, %rdi = dec_count. Frontier: nonzero |x| >= 1e-17 and the (int,dec) measured zone of hbc.rs (oracles hk278-hk288).
# Integral F64 values are exact integers within the checked i64 range.
# Avoid decimal normalization losing low digits near 2^53. This helper
# is used only by the mixed numeric LOCAL output boundary.
hbc_print_num_f64:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rdi, -8(%rbp)
    movsd %xmm0, -16(%rbp)
    cvttsd2si %xmm0, %rax
    mov $0x8000000000000000, %rcx
    cmp %rcx, %rax
    je .Lnum_fallback
    cvtsi2sd %rax, %xmm1
    ucomisd %xmm1, %xmm0
    jp .Lnum_fallback
    jne .Lnum_fallback
    # Exact integer printing only below 2^53: there it equals Harbour's
    # 16-digit image, while the decimal normalisation of hbc_print_f64
    # loses the last digit. Above 2^53 Harbour rounds to 16 digits, which
    # is hbc_print_f64's image.
    mov %rax, %rcx
    sar $63, %rcx
    mov %rax, %r11
    xor %rcx, %r11
    sub %rcx, %r11
    movabs $9007199254740992, %rcx
    cmp %rcx, %r11
    jae .Lnum_fallback
    mov $10, %ecx
    mov $9999999999, %r11
    cmp %r11, %rax
    jg .Lnum_wide
    cmp $-999999999, %rax
    jge .Lnum_width
.Lnum_wide:
    mov $20, %ecx
.Lnum_width:
    mov %rdi, %r11
    shr $16, %r11
    cmp %rcx, %r11
    jne .Lnum_fallback
    call hbc_print_i64c
    movzwl -8(%rbp), %edx
    test %edx, %edx
    jz .Lnum_print_done
    inc %edx
    lea .Lnum_decimal_zeros(%rip), %rax
    call hbc_print_str
.Lnum_print_done:
    leave
    ret
.Lnum_fallback:
    mov -8(%rbp), %rdi
    movsd -16(%rbp), %xmm0
    leave
    jmp hbc_print_f64
.pushsection .rodata
.Lnum_decimal_zeros:
    .ascii "."
    .rept 435
    .byte 48
    .endr
.popsection
hbc_print_f64:
    push %rbp
    mov %rsp, %rbp
    push %r12
    push %r13
    push %r14
    push %r15
    sub $512, %rsp
    mov %rdi, -40(%rbp)          # packed metadata: (length << 16) | dec
    # Str explicit-dec mode (clean-room Round increment): hbc_str_f64
    # sets bit 32 of the packed metadata when a dec argument was given;
    # the round step below then TRUNCATES at the dec boundary instead of
    # rounding half-up (oracle M_1235: Str(9.995,20,15) prints
    # 9.994999999999999). Stash the flag in the red zone (no call
    # reaches it before the round step) and strip it for the unpack.
    mov %rdi, %rax
    shr $32, %rax
    and $1, %eax
    mov %al, -552(%rbp)
    movabs $4294967295, %rax
    and %rax, %rdi
    mov %rdi, -40(%rbp)
    # Non-finite (inf from overflow, NaN from inf-inf): Harbour fills the
    # whole field with '*' - iSize = length + (dec ? 1 + dec : 0) stars
    # and NO padding (oracle hk299).
    movq %xmm0, %rax
    mov $0x7ff0000000000000, %rcx
    and %rcx, %rax          # exponent field only (NaN and inf both all-ones)
    cmp %rcx, %rax
    jne .Lf64_fin
    mov -40(%rbp), %r13
    mov %r13, %r15
    shr $16, %r15               # Harbour item length
    movzwl %r13w, %r13d         # dec
    test %r13d, %r13d
    jz .Lf64_st
    inc %r15
    add %r13, %r15
.Lf64_st:
    cmp $456, %r15              # bounded scratch (63zc frontier)
    jbe .Lf64_st3
    # Wider all-star field (oracle H_0676: Round dec 1000 -> 1011 stars):
    # the scratch cannot hold it, so fill a heap buffer instead.
    mov %r15, %rsi
    call hbc_stralloc
    mov %rax, %r14
    mov %r15d, %ecx
    mov %r14, %r9
.Lf64_st4:  movb $42, (%r9)
    inc %r9
    dec %ecx
    jnz .Lf64_st4
    mov %r14, %rax
    mov %r15, %rdx
    call hbc_print_str
    mov %rax, -480(%rbp)
    mov %rdx, -472(%rbp)
    mov %r14, %rdi
    call hbc_freestr
    mov -480(%rbp), %rax
    mov -472(%rbp), %rdx
    add $512, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    leave
    ret
.Lf64_st3:
    lea -544(%rbp), %r9
    mov %r15d, %ecx
.Lf64_st2:  movb $42, (%r9)
    inc %r9
    dec %ecx
    jnz .Lf64_st2
    lea -544(%rbp), %rax
    mov %r15, %rdx
    call hbc_print_str
    add $512, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    leave
    ret
    .balign 8
.Lf64_pow5tab:
    .quad 1, 5, 25, 125, 625, 3125, 15625, 78125, 390625, 1953125, 9765625, 48828125, 244140625, 1220703125, 6103515625, 30517578125, 152587890625, 762939453125, 3814697265625, 19073486328125, 95367431640625, 476837158203125, 2384185791015625, 11920928955078125, 59604644775390625, 298023223876953125, 1490116119384765625
.Lf64_fin:
    # sign / |x|
    xor %r10d, %r10d
    movq %xmm0, %rax
    test %rax, %rax
    jns .Lf64_10
    mov $1, %r10d
    mov $0x7fffffffffffffff, %rcx
    and %rcx, %rax
    movq %rax, %xmm0
.Lf64_10:
    # zero? (covers -0.0: sign dropped, oracle hk282)
    xorpd %xmm2, %xmm2
    ucomisd %xmm2, %xmm0
    jp .Lf64_11                      # unordered (NaN): treat as nonzero-defensive
    je .Lf64_20                      # zero
.Lf64_11:
    # Exact image for integral values (clean-room Round increment; oracle
    # F_0471 family: 9007199254740991 and 1e16 render their own digits,
    # which the repeated-divide normalization loses).
    cvttsd2siq %xmm0, %rax
    movabs $-9223372036854775808, %rcx
    cmp %rcx, %rax
    je .Lf64_flt
    cvtsi2sdq %rax, %xmm2
    ucomisd %xmm2, %xmm0
    jp .Lf64_flt
    jne .Lf64_flt
    mov $10, %rcx
    mov $1, %r8d
.Lf64_dcnt:
    cmp %rcx, %rax
    jb .Lf64_dgot
    movabs $1000000000000000000, %rdx
    cmp %rdx, %rcx
    jb .Lf64_dmul
    # rcx = 1e18 and rax >= rcx: rax is a 19-digit value (next imul
    # would overflow i64), so the count is 19, not the loop's 18
    # (probe t749: 2^63-1 / 3 imaged with a leading zero and e one
    # short).
    mov $19, %r8d
    jmp .Lf64_dgot
.Lf64_dmul:
    imul $10, %rcx
    inc %r8d
    jmp .Lf64_dcnt
.Lf64_dgot:
    cmp $16, %r8d
    ja .Lf64_ibig
    mov $16, %r9d
    sub %r8d, %r9d
    jz .Lf64_nk
.Lf64_scl:
    imul $10, %rax
    dec %r9d
    jnz .Lf64_scl
    jmp .Lf64_nk
.Lf64_ibig:
    mov $1, %ecx
    mov %r8d, %r9d
    sub $16, %r9d
.Lf64_ipow:
    imul $10, %rcx
    dec %r9d
    jnz .Lf64_ipow
    xor %edx, %edx
    div %rcx
    add %rdx, %rdx
    cmp %rcx, %rdx
    jb .Lf64_nk
    inc %rax
.Lf64_nk:
    mov %r8d, %r11d
    dec %r11d
    jmp .Lf64_5
.Lf64_flt:
    # decimal exponent e10 in %r11, counted on a COPY (xmm3): the
    # original |x| stays in xmm0 for the exact image below (clean-room
    # Round increment: divide-to-normalize loses the last bit - 99.5
    # becomes 9.9499...9 and images as ...999 instead of ...000).
    xor %r11d, %r11d
    mov $0x4024000000000000, %rax
    movq %rax, %xmm1            # 10.0
    movaps %xmm0, %xmm3
.Lf64_1:  comisd %xmm1, %xmm3
    jb .Lf64_2
    divsd %xmm1, %xmm3
    inc %r11
    jmp .Lf64_1
.Lf64_2:  mov $0x3FF0000000000000, %rax
    movq %rax, %xmm2            # 1.0
.Lf64_3:  comisd %xmm2, %xmm3
    jae .Lf64_4
    mulsd %xmm1, %xmm3
    dec %r11
    jmp .Lf64_3
.Lf64_4:
    # N = round-half-up(|x| * 10^k) EXACTLY, k = 15 - e10:
    # |x| = M * 2^(E-52) with M the 53-bit mantissa, so |x|*10^k =
    # (M * 5^k) * 2^(E-52+k), a 128-bit product and one shift. Exact
    # iff e10 in [-11,15] (k in [0,26]: 5^k < 2^61, P < 2^114, shift
    # s <= 63 or t in {0,1}). Outside that envelope the normalized-m
    # image (old path) is used (|x| >= 1e16 is integral anyway).
    cmp $15, %r11
    jg .Lf64_old
    cmp $-11, %r11
    jl .Lf64_old
    movq %xmm0, %r8
    shr $52, %r8
    sub $1023, %r8d             # E
    movq %xmm0, %rcx
    movabs $4503599627370495, %rax
    and %rax, %rcx
    movabs $4503599627370496, %rax
    or %rax, %rcx               # M
    mov $15, %r9d
    sub %r11d, %r9d             # k
    lea .Lf64_pow5tab(%rip), %rdx
    mov (%rdx,%r9,8), %r12      # 5^k
    mov %rcx, %rax
    mul %r12                    # P = M * 5^k in rdx:rax
    add %r9d, %r8d
    sub $52, %r8d               # t = E - 52 + k
    test %r8d, %r8d
    js .Lf64_shr
    cmp $1, %r8d
    ja .Lf64_old                # t > 1: outside the envelope (k = 0 only)
    test %rdx, %rdx
    jnz .Lf64_old
    test %r8d, %r8d
    jz .Lf64_gotN
    add %rax, %rax              # t = 1: N = P * 2 (rdx = 0)
    jmp .Lf64_gotN
.Lf64_shr:
    neg %r8d                    # s = -t in [1,63]
    cmp $63, %r8d
    ja .Lf64_old
    mov %r8d, %ecx
    dec %ecx
    mov $1, %r9
    shl %cl, %r9                # round bit 2^(s-1)
    add %r9, %rax
    jnc 993f
    inc %rdx
993:
    mov %r8d, %ecx
    shr %cl, %rax
    mov %rdx, %r9
    neg %ecx
    add $64, %ecx
    shl %cl, %r9
    or %r9, %rax                # N = round-half-up(P >> s)
.Lf64_gotN:
    # fixup into [1e15, 1e16): boundary rounding can give 1e16 (divide
    # out half-up); an off-by-one e10 count gives < 1e15 (scale up is
    # exact).
    mov $10000000000000000, %rcx
    cmp %rcx, %rax
    jae .Lf64_dn10
.Lf64_up10:
    mov $1000000000000000, %rcx
    cmp %rcx, %rax
    jae .Lf64_5
    imul $10, %rax
    dec %r11
    jmp .Lf64_gotN
.Lf64_dn10:
    add $5, %rax
    mov $10, %r9
    xor %edx, %edx
    div %r9
    inc %r11
    jmp .Lf64_up10
.Lf64_old:
    # fallback: image of the normalized m in [1,10) (last-bit noise
    # from the divide loop, used only outside the exact envelope).
    movaps %xmm3, %xmm0
    # N = round-half-up(m * 1e15) EXACTLY (clean-room Round increment):
    # m = M * 2^(e-52) with M the 53-bit mantissa, so m*1e15 =
    # M * 5^15 * 2^(e-37) with e in [0,3], a 34..37 right shift of a
    # 128-bit product. The f64 mulsd+addsd chain double-rounded
    # (0.23 printed ...00010 at dec 17; 0.07 at |m*1e15| >= 2^52).
    movq %xmm0, %r8
    shr $52, %r8
    sub $1023, %r8d
    movq %xmm0, %rcx
    movabs $4503599627370495, %rax
    and %rax, %rcx
    movabs $4503599627370496, %rax
    or %rax, %rcx
    movabs $30517578125, %rdx
    mov %rcx, %rax
    mul %rdx
    mov $37, %ecx
    sub %r8d, %ecx
    dec %ecx
    mov $1, %r9
    shl %cl, %r9
    inc %ecx
    add %r9, %rax
    jnc 991f
    inc %rdx
991:
    shr %cl, %rax
    mov %rdx, %r9
    neg %ecx
    add $64, %ecx
    shl %cl, %r9
    or %r9, %rax
    # carry: N == 1e16 -> N=1e15, e++
    mov $10000000000000000, %rcx
    cmp %rcx, %rax
    jne .Lf64_5
    mov $1000000000000000, %rax
    inc %r11
.Lf64_5:
    mov %rax, -48(%rbp)         # N
    mov %r11, -56(%rbp)         # e
    jmp .Lf64_30
.Lf64_20: # zero: N=0, e=0, sign=0
    xor %r10d, %r10d
    movq $0, -48(%rbp)
    movq $0, -56(%rbp)
.Lf64_30:
    # digit buffer: 16 digits of N at -48..-65(%rbp) (ASCII, most significant first)
    mov -48(%rbp), %rax
    lea -65(%rbp), %rsi
    mov $16, %ecx
.Lf64_6:  xor %edx, %edx
    mov $10, %r8
    div %r8
    add $48, %dl
    mov %dl, (%rsi)
    dec %rsi
    dec %ecx
    jnz .Lf64_6
    # hk301/hk301b: Harbour rounds the printed value HALF-UP (half-away
    # from zero - the sign is handled separately) at the dec boundary,
    # applied to the 16-significant-digit image: 0.125/1 -> 0.13,
    # 0.665/1 -> 0.67 (the double is 0.66499...; the image carries the
    # tie), 1.5/2.25 -> 0.67, 9.995/1 -> 10.00 with carry into the
    # integer part, 0.0999/1 -> 0.10 with carry through the leading
    # fraction zeros.
    movb $48, -160(%rbp)         # integer char when e<0 ("0"); -160/-161 are free frame bytes (saved regs occupy -8..-32)
    movb $0, -161(%rbp)          # leading-zero fraction position raised by a carry (0 = none)
    movzwl -40(%rbp), %r13d     # dec
    mov -56(%rbp), %r11         # e
    mov $1, %r12
    test %r11, %r11
    js .Lf64_50
    lea 1(%r11), %r12           # int_len = e+1
.Lf64_50:
    # round source = digit at position int_len+dec+1 of the sequence
    # (e>=0: N[i-1] or '0' past 16; e<0: '0' through the -e-1 leading
    # fraction zeros, then N[k+e]).
    lea 1(%r12,%r13), %rcx
    mov $48, %dl
    test %r11, %r11
    js .Lf64_51
    cmp $16, %rcx
    ja .Lf64_52
    mov -81(%rbp,%rcx), %dl
    jmp .Lf64_52
.Lf64_51:
    lea -1(%rcx), %rax          # fraction index k
    mov %r11, %r8
    neg %r8
    dec %r8                     # -e-1
    cmp %r8, %rax
    jle .Lf64_52                # inside the leading zeros: source is '0'
    lea (%rax,%r11), %r8        # N index = k+e
    cmp $16, %r8
    jae .Lf64_52
    mov -80(%rbp,%r8), %dl
.Lf64_52:
    cmp $53, %dl                # '5'
    jb .Lf64_60
    cmpb $0, -552(%rbp)
    jne .Lf64_60                # Str explicit dec: truncate, never round
    # increment at position int_len+dec and walk the carry left
    lea (%r12,%r13), %rcx
.Lf64_54:
    test %r11, %r11
    js .Lf64_55
    mov -81(%rbp,%rcx), %dl     # e>=0: position rcx maps to N[rcx-1]
    cmp $57, %dl
    je .Lf64_57
    inc %dl
    mov %dl, -81(%rbp,%rcx)
    jmp .Lf64_60
.Lf64_57:
    movb $48, -81(%rbp,%rcx)
    dec %rcx
    jnz .Lf64_54
    # full carry: the image becomes 1 followed by zeros - clear ALL 16
    # digits (the round source and everything past it are stale)
    lea -80(%rbp), %rsi
    mov $16, %ecx
.Lf64_62:  movb $48, (%rsi)
    inc %rsi
    dec %ecx
    jnz .Lf64_62
    movb $49, -80(%rbp)
    incq -56(%rbp)              # e grows: 9.995/1 -> 10.00 (hk301)
    jmp .Lf64_60
.Lf64_55:
    cmp $1, %rcx
    je .Lf64_58
    lea -1(%rcx), %rax          # fraction index k
    mov %r11, %r8
    neg %r8
    dec %r8                     # -e-1
    cmp %r8, %rax
    jle .Lf64_59                # leading-zero region: '0' -> '1'
    lea (%rax,%r11), %r8        # N index = k+e
    mov -80(%rbp,%r8), %dl
    cmp $57, %dl
    je .Lf64_61
    inc %dl
    mov %dl, -80(%rbp,%r8)
    jmp .Lf64_60
.Lf64_61:
    movb $48, -80(%rbp,%r8)
    dec %rcx
    jmp .Lf64_54
.Lf64_59:
    movb %al, -161(%rbp)         # raised leading-zero position
    jmp .Lf64_60
.Lf64_58:
    movb $49, -160(%rbp)         # the integer "0" becomes "1"
.Lf64_60:

    # compose output at -544(%rbp) forward; r9 = cursor
    lea -544(%rbp), %r9
    # total_len = sign + int_len + 1 + dec ; width = 11 + dec ; pad = max(width-total,0)
    mov -56(%rbp), %r11         # e
    mov $1, %r12                # int_len (e<0 -> "0")
    test %r11, %r11
    js .Lf64_7
    lea 1(%r11), %r12           # int_len = e+1
.Lf64_7:  mov -40(%rbp), %r13          # packed metadata: dec = low 16 bits, Harbour item length (10/20) above them
    mov %r13, %r15
    shr $16, %r15               # length: 10 for literals and small results, 20 for the asymmetric width bounds (oracles hk293/hk297)
    movzwl %r13w, %r13d         # dec
    lea (%r12,%r13), %r14       # int_len + dec
    test %r13d, %r13d
    jz .Lf64_7b
    inc %r14                    # + the dot (only when dec > 0)
.Lf64_7b:
    test %r10d, %r10d
    jz .Lf64_8
    inc %r14
.Lf64_8:  test %r13d, %r13d
    jz .Lf64_8b
    inc %r15
    add %r13, %r15              # width = length + 1 + dec (dec > 0 only)
.Lf64_8b:
    sub %r14, %r15              # pad (may be negative)
    # bounded compose scratch: total + pad must fit 456 bytes (Harbour
    # grows its print buffer dynamically; 63zc registered frontier)
    mov %r14, %rax
    test %r15, %r15
    jle .Lf64_70
    add %r15, %rax
.Lf64_70:
    cmp $456, %rax
    jbe .Lf64_71
    call hbc_f64range_error
.Lf64_71:
    test %r15, %r15
    jle .Lf64_9
.Lf64_12: movb $32, (%r9)
    inc %r9
    dec %r15d
    jnz .Lf64_12
.Lf64_9:  test %r10d, %r10d
    jz .Lf64_13
    movb $45, (%r9)
    inc %r9
.Lf64_13:
    # integer part
    mov -56(%rbp), %r11
    test %r11, %r11
    js .Lf64_14
    # copy e+1 digits from digit buf (leading zeros within 16-digit N are real)
    lea -80(%rbp), %rsi
    mov %r12, %rcx
    # skip (16 - int_len - max(frac...)) hmm: N always has exactly 16 digits incl leading zeros; int part = FIRST int_len of the 16 only when N>=10^(16-int_len)... For zero N this is wrong; zero handled: digits are "0000000000000000", int="0".
    mov -48(%rbp), %rax
    test %rax, %rax
    jnz .Lf64_15
    movb $48, (%r9)
    inc %r9
    jmp .Lf64_16
.Lf64_15: # nonzero: first int_len digits are the integer part (N in [1e15,1e16) so no leading zeros within int_len when int_len=e+1)
    # N carries only 16 significant digits: an int_len past 16 (runtime
    # division results like 2^63, oracle hk293) reads trailing ZEROS, not
    # bytes past the digit buffer.
    mov %r12, %rcx
    cmp $16, %rcx
    jle .Lf64_17
    mov $16, %rcx
.Lf64_17: movsbq (%rsi), %rdx
    mov %dl, (%r9)
    inc %rsi
    inc %r9
    dec %ecx
    jnz .Lf64_17
    mov %r12, %rcx
    sub $16, %rcx
    jle .Lf64_16
.Lf64_41: movb $48, (%r9)
    inc %r9
    dec %ecx
    jnz .Lf64_41
    jmp .Lf64_16
.Lf64_14: movb -160(%rbp), %al        # e<0: integer char ("0"; a round carry may have raised it to "1", hk301b)
    mov %al, (%r9)
    inc %r9
.Lf64_16:
    movzwl -40(%rbp), %r13d     # dec remaining (low 16 bits of the packed metadata)
    test %r13, %r13
    jz .Lf64_40                 # dec 0: no dot, no fraction
    movb $46, (%r9)             # '.'
    inc %r9
    # fraction sequence: [(-e-1) zeros if e<0] + [16 digits of N after int part] + zeros; take dec chars
    mov -56(%rbp), %r11
    # leading zeros for e<0
    test %r11, %r11
    jns .Lf64_18
    mov %r11, %rcx
    neg %rcx
    dec %rcx                    # -e-1
.Lf64_19: test %r13, %r13
    jz .Lf64_40
    test %rcx, %rcx
    jz .Lf64_18
    # 1-based fraction position of this leading zero: (-e-1) - rcx + 1;
    # a round carry may have raised one of them to '1' (hk301b 0.0999/1).
    mov -56(%rbp), %rax
    neg %rax
    dec %rax
    sub %rcx, %rax
    inc %rax
    movb $48, %dl
    cmpb -161(%rbp), %al
    jne .Lf64_19b
    movb $49, %dl
.Lf64_19b:
    mov %dl, (%r9)
    inc %r9
    dec %r13
    dec %rcx
    jmp .Lf64_19
.Lf64_18:
    # digits of N after the integer part: rsi points into digit buf
    lea -80(%rbp), %rsi
    xor %r12d, %r12d            # e<0: fraction starts at digit 0 of N
    mov -56(%rbp), %r11
    test %r11, %r11
    js .Lf64_21
    lea 1(%r11), %r12           # e>=0: skip the e+1 integer digits
.Lf64_21: add %r12, %rsi              # first fraction digit
    lea -64(%rbp), %rdx         # end of 16 digits (exclusive)
.Lf64_22: test %r13, %r13
    jz .Lf64_40
    cmp %rdx, %rsi
    jae .Lf64_23
    movsbq (%rsi), %rcx
    mov %cl, (%r9)
    inc %r9
    inc %rsi
    dec %r13
    jmp .Lf64_22
.Lf64_23: movb $48, (%r9)             # zero pad
    inc %r9
    dec %r13
    jmp .Lf64_22
.Lf64_40:
    # A value that rounds to zero prints without its sign (Harbour: -0.001
    # with 2 decimals is 0.00): no digit 1-9 in the field -> '-' becomes ' '.
    lea -544(%rbp), %rcx
    xor %r8d, %r8d
.Lf64_nz:
    cmp %r9, %rcx
    jae .Lf64_nzend
    movzbl (%rcx), %eax
    cmp $45, %eax
    jne .Lf64_nzd
    mov %rcx, %r8
    jmp .Lf64_nzn
.Lf64_nzd:
    cmp $49, %eax
    jb .Lf64_nzn
    cmp $57, %eax
    jbe .Lf64_nzkeep
.Lf64_nzn:
    inc %rcx
    jmp .Lf64_nz
.Lf64_nzend:
    test %r8, %r8
    jz .Lf64_nzkeep
    movb $32, (%r8)
.Lf64_nzkeep:
    # write: start -112, len = r9 - start
    lea -544(%rbp), %rax
    mov %r9, %rdx
    sub %rax, %rdx
    call hbc_print_str
    add $512, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    leave
    ret


# --- math builtins (Sqrt/Exp/Log/Mod), dec = SET(2) like Harbour RTL ---
hbc_math_sqrt:
    xorpd %xmm2, %xmm2
    ucomisd %xmm2, %xmm0
    jp .Lsqrt_zero
    jbe .Lsqrt_zero
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    movsd %xmm0, (%rsp)
    movsd .Lmath_half(%rip), %xmm1
    movsd %xmm1, 8(%rsp)
    fldl 8(%rsp)
    fldl (%rsp)
    fyl2x
    fld %st(0)
    frndint
    fxch %st(1)
    fsub %st(1), %st(0)
    f2xm1
    fld1
    faddp %st(0), %st(1)
    fscale
    fstp %st(1)
    fstpl (%rsp)
    movsd (%rsp), %xmm0
    leave
    jmp .Lsqrt_meta
.Lsqrt_zero:
    xorpd %xmm0, %xmm0
.Lsqrt_meta:
    mov $655362, %edi
    ret

# hbc_math_exp: xmm0 = x -> exp(x) = 2^(x*log2(e)), rdi = (10<<16)|2
hbc_math_exp:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    movsd .Lmath_log2e(%rip), %xmm1
    mulsd %xmm1, %xmm0
    movsd %xmm0, (%rsp)
    fldl (%rsp)
    fld %st(0)
    frndint
    fxch %st(1)
    fsub %st(1), %st(0)
    f2xm1
    fld1
    faddp %st(0), %st(1)
    fscale
    fstp %st(1)
    fstpl (%rsp)
    movsd (%rsp), %xmm0
    mov $655362, %edi
    leave
    ret

# hbc_math_log: xmm0 = x -> ln(x), rdi = (20<<16)|2 for non-finite, else (10<<16)|2
hbc_math_log:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    movsd %xmm0, (%rsp)
    movsd .Lmath_ln2(%rip), %xmm1
    movsd %xmm1, 8(%rsp)
    fldl 8(%rsp)
    fldl (%rsp)
    fyl2x
    fstpl (%rsp)
    movsd (%rsp), %xmm0
    movq %xmm0, %rax
    mov $0x7ff0000000000000, %rcx
    and %rcx, %rax
    cmp %rcx, %rax
    mov $655362, %edi
    jne .Llog_meta
    mov $1310722, %edi
.Llog_meta:
    leave
    ret

# hbc_math_mod: xmm0 = a, rdi = a metadata, xmm1 = b -> fmod; b==0 returns a
hbc_math_mod:
    xorpd %xmm2, %xmm2
    ucomisd %xmm2, %xmm1
    jp .Lmod_nz
    jne .Lmod_nz
    ret
.Lmod_nz:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    movsd %xmm0, 8(%rsp)
    movsd %xmm1, (%rsp)
    fldl (%rsp)
    fldl 8(%rsp)
.Lmod_loop:
    fprem
    fnstsw %ax
    test $4, %ah
    jnz .Lmod_loop
    fstpl 8(%rsp)
    fstp %st(0)
    movsd 8(%rsp), %xmm0
    # Harbour's remainder follows the divisor's sign, unlike FPREM.
    # Preserve zero (including signed zero) and unordered results.
    xorpd %xmm2, %xmm2
    ucomisd %xmm2, %xmm0
    jp .Lmod_meta
    je .Lmod_meta
    movsd (%rsp), %xmm1
    movq %xmm0, %rax
    movq %xmm1, %rcx
    xor %rcx, %rax
    test %rax, %rax
    jns .Lmod_meta
    addsd %xmm1, %xmm0
.Lmod_meta:
    mov $655362, %edi
    leave
    ret

.pushsection .rodata
.align 8
.Lmath_log2e:
    .quad 0x3ff71547652b82fe
.Lmath_half:
    .quad 0x3fe0000000000000
.Lmath_ln2:
    .quad 0x3fe62e42fefa39ef
.popsection

"#;

// Win64 runtime helpers (ours): same internal convention as the linux ones
// (print_str takes ptr/len in rax/rdx, print_i64 takes the value in rax)
// but I/O and exit go through kernel32. Win64 calling convention: args in
// rcx, rdx, r8, r9, 32 bytes of shadow space, 16-byte stack alignment at
// every call. Only VOLATILE registers (rax, rcx, rdx, r8-r11) are touched;
// no callee-saved register needs preserving. Return values of kernel32
// calls are not checked (no I/O error handling in this PoC).
// Presentation only: copy bounded chunks to stack scratch, replace NUL,
// then use the target's existing raw writer. Source bytes, lengths, ownership
// and allocation counters are untouched. Other GTSTD controls stay outside
// this increment; OutStd/OutErr bypass conversion entirely.
pub(crate) const IDLESLEEP_LINUX: &str = r#"
# --- hb_idleSleep ([nSeconds]) ---
# hbc_idlesleep: xmm0 = seconds. Negative is a no-op (oracle-measured).
# A single nanosleep covers the whole span: Harbour's per-slice
# hb_idleState loop serves idle tasks, and none exist in this runtime.
hbc_idlesleep:
    xorpd %xmm1, %xmm1
    ucomisd %xmm1, %xmm0
    jp .Lidl_ret
    jbe .Lidl_ret
    cvttsd2si %xmm0, %rax
    cvtsi2sd %rax, %xmm2
    subsd %xmm2, %xmm0
    mov $1000000000, %ecx
    cvtsi2sd %rcx, %xmm3
    mulsd %xmm3, %xmm0
    cvttsd2si %xmm0, %rdx
    sub $24, %rsp
    mov %rax, (%rsp)
    mov %rdx, 8(%rsp)
    mov $35, %eax
    mov %rsp, %rdi
    xor %esi, %esi
    syscall
    add $24, %rsp
.Lidl_ret:
    ret
"#;

pub(crate) const IDLESLEEP_WIN: &str = r#"
# --- hb_idleSleep ([nSeconds]) ---
# hbc_idlesleep: xmm0 = seconds. Negative is a no-op (oracle-measured);
# positive sleeps via kernel32 Sleep (no idle tasks to serve here).
hbc_idlesleep:
    xorpd %xmm1, %xmm1
    ucomisd %xmm1, %xmm0
    jp .Lidlw_ret
    jbe .Lidlw_ret
    mov $1000, %ecx
    cvtsi2sd %rcx, %xmm2
    mulsd %xmm2, %xmm0
    cvttsd2si %xmm0, %rcx
    sub $40, %rsp
    call Sleep
    add $40, %rsp
.Lidlw_ret:
    ret
"#;

pub(crate) const CONSOLE_NUL_HELPER: &str = r#"
    .bss
    .balign 8
hbc_console_mode: .quad 0
    .text
hbc_print_str:
    cmpq $0, hbc_console_mode(%rip)
    je hbc_write_bytes
    push %rbp
    mov %rsp, %rbp
    sub $288, %rsp
    mov %rax, -8(%rbp)
    mov %rdx, -16(%rbp)
.Lcnull_chunk:
    mov -16(%rbp), %rcx
    test %rcx, %rcx
    jz .Lcnull_done
    cmp $256, %rcx
    jbe .Lcnull_count
    mov $256, %ecx
.Lcnull_count:
    mov %rcx, -24(%rbp)
    mov -8(%rbp), %rsi
    xor %r8d, %r8d
.Lcnull_byte:
    movzbl (%rsi,%r8), %eax
    test %eax, %eax
    jnz .Lcnull_store
    mov $46, %eax
.Lcnull_store:
    mov %al, -288(%rbp,%r8)
    inc %r8
    cmp %rcx, %r8
    jb .Lcnull_byte
    lea -288(%rbp), %rax
    mov %rcx, %rdx
    call hbc_write_bytes
    mov -24(%rbp), %rcx
    add %rcx, -8(%rbp)
    sub %rcx, -16(%rbp)
    jmp .Lcnull_chunk
.Lcnull_done:
    leave
    ret
"#;

pub(crate) const WIN_HELPERS: &str = r#"
# hbc_print_str: %rax = ptr, %rdx = len. Prints the bytes + newline.
hbc_write_bytes:
    push %rbp
    mov %rsp, %rbp
    sub $64, %rsp
    mov %rdx, -8(%rbp)
    mov %rax, -16(%rbp)
    mov $-11, %ecx
    call GetStdHandle
    mov %rax, %rcx
    mov -16(%rbp), %rdx
    mov -8(%rbp), %r8d
    lea -24(%rbp), %r9
    movq $0, 32(%rsp)
    call WriteFile
    leave
    ret

# hbc_print_nl / hbc_print_sep: the `?` leading newline / item separator.
hbc_print_nl:
    lea .Lqout_pe_crlf(%rip), %rax
    mov $2, %edx
    jmp hbc_print_str
.Lqout_pe_crlf:
    .byte 13,10
hbc_print_sep:
    lea .Lpad20(%rip), %rax
    mov $1, %edx
    jmp hbc_print_str

# hbc_pstrt: %rax = ptr, %rdx = len. Prints the bytes right-trimmed of
# 0x20 and HOLDS the trimmed count in hbc_pending; hbc_pflush re-emits
# the held spaces. Harbour flushes (and trims) a QOut line at its
# newline, at an OutStd write, or at program exit - never at a `??`
# statement boundary (oracle matrix q1-q17, 31Oct; this REPLACES the
# hk274-hk276 comment claim of a per-statement `??` trim, which had no
# preserved probes and is falsified by q3/q6/q7).
hbc_pstrt:
    # Stack slots: current pointer, remaining bytes, trim count.
    # LF splits formatted console lines; raw writers never enter here.
    sub $56, %rsp
    mov %r8, 40(%rsp)
    mov %rax, (%rsp)
    mov %rdx, 8(%rsp)
.Lpseg_begin:
    xor %r8d, %r8d
.Lpseg_scan:
    cmp %rdx, %r8
    je .Lpseg_last
    cmpb $10, (%rax,%r8)
    je .Lpseg_lf
    inc %r8
    jmp .Lpseg_scan
.Lpseg_lf:
    # Windows (Harbour GTCGI): write the earlier hold, then the segment
    # through its LF byte for byte; continue after the LF.
    lea 1(%rax,%r8), %rcx
    mov %rcx, (%rsp)
    sub %r8, %rdx
    dec %rdx
    mov %rdx, 8(%rsp)
    lea 1(%r8), %rdx
    mov %rax, 24(%rsp)
    mov %rdx, 32(%rsp)
    call hbc_pflush
    mov 24(%rsp), %rax
    mov 32(%rsp), %rdx
    call hbc_print_str
    mov (%rsp), %rax
    mov 8(%rsp), %rdx
    jmp .Lpseg_begin
.Lpseg_last:
    mov %rdx, 16(%rsp)
.Lpseg_trim_last:
    test %rdx, %rdx
    jz .Lpseg_last_ready
    cmpb $32, -1(%rax,%rdx)
    jne .Lpseg_last_ready
    dec %rdx
    jmp .Lpseg_trim_last
.Lpseg_last_ready:
    mov 16(%rsp), %rcx
    sub %rdx, %rcx
    mov %rcx, 16(%rsp)
    test %rdx, %rdx
    jz .Lpseg_hold
    mov %rax, 24(%rsp)
    mov %rdx, 32(%rsp)
    call hbc_pflush
    mov 24(%rsp), %rax
    mov 32(%rsp), %rdx
    call hbc_print_str
.Lpseg_hold:
    mov 16(%rsp), %rcx
    add %rcx, hbc_pending(%rip)
    mov 40(%rsp), %r8
    add $56, %rsp
    ret

# hbc_pflush: writes the held spaces and clears the hold. Called before
# the first byte a `??` statement prints; `?` (leading newline) and
# OutStd instead DROP the hold (hbc_pending zeroed at their cg sites).
hbc_pflush:
    sub $8, %rsp
97:
    mov hbc_pending(%rip), %rdx
    test %rdx, %rdx
    jz 98f
    cmp $20, %rdx
    jbe 99f
    mov $20, %edx
99:
    sub %rdx, hbc_pending(%rip)
    lea .Lpad20(%rip), %rax
    call hbc_print_str
    jmp 97b
98:
    add $8, %rsp
    ret


# hbc_str_eq: %rax = lhs ptr, %rdx = lhs len, %rcx = rhs ptr, %r8 = rhs len.
# Returns %rax = 1 when equal, 0 otherwise. Harbour default (SET EXACT
# OFF) `=`: compare over the length of the RIGHT operand, left read
# NUL-padded - "abcd" = "abc" is true, "abc" = "abcd" false, anything
# = "" true (probe b23). Harbour's exact `==` is not in this grammar.
# Leaf routine: no calls, only volatile registers.
hbc_str_eq:
    xor %r9, %r9
91:
    cmp %r8, %r9
    jae 92f
    movzbl (%rcx,%r9), %r10d
    cmp %rdx, %r9
    jae 94f
    movzbl (%rax,%r9), %r11d
    jmp 93f
94:
    xor %r11d, %r11d
93:
    cmp %r11b, %r10b
    jne 90f
    inc %r9
    jmp 91b
92:
    mov $1, %eax
    ret
90:
    xor %eax, %eax
    ret

# hbc_str_xeq: same inputs as hbc_str_eq. Returns %rax = 1 only when the
# lengths match AND every byte matches - Harbour's exact `==` (hk124:
# "a"=="a" .T., "a"=="a " .F., "a "=="a" .F.). Leaf routine: no calls,
# only volatile registers.
hbc_str_xeq:
    cmp %r8, %rdx
    jne 90f
    xor %r9, %r9
91:
    cmp %r8, %r9
    jae 92f
    movzbl (%rax,%r9), %r10d
    movzbl (%rcx,%r9), %r11d
    cmp %r11b, %r10b
    jne 90f
    inc %r9
    jmp 91b
92:
    mov $1, %eax
    ret
90:
    xor %eax, %eax
    ret

# hbc_str_cmp: same inputs as hbc_str_eq. Returns %rax = -1, 0 or 1.
# Harbour default (SET EXACT OFF) ordering: compare over the length of
# the RIGHT operand only; the left operand is read NUL-padded past its
# end, so "abc" < "abcd" is true but "abcd" > "abc" is false and
# "abcd" <= "abc" is true (xBase asymmetric prefix rule, probe b22).
# No collation, no Unicode awareness. Leaf: no calls, volatile regs.
hbc_str_cmp:
    xor %r9d, %r9d
95:
    cmp %r8, %r9
    jae 96f
    movzbl (%rcx,%r9), %r10d
    cmp %rdx, %r9
    jae 94f
    movzbl (%rax,%r9), %r11d
    jmp 93f
94:
    xor %r11d, %r11d
93:
    cmp %r11b, %r10b
    jb 98f
    ja 97f
    inc %r9
    jmp 95b
96:
    xor %eax, %eax
    ret
98:
    mov $1, %eax
    ret
97:
    mov $-1, %rax
    ret

# hbc_print_i64: %rax = signed value. Prints decimal + newline.
# The digit loop touches only volatile registers and calls nothing, so the
# Win64 call at the end is the only ABI-sensitive point.
hbc_print_i64:
    push %rbp
    mov %rsp, %rbp
    sub $64, %rsp
    xor %r9d, %r9d
    test %rax, %rax
    jns 1f
    mov $1, %r9d
    neg %rax
1:
    lea -1(%rbp), %r10
    mov $10, %r8
2:
    xor %edx, %edx
    div %r8
    add $48, %dl
    mov %dl, (%r10)
    dec %r10
    test %rax, %rax
    jnz 2b
    test %r9d, %r9d
    jz 3f
    movb $45, (%r10)
    dec %r10
3:
    # Harbour `?` integer field (probes q1/q5/q6): positives right-align in
    # max(10, digits+1); negatives in 10 when they fit, 20 otherwise.
    lea 1(%r10), %rax
    mov %rbp, %rdx
    sub %r10, %rdx
    dec %rdx
    cmpb $45, (%rax)
    je 5f
    lea 1(%rdx), %rcx
    mov $10, %r8
    cmp %r8, %rcx
    cmovae %rcx, %r8
    jmp 6f
5:
    mov $10, %r8
    cmp %r8, %rdx
    jbe 6f
    mov $20, %r8
6:
    sub %rdx, %r8
    jle 7f
    mov %rax, -32(%rbp)
    mov %rdx, -40(%rbp)
    lea .Lpad20(%rip), %rax
    mov %r8, %rdx
    call hbc_print_str
    mov -32(%rbp), %rax
    mov -40(%rbp), %rdx
7:
    call hbc_print_str
    leave
    ret

# hbc_print_i64w: %rax = signed value, %edi = fixed field width. Harbour
# date parts print with their own field (oracle pdate: Year 5, Month/Day/
# DoW 3). Values wider than the field keep the digits.
hbc_print_i64w:
    push %rbp
    mov %rsp, %rbp
    sub $64, %rsp
    mov %edi, -48(%rbp)
    xor %r9d, %r9d
    test %rax, %rax
    jns 1f
    mov $1, %r9d
    neg %rax
1:
    lea -1(%rbp), %r10
    mov $10, %r8
2:
    xor %edx, %edx
    div %r8
    add $48, %dl
    mov %dl, (%r10)
    dec %r10
    test %rax, %rax
    jnz 2b
    test %r9d, %r9d
    jz 3f
    movb $45, (%r10)
    dec %r10
3:
    lea 1(%r10), %rax
    mov %rbp, %rdx
    sub %r10, %rdx
    dec %rdx
    mov -48(%rbp), %r11d
    cmp %rdx, %r11
    jae 4f
    mov %rdx, %r11
4:
    sub %rdx, %r11
    jle 7f
    mov %rax, -32(%rbp)
    mov %rdx, -40(%rbp)
    lea .Lpad20(%rip), %rax
    mov %r11, %rdx
    call hbc_print_str
    mov -32(%rbp), %rax
    mov -40(%rbp), %rdx
7:
    call hbc_print_str
    leave
    ret

# hbc_print_i64c: computed (runtime) i64 field (hk327/hk328). Harbour
# stamps runtime integers with the 10/20 width (oracle
# w_var, 31Oct): 10 for -999999999..9999999999, else 20. Literal/folded
# integers use hbc_print_i64 instead (positives max(10, digits+1));
# Dyn integers carry the same provenance explicitly: tag 9 is
# literal/copy, tag 0 runtime-computed.
hbc_print_i64c:
    push %rbp
    mov %rsp, %rbp
    sub $64, %rsp
    xor %r9d, %r9d
    test %rax, %rax
    jns 1f
    mov $1, %r9d
    neg %rax
1:
    lea -1(%rbp), %r10
    mov $10, %r8
2:
    xor %edx, %edx
    div %r8
    add $48, %dl
    mov %dl, (%r10)
    dec %r10
    test %rax, %rax
    jnz 2b
    test %r9d, %r9d
    jz 3f
    movb $45, (%r10)
    dec %r10
3:
    lea 1(%r10), %rax
    mov %rbp, %rdx
    sub %r10, %rdx
    dec %rdx
    mov $10, %r8
    cmp %r8, %rdx
    jbe 6f
    mov $20, %r8
6:
    sub %rdx, %r8
    jle 7f
    mov %rax, -32(%rbp)
    mov %rdx, -40(%rbp)
    lea .Lpad20(%rip), %rax
    mov %r8, %rdx
    call hbc_print_str
    mov -32(%rbp), %rax
    mov -40(%rbp), %rdx
7:
    call hbc_print_str
    leave
    ret

# hbc_print_dyn: %rax = tag, %rdx = payload. Prints NIL (no field width,
# probe n1) for tag 1, the raw string bytes for tag 2 (payload points at
# the bytes, length header at payload-8 - same layout as a hash key
# copy); tag 8 (Dyn-held array) prints NOTHING (Harbour oracle: a whole
# array prints as an empty line). Integer tag 9 uses hbc_print_i64;
# tag 0 uses the runtime width from hbc_print_i64c; tag 5 (Dyn double,
# with the decimal count in the tag's high bits) takes the field arm
# below (hbc_pflush, then hbc_print_num_f64).
hbc_print_dyn:
    @HBC_TAG_KIND@cmp $9, %rax@HBC_TAG_END@
    jne 90f
    mov %rdx, %rax
    jmp hbc_print_i64
90:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    @HBC_TAG_KIND@test %rax, %rax@HBC_TAG_END@
    jz 8f
    @HBC_TAG_KIND@cmp $2, %rax@HBC_TAG_END@
    je 10f
    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@
    je 10f
    @HBC_TAG_KIND@cmp $3, %rax@HBC_TAG_END@
    je 11f
    @HBC_TAG_KIND@cmp $8, %rax@HBC_TAG_END@
    je 9f
    @HBC_TAG_KIND@cmp $16, %rax@HBC_TAG_END@
    je 9f
    mov %rax, %r10
    and $255, %r10
    @HBC_TAG_KIND@cmp $5, %r10@HBC_TAG_END@
    je 14f
    lea .Lnilmsg(%rip), %rax
    mov $3, %edx
    call hbc_print_str
    jmp 9f
8:  mov %rdx, %rax
    call hbc_print_i64c
    jmp 9f
10: mov %rdx, %rax
    mov -8(%rax), %rdx
    call hbc_print_str
    jmp 9f
11: lea .Lfmsg(%rip), %rax
    test %rdx, %rdx
    jz 12f
    lea .Ltmsg(%rip), %rax
12: mov $3, %edx
    call hbc_print_str
    jmp 9f
    # Dyn double (milestone 2.6: reachable on Windows through the Extend
    # bridge - a C hb_retnd / itemReturn answer): same arm as the Linux
    # variant. Flush the pending separator BEFORE the field (review v7),
    # width by the asymmetric 10/20 zone, dec from the tag's high bits
    # (0 = the default, 2).
14: test %rax, %rax
    jns .Ldynfloat_print_legacy
    call hbc_float_unpack
    sub $16, %rsp
    movsd %xmm0, (%rsp)
    mov %rdi, 8(%rsp)
    call hbc_pflush
    movsd (%rsp), %xmm0
    mov 8(%rsp), %rdi
    add $16, %rsp
    leave
    jmp hbc_print_num_f64
.Ldynfloat_print_legacy:
    push %rax
    push %rdx
    call hbc_pflush
    pop %rdx
    pop %rax
    movq %rdx, %xmm0
    mov $10, %edi
    movsd .Ldynw_hi(%rip), %xmm1
    ucomisd %xmm1, %xmm0
    ja 15f
    movsd .Ldynw_lo(%rip), %xmm1
    ucomisd %xmm1, %xmm0
    jae 16f
15: mov $20, %edi
16: shl $16, %rdi
    shr $8, %rax
    test %rax, %rax
    jnz 17f
    mov $2, %eax
17: or %rax, %rdi
    leave
    jmp hbc_print_num_f64
9:  leave
    ret

# hbc_print_dyncell (ains piece 1b step (c)-next): %rax = tag, %rdx =
# payload of a RAW BORROWED Dyn cell consumed by an output verb (the iif
# raw-cell arm). tag 0 prints the computed-width integer (defensive: a
# numeric normally takes the owned hb_ntos arm), 1 prints NIL, 3 prints
# .T./.F., 2/4 print the string bytes (reached only from nested Out*
# renderings - the caller's inline path handles them); tag 6 (array) and
# every other tag (5 is reserved) raise the clean registered type error.
# The cell is BORROWED: nothing is ever freed here.
hbc_print_dyncell:
    @HBC_TAG_KIND@cmp $9, %rax@HBC_TAG_END@
    jne 90f
    mov %rdx, %rax
    jmp hbc_print_i64
90:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    @HBC_TAG_KIND@test %rax, %rax@HBC_TAG_END@
    jz 8f
    @HBC_TAG_KIND@cmp $1, %rax@HBC_TAG_END@
    je 13f
    @HBC_TAG_KIND@cmp $2, %rax@HBC_TAG_END@
    je 10f
    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@
    je 10f
    @HBC_TAG_KIND@cmp $3, %rax@HBC_TAG_END@
    je 11f
    @HBC_TAG_KIND@cmp $16, %rax@HBC_TAG_END@
    je 9f
    call hbc_type_error
8:  mov %rdx, %rax
    call hbc_print_i64c
    jmp 9f
13: lea .Lnilmsg(%rip), %rax
    mov $3, %edx
    call hbc_print_str
    jmp 9f
11: lea .Lfmsg(%rip), %rax
    test %rdx, %rdx
    jz 12f
    lea .Ltmsg(%rip), %rax
12: mov $3, %edx
    call hbc_print_str
    jmp 9f
10: mov %rdx, %rax
    mov -8(%rax), %rdx
    call hbc_print_str
    jmp 9f
9:  leave
    ret

# hbc_dyn_to_i64: tagged pair -> %rax = value, %rdx = format
# (0 runtime, 1 literal/copy). NIL here is
# a Harbour type error; see the linux copy for the failure-mode note.
hbc_dyn_to_i64:
    @HBC_TAG_KIND@cmp $9, %rax@HBC_TAG_END@
    je 91f
    @HBC_TAG_KIND@test %rax, %rax@HBC_TAG_END@
    jnz hbc_type_error
    mov %rdx, %rax
    xor %edx, %edx
    ret
91: mov %rdx, %rax
    mov $1, %edx
    ret
# hbc_aview_get (ains piece 1b, spec v3): rdi = header {kind, ptr, len},
# rsi = 1-based index, rdx = 32-byte out slot in the CALLER frame (only
# DESC kinds fill it). Returns rax = cell tag, rdx = cell payload; a DESC
# child returns rax=6 and rdx=&out-slot with the COMPLETE child header
# {childkind, ptr, len}. kind: 0 RAW8 (stride-8 i64), 1 TAG16 (tagged 16B
# cells), 2/3/4 DESC1/2/3 (2-word child descriptors; childkind = kind-1,
# so DESC1 children are TAG16). A {null,0} descriptor is a NIL cell
# (rax=1, rdx=0), never an accessor error. Out-of-range: hbc_bound_error.
# Clobbers caller-saved only (rbx saved); no calls on success paths;
# same code on both targets.
hbc_aview_get:
    push %rbx
    mov %rdx, %rbx
    mov 16(%rdi), %rcx
    cmp $1, %rsi
    jl 9f
    cmp %rcx, %rsi
    jg 9f
    dec %rsi
    mov 8(%rdi), %r8
    mov (%rdi), %rax
    test %rax, %rax
    jnz 1f
    mov (%r8,%rsi,8), %rdx
    xor %eax, %eax
    pop %rbx
    ret
1:  cmp $1, %rax
    jne 2f
    mov %rsi, %rax
    shl $4, %rax
    add %r8, %rax
    mov 8(%rax), %rdx
    mov (%rax), %rax
    pop %rbx
    ret
2:  mov %rsi, %rax
    shl $4, %rax
    add %r8, %rax
    mov (%rax), %r9
    test %r9, %r9
    jnz 3f
    mov $1, %eax
    xor %edx, %edx
    pop %rbx
    ret
3:  mov 8(%rax), %r10
    mov (%rdi), %rax
    dec %rax
    mov %rax, (%rbx)
    mov %r9, 8(%rbx)
    mov %r10, 16(%rbx)
    mov $6, %eax
    mov %rbx, %rdx
    pop %rbx
    ret
9:  pop %rbx
    jmp hbc_bound_error

# hbc_dyn_to_log: %rax = tag, %rdx = payload -> %rax = 0/1 (the logical
# payload). Only tag 3 is a valid condition: NIL (hk266), integers
# (hk267) and strings are Harbour's type error (clean named exit 1).
hbc_dyn_to_log:
    # Only a logical cell is a valid condition (hk266/hk267); see the
    # linux copy for the failure-mode note.
    @HBC_TAG_KIND@cmp $3, %rax@HBC_TAG_END@
    jne hbc_dynlog_error
    mov %rdx, %rax
    ret

# hbc_dynlog_error: reached via a JUMP, so force 16-byte alignment
# before calling out (noreturn).
hbc_dynlog_error:
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    sub $48, %rsp
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqx_dynlog
    lea .Llogmsg(%rip), %rax
    mov $39, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess
.Lseqx_dynlog:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error

# hbc_dbfstr_error: see the linux copy.
hbc_dbfstr_error:
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    sub $48, %rsp
    lea .Ldbfstrmsg(%rip), %rax
    mov $43, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess

# hbc_dyn_eq: %rax/%rdx = lhs tag/payload, %rcx/%r8 = rhs tag/payload ->
# %rax = 1/0. NIL = NIL is .T.; NIL against a payload is .F. (probes n1-n3;
# string casilla x NIL casilla .F. in both directions - hk147). Two string
# casillas compare by CONTENT with Harbour's prefix rule over the right
# operand's length (hbc_str_eq tail call - hk145; before this fix they
# answered .T. by tag alone, a divergence). A string casilla against an
# integer casilla is Harbour's BASE/1071 "Argument error: =" (hk146,
# dialog hangs headless) - clean named exit 1 via hbc_dyncmp_eq_error,
# registered failure mode, not exact equivalence. Leaf routine.
hbc_dyn_eq:
    @HBC_TAG_KIND@cmp $9, %rax@HBC_TAG_END@
    jne 91f
    xor %eax, %eax
91: @HBC_TAG_KIND@cmp $9, %rcx@HBC_TAG_END@
    jne 92f
    xor %ecx, %ecx
92:
    # tag 4 (owned string) behaves exactly like tag 2 (borrowed string)
    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@
    jne 80f
    mov $2, %eax
80: @HBC_TAG_KIND@cmp $4, %rcx@HBC_TAG_END@
    jne 81f
    mov $2, %ecx
81:
    cmpb $5, %al
    je 50f
    cmpb $5, %cl
    je 50f
    @HBC_TAG_KIND@cmp %rcx, %rax@HBC_TAG_END@
    jne 7f
    @HBC_TAG_KIND@cmp $2, %rax@HBC_TAG_END@
    je 6f
    cmp %r8, %rdx
    jne 8f
9:  mov $1, %eax
    ret
8:  xor %eax, %eax
    ret
6:  mov -8(%rdx), %r10
    mov -8(%r8), %r9
    mov %rdx, %rax
    mov %r8, %rcx
    mov %r9, %r8
    mov %r10, %rdx
    jmp hbc_str_eq
7:  @HBC_TAG_KIND@test %rax, %rax@HBC_TAG_END@
    je 71f
    @HBC_TAG_KIND@cmp $2, %rax@HBC_TAG_END@
    je 72f
    jmp 8b
71: @HBC_TAG_KIND@cmp $2, %rcx@HBC_TAG_END@
    je hbc_dyncmp_eq_error
    jmp 8b
72: @HBC_TAG_KIND@cmp $1, %rcx@HBC_TAG_END@
    je 8b
    jmp hbc_dyncmp_eq_error

50:
    # float arm: both sides must be numbers (tag 0 integer or kind 5 float); heap floats carry bit63
    cmpb $5, %al
    jne 51f
    test %rax, %rax
    js 52f
    movq %rdx, %xmm0
    jmp 53f
52: movsd (%rdx), %xmm0
    jmp 53f
51: @HBC_TAG_KIND@test %rax, %rax@HBC_TAG_END@
    jne 57f
    cvtsi2sd %rdx, %xmm0
53: cmpb $5, %cl
    jne 54f
    test %rcx, %rcx
    js 55f
    movq %r8, %xmm1
    jmp 56f
55: movsd (%r8), %xmm1
    jmp 56f
54: @HBC_TAG_KIND@test %rcx, %rcx@HBC_TAG_END@
    jne 57f
    cvtsi2sd %r8, %xmm1
56: ucomisd %xmm1, %xmm0
    jp 58f
    jne 58f
    mov $1, %eax
    ret
58: xor %eax, %eax
    ret
57:
    @HBC_TAG_KIND@cmp $1, %rax@HBC_TAG_END@
    je 58b
    @HBC_TAG_KIND@cmp $1, %rcx@HBC_TAG_END@
    je 58b
    jmp hbc_dyncmp_eq_error

# hbc_dynxcmp: %rax/%rdx = lhs tag/payload, %rcx/%r8 = rhs tag/payload,
# %r9d = operator (1=<, 2=>, 3=<=, 4=>=) -> %rax = -1/0/1 (signed).
# Ordering between two Dyn casillas (hk148): int x int numerically;
# string x string byte-wise over the right operand's length (hbc_str_cmp
# tail call); string x integer is Harbour's BASE/1073/1075/1074/1076 per
# operator (hk149-hk152 - dialogs hang headless): clean named exit 1 via
# the hbc_dyncmp_*_error stubs, registered failure modes, not exact
# equivalence. A NIL casilla in an ordering comparison is a Harbour
# type error: hbc_type_error (registered failure mode). Leaf routine.
hbc_dynxcmp:
    @HBC_TAG_KIND@cmp $9, %rax@HBC_TAG_END@
    jne 91f
    xor %eax, %eax
91: @HBC_TAG_KIND@cmp $9, %rcx@HBC_TAG_END@
    jne 92f
    xor %ecx, %ecx
92:
    # tag 4 (owned string) behaves exactly like tag 2 (borrowed string)
    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@
    jne 80f
    mov $2, %eax
80: @HBC_TAG_KIND@cmp $4, %rcx@HBC_TAG_END@
    jne 81f
    mov $2, %ecx
81:
    cmpb $5, %al
    je 50f
    cmpb $5, %cl
    je 50f
    @HBC_TAG_KIND@cmp %rcx, %rax@HBC_TAG_END@
    jne 70f
    @HBC_TAG_KIND@test %rax, %rax@HBC_TAG_END@
    jnz 71f
    xor %eax, %eax
    cmp %r8, %rdx
    je 79f
    jl 77f
    mov $1, %eax
    ret
77: mov $-1, %rax
79: ret
71: @HBC_TAG_KIND@cmp $2, %rax@HBC_TAG_END@
    je 72f
    jmp hbc_type_error
72: mov -8(%rdx), %r10
    mov -8(%r8), %r11
    mov %rdx, %rax
    mov %r8, %rcx
    mov %r11, %r8
    mov %r10, %rdx
    jmp hbc_str_cmp
70: @HBC_TAG_KIND@cmp $1, %rax@HBC_TAG_END@
    je hbc_type_error
    @HBC_TAG_KIND@cmp $1, %rcx@HBC_TAG_END@
    je hbc_type_error
    cmp $1, %r9d
    je hbc_dyncmp_lt_error
    cmp $2, %r9d
    je hbc_dyncmp_gt_error
    cmp $3, %r9d
    je hbc_dyncmp_le_error
    jmp hbc_dyncmp_ge_error

50:
    # float arm: both sides must be numbers (tag 0 integer or kind 5 float); heap floats carry bit63
    cmpb $5, %al
    jne 51f
    test %rax, %rax
    js 52f
    movq %rdx, %xmm0
    jmp 53f
52: movsd (%rdx), %xmm0
    jmp 53f
51: @HBC_TAG_KIND@test %rax, %rax@HBC_TAG_END@
    jne 57f
    cvtsi2sd %rdx, %xmm0
53: cmpb $5, %cl
    jne 54f
    test %rcx, %rcx
    js 55f
    movq %r8, %xmm1
    jmp 56f
55: movsd (%r8), %xmm1
    jmp 56f
54: @HBC_TAG_KIND@test %rcx, %rcx@HBC_TAG_END@
    jne 57f
    cvtsi2sd %r8, %xmm1
56: ucomisd %xmm1, %xmm0
    ja 59f
    jb 60f
    xor %eax, %eax
    ret
59: mov $1, %eax
    ret
60: mov $-1, %rax
    ret
57:
    jmp 70b

# hbc_dynxeq_dd: %rax/%rdx = lhs tag/payload, %rcx/%r8 = rhs tag/payload ->
# %rax = 1/0. Harbour's `==` between casillas (hk132/hk133/hk138/hk140):
# NIL x NIL .T., NIL x payload .F., number x number by value, string x
# string the EXACT byte compare (length header at payload-8). Mixed
# number x string raises Harbour's BASE/1070 (hk139/hk139b/hk139c -
# dialog hangs headless): a clean named exit 1, registered failure mode,
# not exact equivalence. Leaf routine: the error path is a noreturn stub.
hbc_dynxeq_dd:
    @HBC_TAG_KIND@cmp $9, %rax@HBC_TAG_END@
    jne 91f
    xor %eax, %eax
91: @HBC_TAG_KIND@cmp $9, %rcx@HBC_TAG_END@
    jne 92f
    xor %ecx, %ecx
92:
    # tag 4 (owned string) behaves exactly like tag 2 (borrowed string)
    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@
    jne 80f
    mov $2, %eax
80: @HBC_TAG_KIND@cmp $4, %rcx@HBC_TAG_END@
    jne 81f
    mov $2, %ecx
81:
    cmpb $5, %al
    je 50f
    cmpb $5, %cl
    je 50f
    @HBC_TAG_KIND@cmp %rcx, %rax@HBC_TAG_END@
    jne 5f
    @HBC_TAG_KIND@cmp $2, %rax@HBC_TAG_END@
    je 2f
    @HBC_TAG_KIND@cmp $1, %rax@HBC_TAG_END@
    je 9f
    cmp %r8, %rdx
    jne 8f
9:  mov $1, %eax
    ret
2:  mov -8(%rdx), %r10
    cmp -8(%r8), %r10
    jne 8f
    xor %r9, %r9
3:  cmp %r10, %r9
    jae 9b
    movzbl (%rdx,%r9), %r11d
    movzbl (%r8,%r9), %eax
    cmp %eax, %r11d
    jne 8f
    inc %r9
    jmp 3b
5:  @HBC_TAG_KIND@cmp $1, %rax@HBC_TAG_END@
    je 8f
    @HBC_TAG_KIND@cmp $1, %rcx@HBC_TAG_END@
    je 8f
    jmp hbc_dynxeq_error
8:  xor %eax, %eax
    ret
50:
    # float arm: both sides must be numbers (tag 0 integer or kind 5 float); heap floats carry bit63
    cmpb $5, %al
    jne 51f
    test %rax, %rax
    js 52f
    movq %rdx, %xmm0
    jmp 53f
52: movsd (%rdx), %xmm0
    jmp 53f
51: @HBC_TAG_KIND@test %rax, %rax@HBC_TAG_END@
    jne 57f
    cvtsi2sd %rdx, %xmm0
53: cmpb $5, %cl
    jne 54f
    test %rcx, %rcx
    js 55f
    movq %r8, %xmm1
    jmp 56f
55: movsd (%r8), %xmm1
    jmp 56f
54: @HBC_TAG_KIND@test %rcx, %rcx@HBC_TAG_END@
    jne 57f
    cvtsi2sd %r8, %xmm1
56: ucomisd %xmm1, %xmm0
    jp 58f
    jne 58f
    mov $1, %eax
    ret
58: xor %eax, %eax
    ret
57:
    @HBC_TAG_KIND@cmp $1, %rax@HBC_TAG_END@
    je 58b
    @HBC_TAG_KIND@cmp $1, %rcx@HBC_TAG_END@
    je 58b
    jmp hbc_dynxeq_error
# hbc_dynxcmp_n: ordering between a Dyn and an integer cell (the cells are Dyn-boxed). A float on either
# side takes the numeric float arm of hbc_dynxcmp; any other non-integer cell keeps the type error the integer
# extraction raised before (NIL, string).
hbc_dynxcmp_n:
    cmpb $5, %al
    je hbc_dynxcmp
    cmpb $5, %cl
    je hbc_dynxcmp
    @HBC_TAG_KIND@cmp $9, %rax@HBC_TAG_END@
    je 1f
    @HBC_TAG_KIND@test %rax, %rax@HBC_TAG_END@
    jne hbc_type_error
1:  @HBC_TAG_KIND@cmp $9, %rcx@HBC_TAG_END@
    je 2f
    @HBC_TAG_KIND@test %rcx, %rcx@HBC_TAG_END@
    jne hbc_type_error
2:  jmp hbc_dynxcmp

# hbc_type_error: NIL used as a number at runtime. Reached via a JUMP from
# hbc_dyn_to_i64, so force 16-byte alignment before calling out (noreturn).
hbc_objnil_error:
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_objnil
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    sub $48, %rsp
    lea .Lobjnilmsg(%rip), %rax
    mov $21, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess

hbc_objdyn_error:
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_objdyn
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    sub $48, %rsp
    lea .Lobjdymsg(%rip), %rax
    mov $28, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess


hbc_divarg_error:
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_divarg
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    sub $48, %rsp
    lea .Ldivargmsg(%rip), %rax
    mov $18, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess

hbc_strarg_error:
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_strarg
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    sub $48, %rsp
    lea .Lstrargmsg(%rip), %rax
    mov $18, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess

hbc_type_error:
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_type
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    sub $48, %rsp
    lea .Ltypemsg(%rip), %rax
    mov $33, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess

# hbc_bound_error: array index outside 1..=n at runtime (noreturn). Same
# wording as the linux helper; exit code 1 via ExitProcess.
hbc_bound_error:
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_bound
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    lea .Lboundmsg(%rip), %rax
    mov $26, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess

# hbc_div0_error: division by zero at runtime (noreturn). Same wording as
# the linux helper; exit code 1 via ExitProcess.
hbc_div0_error:
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_div0
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    lea .Ldiv0msg(%rip), %rax
    mov $24, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess

hbc_persistent_scalar_limit:
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    sub $48, %rsp
    lea .Lpersistmsg(%rip), %rax
    mov $59, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess

hbc_static_overflow:
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    sub $48, %rsp
    lea .Lstaticovmsg(%rip), %rax
    mov $48, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess

hbc_inc_overflow:
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    sub $48, %rsp
    lea .Lincmsg(%rip), %rax
    mov $50, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess

hbc_space_range_error:
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    sub $48, %rsp
    lea .Lspace_range_msg(%rip), %rax
    mov $40, %edx
    call hbc_print_str
    jmp hbc_panic_exit

# hbc_f64range_error: same wording as the linux helper; exit code 1.
hbc_f64range_error:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    lea .Lf64rangemsg(%rip), %rax
    mov $32, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess

# hbc_round: %xmm0 = n, %rdi = d (i64, sign kept) -> %xmm0 = rounded value,
# %rdi = PACKED metadata (dec low16 | length<<16).
# Clean-room implementation, designed from the black-box oracle spec only
# (round-oracle-spec, 2146 cases; no Harbour sources read): scale by 10^|d|
# (exact table to 22, repeated squaring beyond), lift by one ulp factor
# (1+2^-52), round half away from zero, unscale. dec' = max(d,0); length 20
# when v > 9999999999.0 or v < -999999999.0, else 10. d > 308: 10^d
# overflows to +Inf and the natural chain yields NaN (oracle H_0676: a
# non-finite result that every Str width renders as stars). d < -308:
# copysign(0,n) (UNVERIFIED: outside the measured zone; the formula's
# limit). No GPL-derived constants or code.
hbc_round:
    cmp $-308, %rdi
    jl .Lround_zero
    mov %rdi, %rax
    neg %rax
    cmovs %rdi, %rax
    cmp $22, %rax
    ja .Lround_bigp
    lea .Lround_pow10(%rip), %rcx
    movsd (%rcx,%rax,8), %xmm2
    jmp .Lround_scale
.Lround_bigp:
    movsd .Lround_one(%rip), %xmm2
    movsd .Lround_ten(%rip), %xmm3
.Lround_powl:
    test $1, %al
    jz .Lround_pown
    mulsd %xmm3, %xmm2
.Lround_pown:
    mulsd %xmm3, %xmm3
    shr $1, %rax
    jne .Lround_powl
.Lround_scale:
    sub $16, %rsp
    movsd %xmm2, (%rsp)
    test %rdi, %rdi
    js .Lround_negd
    mulsd %xmm2, %xmm0
    jmp .Lround_lift
.Lround_negd:
    divsd %xmm2, %xmm0
.Lround_lift:
    movsd .Lround_lift1(%rip), %xmm3
    mulsd %xmm3, %xmm0
    movq %xmm0, %r10
    movabs $-9223372036854775808, %rax
    and %rax, %r10
    movq %xmm0, %rcx
    movabs $9223372036854775807, %rax
    and %rax, %rcx
    movq %rcx, %xmm1
    addsd .Lround_half(%rip), %xmm1
    movsd .Lround_big62(%rip), %xmm2
    ucomisd %xmm2, %xmm1
    jae .Lround_huger
    cvttsd2siq %xmm1, %rax
    cvtsi2sdq %rax, %xmm2
    jmp .Lround_sign
.Lround_huger:
    movaps %xmm1, %xmm2
.Lround_sign:
    movq %xmm2, %rax
    or %r10, %rax
    movq %rax, %xmm2
    movsd (%rsp), %xmm1
    add $16, %rsp
    test %rdi, %rdi
    js .Lround_mulp
    divsd %xmm1, %xmm2
    jmp .Lround_meta
.Lround_mulp:
    mulsd %xmm1, %xmm2
.Lround_meta:
    movaps %xmm2, %xmm0
    xor %eax, %eax
    test %rdi, %rdi
    js .Lround_len
    mov %rdi, %rax
    cmp $65535, %rax
    jbe .Lround_len
    mov $65535, %eax
.Lround_len:
    movsd .Lround_lenmax(%rip), %xmm2
    ucomisd %xmm2, %xmm0
    ja .Lround_l20
    movsd .Lround_lenmin(%rip), %xmm3
    ucomisd %xmm0, %xmm3
    ja .Lround_l20
    mov $10, %edi
    jmp .Lround_pack
.Lround_l20:
    mov $20, %edi
.Lround_pack:
    shl $16, %rdi
    or %rdi, %rax
    mov %rax, %rdi
    ret
.Lround_zero:
    movq %xmm0, %rax
    movabs $-9223372036854775808, %r10
    and %r10, %rax
    movq %rax, %xmm0
    xor %eax, %eax
    mov $10, %edi
    shl $16, %rdi
    or %rdi, %rax
    mov %rax, %rdi
    ret

# hbc_round_arg_error: Round with a non-numeric argument or fewer than two
# arguments. Harbour raises a recoverable Argument error; the caught value's
# description is the string "Argument error" (oracle K/L sections). Without
# an enclosing BEGIN SEQUENCE/TRY: clean exit 1 (Harbour opens a dialog;
# registered failure-mode difference).
hbc_round_arg_error:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_roundarg
    lea .Lroundargmsg(%rip), %rax
    mov $15, %edx
    mov %rax, %rcx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess
.Lseqt_roundarg:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error

# hbc_val_arg_error: clean-room Val Argument error (see the Linux twin;
# oracle C/D sections). UNVERIFIED on Windows in this package (no Wine).
hbc_val_arg_error:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_valarg
    lea .Lroundargmsg(%rip), %rax
    mov $15, %edx
    mov %rax, %rcx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess
.Lseqt_valarg:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error

# hbc_atokens_arg_error: clean-room hb_ATokens Argument error (see the
# Linux twin). UNVERIFIED on Windows in this package (no Wine).
hbc_atokens_arg_error:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_atokensarg
    lea .Lroundargmsg(%rip), %rax
    mov $15, %edx
    mov %rax, %rcx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess
.Lseqt_atokensarg:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error

# Release only logically freed blocks, not live registry entries.
hbc_str_cache_flush:
    push %rbp
    mov %rsp, %rbp
    push %r12
    push %r13
    sub $48, %rsp
    mov $-7, %r12
    lea hbc_str_cache(%rip), %r13
.Lcache_flush_w_next:
    mov (%r13,%r12,8), %r8
    movq $0, (%r13,%r12,8)
    test %r8, %r8
    jz .Lcache_flush_w_skip
    mov %r8, -32(%rbp)
    call GetProcessHeap
    mov %rax, %rcx
    xor %edx, %edx
    mov -32(%rbp), %r8
    call HeapFree
    test %rax, %rax
    jz hbc_os_bad
.Lcache_flush_w_skip:
    inc %r12
    cmp $-5, %r12
    jne .Lcache_flush_w_cont
    xor %r12d, %r12d
.Lcache_flush_w_cont:
    cmp $16, %r12
    jl .Lcache_flush_w_next
    add $48, %rsp
    movq $0, -64(%r13)
    pop %r13
    pop %r12
    pop %rbp
    ret

# ---- dynamic array heap (kernel32 Heap API) ----
# hbc_alloc: rdi = bytes -> rax = base. HeapAlloc failure returns NULL.
hbc_alloc:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    mov %rdi, %r8
    mov %rdi, 32(%rsp)
    call GetProcessHeap
    mov %rax, %rcx
    xor %edx, %edx
    call HeapAlloc
    test %rax, %rax
    jz hbc_oom
@REG_ALLOC_W@    incq hbc_mem_allocs(%rip)
    leave
    ret

# hbc_oom / hbc_asize_neg: print the message, exit 1 (noreturn)
# Entered via a conditional JUMP, not a call: the stack alignment at entry
# is the caller's, so force 16-byte alignment explicitly before calling out.
hbc_oom:
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    sub $48, %rsp
    lea .Loommsg(%rip), %rax
    mov $14, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess

hbc_asize_neg:
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_asize
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    sub $48, %rsp
    lea .Lasizenegmsg(%rip), %rax
    mov $21, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess

# hbc_len_error: len() of a NIL slot (noreturn) - see the linux copy.
hbc_len_error:
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    sub $48, %rsp
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqx_len
    lea .Llenerrmsg(%rip), %rax
    mov $20, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess
.Lseqx_len:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error

# hbc_param_error: see the linux copy.
hbc_param_error:
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    sub $48, %rsp
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqx_param
    lea .Lparamerrmsg(%rip), %rax
    mov $22, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess
.Lseqx_param:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error

# hbc_aadd_error / hbc_asize_error: see the linux copies.
hbc_snil_error:
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    sub $48, %rsp
    lea .Lsnilmsg(%rip), %rax
    mov $47, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess

hbc_dyncmp_eq_error:
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    sub $48, %rsp
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_dyncmp_eq
    lea .Ldyncmpeqmsg(%rip), %rax
    mov $18, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess
.Lseqt_dyncmp_eq:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error

hbc_dyncmp_ne_error:
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    sub $48, %rsp
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_dyncmp_ne
    lea .Ldyncmpnemsg(%rip), %rax
    mov $19, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess
.Lseqt_dyncmp_ne:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error

# hbc_dynxeq_error: numeric casilla compared against a string under `==`
# (noreturn). Harbour raises BASE/1070 "Argument error: ==" (hk139/
# hk139b/hk139c, dialogs that hang headless) - clean named exit 1 here,
# registered failure mode, same error condition.
hbc_dynxeq_error:
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    sub $48, %rsp
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_dynxeq
    lea .Ldynxeqmsg(%rip), %rax
    mov $19, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess
.Lseqt_dynxeq:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error

# hbc_swxeq_nil_error: a NIL casilla reaches a SWITCH selector (noreturn).
# Harbour raises BASE/3104 "Argument error: SWITCH" (oracle sw-nil-oth:
# fails at entry, before any comparison; dialog hangs headless) - clean
# named exit 1 here, registered failure mode, same error condition.
hbc_swxeq_nil_error:
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    sub $48, %rsp
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqx_swxeq_nil
    lea .Lswxnilmsg(%rip), %rax
    mov $23, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess
.Lseqx_swxeq_nil:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error

hbc_dyncmp_lt_error:
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    sub $48, %rsp
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_dyncmp_lt
    lea .Ldyncmpltmsg(%rip), %rax
    mov $18, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess
.Lseqt_dyncmp_lt:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error

hbc_dyncmp_gt_error:
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    sub $48, %rsp
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_dyncmp_gt
    lea .Ldyncmpgtmsg(%rip), %rax
    mov $18, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess
.Lseqt_dyncmp_gt:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error

hbc_dyncmp_le_error:
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    sub $48, %rsp
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_dyncmp_le
    lea .Ldyncmplemsg(%rip), %rax
    mov $19, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess
.Lseqt_dyncmp_le:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error

hbc_dyncmp_ge_error:
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    sub $48, %rsp
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqt_dyncmp_ge
    lea .Ldyncmpgemsg(%rip), %rax
    mov $19, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess
.Lseqt_dyncmp_ge:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error

hbc_arracc_error:
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    sub $48, %rsp
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqx_arracc
    lea .Larraccmsg(%rip), %rax
    mov $29, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess
.Lseqx_arracc:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error

hbc_aadd_error:
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    sub $48, %rsp
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqx_aadd
    lea .Laadderrmsg(%rip), %rax
    mov $21, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess
.Lseqx_aadd:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error
hbc_asize_error:
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    sub $48, %rsp
    cmpq $0, hbc_seq_edepth(%rip)
    jne .Lseqx_asize
    lea .Lasizeerrmsg(%rip), %rax
    mov $22, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess
.Lseqx_asize:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error

# hbc_free: rdi = data pointer (non-null), rsi = element size (unused:
# HeapFree needs the base pointer, not the length).
hbc_free:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
@REG_FREE_W@    sub $8, %rdi
    mov %rdi, %r8
    call GetProcessHeap
    mov %rax, %rcx
    xor %edx, %edx
    call HeapFree
    # HeapFree result: nonzero on success - a registry match alone does
    # not prove the OS released the block.
    test %rax, %rax
    jz hbc_os_bad
    incq hbc_mem_frees(%rip)
    leave
    ret

# hbc_freestr: rdi = string data pointer (non-null). String layout:
# capacity at -16(%rdi), length at -8(%rdi); HeapFree needs only the
# base (rdi-16), but the registry snippet validates 16 + cap.
hbc_freestr:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
@REG_SFREE_W@    mov -16(%rdi), %rsi
    cmp $1048576, %rsi
    ja .Lstr_release_w
    add $16, %rsi
    lea hbc_str_cache(%rip), %r11
    mov -64(%r11), %rax
    add %rsi, %rax
    cmp $1048832, %rax
    ja .Lstr_release_w
    cmp $65552, %rsi
    ja .Lstr_free_large_w
    mov -16(%rdi), %rcx
    and $7, %ecx
    shl $4, %rcx
    lea (%r11,%rcx), %rcx
    jmp .Lstr_free_slots_w
.Lstr_free_large_w:
    lea -56(%r11), %rcx
.Lstr_free_slots_w:
    cmpq $0, (%rcx)
    je .Lstr_free_keep_w
    add $8, %rcx
    cmpq $0, (%rcx)
    jne .Lstr_release_w
.Lstr_free_keep_w:
    mov %rax, -64(%r11)
    lea -16(%rdi), %rax
    mov %rax, (%rcx)
    incq hbc_mem_frees(%rip)
    leave
    ret
.Lstr_release_w:
    sub $16, %rdi
    mov %rdi, %r8
    call GetProcessHeap
    mov %rax, %rcx
    xor %edx, %edx
    call HeapFree
    test %rax, %rax
    jz hbc_os_bad
    incq hbc_mem_frees(%rip)
    leave
    ret

# hbc_hfreeblock: rdi = hash block data pointer (non-null). Frees the
# whole block: buckets (cap*4B) + next (cap*4B) + 16-byte header
# [flags @0][capacity @8] + entries (cap*32B), so the block base is
# rdi-16-cap*8 (HeapFree needs the base, not the length; the registry
# snippet computes and checks the recorded size).
hbc_hfreeblock:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
@REG_HFREE_W@    mov -8(%rdi), %rax
    shl $3, %rax
    lea -16(%rdi), %rdi
    sub %rax, %rdi
    mov %rdi, %r8
    call GetProcessHeap
    mov %rax, %rcx
    xor %edx, %edx
    call HeapFree
    test %rax, %rax
    jz hbc_os_bad
    incq hbc_mem_frees(%rip)
    leave
    ret

@REG_BAD_W@# hbc_os_bad: HeapFree reported failure (noreturn). Entered via JUMP.
hbc_os_bad:
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    sub $48, %rsp
    lea .Losbadmsg(%rip), %rax
    mov $31, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess

# hbc_free2: rdi = outer data pointer (non-null), rsi = outer length.
hbc_free2:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    sub $56, %rsp
    mov %rdi, %rbx
    mov %rsi, %r12
    xor %r13, %r13
71: cmp %r12, %r13
    jge 72f
    mov %r13, %rax
    shl $4, %rax
    mov (%rbx,%rax), %rdi
    test %rdi, %rdi
    jz 73f
    mov 8(%rbx,%rax),%rdx
    call hbc_float_cells_release
    mov $16, %esi
    call hbc_free
73: inc %r13
    jmp 71b
72: mov %rbx, %rdi
    mov $16, %esi
    call hbc_free
    add $56, %rsp
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret

# hbc_dfree: rdi = Dyn-cell array data pointer (non-null), rsi = live
# element count (ains piece 1a). Frees each owned payload (tag 4 string
# copy) then the block itself. Tag 6 (owned subarray) has no cells in
# piece 1a; piece 1b extends the walk recursively with the child length
# from the subarray's own header.
hbc_dfree:
    push %rbx
    push %r12
    push %r13
    mov %rdi, %rbx
    mov %rsi, %r12
    xor %r13, %r13
881: cmp %r12, %r13
    jge 882f
    mov %r13, %rax
    shl $4, %rax
    mov (%rbx,%rax), %rcx
    cmp $5, %cl
    jne .Ldfree_not_float
    test %rcx, %rcx
    jns 883f
    jmp .Ldfree_owned
.Ldfree_not_float:
    @HBC_TAG_KIND@cmp $8, %rcx@HBC_TAG_END@
    jne .Ldfree_not_array
    mov 8(%rbx,%rax), %rdi
    test %rdi, %rdi
    jz 883f
    mov -8(%rdi), %rsi
    call hbc_dfree
    jmp 883f
.Ldfree_not_array:
    @HBC_TAG_KIND@cmp $4, %rcx@HBC_TAG_END@
    jne 883f
.Ldfree_owned:
    mov 8(%rbx,%rax), %rdi
    test %rdi, %rdi
    jz 883f
    call hbc_freestr
883: inc %r13
    jmp 881b
882: mov %rbx, %rdi
    mov $16, %esi
    call hbc_free
    pop %r13
    pop %r12
    pop %rbx
    ret

# hbc_darrclone: rdi = Dyn-cell array DATA pointer (tag-8 payload, live
# count at -8). Deep clone of owned Dyn cells: scalar cells copy verbatim,
# owned tag-8 child arrays recurse, owned string cells (tag 4) and owned
# float cells are re-created so the clone
# owns its payloads independently. Returns rax = new data pointer; the
# caller owns it. Used by Break(Dyn) so the exception entry never shares
# the source slot's array.
hbc_darrclone:
    push %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    mov %rdi, %rbx
    mov -8(%rbx), %r12
    mov %r12, %rdi
    shl $4, %rdi
    add $8, %rdi
    call hbc_alloc
    mov %r12, (%rax)
    add $8, %rax
    mov %rax, %r13
    xor %r14, %r14
.Ldacl_loop:
    cmp %r12, %r14
    jge .Ldacl_done
    mov %r14, %rax
    shl $4, %rax
    mov (%rbx,%rax), %rcx
    mov 8(%rbx,%rax), %rdx
    mov %rcx, %rax
    call hbc_float_clone
    @HBC_TAG_KIND@cmp $8, %rax@HBC_TAG_END@
    jne .Ldacl_not_array
    mov %rdx, %rdi
    call hbc_darrclone
    mov %rax, %rdx
    mov $8, %eax
    jmp .Ldacl_store
.Ldacl_not_array:
    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@
    jne .Ldacl_store
    mov %rdx, %rdi
    mov -8(%rdx), %rsi
    call hbc_strcpy
    mov %rax, %rdx
    mov $4, %eax
.Ldacl_store:
    mov %r14, %rcx
    shl $4, %rcx
    mov %rax, (%r13,%rcx)
    mov %rdx, 8(%r13,%rcx)
    inc %r14
    jmp .Ldacl_loop
.Ldacl_done:
    mov %r13, %rax
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret

# hbc_rfree: rdi = block of (ptr,len) pairs, rsi = pair count, rdx =
# pair-levels (>= 2). Same generic recursive free as the SysV helper.
hbc_rfree:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    sub $48, %rsp
    mov %rdi, %rbx
    mov %rsi, %r12
    mov %rdx, %r14
    xor %r13, %r13
71: cmp %r12, %r13
    jge 72f
    mov %r13, %rax
    shl $4, %rax
    mov (%rbx,%rax), %rdi
    test %rdi, %rdi
    jz 73f
    mov 8(%rbx,%rax), %rsi
    cmp $2, %r14
    je 74f
    lea -1(%r14), %rdx
    call hbc_rfree
    jmp 73f
74: call hbc_free2
73: inc %r13
    jmp 71b
72: mov %rbx, %rdi
    mov $16, %esi
    call hbc_free
    add $48, %rsp
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret

# hbc_aadd: rdi = slot address (ptr,len), rsi = element size (8 or 16),
# rdx = pointer to the new element. A failed allocation leaves the old
# block and the slot untouched.
hbc_aadd:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    sub $48, %rsp
    mov %rdi, %rbx
    mov %rsi, %r14
    mov %rdx, %r12
    mov (%rbx), %r13
    xor %ecx, %ecx
    test %r13, %r13
    jz 51f
    mov -8(%r13), %rcx
51: cmp 8(%rbx), %rcx
    jg 54f
    mov $4, %eax
    test %rcx, %rcx
    jz 52f
    lea (%rcx,%rcx), %rax
52: mov $0x2000000000000000, %rdx
    cmp %rdx, %rax
    jae hbc_oom
    mov %rcx, -40(%rbp)
    mov %rax, -48(%rbp)
    mov %rax, %rdi
    imul %r14, %rdi
    jo hbc_oom
    add $8, %rdi
    jc hbc_oom
    call hbc_alloc
    mov -48(%rbp), %rdx
    mov %rdx, (%rax)
    test %r13, %r13
    jz 53f
    mov 8(%rbx), %r8
    xor %r9, %r9
55: cmp %r8, %r9
    jge 56f
    mov %r9, %r10
    imul %r14, %r10
    mov (%r13,%r10), %rcx
    mov %rcx, 8(%rax,%r10)
    cmp $16, %r14
    jne 57f
    mov 8(%r13,%r10), %rcx
    mov %rcx, 16(%rax,%r10)
57: inc %r9
    jmp 55b
56: mov %rax, -40(%rbp)
    mov %r13, %rdi
    mov %r14, %rsi
    call hbc_free
    mov -40(%rbp), %rax
53: add $8, %rax
    mov %rax, (%rbx)
    mov %rax, %r13
54: mov 8(%rbx), %rcx
    mov %rcx, %r10
    imul %r14, %r10
    mov (%r12), %rax
    mov %rax, (%r13,%r10)
    cmp $16, %r14
    jne 58f
    mov 8(%r12), %rax
    mov %rax, 8(%r13,%r10)
58: inc %rcx
    mov %rcx, 8(%rbx)
    add $48, %rsp
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret

# hbc_asize: rdi = slot address, rsi = new length, rdx = element size,
# rcx = deep flag (1: free removed children on shrink). Grown i64 slots
# read NIL (probe e1); a DArr2 grows with the empty (null, 0) child.
hbc_asize:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $56, %rsp
    mov %rdi, %rbx
    mov %rsi, %r12
    mov %rdx, %r14
    mov %rcx, %r15
    test %r12, %r12
    js hbc_asize_neg
    mov 8(%rbx), %rcx
    cmp %rcx, %r12
    jle 59f
    mov (%rbx), %r13
    xor %edx, %edx
    test %r13, %r13
    jz 61f
    mov -8(%r13), %rdx
61: cmp %rdx, %r12
    jle 63f
    mov $4, %eax
    test %rdx, %rdx
    jz 62f
    lea (%rdx,%rdx), %rax
62: cmp %rax, %r12
    jle 64f
    mov %r12, %rax
64: mov $0x2000000000000000, %r8
    cmp %r8, %rax
    jae hbc_oom
    mov %rdx, -48(%rbp)
    mov %rax, -56(%rbp)
    mov %rax, %rdi
    imul %r14, %rdi
    jo hbc_oom
    add $8, %rdi
    jc hbc_oom
    call hbc_alloc
    mov -56(%rbp), %rdx
    mov %rdx, (%rax)
    mov 8(%rbx), %r8
    test %r13, %r13
    jz 65f
    xor %r9, %r9
66: cmp %r8, %r9
    jge 69f
    mov %r9, %r10
    imul %r14, %r10
    mov (%r13,%r10), %rcx
    mov %rcx, 8(%rax,%r10)
    cmp $16, %r14
    jne 60f
    mov 8(%r13,%r10), %rcx
    mov %rcx, 16(%rax,%r10)
60: inc %r9
    jmp 66b
69: mov %rax, -48(%rbp)
    mov %r13, %rdi
    mov %r14, %rsi
    call hbc_free
    mov -48(%rbp), %rax
65: add $8, %rax
    mov %rax, (%rbx)
    mov %rax, %r13
63: mov 8(%rbx), %rcx
67: cmp %r12, %rcx
    jge 68f
    mov %rcx, %r10
    shl $4, %r10
    cmp $1, %r15
    je 79f
    cmp $3, %r15
    je 79f
    # flat arrays and arrays of strings grow with NIL {1, 0} (probe e1;
    # hk13/hk14 for the string array: grown casillas read NIL)
    movq $1, (%r13,%r10)
    movq $0, 8(%r13,%r10)
    jmp 74f
79: # a DArr2 grows with the empty child (null, 0) - m-probes, unchanged
    movq $0, (%r13,%r10)
    movq $0, 8(%r13,%r10)
74: inc %rcx
    jmp 67b
68: mov %r12, 8(%rbx)
    jmp 75f
59: # flat shrink releases owned float payloads, never moved cells.
    test %r15,%r15
    jnz 59f
    mov (%rbx),%rdi
    test %rdi,%rdi
    jz 76f
    mov %r12,%rax
    shl $4,%rax
    add %rax,%rdi
    mov 8(%rbx),%rdx
    sub %r12,%rdx
    call hbc_float_cells_release
    jmp 76f
59:
    cmp $2, %r15
    je 80f
    cmp $3, %r15
    je 83f
    test %r15, %r15
    jz 76f
    mov (%rbx), %r13
    mov %r12, -48(%rbp)
77: mov -48(%rbp), %r9
    cmp 8(%rbx), %r9
    jge 76f
    mov %r9, %r10
    shl $4, %r10
    mov (%r13,%r10), %rdi
    test %rdi, %rdi
    jz 78f
    mov 8(%r13,%r10), %rdx
    call hbc_float_cells_release
    mov $16, %esi
    call hbc_free
78: incq -48(%rbp)
    jmp 77b
80: mov (%rbx), %r13
    mov %r12, -48(%rbp)
81: mov -48(%rbp), %r9
    cmp 8(%rbx), %r9
    jge 76f
    mov %r9, %r10
    shl $4, %r10
    @HBC_TAG_KIND@cmpq $2, (%r13,%r10)@HBC_TAG_END@
    jne 82f
    mov 8(%r13,%r10), %rdi
    test %rdi, %rdi
    jz 82f
    call hbc_freestr
82: incq -48(%rbp)
    jmp 81b
    # kind 3: three levels - removed DArr2 children freed with
    # hbc_free2 (their DArr1 children inside); same stack-counter
    # pattern as kind 1.
83: mov (%rbx), %r13
    mov %r12, -48(%rbp)
84: mov -48(%rbp), %r9
    cmp 8(%rbx), %r9
    jge 76f
    mov %r9, %r10
    shl $4, %r10
    mov (%r13,%r10), %rdi
    test %rdi, %rdi
    jz 85f
    mov 8(%r13,%r10), %rsi
    call hbc_free2
85: incq -48(%rbp)
    jmp 84b
76: mov %r12, 8(%rbx)
75: add $56, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret

    .data
    .align 8
hbc_mem_allocs: .quad 0
hbc_mem_frees:  .quad 0
# Cache-local metadata before the unchanged sixteen small slots:
# used physical bytes at -64; two large slots at -56/-48. Linux MT
# maps these to existing unused TLS64/72/80, not the owner pointer120.
    .zero 64
hbc_str_cache: .zero 128

    .text
# --- TRY/CATCH sequence stack -------------------------------------------
# TRY ... CATCH ... END compiles to a landing pad on the sequence stack:
# hbc_seq_push saves the callee-saved registers, rsp/rbp and the handler
# address; the throwable runtime-error helpers and Break() push the value
# on the exception stack and unwind to the innermost pad. FINALLY bodies
# are local subroutines the normal path and the handler both call; a TRY
# without CATCH re-enters hbc_seq_unwind afterwards. 256 pads of 80 bytes (offset 64 saves the receiving trace top, offset 72 the macro frame mark),
# 256 pending exceptions of 16 bytes. Registered limits: the stacks are
# process-global (TRY inside hb_threadStart code is out of this
# increment), and an unwound frame's owned temporaries leak (error paths).
hbc_seq_push_bo:
    movb $1, hbc_seq_nextbo(%rip)
hbc_seq_push:
    mov hbc_seq_depth(%rip), %eax
    cmp $256, %eax
    jae hbc_seq_overflow
    lea hbc_seq_bo(%rip), %r11
    add %rax, %r11
    cmpb $0, hbc_seq_nextbo(%rip)
    setne (%r11)
    jne .Lsp_nob
    incq hbc_seq_edepth(%rip)
.Lsp_nob:
    movb $0, hbc_seq_nextbo(%rip)
    imul $80, %rax
    lea hbc_seq_pads(%rip), %r11
    add %rax, %r11
    mov %rbx, 0(%r11)
    mov %rbp, 8(%r11)
    mov %r12, 16(%r11)
    mov %r13, 24(%r11)
    mov %r14, 32(%r11)
    mov %r15, 40(%r11)
    lea 8(%rsp), %rax
    mov %rax, 48(%r11)
    mov %rdi, 56(%r11)
    mov hbc_trace_top(%rip), %rax
    mov %rax, 64(%r11)
    movq $0, 72(%r11)
    # @SEQ_MACRO_MARK@
    incq hbc_seq_depth(%rip)
    ret

hbc_seq_pop:
    decq hbc_seq_depth(%rip)
    push %rax
    push %r11
    mov hbc_seq_depth(%rip), %eax
    lea hbc_seq_bo(%rip), %r11
    cmpb $0, (%r11,%rax)
    jne .Lspop_bo
    decq hbc_seq_edepth(%rip)
.Lspop_bo:
    pop %r11
    pop %rax
    ret

# --- ArrSet owned-value guard stack (separate from the 256 TRY pads) ---
# The ArrSet string/Dyn store keeps its owned RHS pair across the index
# evaluation, and the index may call code that throws under a user TRY.
# The guard must not consume a TRY pad: it records the sequence depth at
# entry in its own 256-entry stack of 32-byte pads (+0 recorded depth,
# +8 tag, +16 payload). hbc_seq_unwind drains every guard recorded above
# the depth it unwinds to, releasing the pair exactly once; the normal
# path pops the guard before the bounds check.
hbc_aux_push:
    mov hbc_aux_depth(%rip), %eax
    cmp $256, %eax
    jae hbc_seq_overflow
    shl $5, %eax
    lea hbc_aux_pads(%rip), %r11
    add %rax, %r11
    mov hbc_seq_depth(%rip), %rax
    mov %rax, 0(%r11)
    mov %rdi, 8(%r11)
    mov %rsi, 16(%r11)
    movq $0, 24(%r11)
    incq hbc_aux_depth(%rip)
    ret

hbc_aux_pop:
    decq hbc_aux_depth(%rip)
    ret

# hbc_aux_drain: release every guard pad recorded above the current
# hbc_seq_depth. Called from hbc_seq_unwind with the consumed TRY pad
# pointer in %r11 (preserved by the caller). Tag/payload are re-read
# from the pad memory after the release calls, so only %rbx must be
# saved here.
hbc_aux_drain:
    push %rbx
.Lauxdrain:
    mov hbc_aux_depth(%rip), %eax
    test %eax, %eax
    jz .Lauxdone
    dec %eax
    shl $5, %eax
    lea hbc_aux_pads(%rip), %rbx
    add %rax, %rbx
    mov 0(%rbx), %rax
    cmp hbc_seq_depth(%rip), %rax
    jle .Lauxdone
    mov 8(%rbx), %rax
    mov 16(%rbx), %rdx
    decq hbc_aux_depth(%rip)
    call hbc_float_release
    @HBC_TAG_KIND@cmpq $4, 8(%rbx)@HBC_TAG_END@
    jne .Lauxdrain
    mov 16(%rbx), %rdi
    test %rdi, %rdi
    jz .Lauxdrain
    call hbc_freestr
    jmp .Lauxdrain
.Lauxdone:
    pop %rbx
    ret

# hbc_seq_exc_take: -> rax = tag, rdx = payload of the innermost pending
# exception; pops it. Called first thing by a CATCH handler (CatchBind).
hbc_seq_exc_take:
    mov hbc_seq_exc_depth(%rip), %eax
    dec %eax
    mov %eax, hbc_seq_exc_depth(%rip)
    shl $4, %eax
    lea hbc_seq_exc(%rip), %r11
    add %rax, %r11
    mov 0(%r11), %rax
    mov 8(%r11), %rdx
    ret

# hbc_seq_throw_error: rsi = description as a borrowed Dyn string pointer
# (tag 2, length at -8). The caught value IS the description string in
# this increment (the ERROR object lands with the class/tag domain).
hbc_seq_throw_error:
    mov $2, %edi
    jmp hbc_seq_throw_common

# hbc_seq_break: rdi = tag, rsi = payload of the Break() value.
hbc_seq_break:
    jmp hbc_seq_throw_common

hbc_seq_throw_common:
    mov hbc_seq_exc_depth(%rip), %eax
    cmp $256, %eax
    jae hbc_seq_overflow
    shl $4, %eax
    lea hbc_seq_exc(%rip), %r11
    add %rax, %r11
    mov %rdi, 0(%r11)
    mov %rsi, 8(%r11)
    incq hbc_seq_exc_depth(%rip)
hbc_seq_unwind:
    mov hbc_seq_depth(%rip), %eax
    test %eax, %eax
    jz hbc_seq_uncaught
    dec %eax
    mov %eax, hbc_seq_depth(%rip)
    mov hbc_seq_depth(%rip), %ecx
    lea hbc_seq_bo(%rip), %rdx
    cmpb $0, (%rdx,%rcx)
    jne .Lsu_bo
    decq hbc_seq_edepth(%rip)
.Lsu_bo:
    imul $80, %rax
    lea hbc_seq_pads(%rip), %r11
    add %rax, %r11
    push %r11
    push %r11
    call hbc_aux_drain
    pop %r11
    pop %r11
    mov 0(%r11), %rbx
    mov 8(%r11), %rbp
    mov 16(%r11), %r12
    mov 24(%r11), %r13
    mov 32(%r11), %r14
    mov 40(%r11), %r15
    mov 64(%r11), %rax
    mov %rax, hbc_trace_top(%rip)
    # @SEQ_MACRO_UNWIND@
    mov 48(%r11), %rsp
    mov 56(%r11), %r11
    jmp *%r11

# Per-site entries from the throwable helpers.
.Lseqt_bound:
    lea .LseqD_bound(%rip), %rsi
    jmp hbc_seq_throw_error
.Lseqt_div0:
    lea .LseqD_div0(%rip), %rsi
    jmp hbc_seq_throw_error
.Lseqt_type:
    lea .LseqD_type(%rip), %rsi
    jmp hbc_seq_throw_error
.Lseqt_objnil:
    lea .LseqD_objnil(%rip), %rsi
    jmp hbc_seq_throw_error
.Lseqt_objdyn:
    lea .LseqD_objdyn(%rip), %rsi
    jmp hbc_seq_throw_error
.Lseqt_divarg:
    lea .LseqD_divarg(%rip), %rsi
    jmp hbc_seq_throw_error
.Lseqt_strarg:
    lea .LseqD_strarg(%rip), %rsi
    jmp hbc_seq_throw_error
.Lseqt_round:
    lea .LseqD_roundarg(%rip), %rsi
    jmp hbc_seq_throw_error
.Lseqt_asize:
    lea .LseqD_asize(%rip), %rsi
    jmp hbc_seq_throw_error

hbc_seq_uncaught:
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    sub $48, %rsp
    mov hbc_seq_exc_depth(%rip), %eax
    test %eax, %eax
    jz .Lseq_unc_generic
    dec %eax
    mov %eax, hbc_seq_exc_depth(%rip)
    shl $4, %eax
    lea hbc_seq_exc(%rip), %r11
    add %rax, %r11
    mov 0(%r11), %rax
    mov 8(%r11), %r10
    cmp $2, %rax
    jne .Lseq_unc_generic
    mov %r10, %rax
    mov -8(%r10), %rdx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess
.Lseq_unc_generic:
    lea .Lsequncmsg(%rip), %rax
    mov $25, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess

hbc_seq_overflow:
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    sub $48, %rsp
    lea .Lseqovfmsg(%rip), %rax
    mov $28, %edx
    call hbc_print_str
    mov $1, %ecx
    call ExitProcess

    .bss
    .align 8
hbc_seq_depth: .skip 8
hbc_seq_edepth: .skip 8
hbc_seq_nextbo: .skip 8
hbc_seq_bo: .skip 256
hbc_seq_exc_depth: .skip 8
hbc_aux_depth: .skip 8
hbc_seq_pads: .skip 20480
hbc_aux_pads: .skip 8192
hbc_seq_exc: .skip 4096
    .data
@REG_DATA@    .text
"#;

pub(crate) const ARENA_LINUX: &str = r#"
# ---- scope arena (Goose hybrid I2): bump segments + loose list ----
    .bss
    .align 8
hbc_arena_seg:    .quad 0
hbc_arena_off:    .quad 0
hbc_arena_loose:  .quad 0
hbc_arena_marksp: .quad 0
hbc_arena_broken: .quad 0
hbc_arena_bytes:  .quad 0
hbc_arena_markstk: .zero 6144
hbc_arena_ok:     .byte 0
    .data
    .align 8
hbc_arena_on:     .byte 1
    .text
# --- env scan: rdi = initial rsp (argc at (%rdi)); HB_ARENA=off -> on=0 ---
hbc_arena_env_init:
    mov (%rdi), %rax
    lea 16(%rdi,%rax,8), %rsi
    movb $1, hbc_arena_on(%rip)
.Larenv_loop:
    mov (%rsi), %rdi
    test %rdi, %rdi
    je .Larenv_done
    mov (%rdi), %rax
    movabs $0x414e4552415f4248, %rcx   # "HB_ARENA"
    cmp %rcx, %rax
    jne .Larenv_next
    cmpb $61, 8(%rdi)    # '='
    jne .Larenv_next
    cmpb $111, 9(%rdi)   # 'o'
    jne .Larenv_next
    cmpb $102, 10(%rdi)  # 'f'
    jne .Larenv_next
    cmpb $102, 11(%rdi)  # 'f'
    jne .Larenv_next
    movb $0, hbc_arena_on(%rip)
    jmp .Larenv_done
.Larenv_next:
    add $8, %rsi
    jmp .Larenv_loop
.Larenv_done:
    cmpb $0, hbc_arena_on(%rip)
    je .Larenv_ret
    # Pre-create the base segment: with an empty arena a mark records
    # seg=NULL, and the rewind would munmap the one segment the next
    # allocation created - per-iteration mmap+munmap churn (b5 probe).
    mov $65536, %rdi
    call hbc_alloc_raw
@REG_ARENA_ALLOC@    movq $0, (%rax)
    movq $65536, 8(%rax)
    mov %rax, hbc_arena_seg(%rip)
    movq $32, hbc_arena_off(%rip)
    addq $65536, hbc_arena_bytes(%rip)
.Larenv_ret:
    ret

# --- mark / enter (same op) ---
hbc_arena_mark:
hbc_arena_enter:
    mov hbc_arena_marksp(%rip), %rax
    cmp $256, %rax
    jae .Larmark_ovf
    lea (%rax,%rax,2), %r8
    lea hbc_arena_markstk(%rip), %rcx
    lea (%rcx,%r8,8), %r8
    mov hbc_arena_seg(%rip), %rdx
    mov %rdx, (%r8)
    mov hbc_arena_off(%rip), %rdx
    mov %rdx, 8(%r8)
    mov hbc_arena_loose(%rip), %rdx
    mov %rdx, 16(%r8)
    inc %rax
    mov %rax, hbc_arena_marksp(%rip)
    ret
.Larmark_ovf:
    incq hbc_arena_broken(%rip)
    ret

# --- rewind / leave (same op) ---
hbc_arena_rewind:
hbc_arena_leave:
    mov hbc_arena_broken(%rip), %rax
    test %rax, %rax
    jz .Larw_normal
    decq hbc_arena_broken(%rip)
    ret
.Larw_normal:
    mov hbc_arena_marksp(%rip), %rax
    test %rax, %rax
    je .Larw_ret
    dec %rax
    mov %rax, hbc_arena_marksp(%rip)
    lea (%rax,%rax,2), %r8
    lea hbc_arena_markstk(%rip), %rcx
    lea (%rcx,%r8,8), %r8
    mov (%r8), %r9        # marked seg (r9 survives syscall)
    mov 8(%r8), %r10      # marked off (r10 survives syscall)
    # marked loose is re-read from the entry: syscall clobbers r11
.Larw_loose:
    mov hbc_arena_loose(%rip), %rdi
    cmp 16(%r8), %rdi
    je .Larw_segs
    mov (%rdi), %rcx
    mov %rcx, hbc_arena_loose(%rip)
    mov 8(%rdi), %rsi
    sub %rsi, hbc_arena_bytes(%rip)
    mov $11, %eax
    syscall
    test %rax, %rax
    jnz hbc_os_bad
    jmp .Larw_loose
.Larw_segs:
    mov hbc_arena_seg(%rip), %rdi
.Larw_segloop:
    cmp %r9, %rdi
    je .Larw_set
    mov (%rdi), %rcx
    mov %rcx, hbc_arena_seg(%rip)
    mov 8(%rdi), %rsi
    sub %rsi, hbc_arena_bytes(%rip)
    mov $11, %eax
    syscall
    test %rax, %rax
    jnz hbc_os_bad
    mov hbc_arena_seg(%rip), %rdi
    jmp .Larw_segloop
.Larw_set:
    mov %r10, hbc_arena_off(%rip)
.Larw_ret:
    ret

# --- aalloc: rdi=size -> rax ---
hbc_aalloc:
    add $15, %rdi
    and $-16, %rdi
    cmpq $0, hbc_arena_marksp(%rip)
    je hbc_alloc
    cmpb $0, hbc_arena_on(%rip)
    je .Lara_loose
    mov hbc_arena_bytes(%rip), %rax
    cmp $268435456, %rax
    ja .Lara_loose
    cmp $65504, %rdi
    ja .Lara_loose
    mov hbc_arena_seg(%rip), %rcx
    test %rcx, %rcx
    je .Lara_newseg
    mov hbc_arena_off(%rip), %rax
    lea (%rax,%rdi), %rdx
    cmp $65536, %rdx
    ja .Lara_newseg
    mov %rdx, hbc_arena_off(%rip)
    add %rax, %rcx
    mov %rcx, %rax
    ret
.Lara_newseg:
    push %rdi
    mov $65536, %rdi
    call hbc_alloc_raw
@REG_ARENA_ALLOC@    pop %rdi
    mov hbc_arena_seg(%rip), %rcx
    mov %rcx, (%rax)
    movq $65536, 8(%rax)
    mov %rax, hbc_arena_seg(%rip)
    addq $65536, hbc_arena_bytes(%rip)
    lea 32(%rdi), %rcx
    mov %rcx, hbc_arena_off(%rip)
    add $32, %rax
    ret
.Lara_loose:
    push %rdi
    lea 16(%rdi), %rdi
    call hbc_alloc_raw
@REG_ARENA_ALLOC@    pop %rdi
    mov hbc_arena_loose(%rip), %rcx
    mov %rcx, (%rax)
    lea 16(%rdi), %rcx
    mov %rcx, 8(%rax)
    mov %rax, hbc_arena_loose(%rip)
    add %rcx, hbc_arena_bytes(%rip)
    add $16, %rax
    ret

# --- process-exit teardown: release every segment and loose block so the
# arena never shows as a leak (HB_MEMCHECK balance, t1618) ---
hbc_arena_flush:
.Larf_segloop:
    mov hbc_arena_seg(%rip), %rdi
    test %rdi, %rdi
    je .Larf_looseloop
    mov (%rdi), %rcx
    mov %rcx, hbc_arena_seg(%rip)
    mov 8(%rdi), %rsi
    sub %rsi, hbc_arena_bytes(%rip)
    mov $11, %eax
    syscall
    test %rax, %rax
    jnz hbc_os_bad
    jmp .Larf_segloop
.Larf_looseloop:
    mov hbc_arena_loose(%rip), %rdi
    test %rdi, %rdi
    je .Larf_done
    mov (%rdi), %rcx
    mov %rcx, hbc_arena_loose(%rip)
    mov 8(%rdi), %rsi
    sub %rsi, hbc_arena_bytes(%rip)
    mov $11, %eax
    syscall
    test %rax, %rax
    jnz hbc_os_bad
    jmp .Larf_looseloop
.Larf_done:
    movq $0, hbc_arena_off(%rip)
    movq $0, hbc_arena_marksp(%rip)
    ret

"#;

pub(crate) const ARENA_WINDOWS: &str = r#"
# ---- scope arena (Goose hybrid I2): bump segments + loose list ----
    .bss
    .align 8
hbc_arena_seg:    .quad 0
hbc_arena_off:    .quad 0
hbc_arena_loose:  .quad 0
hbc_arena_marksp: .quad 0
hbc_arena_broken: .quad 0
hbc_arena_bytes:  .quad 0
hbc_arena_markstk: .zero 6144
hbc_arena_ok:     .byte 0
hbc_arena_envbuf: .zero 16
    .data
    .align 8
hbc_arena_on:     .byte 1
    .section .rdata,"r"
hbc_arena_envname: .asciz "HB_ARENA"
    .text
# hbc_arena_free_base: rdi = base to HeapFree
hbc_arena_free_base:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    mov %rdi, 32(%rsp)
    call GetProcessHeap
    mov %rax, %rcx
    xor %edx, %edx
    mov 32(%rsp), %r8
    call HeapFree
    leave
    ret

# env: HB_ARENA=off -> on=0
hbc_arena_env_init:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    movb $1, hbc_arena_on(%rip)
    lea hbc_arena_envname(%rip), %rcx
    lea hbc_arena_envbuf(%rip), %rdx
    mov $16, %r8d
    call GetEnvironmentVariableA
    cmp $3, %rax
    jne .Larenvw_done
    lea hbc_arena_envbuf(%rip), %rdx
    cmpb $111, (%rdx)
    jne .Larenvw_done
    cmpb $102, 1(%rdx)
    jne .Larenvw_done
    cmpb $102, 2(%rdx)
    jne .Larenvw_done
    movb $0, hbc_arena_on(%rip)
.Larenvw_done:
    cmpb $0, hbc_arena_on(%rip)
    je .Larenvw_ret
    mov $65536, %edi
    call hbc_alloc
@REG_ARENA_ALLOC@    movq $0, (%rax)
    movq $65536, 8(%rax)
    mov %rax, hbc_arena_seg(%rip)
    movq $32, hbc_arena_off(%rip)
    addq $65536, hbc_arena_bytes(%rip)
.Larenvw_ret:
    leave
    ret

# mark / enter (pure memory, no Win32)
hbc_arena_mark:
hbc_arena_enter:
    mov hbc_arena_marksp(%rip), %rax
    cmp $256, %rax
    jae .Larmarkw_ovf
    lea (%rax,%rax,2), %r8
    lea hbc_arena_markstk(%rip), %rcx
    lea (%rcx,%r8,8), %r8
    mov hbc_arena_seg(%rip), %rdx
    mov %rdx, (%r8)
    mov hbc_arena_off(%rip), %rdx
    mov %rdx, 8(%r8)
    mov hbc_arena_loose(%rip), %rdx
    mov %rdx, 16(%r8)
    inc %rax
    mov %rax, hbc_arena_marksp(%rip)
    ret
.Larmarkw_ovf:
    incq hbc_arena_broken(%rip)
    ret

# rewind / leave: marked values on the frame (Win32 calls clobber volatiles)
hbc_arena_rewind:
hbc_arena_leave:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    mov hbc_arena_broken(%rip), %rax
    test %rax, %rax
    jz .Larww_normal
    decq hbc_arena_broken(%rip)
    jmp .Larww_done
.Larww_normal:
    mov hbc_arena_marksp(%rip), %rax
    test %rax, %rax
    je .Larww_done
    dec %rax
    mov %rax, hbc_arena_marksp(%rip)
    lea (%rax,%rax,2), %r8
    lea hbc_arena_markstk(%rip), %rcx
    lea (%rcx,%r8,8), %r8
    mov (%r8), %rcx
    mov %rcx, -8(%rbp)
    mov 8(%r8), %rcx
    mov %rcx, -16(%rbp)
    mov 16(%r8), %rcx
    mov %rcx, -24(%rbp)
.Larww_loose:
    mov hbc_arena_loose(%rip), %rdi
    cmp -24(%rbp), %rdi
    je .Larww_segs
    mov (%rdi), %rcx
    mov %rcx, hbc_arena_loose(%rip)
    mov 8(%rdi), %rcx
    sub %rcx, hbc_arena_bytes(%rip)
    call hbc_arena_free_base
    jmp .Larww_loose
.Larww_segs:
    mov hbc_arena_seg(%rip), %rdi
.Larww_segloop:
    cmp -8(%rbp), %rdi
    je .Larww_set
    mov (%rdi), %rcx
    mov %rcx, hbc_arena_seg(%rip)
    mov 8(%rdi), %rcx
    sub %rcx, hbc_arena_bytes(%rip)
    call hbc_arena_free_base
    mov hbc_arena_seg(%rip), %rdi
    jmp .Larww_segloop
.Larww_set:
    mov -16(%rbp), %rcx
    mov %rcx, hbc_arena_off(%rip)
.Larww_done:
    leave
    ret

# aalloc: rdi = size -> rax
hbc_aalloc:
    add $15, %rdi
    and $-16, %rdi
    cmpq $0, hbc_arena_marksp(%rip)
    je hbc_alloc
    cmpb $0, hbc_arena_on(%rip)
    je .Laraw_loose
    mov hbc_arena_bytes(%rip), %rax
    cmp $268435456, %rax
    ja .Laraw_loose
    cmp $65504, %rdi
    ja .Laraw_loose
    mov hbc_arena_seg(%rip), %rcx
    test %rcx, %rcx
    je .Laraw_newseg
    mov hbc_arena_off(%rip), %rax
    lea (%rax,%rdi), %rdx
    cmp $65536, %rdx
    ja .Laraw_newseg
    mov %rdx, hbc_arena_off(%rip)
    add %rax, %rcx
    mov %rcx, %rax
    ret
.Laraw_newseg:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    sub $8, %rsp
    mov %rdi, %rbx
    mov $65536, %edi
    call hbc_alloc
@REG_ARENA_ALLOC@    mov hbc_arena_seg(%rip), %rcx
    mov %rcx, (%rax)
    movq $65536, 8(%rax)
    mov %rax, hbc_arena_seg(%rip)
    addq $65536, hbc_arena_bytes(%rip)
    lea 32(%rbx), %rcx
    mov %rcx, hbc_arena_off(%rip)
    add $32, %rax
    add $8, %rsp
    pop %rbx
    pop %rbp
    ret
.Laraw_loose:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    sub $8, %rsp
    mov %rdi, %rbx
    lea 16(%rdi), %rdi
    call hbc_alloc
@REG_ARENA_ALLOC@    mov hbc_arena_loose(%rip), %rcx
    mov %rcx, (%rax)
    lea 16(%rbx), %rcx
    mov %rcx, 8(%rax)
    mov %rax, hbc_arena_loose(%rip)
    add %rcx, hbc_arena_bytes(%rip)
    add $16, %rax
    add $8, %rsp
    pop %rbx
    pop %rbp
    ret

# process-exit teardown (t1618 balance)
hbc_arena_flush:
    push %rbp
    mov %rsp, %rbp
    sub $16, %rsp
.Larfw_segloop:
    mov hbc_arena_seg(%rip), %rdi
    test %rdi, %rdi
    je .Larfw_looseloop
    mov (%rdi), %rcx
    mov %rcx, hbc_arena_seg(%rip)
    mov 8(%rdi), %rcx
    sub %rcx, hbc_arena_bytes(%rip)
    call hbc_arena_free_base
    jmp .Larfw_segloop
.Larfw_looseloop:
    mov hbc_arena_loose(%rip), %rdi
    test %rdi, %rdi
    je .Larfw_done
    mov (%rdi), %rcx
    mov %rcx, hbc_arena_loose(%rip)
    mov 8(%rdi), %rcx
    sub %rcx, hbc_arena_bytes(%rip)
    call hbc_arena_free_base
    jmp .Larfw_looseloop
.Larfw_done:
    movq $0, hbc_arena_off(%rip)
    movq $0, hbc_arena_marksp(%rip)
    leave
    ret

"#;

// Black-box Linux GTSTD oracle: physical cwd without its leading slash;
// root, syscall failure (measured with deleted cwd), and paths of >=264 bytes return empty.
// 263-byte cwd succeeds. Fixed 264-byte syscall buffer measures that boundary
// without truncating a longer path or trusting the shell's PWD variable.
pub(crate) const CURDIR_LINUX_HELPER: &str = r#"
    .text
hbc_curdir_linux:
    push %rbp
    mov %rsp, %rbp
    sub $272, %rsp
    mov $79, %eax
    mov %rsp, %rdi
    mov $264, %esi
    syscall
    test %rax, %rax
    jle .Lcurdir_empty
    cmp $2, %rax
    jb .Lcurdir_empty
    cmpb $47, (%rsp)
    jne .Lcurdir_empty
    lea 1(%rsp), %rdi
    lea -2(%rax), %rsi
    jmp .Lcurdir_copy
.Lcurdir_empty:
    mov %rsp, %rdi
    xor %esi, %esi
.Lcurdir_copy:
    call hbc_strcpy
    leave
    ret
"#;

pub(crate) const CURDIR_DARWIN_HELPER: &str = r#"
    .text
hbc_curdir_linux:
    push %rbp
    mov %rsp, %rbp
    sub $1040, %rsp
    lea .Lcurdir_dot(%rip), %rdi
    xor %esi, %esi
    mov $2, %eax
    syscall
    test %rax, %rax
    js .Lcurdir_empty
    mov %rax, -8(%rbp)
    mov -8(%rbp), %rdi
    mov $50, %esi
    lea -1040(%rbp), %rdx
    mov $72, %eax
    syscall
    mov %rax, -16(%rbp)
    mov -8(%rbp), %rdi
    mov $3, %eax
    syscall
    mov -16(%rbp), %rax
    test %rax, %rax
    jnz .Lcurdir_empty
    lea -1040(%rbp), %r8
    cmpb $47, (%r8)
    jne .Lcurdir_empty
    xor %ecx, %ecx
.Lcurdir_len:
    cmpb $0, (%r8,%rcx)
    je .Lcurdir_len_done
    inc %rcx
    cmp $1040, %rcx
    jae .Lcurdir_empty
    jmp .Lcurdir_len
.Lcurdir_len_done:
    test %rcx, %rcx
    jz .Lcurdir_empty
    lea 1(%r8), %rdi
    mov %rcx, %rsi
    dec %rsi
    jmp .Lcurdir_copy
.Lcurdir_empty:
    mov %rsp, %rdi
    xor %esi, %esi
.Lcurdir_copy:
    call hbc_strcpy
    leave
    ret
.Lcurdir_dot:
    .asciz "."
"#;

// Own packed calendar scalar, YYYYMMDD (zero empty). Not a Harbour Julian
// payload and never exposed as an integer. Order preserves calendar order.
// Parser behavior was measured independently; all digit accumulators wrap
// modulo 2^32, including long runs. No reference implementation imported.
pub(crate) const DATE_PORT_HELPERS: &str = r#"
    .text
# r8d=year, r9d=month, r10d=day -> rax packed scalar, zero invalid.
hbc_date_pack:
    cmp $9999, %r8d
    ja .Ldate_bad
    cmp $1, %r9d
    jb .Ldate_bad
    cmp $12, %r9d
    ja .Ldate_bad
    cmp $1, %r10d
    jb .Ldate_bad
    lea .Ldate_month_lengths(%rip), %r11
    movzbl -1(%r11,%r9), %ecx
    cmp $2, %r9d
    jne .Ldate_day_limit
    mov %r8d, %eax
    test $3, %eax
    jnz .Ldate_day_limit
    xor %edx, %edx
    mov $100, %r11d
    div %r11d
    test %edx, %edx
    jnz .Ldate_leap_limit
    xor %edx, %edx
    mov %r8d, %eax
    mov $400, %r11d
    div %r11d
    test %edx, %edx
    jnz .Ldate_day_limit
.Ldate_leap_limit:
    inc %ecx
.Ldate_day_limit:
    cmp %ecx, %r10d
    ja .Ldate_bad
    imul $10000, %r8d, %eax
    imul $100, %r9d, %ecx
    add %ecx, %eax
    add %r10d, %eax
    ret
.Ldate_bad:
    xor %eax, %eax
    ret
.Ldate_month_lengths:
    .byte 31,28,31,30,31,30,31,31,30,31,30,31

# Year(d): rdi = packed date -> rax = year half; empty (0) answers 0.
hbc_year:
    xor %eax, %eax
    test %rdi, %rdi
    jz .Lyear_done
    mov %rdi, %rax
    xor %edx, %edx
    mov $10000, %r9d
    div %r9
.Lyear_done:
    ret

# Packed civil date -> day number (Howard Hinnant's days_from_civil).
# Years 0..9999 (Harbour admits year 0, a leap year). The year is
# shifted by +400 (one 146097-day era) so every operand stays
# non-negative and truncated division is floor division, also for
# January/February of year 0. rdi = packed -> rax = days.
hbc_date_days:
    push %rbx
    mov %rdi, %rax
    xor %edx, %edx
    mov $10000, %r9d
    div %r9
    mov %rax, %r8        # y
    add $400, %r8        # era shift (undone below)
    mov %rdx, %rax
    xor %edx, %edx
    mov $100, %r9d
    div %r9
    mov %rax, %r9        # m
    mov %rdx, %r10       # d
    cmp $2, %r9
    ja .Ldy_m
    dec %r8
    add $9, %r9
    jmp .Ldy_mp
.Ldy_m:
    sub $3, %r9
.Ldy_mp:
    imul $153, %r9, %r11
    add $2, %r11
    mov %r11, %rax
    xor %edx, %edx
    mov $5, %r11d
    div %r11
    add %r10, %rax
    dec %rax             # doy
    mov %rax, %r11
    mov %r8, %rax
    xor %edx, %edx
    mov $400, %r9d
    div %r9              # rax = era
    imul $400, %rax, %rsi
    sub %rsi, %r8        # yoe
    mov %rax, %rbx       # era
    mov %r8, %rax
    imul $365, %rax, %r10
    mov %r8, %rsi
    shr $2, %rsi
    add %rsi, %r10       # + yoe/4
    mov %r8, %rax
    xor %edx, %edx
    mov $100, %r9d
    div %r9              # yoe/100
    sub %rax, %r10
    add %r11, %r10       # doe
    mov %rbx, %rax
    imul $146097, %rax, %rax
    add %r10, %rax
    sub $865565, %rax    # days (719468 + 146097 era shift)
    pop %rbx
    ret

# Day number -> packed civil date (civil_from_days). rdi = days -> rax.
# Same +400-year era shift as hbc_date_days; a result outside years
# 0..9999 answers the empty date (0).
hbc_date_from_days:
    push %rbx
    push %r12
    push %r13
    push %r14
    lea 865565(%rdi), %r8    # z (719468 + 146097 era shift)
    test %r8, %r8
    js .Ldf_neg
    mov %r8, %rax
    xor %edx, %edx
    movabs $146097, %r9
    div %r9                  # era (z >= 0)
    mov %rax, %r12           # era
    imul $146097, %rax, %r9
    sub %r9, %r8             # doe
    mov %r8, %r10
    mov %r8, %rax
    xor %edx, %edx
    mov $1460, %r9d
    div %r9
    sub %rax, %r10
    mov %r8, %rax
    xor %edx, %edx
    movabs $36524, %r9
    div %r9
    add %rax, %r10
    mov %r8, %rax
    xor %edx, %edx
    movabs $146096, %r9
    div %r9
    sub %rax, %r10
    mov %r10, %rax
    xor %edx, %edx
    mov $365, %r9d
    div %r9
    mov %rax, %r11           # yoe
    imul $400, %r12, %r12
    add %rax, %r12           # y (pre-leap)
    mov %r8, %r13            # doe kept for doy
    mov %r11, %rax
    imul $365, %rax, %r9
    mov %r11, %r14
    shr $2, %r14
    add %r14, %r9            # 365*yoe + yoe/4
    mov %r11, %r14
    xor %edx, %edx
    push %r9
    mov $100, %r9d
    div %r9
    pop %r9
    sub %rax, %r9
    sub %r9, %r13            # doy
    # mp = (5*doy + 2)/153
    lea (%r13,%r13,4), %r9
    add $2, %r9
    mov %r9, %rax
    xor %edx, %edx
    mov $153, %r14d
    div %r14
    mov %rax, %r14           # mp
    imul $153, %rax, %r9
    add $2, %r9
    mov %r9, %rax
    xor %edx, %edx
    mov $5, %r9d
    div %r9
    sub %rax, %r13
    inc %r13                 # d
    # m = mp + (mp < 10 ? 3 : -9); y += (m <= 2)
    cmp $10, %r14
    jb .Ldf_mneg
    sub $9, %r14
    jmp .Ldf_mpos
.Ldf_mneg:
    add $3, %r14
.Ldf_mpos:
    cmp $2, %r14
    ja .Ldf_pack
    inc %r12
.Ldf_pack:
    sub $400, %r12           # undo the era shift
    xor %eax, %eax
    cmp $9999, %r12          # unsigned: also catches years < 0
    ja .Ldf_done
    imul $10000, %r12, %rax
    imul $100, %r14, %r9
    add %r9, %rax
    add %r13, %rax           # packed
    jmp .Ldf_done
.Ldf_neg:
    xor %eax, %eax
.Ldf_done:
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    ret

# hbc_date_add: rdi = packed date, rsi = signed days -> rax = packed.
# An empty (0) date stays empty through arithmetic.
hbc_date_add:
    test %rdi, %rdi
    jz .Ldad_empty
    push %r12
    push %r13
    mov %rdi, %r12
    mov %rsi, %r13
    call hbc_date_days
    add %r13, %rax
    mov %rax, %rdi
    call hbc_date_from_days
    pop %r13
    pop %r12
    ret
.Ldad_empty:
    xor %eax, %eax
    ret

# hbc_date_diff: rdi = packed a, rsi = packed b -> rax = days(a - b).
# An empty date answers 0 (Harbour's empty-date arithmetic in this
# subset stays empty/0 instead of raising).
hbc_date_diff:
    test %rdi, %rdi
    jz .Ldif_empty2
    test %rsi, %rsi
    jz .Ldif_empty2
    push %r12
    push %r13
    mov %rsi, %r13      # save b first: date_days clobbers rsi
    call hbc_date_days
    mov %rax, %r12
    mov %r13, %rdi
    call hbc_date_days
    sub %rax, %r12
    mov %r12, %rax
    pop %r13
    pop %r12
    ret
.Ldif_empty2:
    xor %eax, %eax
    ret

# hbc_dtos: rdi = packed date -> OWNED yyyymmdd text (rax/rdx pair);
# an empty date renders 8 spaces (Harbour DToS(CToD(""))).
hbc_dtos:
    push %r12
    push %r13
    push %r14
    mov %rdi, %r12        # the packed scalar: stralloc clobbers rdi
    mov $8, %esi
    call hbc_stralloc
    mov %rax, %r13        # base bytes
    mov %rax, %r14        # write pointer
    test %r12, %r12
    jz .Ldtos_spaces
    mov %r12, %rax
    xor %edx, %edx
    mov $10000, %r9d
    div %r9               # rax = y, rdx = rest
    mov %rdx, %r10        # rest = m*100 + d
    mov %rax, %r9         # y
    xor %edx, %edx
    mov $1000, %r8d
    div %r8
    add $48, %al
    mov %al, (%r14)
    inc %r14
    mov %rdx, %rax
    xor %edx, %edx
    mov $100, %r8d
    div %r8
    add $48, %al
    mov %al, (%r14)
    inc %r14
    mov %rdx, %rax
    xor %edx, %edx
    mov $10, %r8d
    div %r8
    add $48, %al
    mov %al, (%r14)
    inc %r14
    add $48, %dl
    mov %dl, (%r14)
    inc %r14
    mov %r10, %rax
    xor %edx, %edx
    mov $100, %r8d
    div %r8               # rax = m, rdx = d
    mov %rdx, %r10        # d
    xor %edx, %edx
    mov $10, %r8d
    div %r8
    add $48, %al
    mov %al, (%r14)
    inc %r14
    add $48, %dl
    mov %dl, (%r14)
    inc %r14
    mov %r10, %rax
    xor %edx, %edx
    mov $10, %r8d
    div %r8
    add $48, %al
    mov %al, (%r14)
    inc %r14
    add $48, %dl
    mov %dl, (%r14)
    mov $8, %edx
    mov %r13, %rax
    pop %r14
    pop %r13
    pop %r12
    ret
.Ldtos_spaces:
    movabs $0x2020202020202020, %r8
    mov %r8, (%r14)
    mov $8, %edx
    mov %r13, %rax
    pop %r14
    pop %r13
    pop %r12
    ret

# hbc_stod: rdi/rsi = borrowed text -> rax = packed date through the
# hbc_date_pack validation; exactly eight digits split 4/2/2, anything
# invalid or short answers the empty date (0).
hbc_stod:
    xor %r8d, %r8d
    xor %r9d, %r9d
.Lstod_loop:
    test %rsi, %rsi
    jz .Lstod_bad
    movzbl (%rdi), %eax
    test %eax, %eax
    jz .Lstod_bad
    inc %rdi
    dec %rsi
    sub $48, %eax
    cmp $9, %eax
    ja .Lstod_bad
    imul $10, %r9d, %r9d
    add %eax, %r9d
    inc %r8d
    cmp $8, %r8d
    jb .Lstod_loop
    mov %r9d, %eax
    xor %edx, %edx
    mov $10000, %r10d
    div %r10
    mov %eax, %r8d        # year
    mov %edx, %r9d        # rest
    mov %r9d, %eax
    xor %edx, %edx
    mov $100, %r10d
    div %r10
    mov %eax, %r9d        # month
    mov %edx, %r10d       # day
    jmp hbc_date_pack
.Lstod_bad:
    xor %r8d, %r8d
    xor %r9d, %r9d
    xor %r10d, %r10d
    jmp hbc_date_pack

# ptr/len rdi/rsi; three unsigned 32-bit runs. Nondigits separate runs.
hbc_ctod:
    sub $24, %rsp
    movq $0, (%rsp)
    movq $0, 8(%rsp)
    xor %r8d, %r8d
    xor %r9d, %r9d
.Ldate_parse_byte:
    test %rsi, %rsi
    jz .Ldate_parse_done
    movzbl (%rdi), %eax
    test %eax, %eax
    jz .Ldate_parse_done
    inc %rdi
    dec %rsi
    sub $48, %eax
    cmp $9, %eax
    ja .Ldate_separator
    mov $1, %r9d
    imul $10, (%rsp,%r8,4), %ecx
    add %eax, %ecx
    mov %ecx, (%rsp,%r8,4)
    jmp .Ldate_parse_byte
.Ldate_separator:
    test %r9d, %r9d
    jz .Ldate_parse_byte
    xor %r9d, %r9d
    inc %r8d
    cmp $3, %r8d
    jb .Ldate_parse_byte
.Ldate_parse_done:
    # Field order follows SET DATE (.Ldate_pfmt, same index as the render
    # table): 0 AMERICAN and 5 USA are M D Y; 2 BRITISH, 3 GERMAN and
    # 4 ITALIAN are D M Y; 1 ANSI and 6 JAPANESE are Y M D.
    mov .Ldate_pfmt(%rip), %rdi
    mov (%rsp), %eax
    mov 4(%rsp), %r9d
    mov 8(%rsp), %r8d
    cmp $1, %rdi
    je .Ldate_order_ymd
    cmp $6, %rdi
    je .Ldate_order_ymd
    cmp $9, %rdi
    je .Ldate_order_ymd
    cmp $10, %rdi
    je .Ldate_order_ymd
    cmp $11, %rdi
    je .Ldate_order_mdy
    cmp $12, %rdi
    jb .Ldate_order_known
    # Families12/13 lack year only when their mask century encoding is
    # the original no-year variant; helper reports that from live mask.
    mov %rdi, 16(%rsp)
    call hbc_date_mask_has_year
    test %rax,%rax
    mov 16(%rsp),%rdi
    mov (%rsp),%eax
    mov 4(%rsp),%r9d
    mov 8(%rsp),%r8d
    jnz .Ldate_order_ymd
    xor %r8d,%r8d
    jmp .Ldate_order_mdy
.Ldate_order_known:
    cmp $7, %rdi
    je .Ldate_order_ydm
    cmp $8, %rdi
    je .Ldate_order_dmy
    cmp $2, %rdi
    jb .Ldate_order_mdy
    cmp $4, %rdi
    jbe .Ldate_order_dmy
.Ldate_order_mdy:
    mov %r9d, %r10d
    mov %eax, %r9d
    jmp .Ldate_order_done
.Ldate_order_dmy:
    mov %eax, %r10d
    jmp .Ldate_order_done
.Ldate_order_ymd:
    mov %r8d, %r10d
    mov %eax, %r8d
    jmp .Ldate_order_done
.Ldate_order_ydm:
    mov %r9d, %r10d
    mov %r8d, %r9d
    mov %eax, %r8d
.Ldate_order_done:
    # 2-digit year: century of SET EPOCH (default 1900); a year below the
    # epoch's last two digits goes to the next century.
    cmp $100, %r8d
    jae .Ldate_parse_year
    mov .Ldate_epoch(%rip), %rax
    xor %edx, %edx
    mov $100, %ecx
    div %rcx
    imul $100, %eax, %eax
    cmp %edx, %r8d
    jae .Ldate_epoch_keep
    add $100, %eax
.Ldate_epoch_keep:
    add %eax, %r8d
.Ldate_parse_year:
    add $24, %rsp
    jmp hbc_date_pack

# rax packed scalar; edx mode:0 raw stdout,1 console hold,2 raw stderr.
hbc_date_render:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %edx, -4(%rbp)
    mov %rax, %rdi
    lea -32(%rbp), %rsi
    call hbc_date_core_c
    mov %rax, %rdx
    lea -32(%rbp), %rax
.Ldate_render_write:
    cmpl $0, -4(%rbp)
    je .Ldate_render_raw
    cmpl $2, -4(%rbp)
    je .Ldate_render_error
    call hbc_pstrt
    leave
    ret
.Ldate_render_raw:
    call hbc_print_str
    leave
    ret
.Ldate_render_error:
    call hbc_eprint_str
    leave
    ret

# hbc_day: packed date -> day of month (0 for the empty date).
hbc_day:
    mov %rdi, %rax
    xor %edx, %edx
    mov $100, %ecx
    div %rcx
    mov %rdx, %rax
    ret

# hbc_month: packed date -> month (0 for the empty date).
hbc_month:
    mov %rdi, %rax
    xor %edx, %edx
    mov $100, %ecx
    div %rcx
    xor %edx, %edx
    div %rcx
    mov %rdx, %rax
    ret

# hbc_dow: packed date -> 1..7 with Sunday = 1 (0 for the empty date).
hbc_dow:
    test %rdi, %rdi
    jz .Ldow_zero
    push %rbp
    mov %rsp, %rbp
    call hbc_date_days
    add $4, %rax
    cqto
    mov $7, %ecx
    idiv %rcx
    test %rdx, %rdx
    jns .Ldow_modok
    add $7, %rdx
.Ldow_modok:
    lea 1(%rdx), %rax
    leave
    ret
.Ldow_zero:
    xor %eax, %eax
    ret

# hbc_cdow: packed date -> borrowed name pointer/length (empty for 0).
hbc_cdow:
    test %rdi, %rdi
    jz .Lcdow_empty
    push %rbp
    mov %rsp, %rbp
    call hbc_dow
    leave
    dec %rax
    cmp $0, %rax
    jne .Lcdow_1
    lea .Lcdow0(%rip), %rax
    mov $6, %edx
    ret
.Lcdow_1:
    cmp $1, %rax
    jne .Lcdow_2
    lea .Lcdow1(%rip), %rax
    mov $6, %edx
    ret
.Lcdow_2:
    cmp $2, %rax
    jne .Lcdow_3
    lea .Lcdow2(%rip), %rax
    mov $7, %edx
    ret
.Lcdow_3:
    cmp $3, %rax
    jne .Lcdow_4
    lea .Lcdow3(%rip), %rax
    mov $9, %edx
    ret
.Lcdow_4:
    cmp $4, %rax
    jne .Lcdow_5
    lea .Lcdow4(%rip), %rax
    mov $8, %edx
    ret
.Lcdow_5:
    cmp $5, %rax
    jne .Lcdow_6
    lea .Lcdow5(%rip), %rax
    mov $6, %edx
    ret
.Lcdow_6:
    lea .Lcdow6(%rip), %rax
    mov $8, %edx
    ret
.Lcdow_empty:
    lea .Ldate_name_empty(%rip), %rax
    xor %edx, %edx
    ret

# hbc_cmonth: packed date -> borrowed month name pointer/length.
hbc_cmonth:
    test %rdi, %rdi
    jz .Lcmonth_empty
    call hbc_month
    dec %rax
    cmp $0, %rax
    jne .Lcm_1
    lea .Lcmonth0(%rip), %rax
    mov $7, %edx
    ret
.Lcm_1:
    cmp $1, %rax
    jne .Lcm_2
    lea .Lcmonth1(%rip), %rax
    mov $8, %edx
    ret
.Lcm_2:
    cmp $2, %rax
    jne .Lcm_3
    lea .Lcmonth2(%rip), %rax
    mov $5, %edx
    ret
.Lcm_3:
    cmp $3, %rax
    jne .Lcm_4
    lea .Lcmonth3(%rip), %rax
    mov $5, %edx
    ret
.Lcm_4:
    cmp $4, %rax
    jne .Lcm_5
    lea .Lcmonth4(%rip), %rax
    mov $3, %edx
    ret
.Lcm_5:
    cmp $5, %rax
    jne .Lcm_6
    lea .Lcmonth5(%rip), %rax
    mov $4, %edx
    ret
.Lcm_6:
    cmp $6, %rax
    jne .Lcm_7
    lea .Lcmonth6(%rip), %rax
    mov $4, %edx
    ret
.Lcm_7:
    cmp $7, %rax
    jne .Lcm_8
    lea .Lcmonth7(%rip), %rax
    mov $6, %edx
    ret
.Lcm_8:
    cmp $8, %rax
    jne .Lcm_9
    lea .Lcmonth8(%rip), %rax
    mov $9, %edx
    ret
.Lcm_9:
    cmp $9, %rax
    jne .Lcm_10
    lea .Lcmonth9(%rip), %rax
    mov $7, %edx
    ret
.Lcm_10:
    cmp $10, %rax
    jne .Lcm_11
    lea .Lcmonth10(%rip), %rax
    mov $8, %edx
    ret
.Lcm_11:
    lea .Lcmonth11(%rip), %rax
    mov $8, %edx
    ret
.Lcmonth_empty:
    lea .Ldate_name_empty(%rip), %rax
    xor %edx, %edx
    ret

# hbc_dtoc: packed date -> owned text per the SET DATE / SET CENTURY
# runtime state (runtime/hrdate.c: the state and the layout core live
# in the C blob, included whenever hbc_date_core_c is referenced).
hbc_dtoc:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    lea -32(%rbp), %rsi
    call hbc_date_core_c
    mov %rax, %rsi
    lea -32(%rbp), %rdi
    call hbc_strcpy
    leave
    ret

.Lcdow0: .byte 83,117,110,100,97,121
.Lcdow1: .byte 77,111,110,100,97,121
.Lcdow2: .byte 84,117,101,115,100,97,121
.Lcdow3: .byte 87,101,100,110,101,115,100,97,121
.Lcdow4: .byte 84,104,117,114,115,100,97,121
.Lcdow5: .byte 70,114,105,100,97,121
.Lcdow6: .byte 83,97,116,117,114,100,97,121
.Lcmonth0: .byte 74,97,110,117,97,114,121
.Lcmonth1: .byte 70,101,98,114,117,97,114,121
.Lcmonth2: .byte 77,97,114,99,104
.Lcmonth3: .byte 65,112,114,105,108
.Lcmonth4: .byte 77,97,121
.Lcmonth5: .byte 74,117,110,101
.Lcmonth6: .byte 74,117,108,121
.Lcmonth7: .byte 65,117,103,117,115,116
.Lcmonth8: .byte 83,101,112,116,101,109,98,101,114
.Lcmonth9: .byte 79,99,116,111,98,101,114
.Lcmonth10: .byte 78,111,118,101,109,98,101,114
.Lcmonth11: .byte 68,101,99,101,109,98,101,114
.Ldate_name_empty: .byte 0

"#;

pub(crate) const TZ_LINUX: &str = r#"
    .text
# hbc_tz_off: rdi = UTC epoch seconds -> rax = local UTC offset in seconds
# (signed, |offset| <= 26 h). The zone comes from the TZ variable of the
# initial environment (read from /proc/self/environ): "Area/City" is
# /usr/share/zoneinfo/Area/City, an absolute path is used as is, a leading ':'
# is skipped; TZ unset (or an empty environment) uses /etc/localtime. The file
# must be a regular file in TZif version 2 or later (opened O_NONBLOCK and
# checked with fstat; a FIFO or device is refused); the 64-bit transition
# block is searched for the last transition <= the instant (before the first
# one: type 0; after the last one: a supported recurring footer or the
# last transition's type). The transitions must be strictly
# increasing and every type index must be in range. Every failure answers UTC (0):
# no readable /proc/self/environ, an environment or a zone file over 64 KiB
# (read to EOF, never truncated), a read error, empty TZ, a POSIX TZ string
# without a file, "..", a missing, irregular or malformed file, a TZif version
# 1 file, an offset beyond 26 h. With no TZDIR entry, a missing named file
# can instead be a standard fixed-offset TZ spelling with no DST suffix.
# All buffers are on the caller's stack. Preserves rbx, r12-r15.
# Frame (rbp-relative): path 500 B at -131832; environment length -131328;
# TZ value -131320; file end -131312; type count -131304; stat -131288;
# environment -131128; zone file -65584.
hbc_tz_off:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $131792, %rsp
    movq $0, -131320(%rbp)
    mov %rdi, %r13
    lea .Ltz_environ(%rip), %rdi
    lea -131128(%rbp), %rsi
    call .Ltz_slurp
    test %rax, %rax
    js .Ltz_utc
    mov %rax, -131328(%rbp)
    je .Ltz_unset
    lea -131128(%rbp), %rsi
    lea (%rsi,%rax), %rcx
    movb $0, (%rcx)
.Ltz_scan:
    cmp %rcx, %rsi
    jae .Ltz_unset
    cmpb $84, (%rsi)
    jne .Ltz_skip
    cmpb $90, 1(%rsi)
    jne .Ltz_skip
    cmpb $61, 2(%rsi)
    je .Ltz_found
.Ltz_skip:
    cmpb $0, (%rsi)
    je .Ltz_skipend
    inc %rsi
    jmp .Ltz_skip
.Ltz_skipend:
    inc %rsi
    jmp .Ltz_scan
.Ltz_found:
    lea 3(%rsi), %r8
    cmpb $58, (%r8)
    jne .Ltz_f1
    inc %r8
.Ltz_f1:
    cmpb $0, (%r8)
    je .Ltz_utc
    mov %r8, -131320(%rbp)
    lea -131832(%rbp), %rdi
    cmpb $47, (%r8)
    je .Ltz_copyv
    lea .Ltz_zi(%rip), %rsi
.Ltz_cp1:
    movzbl (%rsi), %eax
    test %eax, %eax
    je .Ltz_copyv
    movb %al, (%rdi)
    inc %rsi
    inc %rdi
    jmp .Ltz_cp1
.Ltz_copyv:
    lea -131332(%rbp), %rcx
.Ltz_cp2:
    movzbl (%r8), %eax
    cmp $46, %eax
    jne .Ltz_cp3
    cmpb $46, 1(%r8)
    je .Ltz_utc
.Ltz_cp3:
    cmp %rcx, %rdi
    jae .Ltz_utc
    movb %al, (%rdi)
    test %eax, %eax
    je .Ltz_open
    inc %rdi
    inc %r8
    jmp .Ltz_cp2
.Ltz_unset:
    lea -131832(%rbp), %rdi
    lea .Ltz_local(%rip), %rsi
.Ltz_cp4:
    movzbl (%rsi), %eax
    movb %al, (%rdi)
    test %eax, %eax
    je .Ltz_open
    inc %rsi
    inc %rdi
    jmp .Ltz_cp4
.Ltz_open:
    lea -131832(%rbp), %rdi
    lea -65584(%rbp), %rsi
    call .Ltz_slurp
    mov %rax, %r14
    cmp $-2, %r14
    je .Ltz_no_zone_file
    cmp $64, %r14
    jl .Ltz_utc
    lea -65584(%rbp), %rbx
    lea 0(%rbx,%r14,1), %rax
    mov %rax, -131312(%rbp)
    cmpl $0x66695a54, (%rbx)
    jne .Ltz_utc
    cmpb $50, 4(%rbx)
    jb .Ltz_utc
    # v1 body size -> r15 = second header
    lea 32(%rbx), %rsi
    call .Ltz_be32
    lea (%rax,%rax,4), %r12
    lea 36(%rbx), %rsi
    call .Ltz_be32
    lea (%rax,%rax,2), %rax
    lea (%r12,%rax,2), %r12
    lea 40(%rbx), %rsi
    call .Ltz_be32
    add %rax, %r12
    lea 28(%rbx), %rsi
    call .Ltz_be32
    lea (%r12,%rax,8), %r12
    lea 24(%rbx), %rsi
    call .Ltz_be32
    add %rax, %r12
    lea 20(%rbx), %rsi
    call .Ltz_be32
    add %rax, %r12
    lea 44(%rbx,%r12,1), %r15
    lea 44(%r15), %rax
    cmp -131312(%rbp), %rax
    ja .Ltz_utc
    cmpl $0x66695a54, (%r15)
    jne .Ltz_utc
    cmpb $50, 4(%r15)
    jb .Ltz_utc
    # v2 body size -> r12; counts: time r14, type at -131304(%rbp)
    lea 32(%r15), %rsi
    call .Ltz_be32
    mov %rax, %r14
    lea (%rax,%rax,8), %r12
    lea 36(%r15), %rsi
    call .Ltz_be32
    mov %rax, -131304(%rbp)
    lea (%rax,%rax,2), %rax
    lea (%r12,%rax,2), %r12
    lea 40(%r15), %rsi
    call .Ltz_be32
    add %rax, %r12
    lea 28(%r15), %rsi
    call .Ltz_be32
    lea (%rax,%rax,2), %rax
    lea (%r12,%rax,4), %r12
    lea 24(%r15), %rsi
    call .Ltz_be32
    add %rax, %r12
    lea 20(%r15), %rsi
    call .Ltz_be32
    add %rax, %r12
    lea 44(%r15,%r12,1), %rax
    cmp -131312(%rbp), %rax
    ja .Ltz_utc
    cmpq $0, -131304(%rbp)
    je .Ltz_utc
    lea 44(%r15), %rbx
    # every transition's type index must be in range (also the ones not used)
    lea 0(%rbx,%r14,8), %rsi
    xor %ecx, %ecx
.Ltz_vidx:
    cmp %r14, %rcx
    jae .Ltz_vdone
    movzbl (%rsi,%rcx), %eax
    cmp -131304(%rbp), %rax
    jae .Ltz_utc
    inc %rcx
    jmp .Ltz_vidx
.Ltz_vdone:
    xor %ecx, %ecx
    mov $-1, %r9
    movabs $0x8000000000000000, %r10
.Ltz_find:
    cmp %r14, %rcx
    jae .Ltz_found_tr
    mov 0(%rbx,%rcx,8), %rax
    bswap %rax
    cmp %rax, %r10
    jge .Ltz_chk
    mov %rax, %r10
    jmp .Ltz_ord
.Ltz_chk:
    test %rcx, %rcx
    jne .Ltz_utc
    mov %rax, %r10
.Ltz_ord:
    cmp %r13, %rax
    jg .Ltz_next
    mov %rcx, %r9
.Ltz_next:
    inc %rcx
    jmp .Ltz_find
.Ltz_found_tr:
    xor %eax, %eax
    cmp $0, %r9
    jl .Ltz_type
    lea 0(%rbx,%r14,8), %rsi
    movzbl (%rsi,%r9), %eax
.Ltz_type:
    cmp -131304(%rbp), %rax
    jae .Ltz_utc
    lea 0(%rbx,%r14,8), %rsi
    add %r14, %rsi
    lea (%rax,%rax,2), %rax
    lea (%rsi,%rax,2), %rsi
    call .Ltz_be32
    movslq %eax, %rax
    mov $93600, %rcx
    cmp %rcx, %rax
    jg .Ltz_utc
    neg %rcx
    cmp %rcx, %rax
    jl .Ltz_utc
    test %r14, %r14
    jz .Ltz_ret
    lea 44(%r15), %rsi
    mov -8(%rsi,%r14,8), %rcx
    bswap %rcx
    cmp %rcx, %r13
    jle .Ltz_ret
    cmpl $0, 28(%r15) # ignore footers in leap-second files
    jne .Ltz_ret
    cmpb $52, 4(%r15) # known versions 2 through 4 only
    ja .Ltz_ret
    lea 44(%r15,%r12), %rdi
    lea 2(%rdi), %rcx
    cmp -131312(%rbp), %rcx
    jae .Ltz_ret # need at least two delimiters and one byte of body
    lea 128(%rdi), %rcx
    cmp -131312(%rbp), %rcx
    jb .Ltz_ret
    push %rax # last explicit offset
    push %rdi # footer start
    call .Ltz_has_dir
    jc .Ltz_footer_keep
    lea 44(%r15), %rsi
    mov -8(%rsi,%r14,8), %rdx
    bswap %rdx
    mov -131312(%rbp), %rsi
    call .Ltz_footer
    test %edx, %edx
    jz .Ltz_footer_keep
    cmp 8(%rsp), %rax # do not extrapolate a contradictory footer
    jne .Ltz_footer_keep
    mov (%rsp), %rdi
    mov -131312(%rbp), %rsi
    mov %r13, %rdx
    call .Ltz_footer
    test %edx, %edx
    jz .Ltz_footer_keep
    add $16, %rsp
    jmp .Ltz_ret
.Ltz_footer_keep:
    add $8, %rsp
    pop %rax
    jmp .Ltz_ret
# rsi -> big-endian u32 in eax
.Ltz_be32:
    mov (%rsi), %eax
    bswap %eax
    ret
# rdi = path, rsi = buffer (65537 bytes) -> rax = length read, or -1: open
# failure other than ENOENT, not a regular file, read error, or too long.
# Return -2 only when open reports ENOENT.
.Ltz_slurp:
    push %rsi
    mov $0x80800, %esi
    xor %edx, %edx
    mov $2, %eax
    syscall
    pop %rsi
    cmp $-2, %rax
    je .Ltz_absent
    test %rax, %rax
    js .Ltz_sfail
    mov %rax, %r12
    mov %r12, %rdi
    push %rsi
    lea -131288(%rbp), %rsi
    mov $5, %eax
    syscall
    pop %rsi
    test %rax, %rax
    jne .Ltz_sclose
    mov -131264(%rbp), %eax
    and $0xF000, %eax
    cmp $0x8000, %eax
    jne .Ltz_sclose
    xor %r14d, %r14d
.Ltz_sread:
    mov $65537, %edx
    sub %r14, %rdx
    jz .Ltz_sclose
    mov %r12, %rdi
    push %rsi
    lea 0(%rsi,%r14,1), %rsi
    xor %eax, %eax
    syscall
    pop %rsi
    test %rax, %rax
    js .Ltz_sclose
    je .Ltz_sdone
    add %rax, %r14
    jmp .Ltz_sread
.Ltz_sdone:
    jmp .Ltz_sok
.Ltz_sclose:
    mov %r12, %rdi
    mov $3, %eax
    syscall
.Ltz_sfail:
    mov $-1, %rax
.Ltz_absent:
    ret
.Ltz_sok:
    mov %r12, %rdi
    mov $3, %eax
    syscall
    mov %r14, %rax
    ret
.Ltz_no_zone_file:
    movq -131320(%rbp), %rdi
    test %rdi, %rdi
    jz .Ltz_utc
    # The existing file lookup does not resolve TZDIR. A configured (even
    # empty) override therefore keeps the old fallback. Check the whole
    # initial environment, including entries after the selected TZ.
    call .Ltz_has_dir
    jc .Ltz_utc
    call .Ltz_fixed
    jmp .Ltz_ret
# Carry if the exact key TZDIR= is found. Preserves rdi.
.Ltz_has_dir:
    lea -131128(%rbp), %rsi
    mov -131328(%rbp), %rcx
    add %rsi, %rcx
.Ltz_check_dir:
    lea 6(%rsi), %rax
    cmp %rcx, %rax
    ja .Ltz_no_dir
    cmpl $0x49445a54, (%rsi) # TZDI
    jne .Ltz_skip_dir
    cmpw $0x3d52, 4(%rsi) # R=
    je .Ltz_has_dir_yes
.Ltz_skip_dir:
    cmpb $0, (%rsi)
    lea 1(%rsi), %rsi
    jne .Ltz_skip_dir
    jmp .Ltz_check_dir
.Ltz_no_dir:
    cmp %eax, %eax # clear carry
    ret
.Ltz_has_dir_yes:
    xor %eax, %eax
    cmp $1, %eax # set carry
    ret
# Recognize only a complete fixed-offset POSIX spec with no DST suffix.
# A failed parse gives the preexisting UTC fallback. File-backed zones go
# through exactly the same reader as before and take precedence.
.Ltz_fixed:
    xor %r8d, %r8d
    cmpb $60, (%rdi)
    je .Ltz_fixed_angle_start
.Ltz_fixed_alpha:
    movzbl (%rdi), %eax
    or $32, %al
    sub $97, %al
    cmp $25, %al
    ja .Ltz_fixed_name_done
    inc %r8d
    inc %rdi
    jmp .Ltz_fixed_alpha
.Ltz_fixed_angle_start:
    inc %rdi
.Ltz_fixed_angle:
    movzbl (%rdi), %eax
    cmp $62, %al
    je .Ltz_fixed_angle_end
    cmp $43, %al
    je .Ltz_fixed_angle_char
    cmp $45, %al
    je .Ltz_fixed_angle_char
    cmp $48, %al
    jb .Ltz_fixed_invalid
    cmp $57, %al
    jbe .Ltz_fixed_angle_char
    or $32, %al
    sub $97, %al
    cmp $25, %al
    ja .Ltz_fixed_invalid
.Ltz_fixed_angle_char:
    inc %r8d
    inc %rdi
    jmp .Ltz_fixed_angle
.Ltz_fixed_angle_end:
    inc %rdi
.Ltz_fixed_name_done:
    cmp $3, %r8d
    jb .Ltz_fixed_invalid
    mov $-1, %r8d
    cmpb $45, (%rdi)
    jne .Ltz_fixed_plus
    mov $1, %r8d
    inc %rdi
    jmp .Ltz_fixed_hour
.Ltz_fixed_plus:
    cmpb $43, (%rdi)
    jne .Ltz_fixed_hour
    inc %rdi
.Ltz_fixed_hour:
    call .Ltz_fixed_number
    cmp $24, %eax
    ja .Ltz_fixed_invalid
    imul $3600, %eax, %r9d
    cmpb $58, (%rdi)
    jne .Ltz_fixed_finish
    inc %rdi
    call .Ltz_fixed_number
    cmp $59, %eax
    ja .Ltz_fixed_invalid
    imul $60, %eax, %eax
    add %eax, %r9d
    cmpb $58, (%rdi)
    jne .Ltz_fixed_finish
    inc %rdi
    call .Ltz_fixed_number
    cmp $59, %eax
    ja .Ltz_fixed_invalid
    add %eax, %r9d
.Ltz_fixed_finish:
    cmpb $0, (%rdi)
    jne .Ltz_fixed_invalid
    imul %r8d, %r9d
    movslq %r9d, %rax
    ret
.Ltz_fixed_invalid:
    xor %eax, %eax
    ret
# Read one bounded unsigned decimal component and advance the cursor.
.Ltz_fixed_number:
    xor %eax, %eax
    movzbl (%rdi), %edx
    sub $48, %edx
    cmp $9, %edx
    ja .Ltz_fixed_bad_number
.Ltz_fixed_digit:
    imul $10, %eax, %eax
    add %edx, %eax
    cmp $59, %eax
    ja .Ltz_fixed_bad_number
    inc %rdi
    movzbl (%rdi), %edx
    sub $48, %edx
    cmp $9, %edx
    jbe .Ltz_fixed_digit
    ret
.Ltz_fixed_bad_number:
    mov $-1, %eax
    ret
# rdi..rsi = exact tail of TZif, rdx = epoch. Return offset in rax and
# success flag in edx. Only an explicitly framed footer can get here.
.Ltz_footer:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    mov %rdx, -8(%rbp)
    cmpb $10, (%rdi)
    jne .Ltz_fbad
    cmpb $10, -1(%rsi)
    jne .Ltz_fbad
    inc %rdi
    dec %rsi
    call .Ltz_fname
    jc .Ltz_fbad
    xor %r8d, %r8d
    cmp %rsi, %rdi
    jae .Ltz_fbad
    cmpb $45, (%rdi)
    jne .Ltz_fplus
    mov $1, %r8d
    inc %rdi
    jmp .Ltz_fhour
.Ltz_fplus:
    cmpb $43, (%rdi)
    jne .Ltz_fhour
    inc %rdi
.Ltz_fhour:
    call .Ltz_fnumber
    cmp $23, %eax
    ja .Ltz_fbad
    imul $3600, %eax, %r9d
    cmp %rsi, %rdi
    jae .Ltz_fbad
    cmpb $58, (%rdi)
    jne .Ltz_fstd
    inc %rdi
    mov %rdi, %r10
    call .Ltz_fnumber
    cmp $59, %eax
    ja .Ltz_fbad
    add $2, %r10
    cmp %r10, %rdi
    jne .Ltz_fbad
    imul $60, %eax, %eax
    add %eax, %r9d
.Ltz_fstd:
    test %r8d, %r8d
    jnz .Ltz_fstd_ready
    neg %r9d
.Ltz_fstd_ready:
    mov %r9d, -12(%rbp)
    call .Ltz_fname
    jc .Ltz_fbad
    call .Ltz_frule
    jc .Ltz_fbad
    mov %eax, -16(%rbp)
    call .Ltz_frule
    jc .Ltz_fbad
    cmp %rdi, %rsi
    jne .Ltz_fbad
    cmp %al, -16(%rbp)
    je .Ltz_fbad
    mov %eax, -20(%rbp)
    # UTC year, 1970..9999. The supported rule months and wall times
    # cannot move a transition to a different UTC year.
    mov -8(%rbp), %rax
    test %rax, %rax
    js .Ltz_fbad
    movabs $253402300799, %rdx
    cmp %rdx, %rax
    ja .Ltz_fbad
    xor %edx, %edx
    mov $86400, %ecx
    div %rcx
    mov %eax, %r10d
    xor %edx, %edx
    mov $146097, %ecx
    div %ecx
    imul $400, %eax, %r8d
    add $1970, %r8d
    mov %edx, %r9d
.Ltz_fyear:
    mov %r8d, %eax
    call .Ltz_fleap
    lea 365(%rax), %ecx
    cmp %ecx, %r9d
    jb .Ltz_fjan
    sub %ecx, %r9d
    inc %r8d
    jmp .Ltz_fyear
.Ltz_fjan:
    mov %eax, -24(%rbp) # leap flag
    sub %r9d, %r10d   # Unix day at January 1
    imul $86400, %r10, %rcx
    sub %rcx, -8(%rbp)
    lea 4(%r10), %rax  # Unix epoch day 0 was Thursday
    xor %edx, %edx
    mov $7, %ecx
    div %ecx
    mov %edx, -28(%rbp)
    mov -16(%rbp), %edi
    call .Ltz_fevent
    sub -12(%rbp), %eax # start rule is in standard wall time
    mov %eax, -32(%rbp)
    mov -20(%rbp), %edi
    call .Ltz_fevent
    sub -12(%rbp), %eax # end rule is in DST wall time
    sub $3600, %eax
    mov -32(%rbp), %ecx
    mov -8(%rbp), %rdx
    cmp %eax, %ecx
    je .Ltz_fstd_out # coincident rules form an empty daylight interval
    jl .Ltz_fnorth
    cmp %rcx, %rdx
    jge .Ltz_fduring
    cmp %rax, %rdx
    jl .Ltz_fduring
    jmp .Ltz_fstd_out
.Ltz_fnorth:
    cmp %rcx, %rdx
    jl .Ltz_fstd_out
    cmp %rax, %rdx
    jge .Ltz_fstd_out
.Ltz_fduring:
    mov $3600, %eax
    add -12(%rbp), %eax
    jmp .Ltz_fok
.Ltz_fstd_out:
    mov -12(%rbp), %eax
.Ltz_fok:
    cltq
    mov $1, %edx
    leave
    ret
.Ltz_fbad:
    xor %edx, %edx
    leave
    ret
# Read one name made of at least three ASCII letters. Carry on error.
.Ltz_fname:
    mov %rdi, %rcx
.Ltz_fname_next:
    cmp %rsi, %rdi
    jae .Ltz_fname_stop
    movzbl (%rdi), %eax
    or $32, %al
    sub $97, %al
    cmp $25, %al
    ja .Ltz_fname_stop
    inc %rdi
    jmp .Ltz_fname_next
.Ltz_fname_stop:
    lea 3(%rcx), %rax
    cmp %rax, %rdi
    ret
# Read one or two decimal bytes without crossing the end pointer.
.Ltz_fnumber:
    cmp %rsi, %rdi
    jae .Ltz_fnum_bad
    movzbl (%rdi), %eax
    sub $48, %eax
    cmp $9, %eax
    ja .Ltz_fnum_bad
    inc %rdi
    cmp %rsi, %rdi
    jae .Ltz_fnum_end
    movzbl (%rdi), %edx
    sub $48, %edx
    cmp $9, %edx
    ja .Ltz_fnum_end
    imul $10, %eax, %eax
    add %edx, %eax
    inc %rdi
.Ltz_fnum_end:
    ret
.Ltz_fnum_bad:
    mov $-1, %eax
    ret
# Read ,Mmonth.week.weekday[/hour]; pack as four bytes. Carry on error.
.Ltz_frule:
    lea 2(%rdi), %rax
    cmp %rsi, %rax
    ja .Ltz_frule_bad
    cmpw $0x4d2c, (%rdi) # ,M
    jne .Ltz_frule_bad
    mov %rax, %rdi
    call .Ltz_fnumber
    lea -2(%rax), %edx
    cmp $9, %edx
    ja .Ltz_frule_bad
    mov %eax, %r8d
    lea 4(%rdi), %rax
    cmp %rsi, %rax
    ja .Ltz_frule_bad
    cmpb $46, (%rdi)
    jne .Ltz_frule_bad
    movzbl 1(%rdi), %eax
    sub $49, %eax
    cmp $4, %eax
    ja .Ltz_frule_bad
    inc %eax
    shl $8, %eax
    or %eax, %r8d
    cmpb $46, 2(%rdi)
    jne .Ltz_frule_bad
    movzbl 3(%rdi), %eax
    sub $48, %eax
    cmp $6, %eax
    ja .Ltz_frule_bad
    shl $16, %eax
    or %eax, %r8d
    add $4, %rdi
    mov $2, %eax
    cmp %rsi, %rdi
    jae .Ltz_frule_ready
    cmpb $47, (%rdi)
    jne .Ltz_frule_ready
    inc %rdi
    call .Ltz_fnumber
    cmp $23, %eax
    ja .Ltz_frule_bad
.Ltz_frule_ready:
    shl $24, %eax
    or %r8d, %eax
    cmp %eax, %eax # clear carry
    ret
.Ltz_frule_bad:
    xor %eax, %eax
    cmp $1, %eax # set carry
    ret
# Gregorian leap year; preserve r8, r9, r10 used by the year walk.
.Ltz_fleap:
    test $3, %eax
    jnz .Ltz_fcommon
    xor %edx, %edx
    mov $100, %ecx
    div %ecx
    test %edx, %edx
    jnz .Ltz_fleap_yes
    test $3, %eax
    jnz .Ltz_fcommon
.Ltz_fleap_yes:
    mov $1, %eax
    ret
.Ltz_fcommon:
    xor %eax, %eax
    ret
# Return wall-clock seconds since January 1 for one packed M rule.
.Ltz_fevent:
    movzbl %dil, %r8d
    lea .Ltz_months(%rip), %rdx
    mov -4(%rdx,%r8,4), %r9d
    mov (%rdx,%r8,4), %r10d
    sub %r9d, %r10d
    cmp $2, %r8d
    jb .Ltz_fmonth
    ja .Ltz_fafter_feb
    add -24(%rbp), %r10d
    jmp .Ltz_fmonth
.Ltz_fafter_feb:
    add -24(%rbp), %r9d
.Ltz_fmonth:
    mov %edi, %r8d
    shr $16, %r8d
    and $255, %r8d
    lea 7(%r8), %rax
    sub -28(%rbp), %eax
    sub %r9d, %eax
    add $371, %eax # nonnegative, same residue modulo seven
    xor %edx, %edx
    mov $7, %ecx
    div %ecx
    mov %edi, %ecx
    shr $8, %ecx
    and $255, %ecx
    imul $7, %ecx, %ecx
    lea -7(%rdx,%rcx), %eax
    cmp %r10d, %eax
    jb .Ltz_fday
    sub $7, %eax # week five is the last occurrence
.Ltz_fday:
    add %r9d, %eax
    imul $86400, %eax, %eax
    shr $24, %edi
    imul $3600, %edi, %edi
    add %edi, %eax
    ret
.Ltz_months:
    .long 0,31,59,90,120,151,181,212,243,273,304,334,365
.Ltz_utc:
    xor %eax, %eax
.Ltz_ret:
    add $131792, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret
.Ltz_environ: .asciz "/proc/self/environ"
.Ltz_zi: .asciz "/usr/share/zoneinfo/"
.Ltz_local: .asciz "/etc/localtime"
"#;

pub(crate) const DATE_TODAY_LINUX: &str = r#"
    .text
# Linux: the local calendar day (TZ / /etc/localtime through hbc_tz_off; UTC
# when the zone cannot be read).
hbc_date_today:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    xor %edi, %edi
    mov $201, %eax
    syscall
    test %rax, %rax
    js .Ldate_today_fail
    mov %rax, -24(%rbp)
    mov %rax, %rdi
    call hbc_tz_off
    add -24(%rbp), %rax
    movq $0, -32(%rbp)
    test %rax, %rax
    jns .Ldate_today_pos
    movabs $12622780800, %rcx
    add %rcx, %rax
    movq $400, -32(%rbp)
.Ldate_today_pos:
    xor %edx, %edx
    mov $86400, %ecx
    div %rcx
    mov %rax, -8(%rbp)
    movl $1970, -12(%rbp)
.Ldate_today_year:
    mov -12(%rbp), %r8d
    mov $2, %r9d
    mov $29, %r10d
    call hbc_date_pack
    mov $365, %ecx
    test %rax, %rax
    jz .Ldate_today_year_days
    inc %ecx
.Ldate_today_year_days:
    cmp %rcx, -8(%rbp)
    jb .Ldate_today_month_start
    sub %rcx, -8(%rbp)
    incl -12(%rbp)
    jmp .Ldate_today_year
.Ldate_today_month_start:
    movl $1, -16(%rbp)
.Ldate_today_month:
    mov -12(%rbp), %r8d
    mov -16(%rbp), %r9d
    lea .Ldate_month_lengths(%rip), %rcx
    movzbl -1(%rcx,%r9), %r10d
    cmp $2, %r9d
    jne .Ldate_today_month_days
    mov $29, %r10d
    call hbc_date_pack
    mov $28, %r10d
    test %rax, %rax
    jz .Ldate_today_month_days
    inc %r10d
.Ldate_today_month_days:
    cmp %r10, -8(%rbp)
    jb .Ldate_today_finish
    sub %r10, -8(%rbp)
    incl -16(%rbp)
    jmp .Ldate_today_month
.Ldate_today_finish:
    mov -12(%rbp), %r8d
    mov -32(%rbp), %ecx
    sub %ecx, %r8d
    mov -16(%rbp), %r9d
    mov -8(%rbp), %r10d
    inc %r10d
    call hbc_date_pack
    leave
    ret
.Ldate_today_fail:
    xor %eax, %eax
    leave
    ret
"#;

pub(crate) const DATE_TODAY_DARWIN: &str = r#"
    .text
# Preserve existing UTC contract. gettimeofday replaces time(); local
# timezone handling is deferred. timeval: tv_sec at 0, tv_usec at 8.
hbc_date_today:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    lea -48(%rbp), %rdi
    xor %esi, %esi
    mov $96, %eax
    syscall
    test %rax, %rax
    js .Ldate_today_fail
    mov -48(%rbp), %rax
    xor %edx, %edx
    mov $86400, %ecx
    div %rcx
    mov %rax, -8(%rbp)
    movl $1970, -12(%rbp)
.Ldate_today_year:
    mov -12(%rbp), %r8d
    mov $2, %r9d
    mov $29, %r10d
    call hbc_date_pack
    mov $365, %ecx
    test %rax, %rax
    jz .Ldate_today_year_days
    inc %ecx
.Ldate_today_year_days:
    cmp %rcx, -8(%rbp)
    jb .Ldate_today_month_start
    sub %rcx, -8(%rbp)
    incl -12(%rbp)
    jmp .Ldate_today_year
.Ldate_today_month_start:
    movl $1, -16(%rbp)
.Ldate_today_month:
    mov -12(%rbp), %r8d
    mov -16(%rbp), %r9d
    lea .Ldate_month_lengths(%rip), %rcx
    movzbl -1(%rcx,%r9), %r10d
    cmp $2, %r9d
    jne .Ldate_today_month_days
    mov $29, %r10d
    call hbc_date_pack
    mov $28, %r10d
    test %rax, %rax
    jz .Ldate_today_month_days
    inc %r10d
.Ldate_today_month_days:
    cmp %r10, -8(%rbp)
    jb .Ldate_today_finish
    sub %r10, -8(%rbp)
    incl -16(%rbp)
    jmp .Ldate_today_month
.Ldate_today_finish:
    mov -12(%rbp), %r8d
    mov -16(%rbp), %r9d
    mov -8(%rbp), %r10d
    inc %r10d
    call hbc_date_pack
    leave
    ret
.Ldate_today_fail:
    xor %eax, %eax
    leave
    ret
"#;

pub(crate) const DATE_TODAY_WINDOWS: &str = r#"
    .text
hbc_date_today:
    push %rbp
    mov %rsp, %rbp
    sub $64, %rsp
    lea -16(%rbp), %rcx
    call GetLocalTime
    movzwl -16(%rbp), %r8d
    movzwl -14(%rbp), %r9d
    movzwl -10(%rbp), %r10d
    call hbc_date_pack
    leave
    ret
"#;

pub(crate) const SECONDS_LINUX: &str = r#"
    .text
# hbc_seconds: xmm0 = seconds since midnight (double), rdi = meta
# ((width 10 << 16) | dec 2). Local time of day: the UTC epoch second plus
# the offset of hbc_tz_off (TZ / /etc/localtime; UTC when unreadable).
# clock_gettime(CLOCK_REALTIME): millisecond fraction like Harbour's.
hbc_seconds:
    push %rbp
    mov %rsp, %rbp
    sub $16, %rsp
    xor %edi, %edi
    lea -16(%rbp), %rsi
    mov $228, %eax
    syscall
    test %rax, %rax
    jnz .Lseconds_lfail
    mov -16(%rbp), %rdi
    call hbc_tz_off
    add %rax, -16(%rbp)
.Lseconds_neg:
    cmpq $0, -16(%rbp)
    jge .Lseconds_pos
    addq $86400, -16(%rbp)
    jmp .Lseconds_neg
.Lseconds_pos:
    mov -8(%rbp), %rax
    xor %edx, %edx
    mov $1000000, %ecx
    div %rcx
    mov %rax, %r8
    mov -16(%rbp), %rax
    xor %edx, %edx
    mov $86400, %ecx
    div %rcx
    cvtsi2sd %rdx, %xmm0
    cvtsi2sd %r8, %xmm1
    mov $1000, %eax
    cvtsi2sd %eax, %xmm2
    divsd %xmm2, %xmm1
    addsd %xmm1, %xmm0
    jmp .Lseconds_ldone
.Lseconds_lfail:
    xorpd %xmm0, %xmm0
.Lseconds_ldone:
    mov $655362, %edi
    leave
    ret
"#;

pub(crate) const SECONDS_DARWIN: &str = r#"
    .text
# hbc_seconds on Darwin: gettimeofday (UTC, like the date helper);
# timeval tv_sec at 0, tv_usec at 8. Whole seconds only: tv_usec is not
# read, so there is no millisecond fraction (the Linux and Windows helpers
# keep milliseconds). Compiled by the manifest check, not executed.
hbc_seconds:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    lea -32(%rbp), %rdi
    xor %esi, %esi
    mov $96, %eax
    syscall
    xor %edx, %edx
    test %rax, %rax
    js .Lseconds_fail
    mov -32(%rbp), %rax
    mov $86400, %ecx
    div %rcx
.Lseconds_fail:
    cvtsi2sd %rdx, %xmm0
    mov $655362, %edi
    leave
    ret
"#;

pub(crate) const SECONDS_WINDOWS: &str = r#"
    .text
# hbc_seconds: xmm0 = seconds since midnight (double), rdi = meta.
# The 16-byte SYSTEMTIME lives at -16(%rbp), ABOVE the 32-byte shadow
# space of the call (rsp = rbp-48, shadow = rbp-48..rbp-16), so the callee
# cannot clobber it. wHour/wMinute/wSecond are at +8/+10/+12.
hbc_seconds:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    lea -16(%rbp), %rcx
    call GetLocalTime
    movzwl -8(%rbp), %eax
    movzwl -6(%rbp), %ecx
    movzwl -4(%rbp), %edx
    imul $3600, %eax, %eax
    imul $60, %ecx, %ecx
    add %ecx, %eax
    add %edx, %eax
    cvtsi2sd %eax, %xmm0
    movzwl -2(%rbp), %eax
    cvtsi2sd %eax, %xmm1
    mov $1000, %eax
    cvtsi2sd %eax, %xmm2
    divsd %xmm2, %xmm1
    addsd %xmm1, %xmm0
    mov $655362, %edi
    leave
    ret
"#;

pub(crate) const ASORT_BLOCK_HELPER: &str = r#"
    .text
# hbc_asort_b: rdi = cells, rsi = count, rdx = start (1-based), rcx =
# count (-1 -> to the end), r8 = bOrder block function pointer,
# r9 = element family (0: Dyn integer cells, 1: borrowed Str pairs),
# r10 = the owner's %rbp (captures context; reloaded before every block
# call). Stable insertion sort over cells[start-1 .. start-1+count):
# the block receives the two ELEMENTS (x, y) and TRUE places x before y.
# Slots: -8 family, -16 owner ctx, -24 base (0-based first index),
# -32 end (exclusive), -40 i.
hbc_asort_b:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $56, %rsp
    mov %r9, -8(%rbp)
    mov %r10, -16(%rbp)
    mov %rdi, %rbx
    mov %rsi, %r12
    test %r12, %r12
    jz .Lsrtb_done
    cmp $1, %rdx
    jge .Lsrtb_sok
    mov $1, %rdx
.Lsrtb_sok:
    cmp %r12, %rdx
    jg .Lsrtb_done
    # a count below 1 sorts to the end (hbc_asort_i's -1 convention)
    test %rcx, %rcx
    jle .Lsrtb_all
    # count = min(count, len - start + 1)
    mov %r12, %rax
    sub %rdx, %rax
    inc %rax
    cmp %rax, %rcx
    jle .Lsrtb_cok
    mov %rax, %rcx
    jmp .Lsrtb_cok
.Lsrtb_all:
    mov %r12, %rax
    sub %rdx, %rax
    inc %rax
    mov %rax, %rcx
.Lsrtb_cok:
    lea -1(%rdx), %rax
    mov %rax, -24(%rbp)
    add %rcx, %rax
    mov %rax, -32(%rbp)
    mov %r8, %r13
    mov -24(%rbp), %rax
    inc %rax
    mov %rax, -40(%rbp)
.Lsrtb_i:
    mov -40(%rbp), %rax
    cmp -32(%rbp), %rax
    jae .Lsrtb_done
    mov %rax, %r14
.Lsrtb_j:
    mov -24(%rbp), %rax
    cmp %rax, %r14
    jbe .Lsrtb_nexti
    # ---- compare cell[j] vs cell[j-1] through the block ----
    mov %r14, %rcx
    shl $4, %rcx
    add %rbx, %rcx
    cmpq $0, -8(%rbp)
    jne .Lsrtb_strA
    mov (%rcx), %rax
    mov 8(%rcx), %rdx
    call hbc_dyn_to_i64
    jmp .Lsrtb_Agot
.Lsrtb_strA:
    mov 8(%rcx), %rax
    test %rax, %rax
    jnz .Lsrtb_strA2
    xor %edx, %edx
    jmp .Lsrtb_Agot
.Lsrtb_strA2:
    mov -8(%rax), %rdx
.Lsrtb_Agot:
    push %rdx
    push %rax
    mov %r14, %rcx
    shl $4, %rcx
    add %rbx, %rcx
    sub $16, %rcx
    cmpq $0, -8(%rbp)
    jne .Lsrtb_strB
    mov (%rcx), %rax
    mov 8(%rcx), %rdx
    call hbc_dyn_to_i64
    jmp .Lsrtb_Bgot
.Lsrtb_strB:
    mov 8(%rcx), %rax
    test %rax, %rax
    jnz .Lsrtb_strB2
    xor %edx, %edx
    jmp .Lsrtb_Bgot
.Lsrtb_strB2:
    mov -8(%rax), %rdx
.Lsrtb_Bgot:
    push %rdx
    push %rax
    mov -16(%rbp), %r10
    mov %r13, %r11
    test $1, %r11
    jz 8f
    dec %r11
    mov 8(%r11), %r10
    lea 16(%r11,%r10), %r10
    mov (%r11), %r11
8:
    call *%r11
    add $32, %rsp
    test %rax, %rax
    jz .Lsrtb_nexti
    # ---- swap cell[j] and cell[j-1] ----
    mov %r14, %rcx
    shl $4, %rcx
    add %rbx, %rcx
    sub $16, %rcx
    mov (%rcx), %rax
    mov 8(%rcx), %rdx
    mov 16(%rcx), %rsi
    mov 24(%rcx), %rdi
    mov %rsi, (%rcx)
    mov %rdi, 8(%rcx)
    mov %rax, 16(%rcx)
    mov %rdx, 24(%rcx)
    dec %r14
    jmp .Lsrtb_j
.Lsrtb_nexti:
    incq -40(%rbp)
    jmp .Lsrtb_i
.Lsrtb_done:
    lea -40(%rbp), %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret
"#;

pub(crate) const ATOKENS_HELPER: &str = r#"
    .text
# hbc_atokens: clean-room hb_ATokens(cString [, cDelim [, lSkipStrings
# [, lDoubleQuoteOnly]]]) runtime, fitted from the black-box oracle spec
# only (atokens-oracle-spec; model + evidence in the atokens package
# README - 1628/1628 scored rows).
#   rdi = string bytes, rsi = length
#   rdx = separator bytes, rcx = separator length (mode 1 only)
#   r8  = mode: 0 default (space separator, empty tokens dropped),
#         1 string separator (multi-byte, empty tokens kept),
#         2 single whole-string token (logical .T. separator)
#   r9  = flags: bit0 skip quoted stretches, bit1 double-quote only
# Returns the DArrS pair: rax = cells, rdx = count. Cell layout is the
# hbc_aclone_s convention: an 8-byte count header at cells-8, then
# 16-byte {tag, payload} cells; token strings are owned hbc_strcpy
# copies under tag 2, released by hbc_sfree.
# Oracle-pinned behaviour: an EMPTY separator string falls back to mode 0
# (A_0066-A_0070, A_0171-A_0175); with no/empty input in mode 0 the
# result is exactly one empty token (A_0001, A_0036); quote state is
# flat, opens anywhere including mid-token, closes on the same byte, an
# unterminated quote runs to the end (A_0668/A_0703/A_0738); [ ] and
# backtick are NOT quotes (A_0946/A_0981); bit1 restricts the quote set
# to '"' (A_0634/A_1019).
hbc_atokens:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $72, %rsp
    mov %rdi, -48(%rbp)    # str ptr
    mov %rsi, -56(%rbp)    # str len
    mov %rdx, -64(%rbp)    # delim ptr
    mov %rcx, -72(%rbp)    # delim len
    mov %r8, -80(%rbp)     # mode
    mov %r9, -88(%rbp)     # flags
    # mode 1 with an empty separator string falls back to mode 0
    cmp $1, %r8
    jne .Latk_modedone
    test %rcx, %rcx
    jnz .Latk_modedone
    xor %r8d, %r8d
    mov %r8, -80(%rbp)
.Latk_modedone:
    # mode 2: single whole-string token
    cmp $2, %r8
    jne .Latk_notwhole
    mov $24, %edi
    call hbc_alloc
    mov %rax, %r14
    movq $1, (%r14)      # count header
    mov -48(%rbp), %rdi
    mov -56(%rbp), %rsi
    call hbc_strcpy
    movq $2, 8(%r14)     # cell 0 tag: owned string
    mov %rax, 16(%r14)   # cell 0 payload
    lea 8(%r14), %rax
    mov $1, %edx
    jmp .Latk_out
.Latk_notwhole:
    # mode 0: separator is one space byte
    cmpq $0, -80(%rbp)
    jne .Latk_delimok
    lea .Latk_space(%rip), %rax
    mov %rax, -64(%rbp)
    movq $1, -72(%rbp)
.Latk_delimok:
    # cells: (len+1) 16-byte cells max, plus the 8-byte count header
    mov -56(%rbp), %rdi
    inc %rdi
    shl $4, %rdi
    add $8, %rdi
    jc hbc_oom
    call hbc_alloc
    add $8, %rax
    mov %rax, %r14       # cells base (count header at -8(%r14))
    xor %r15d, %r15d     # token count
    mov -48(%rbp), %r12    # cursor
    mov %r12, %rbx         # token start
    mov %r12, %r13         # end
    add -56(%rbp), %r13
    movb $0, -96(%rbp)     # quote state
.Latk_scan:
    cmp %r13, %r12
    jae .Latk_last
    testb $1, -88(%rbp)
    jz .Latk_delimchk
    movzbl -96(%rbp), %eax # q
    test %eax, %eax
    jz .Latk_notinq
    movzbl (%r12), %ecx
    cmp %eax, %ecx
    jne .Latk_adv
    movb $0, -96(%rbp)
    jmp .Latk_adv
.Latk_notinq:
    movzbl (%r12), %eax
    cmp $34, %eax
    je .Latk_setq
    testb $2, -88(%rbp)
    jnz .Latk_delimchk
    cmp $39, %eax
    jne .Latk_delimchk
.Latk_setq:
    mov %al, -96(%rbp)
    jmp .Latk_adv
.Latk_delimchk:
    mov -72(%rbp), %rax    # delim len
    mov %r13, %rdx
    sub %r12, %rdx
    cmp %rax, %rdx
    jb .Latk_adv
    xor %r10d, %r10d
.Latk_cmploop:
    cmp %rax, %r10
    jae .Latk_matched
    mov -64(%rbp), %rsi
    movzbl (%rsi,%r10), %ecx
    movzbl (%r12,%r10), %edx
    cmp %cl, %dl
    jne .Latk_adv
    inc %r10
    jmp .Latk_cmploop
.Latk_matched:
    # flush [rbx, r12); mode 0 drops empty tokens at emission
    mov %r12, %rsi
    sub %rbx, %rsi
    jnz .Latk_emit
    cmpq $0, -80(%rbp)
    je .Latk_skipempty
.Latk_emit:
    mov %rbx, %rdi
    call .Latk_store
.Latk_skipempty:
    add -72(%rbp), %r12
    mov %r12, %rbx
    jmp .Latk_scan
.Latk_adv:
    inc %r12
    jmp .Latk_scan
.Latk_last:
    mov %r13, %rsi
    sub %rbx, %rsi
    jnz .Latk_emitlast
    cmpq $0, -80(%rbp)
    jne .Latk_emitlast
    # mode 0 trailing separator produced no token; if NOTHING was emitted
    # the result is exactly one empty token
    test %r15, %r15
    jnz .Latk_done
    mov %rbx, %rdi
    xor %esi, %esi
    call .Latk_store
    jmp .Latk_done
.Latk_emitlast:
    mov %rbx, %rdi
    call .Latk_store
.Latk_done:
    # Exact-size the result block. The scan reserved len+1 cells of
    # capacity, but the header word is BOTH the live count readers see
    # and the capacity hbc_free uses to compute the unmap length
    # (hbc_aclone_s convention, where count == capacity), so the
    # returned block must hold exactly r15 cells.
    mov -56(%rbp), %rax
    inc %rax               # reserved capacity in elements
    cmp %rax, %r15
    je .Latk_exact
    mov %rax, -8(%r14)     # scan block header = its true capacity
    mov %r15, %rdi
    shl $4, %rdi
    add $8, %rdi
    jc hbc_oom
    call hbc_alloc
    lea 8(%rax), %r12      # new cells base (header written below)
    xor %r13d, %r13d
.Latk_copy:
    cmp %r15, %r13
    jae .Latk_copied
    mov %r13, %rax
    shl $4, %rax
    mov (%r14,%rax), %rcx
    mov %rcx, (%r12,%rax)
    mov 8(%r14,%rax), %rcx
    mov %rcx, 8(%r12,%rax)
    inc %r13
    jmp .Latk_copy
.Latk_copied:
    mov %r14, %rdi
    mov $16, %esi
    call hbc_free          # token strings stay owned by the moved cells
    mov %r12, %r14
.Latk_exact:
    mov %r15, -8(%r14)   # count header (== capacity: exact block)
    mov %r14, %rax
    mov %r15, %rdx
.Latk_out:
    add $72, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret
# .Latk_store: rdi = token bytes, rsi = length -> appended owned copy at
# cells[r15]; clobbers volatile registers only.
.Latk_store:
    sub $8, %rsp
    call hbc_strcpy
    mov %r15, %r10
    shl $4, %r10
    movq $2, (%r14,%r10)
    mov %rax, 8(%r14,%r10)
    inc %r15
    add $8, %rsp
    ret
.Latk_space:
    .byte 32
"#;

pub(crate) const DESCEND_HELPER: &str = r#"
    .text
# hbc_descend_str: borrowed rdi/rsi -> OWNED copy with every byte mapped
# to 256-b (oracle-measured; a single NUL byte maps to NUL, which
# the formula already produces).
hbc_descend_str:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    sub $8, %rsp
    mov %rdi, %r13
    mov %rsi, %r12
    call hbc_stralloc
    mov %rax, %rbx
    mov %r12, %rcx
    mov %r13, %rsi
    mov %rbx, %rdi
.Ldesc_scalar:
    test %rcx, %rcx
    jz .Ldesc_done
    movzbl (%rsi), %eax
    mov $256, %r10d
    sub %eax, %r10d
    mov %r10b, (%rdi)
    inc %rsi
    inc %rdi
    dec %rcx
    jnz .Ldesc_scalar
.Ldesc_done:
    mov %rbx, %rax
    mov %r12, %rdx
    add $8, %rsp
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret

# hbc_descend_date: rdi = packed civil date -> rax/rdx = 5231808 - julian
# day (Harbour date-to-number conversion). The julian day is the
# Hinnant day number plus the 1970-01-01 anchor (JDN 2440588).
hbc_descend_date:
    push %rbx
    mov %rdi, %rbx
    call hbc_date_days
    add $2440588, %rax
    mov $5231808, %r10d
    sub %rax, %r10d
    mov %r10, %rax
    xor %edx, %edx
    pop %rbx
    ret

# hbc_descend_num: xmm0 = value -> xmm0 = -value (double), rdi = the
# default 10.2 metadata like hbc_seconds. When the printed result (two
# decimals, sign included) needs more than 13 characters the metadata is
# 20.2 (the oracle prints 23 columns). Measured rule (DESCEND1 grids): wide
# when the result is below -999999999 or above 9999999999 (strictly; the
# integers -999999999 and 9999999999 themselves stay narrow).
hbc_descend_num:
    xorpd %xmm1, %xmm1
    subsd %xmm0, %xmm1
    movaps %xmm1, %xmm0
    mov $655362, %edi
    movabs $0xc1cdcd64ff800000, %rax
    movq %rax, %xmm2
    ucomisd %xmm0, %xmm2
    ja .Ldesc_wide
    movabs $0x4202a05f1ff80000, %rax
    movq %rax, %xmm3
    ucomisd %xmm3, %xmm0
    ja .Ldesc_wide
    ret
.Ldesc_wide:
    mov $1310722, %edi
    ret
"#;

pub(crate) const TIME_LINUX: &str = r#"
    .text
# hbc_time_str: rax/rdx = owned "HH:MM:SS" (8 bytes), local 24-hour time
# of day. Same local-wall-clock base as hbc_seconds (UTC epoch plus
# hbc_tz_off, wrapped into 0..86399), formatted with two digits per
# field and ':' separators.
hbc_time_str:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    xor %edi, %edi
    lea -16(%rbp), %rsi
    mov $228, %eax
    syscall
    test %rax, %rax
    jz .Ltime_lgot
    movq $0, -16(%rbp)
.Ltime_lgot:
    mov -16(%rbp), %rdi
    call hbc_tz_off
    add %rax, -16(%rbp)
.Ltime_neg:
    cmpq $0, -16(%rbp)
    jge .Ltime_pos
    addq $86400, -16(%rbp)
    jmp .Ltime_neg
.Ltime_pos:
    mov -16(%rbp), %rax
    xor %edx, %edx
    mov $86400, %ecx
    div %rcx
    mov %rdx, %rax
    # hour = sec / 3600
    xor %edx, %edx
    mov $3600, %ecx
    div %rcx
    mov %rax, %r8
    mov %rdx, %r9
    # minute = rem / 60
    mov %r9, %rax
    xor %edx, %edx
    mov $60, %ecx
    div %rcx
    mov %rax, %r10
    mov %rdx, %r11
    # hour digits
    mov %r8, %rax
    xor %edx, %edx
    mov $10, %ecx
    div %rcx
    add $48, %eax
    add $48, %edx
    mov %al, -24(%rbp)
    mov %dl, -23(%rbp)
    movb $58, -22(%rbp)
    # minute digits
    mov %r10, %rax
    xor %edx, %edx
    mov $10, %ecx
    div %rcx
    add $48, %eax
    add $48, %edx
    mov %al, -21(%rbp)
    mov %dl, -20(%rbp)
    movb $58, -19(%rbp)
    # second digits
    mov %r11, %rax
    xor %edx, %edx
    mov $10, %ecx
    div %rcx
    add $48, %eax
    add $48, %edx
    mov %al, -18(%rbp)
    mov %dl, -17(%rbp)
    lea -24(%rbp), %rdi
    mov $8, %esi
    call hbc_strcpy
    leave
    ret
"#;

pub(crate) const TIME_DARWIN: &str = r#"
    .text
# hbc_time_str on Darwin: gettimeofday (UTC, like the seconds helper),
# whole seconds, wrapped into the UTC day (no TZ query, matching the
# Darwin seconds helper); a failed read formats 00:00:00.
hbc_time_str:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    lea -48(%rbp), %rdi
    xor %esi, %esi
    mov $96, %eax
    syscall
    test %rax, %rax
    jz .Ltime_dgot
    movq $0, -48(%rbp)
.Ltime_dgot:
    mov -48(%rbp), %rax
    mov $86400, %ecx
    div %rcx
    mov %rdx, %rax
    xor %edx, %edx
    mov $3600, %ecx
    div %rcx
    mov %rax, %r8
    mov %rdx, %r9
    mov %r9, %rax
    xor %edx, %edx
    mov $60, %ecx
    div %rcx
    mov %rax, %r10
    mov %rdx, %r11
    mov %r8, %rax
    xor %edx, %edx
    mov $10, %ecx
    div %rcx
    add $48, %eax
    add $48, %edx
    mov %al, -40(%rbp)
    mov %dl, -39(%rbp)
    movb $58, -38(%rbp)
    mov %r10, %rax
    xor %edx, %edx
    mov $10, %ecx
    div %rcx
    add $48, %eax
    add $48, %edx
    mov %al, -37(%rbp)
    mov %dl, -36(%rbp)
    movb $58, -35(%rbp)
    mov %r11, %rax
    xor %edx, %edx
    mov $10, %ecx
    div %rcx
    add $48, %eax
    add $48, %edx
    mov %al, -34(%rbp)
    mov %dl, -33(%rbp)
    lea -40(%rbp), %rdi
    mov $8, %esi
    call hbc_strcpy
    leave
    ret
"#;

pub(crate) const TIME_WINDOWS: &str = r#"
    .text
# hbc_time_str: rax/rdx = owned "HH:MM:SS" (8 bytes) from GetLocalTime.
# The 16-byte SYSTEMTIME lives at -48(%rbp), ABOVE the 32-byte shadow
# space of the call (rsp = rbp-64, shadow = rbp-64..rbp-48); the result
# bytes live at -24..-17(%rbp). wHour/wMinute/wSecond at +8/+10/+12.
hbc_time_str:
    push %rbp
    mov %rsp, %rbp
    sub $64, %rsp
    lea -48(%rbp), %rcx
    call GetLocalTime
    movzwl -40(%rbp), %eax
    xor %edx, %edx
    mov $10, %ecx
    div %ecx
    add $48, %eax
    add $48, %edx
    mov %al, -24(%rbp)
    mov %dl, -23(%rbp)
    movb $58, -22(%rbp)
    movzwl -38(%rbp), %eax
    xor %edx, %edx
    mov $10, %ecx
    div %ecx
    add $48, %eax
    add $48, %edx
    mov %al, -21(%rbp)
    mov %dl, -20(%rbp)
    movb $58, -19(%rbp)
    movzwl -36(%rbp), %eax
    xor %edx, %edx
    mov $10, %ecx
    div %ecx
    add $48, %eax
    add $48, %edx
    mov %al, -18(%rbp)
    mov %dl, -17(%rbp)
    lea -24(%rbp), %rdi
    mov $8, %esi
    call hbc_strcpy
    leave
    ret
"#;

// Original implementation: Linux uname syscall, system/release/machine.
// Each kernel field is bounded by the Linux utsname 65-byte ABI slot.
pub(crate) const OS_UNAME_LINUX_HELPER: &str = r#"
.text
hbc_os_uname_linux:
    push %rbp
    mov %rsp, %rbp
    sub $608, %rsp
    mov %rsp, %rdi
    mov $63, %eax
    syscall
    test %rax, %rax
    js .Los_uname_fail
    lea 400(%rsp), %r8
    xor %r9d, %r9d
.Los_uname_field:
    lea .Los_uname_offsets(%rip), %r10
    mov (%r10,%r9,4), %esi
    lea (%rsp,%rsi), %rdi
    xor %ecx, %ecx
.Los_uname_byte:
    cmp $65, %ecx
    jae .Los_uname_fail
    mov (%rdi,%rcx), %al
    test %al, %al
    jz .Los_uname_next
    mov %al, (%r8)
    inc %r8
    inc %ecx
    jmp .Los_uname_byte
.Los_uname_next:
    inc %r9d
    cmp $3, %r9d
    je .Los_uname_copy
    movb $32, (%r8)
    inc %r8
    jmp .Los_uname_field
.Los_uname_copy:
    lea 400(%rsp), %rdi
    mov %r8, %rsi
    sub %rdi, %rsi
    call hbc_strcpy
    leave
    ret
.Los_uname_fail:
    call hbc_type_error
.section .rodata
.align 4
.Los_uname_offsets: .long 0,130,260
.text
"#;

// Own Linux helper, fitted to external hb_MilliSeconds observations.
// Absolute UTC milliseconds with civil-day epoch offset, independent of TZ.
// No monotonic-clock claim. The public no-argument profile is checked above.
pub(crate) const MILLISECONDS_LINUX: &str = r#"
    .text
hbc_milliseconds:
    sub $24, %rsp
    xor %edi, %edi
    mov %rsp, %rsi
    mov $228, %eax
    syscall
    test %rax, %rax
    jnz .Lmilliseconds_fail
    mov (%rsp), %r8
    imul $1000, %r8
    mov 8(%rsp), %rax
    xor %edx, %edx
    mov $1000000, %ecx
    div %rcx
    add %r8, %rax
    movabs $210866803200000, %rcx
    add %rcx, %rax
    xor %edx, %edx
    add $24, %rsp
    ret
.Lmilliseconds_fail:
    xor %eax, %eax
    xor %edx, %edx
    add $24, %rsp
    ret
"#;

// Own weekday prefix arithmetic; ordinals are nonnegative Julian day numbers.
// Day zero has the same weekday residue as Monday. Its use for an empty date
// is local to ft_Workdays and does not change subtraction of dates.
pub(crate) const WORKDAYS_HELPER: &str = r#"
.text
hbc_ft_workdays:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp
    mov %rsi, 8(%rsp)
    xor %eax, %eax
    test %rdi, %rdi
    je .Lwork_a_ord
    call hbc_date_days
    add $2440588, %rax
.Lwork_a_ord:
    mov %rax, (%rsp)
    mov 8(%rsp), %rdi
    xor %eax, %eax
    test %rdi, %rdi
    je .Lwork_b_ord
    call hbc_date_days
    add $2440588, %rax
.Lwork_b_ord:
    mov (%rsp), %rdi
    cmp %rax, %rdi
    jle .Lwork_sorted
    xchg %rax, %rdi
.Lwork_sorted:
    mov %rax, 8(%rsp)
    mov %rdi, (%rsp)
    mov %rax, %rdi
    call .Lwork_prefix
    mov %rax, 16(%rsp)
    mov (%rsp), %rdi
    dec %rdi
    call .Lwork_prefix
    mov 16(%rsp), %rdx
    sub %rax, %rdx
    xor %eax, %eax
    test %rdx, %rdx
    je .Lwork_done
    mov 8(%rsp), %rdi
    cmp (%rsp), %rdi
    je .Lwork_done
    cvtsi2sd %rdx, %xmm0
    movq %xmm0, %rdi
    mov $655362, %esi
    call hbc_float_new
.Lwork_done:
    leave
    ret

# Inclusive Mon-Fri prefix [0, rdi], or zero if rdi < 0.
.Lwork_prefix:
    xor %eax, %eax
    test %rdi, %rdi
    js .Lwork_prefix_done
    mov %rdi, %rax
    xor %edx, %edx
    mov $7, %ecx
    div %rcx
    inc %rdx
    mov $5, %ecx
    cmp %rcx, %rdx
    cmova %rcx, %rdx
    lea (%rax,%rax,4), %rax
    add %rdx, %rax
.Lwork_prefix_done:
    ret
"#;
