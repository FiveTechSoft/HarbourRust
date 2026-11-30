# Original MIT counted-byte bitwise complement copy.
# rdi=bytes,rsi=length -> independent owned string rax/rdx.
.text
hbc_charnot_linux:
    push %rbp
    mov %rsp, %rbp
    call hbc_strcpy
    mov %rax, %rdi
    mov %rdx, %rcx
    test %rcx, %rcx
    jz .Lcharnot_done
.Lcharnot_byte:
    notb (%rdi)
    inc %rdi
    dec %rcx
    jnz .Lcharnot_byte
.Lcharnot_done:
    leave
    ret
