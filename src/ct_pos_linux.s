# Own MIT hbct-style AscPos/ValPos. rdi/rsi=string ptr,len; rdx=position
# (1-based, INT64_MIN = default, last byte); ecx=0 AscPos (byte value), 1 ValPos (digit value
# or 0). Returns the number in rax; 0 when the position is out of range.
.text
hbc_ctpos_linux:
    xor %eax, %eax
    movabs $0x8000000000000000, %r8
    cmp %r8, %rdx
    jne .Lctpos_given
    mov %rsi, %rdx
.Lctpos_given:
    test %rdx, %rdx
    jle .Lctpos_ret
    cmp %rsi, %rdx
    ja .Lctpos_ret
    movzbl -1(%rdi,%rdx), %eax
    test %ecx, %ecx
    jz .Lctpos_ret
    sub $48, %eax
    cmp $9, %eax
    jbe .Lctpos_ret
    xor %eax, %eax
.Lctpos_ret:
    ret
