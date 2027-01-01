.text
.globl invoke_gui
# SysV fn(pointer fn, size_t argc, cells*) -> Cell {tag,payload}; custom ABI.
invoke_gui:
    push %rbp
    mov %rsp,%rbp
    mov %rdi,%r11
    mov %rsi,%rcx
    xor %eax,%eax
1:  cmp %rcx,%rax
    jae 2f
    sub $16,%rsp
    mov (%rdx),%r8
    mov 8(%rdx),%r9
    mov %r8,(%rsp)
    mov %r9,8(%rsp)
    add $16,%rdx
    inc %rax
    jmp 1b
2:  sub $16,%rsp
    mov %rcx,(%rsp)
    movq $0,8(%rsp)
    call *%r11
    leave
    ret
# Native callback receives context in r10, as generated blocks do.
.p2align 1
.globl mock_scoped_callback
mock_scoped_callback:
    incq (%r10)
    xor %eax,%eax
    ret
.globl mock_detach_frame
mock_detach_frame:
    mov %rdi,%r10
    jmp hrgui_detach_frame
.section .note.GNU-stack,"",@progbits
