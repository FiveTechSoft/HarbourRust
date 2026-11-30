# Own MIT hbct-style CharOdd/CharEven/CharMix/CharShl/CharShr/CharRll/CharRlr.
# rdi/rsi=s ptr,len; rdx/rcx=s2 ptr,len (mix) or rdx=count (shifts); r8d=mode.
# modes: 0 odd, 1 even, 2 mix, 3 shl, 4 shr, 5 rll, 6 rlr.
# Returns an exact owned string in rax/rdx.
.text
hbc_ctmisc_linux:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $8, %rsp
    mov %rdi, %rbx
    mov %rsi, %r12
    mov %rdx, %r13
    mov %rcx, %r14
    mov %r8d, %r15d
    mov %rsi, %rax
    cmp $0, %r15d
    jne .Lctm_n1
    inc %rax
    shr $1, %rax
    jmp .Lctm_alloc
.Lctm_n1:
    cmp $1, %r15d
    jne .Lctm_n2
    shr $1, %rax
    jmp .Lctm_alloc
.Lctm_n2:
    cmp $2, %r15d
    jne .Lctm_alloc
    test %r14, %r14
    jz .Lctm_alloc
    add %rax, %rax
.Lctm_alloc:
    mov %rax, %rsi
    call hbc_stralloc
    mov %rax, %rdi
    mov %rdx, 0(%rsp)
    xor %ecx, %ecx
    cmp $2, %r15d
    je .Lctm_mix
    ja .Lctm_shift
    # odd (start 0) / even (start 1), step 2
    mov %r15d, %ecx
.Lctm_oe:
    cmp %r12, %rcx
    jae .Lctm_done
    movzbl (%rbx,%rcx), %eax
    mov %al, (%rdi)
    inc %rdi
    add $2, %rcx
    jmp .Lctm_oe
.Lctm_mix:
    test %r14, %r14
    jnz .Lctm_mix2
    xor %ecx, %ecx
.Lctm_copy:
    cmp %r12, %rcx
    jae .Lctm_done
    movzbl (%rbx,%rcx), %eax
    mov %al, (%rdi,%rcx)
    inc %rcx
    jmp .Lctm_copy
.Lctm_mix2:
    xor %ecx, %ecx
    xor %esi, %esi
.Lctm_mx:
    cmp %r12, %rcx
    jae .Lctm_done
    movzbl (%rbx,%rcx), %eax
    mov %al, (%rdi)
    movzbl (%r13,%rsi), %eax
    mov %al, 1(%rdi)
    add $2, %rdi
    inc %rsi
    cmp %r14, %rsi
    jb .Lctm_mxn
    xor %esi, %esi
.Lctm_mxn:
    inc %rcx
    jmp .Lctm_mx
.Lctm_shift:
    # r13 = count truncated to a signed 32-bit int (oracle: 2^32+3 acts as 3,
    # 2^31+3 acts as negative). Shifts use count&7; rotates: negative = identity.
    movslq %r13d, %rsi
    cmp $5, %r15d
    jb .Lctm_cnt
    test %rsi, %rsi
    jns .Lctm_cnt
    xor %esi, %esi
.Lctm_cnt:
    and $7, %esi
    mov %esi, %r8d
    xor %ecx, %ecx
.Lctm_sh:
    cmp %r12, %rcx
    jae .Lctm_done
    movzbl (%rbx,%rcx), %eax
    mov %r8d, %esi
    push %rcx
    mov %esi, %ecx
    cmp $3, %r15d
    je .Lctm_shl
    cmp $4, %r15d
    je .Lctm_shr
    cmp $5, %r15d
    je .Lctm_rll
    # rlr: (b >> n) | (b << (8-n))
    mov %eax, %edx
    shr %cl, %eax
    neg %ecx
    add $8, %ecx
    shl %cl, %edx
    or %edx, %eax
    jmp .Lctm_st
.Lctm_rll:
    mov %eax, %edx
    shl %cl, %eax
    neg %ecx
    add $8, %ecx
    shr %cl, %edx
    or %edx, %eax
    jmp .Lctm_st
.Lctm_shl:
    shl %cl, %eax
    jmp .Lctm_st
.Lctm_shr:
    shr %cl, %eax
.Lctm_st:
    pop %rcx
    mov %al, (%rdi,%rcx)
    inc %rcx
    jmp .Lctm_sh
.Lctm_done:
    # recover result pointer: rdi advanced for odd/even/mix, so recompute from length
    mov 0(%rsp), %rdx
    mov %rdi, %rax
    cmp $2, %r15d
    ja .Lctm_ptr_ok
    sub %rdx, %rax
    cmp $2, %r15d
    jne .Lctm_ptr_ok
    test %r14, %r14
    jnz .Lctm_ptr_ok
    # copy mode did not advance rdi
    mov %rdi, %rax
.Lctm_ptr_ok:
    add $8, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret
