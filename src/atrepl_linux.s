# Original MIT counted-byte AtRepl: replace non-overlapping occurrences of the
# search bytes in the text (first N, or only the Nth / last in mode T), after
# ignoring the leading bytes. rdi=frame: 0 search ptr,8 len,16 text ptr,24 len,
# 32 repl ptr,40 len,48 n,56 mode,64 ignore -> owned exact-length string rax/rdx.
.text
hbc_atrepl_linux:
    push %rbp
    mov %rsp, %rbp
    push %rbx
    push %r12
    push %r13
    push %r14
    push %r15
    sub $40, %rsp
    mov %rdi, %r12
    xor %r14d, %r14d
    mov 64(%r12), %r13
    test %r13, %r13
    js .Lar_cdone
    cmpq $0, 8(%r12)
    je .Lar_cdone
    mov 24(%r12), %rax
    sub %r13, %rax
    cmp 8(%r12), %rax
    jl .Lar_cdone
.Lar_cl:
    mov %r13, %rax
    add 8(%r12), %rax
    cmp 24(%r12), %rax
    ja .Lar_cdone
    mov 16(%r12), %rdi
    add %r13, %rdi
    mov 0(%r12), %rsi
    mov 8(%r12), %rcx
.Lar_cm:
    movzbl (%rsi), %eax
    movzbl (%rdi), %edx
    cmp %edx, %eax
    jne .Lar_cmiss
    inc %rsi
    inc %rdi
    dec %rcx
    jnz .Lar_cm
    inc %r14
    add 8(%r12), %r13
    jmp .Lar_cl
.Lar_cmiss:
    inc %r13
    jmp .Lar_cl
.Lar_cdone:
    # lo=0(%rsp) hi=8(%rsp)
    cmpq $0, 56(%r12)
    jne .Lar_mt
    movq $1, 0(%rsp)
    mov 48(%r12), %rax
    test %rax, %rax
    jg .Lar_fhi
    movabs $0x7fffffffffffffff, %rax
.Lar_fhi:
    mov %rax, 8(%rsp)
    jmp .Lar_rr
.Lar_mt:
    mov 48(%r12), %rax
    test %rax, %rax
    jg .Lar_mset
    je .Lar_mlast
    movq $1, 0(%rsp)
    movq $0, 8(%rsp)
    jmp .Lar_rr
.Lar_mlast:
    mov %r14, %rax
.Lar_mset:
    mov %rax, 0(%rsp)
    mov %rax, 8(%rsp)
.Lar_rr:
    # R = max(0, min(hi,K) - lo + 1), 0 if K == 0 -> 16(%rsp)
    movq $0, 16(%rsp)
    movq $-1, 32(%rsp)
    test %r14, %r14
    jz .Lar_len
    mov 8(%rsp), %rax
    cmp %r14, %rax
    jle .Lar_min
    mov %r14, %rax
.Lar_min:
    sub 0(%rsp), %rax
    inc %rax
    js .Lar_len
    mov %rax, 16(%rsp)
    cmpq $0, 56(%r12)
    je .Lar_len
    cmpq $0, 48(%r12)
    jne .Lar_len
    mov 24(%r12), %r13
    sub 8(%r12), %r13
.Lar_bs:
    mov 16(%r12), %rdi
    add %r13, %rdi
    mov 0(%r12), %rsi
    mov 8(%r12), %rcx
.Lar_bsm:
    movzbl (%rsi), %eax
    movzbl (%rdi), %edx
    cmp %edx, %eax
    jne .Lar_bsn
    inc %rsi
    inc %rdi
    dec %rcx
    jnz .Lar_bsm
    mov %r13, 32(%rsp)
    jmp .Lar_len
.Lar_bsn:
    dec %r13
    jmp .Lar_bs
.Lar_len:
    mov 40(%r12), %rax
    sub 8(%r12), %rax
    imul 16(%rsp), %rax
    add 24(%r12), %rax
    mov %rax, 24(%rsp)
    mov %rax, %rsi
    call hbc_stralloc
    mov %rax, %rbx
    mov %rax, %r15
    cmpq $0, 16(%rsp)
    jne .Lar_build
    mov 16(%r12), %rsi
    mov 24(%r12), %rcx
    test %rcx, %rcx
    jz .Lar_cp1e
.Lar_cp1:
    movzbl (%rsi), %eax
    mov %al, (%r15)
    inc %rsi
    inc %r15
    dec %rcx
    jnz .Lar_cp1
.Lar_cp1e:
    jmp .Lar_done
.Lar_build:
    cmpq $0, 32(%rsp)
    jl .Lar_gen
    mov 32(%rsp), %r13
    mov 16(%r12), %rsi
    mov %r13, %rcx
    test %rcx, %rcx
    jz .Lar_s1e
.Lar_s1:
    movzbl (%rsi), %eax
    mov %al, (%r15)
    inc %rsi
    inc %r15
    dec %rcx
    jnz .Lar_s1
.Lar_s1e:
    mov 32(%r12), %rsi
    mov 40(%r12), %rcx
    test %rcx, %rcx
    jz .Lar_s2e
.Lar_s2:
    movzbl (%rsi), %eax
    mov %al, (%r15)
    inc %rsi
    inc %r15
    dec %rcx
    jnz .Lar_s2
.Lar_s2e:
    mov 16(%r12), %rsi
    add %r13, %rsi
    add 8(%r12), %rsi
    mov 24(%r12), %rcx
    sub %r13, %rcx
    sub 8(%r12), %rcx
    test %rcx, %rcx
    jz .Lar_done
.Lar_s3:
    movzbl (%rsi), %eax
    mov %al, (%r15)
    inc %rsi
    inc %r15
    dec %rcx
    jnz .Lar_s3
    jmp .Lar_done
.Lar_gen:
    mov 16(%r12), %rsi
    mov 64(%r12), %rcx
    test %rcx, %rcx
    jz .Lar_cp2e
.Lar_cp2:
    movzbl (%rsi), %eax
    mov %al, (%r15)
    inc %rsi
    inc %r15
    dec %rcx
    jnz .Lar_cp2
.Lar_cp2e:
    mov 64(%r12), %r13
    xor %r14d, %r14d
.Lar_bl:
    mov %r13, %rax
    add 8(%r12), %rax
    cmp 24(%r12), %rax
    ja .Lar_tail
    mov 16(%r12), %rdi
    add %r13, %rdi
    mov 0(%r12), %rsi
    mov 8(%r12), %rcx
.Lar_bm:
    movzbl (%rsi), %eax
    movzbl (%rdi), %edx
    cmp %edx, %eax
    jne .Lar_bmiss
    inc %rsi
    inc %rdi
    dec %rcx
    jnz .Lar_bm
    inc %r14
    cmp 0(%rsp), %r14
    jl .Lar_keep
    cmp 8(%rsp), %r14
    jg .Lar_keep
    mov 32(%r12), %rsi
    mov 40(%r12), %rcx
    test %rcx, %rcx
    jz .Lar_cp3e
.Lar_cp3:
    movzbl (%rsi), %eax
    mov %al, (%r15)
    inc %rsi
    inc %r15
    dec %rcx
    jnz .Lar_cp3
.Lar_cp3e:
    add 8(%r12), %r13
    jmp .Lar_bl
.Lar_keep:
    mov 16(%r12), %rax
    add %r13, %rax
    mov %rax, 32(%rsp)
    mov 32(%rsp), %rsi
    mov 8(%r12), %rcx
    test %rcx, %rcx
    jz .Lar_cp4e
.Lar_cp4:
    movzbl (%rsi), %eax
    mov %al, (%r15)
    inc %rsi
    inc %r15
    dec %rcx
    jnz .Lar_cp4
.Lar_cp4e:
    add 8(%r12), %r13
    jmp .Lar_bl
.Lar_bmiss:
    mov 16(%r12), %rax
    movzbl (%rax,%r13), %eax
    mov %al, (%r15)
    inc %r15
    inc %r13
    jmp .Lar_bl
.Lar_tail:
    mov 16(%r12), %rax
    add %r13, %rax
    mov %rax, 32(%rsp)
    mov 24(%r12), %rax
    sub %r13, %rax
    mov %rax, %r14
    mov 32(%rsp), %rsi
    mov %r14, %rcx
    test %rcx, %rcx
    jz .Lar_cp5e
.Lar_cp5:
    movzbl (%rsi), %eax
    mov %al, (%r15)
    inc %rsi
    inc %r15
    dec %rcx
    jnz .Lar_cp5
.Lar_cp5e:
    jmp .Lar_done
.Lar_done:
    mov %rbx, %rax
    mov 24(%rsp), %rdx
    add $40, %rsp
    pop %r15
    pop %r14
    pop %r13
    pop %r12
    pop %rbx
    pop %rbp
    ret
