
# SysV internal ABI on both targets. One-based ordinal in rdi, operation
# in esi (0=name, 1=type, 2=width, 3=decimals). The caller copies any
# borrowed slice immediately, before another DBF operation can invalidate it.
# Layout: runtime/hrdbf.h hrdbf_area, hrdbf_field. Work-area stride comes
# from the target's embedded adapter (runtime/hrdbf_app.c hrdbf_wa).
.text
hrdbf_app_metadata:
    xor %eax, %eax
    xor %edx, %edx
    mov hrdbf_wa_cur(%rip), %ecx
    cmp $8, %ecx
    jae .Lhrmeta_missing
    imul $@STRIDE@, %rcx, %rcx
    lea hrdbf_wa_tab(%rip), %r8
    add %rcx, %r8
    cmpb $0, 40(%r8)
    je .Lhrmeta_missing
    movzwl 36(%r8), %ecx
    dec %rdi
    cmp %rcx, %rdi
    jae .Lhrmeta_missing
    shl $4, %rdi
    lea 64(%r8,%rdi), %rax
    test %esi, %esi
    je .Lhrmeta_name
    cmp $1, %esi
    je .Lhrmeta_type
    cmp $2, %esi
    je .Lhrmeta_width
    movzbl 13(%rax), %eax
    ret
.Lhrmeta_width:
    movzbl 12(%rax), %eax
    ret
.Lhrmeta_type:
    add $11, %rax
    mov $1, %edx
    ret
.Lhrmeta_name:
    cmp $11, %edx
    jae .Lhrmeta_done
    cmpb $0, (%rax,%rdx)
    je .Lhrmeta_done
    inc %rdx
    jmp .Lhrmeta_name
.Lhrmeta_missing:
    cmp $2, %esi
    jae .Lhrmeta_done
    lea .Lhrmeta_empty(%rip), %rax
.Lhrmeta_done:
    ret
.Lhrmeta_empty:
    .byte 0
