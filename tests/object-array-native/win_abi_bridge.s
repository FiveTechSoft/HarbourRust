# Test harness only. Windows MS x64 C ABI <-> HarbourRust internal ABI.
# No mixed-ABI C functions on MinGW. All runtime entry points below have
# at most two integer/pointer arguments and a scalar/void return.
# Current runtime paths do not touch XMM6-XMM15.
.text
.macro HR_CALL name
.globl hr_call_\name
hr_call_\name:
    # Preserve Windows nonvolatile registers that SysV treats as volatile.
    push %rdi
    push %rsi
    sub $8, %rsp
    mov %rcx, %rdi
    mov %rdx, %rsi
    call \name
    add $8, %rsp
    pop %rsi
    pop %rdi
    ret
.endm

HR_CALL hrobj_new
HR_CALL hrobj_release
HR_CALL hbc_oarr_append
HR_CALL hbc_oarr_get
HR_CALL hbc_oarr_clear

.macro HR_CALLBACK name, mock
.globl \name
\name:
    # Preserve original return stack. Align even if an internal caller
    # uses a different stack parity; reserve 32-byte Windows shadow space.
    push %rbp
    mov %rsp, %rbp
    and $-16, %rsp
    sub $32, %rsp
    mov %rdi, %rcx
    mov %rsi, %rdx
    call \mock
    mov %rbp, %rsp
    pop %rbp
    ret
.endm

HR_CALLBACK hbc_alloc, hr_mock_alloc
HR_CALLBACK hbc_free, hr_mock_free
HR_CALLBACK hbc_freestr, hr_mock_freestr
HR_CALLBACK hbc_strcpy, hr_mock_strcpy
# The two following callbacks always abort; no aggregate return crossing.
HR_CALLBACK hbc_float_clone, hr_mock_float_clone
HR_CALLBACK hbc_oom, hr_mock_oom
