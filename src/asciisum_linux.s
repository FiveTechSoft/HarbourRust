# Original MIT counted-byte signed sum (each byte counts as a signed char).
# rdi=bytes,rsi=length -> rax=sum.
.text
hbc_asciisum_linux:
    xor %eax, %eax
    test %rsi, %rsi
    jz .Lasciisum_done
.Lasciisum_byte:
    movsbq (%rdi), %r8
    add %r8, %rax
    inc %rdi
    dec %rsi
    jnz .Lasciisum_byte
.Lasciisum_done:
    ret
