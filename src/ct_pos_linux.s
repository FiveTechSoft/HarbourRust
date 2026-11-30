# Own MIT hbct-style AscPos/ValPos. rdi/rsi=string ptr,len; rdx=position
# (1-based); r8d=1 when no position was given (default = last byte);
# ecx=0 AscPos (byte value), 1 ValPos (digit value or 0).
# Returns the number in rax; 0 when the position is out of range.
.text
hbc_ctpos_linux:
    test %r8d, %r8d
    jz .Lctpos_given
    mov %rsi, %rdx
.Lctpos_given:
    xor %eax, %eax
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
