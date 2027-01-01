"""Third native Win64 increment: page containers, string matrices and masks."""
def emit_v3(g):
    emit,win,pro,call,get,kind,number,ret,check,wtext = (g[k] for k in ("emit","win","pro","call","get","kind","number","ret","check","wtext"))
    # Win64 internal helpers use only volatile registers (also called by WndProc).
    pro("hrgui_apply_pages",112)
    emit("""mov %rcx,64(%rsp)
lea hrgui_handles(%rip),%r10
mov -8(%r10,%rcx,8),%rcx
test %rcx,%rcx
jz .Lgui_pages_done
mov $4875,%edx
xor %r8d,%r8d
xor %r9d,%r9d""")
    call("SendMessageW")
    emit("""movslq %eax,%rax
mov %rax,72(%rsp)
movq $1,80(%rsp)
.Lgui_pages_loop:
mov 80(%rsp),%rax
cmp hrgui_count(%rip),%rax
ja .Lgui_pages_done
lea hrgui_page_owner(%rip),%r10
mov 64(%rsp),%r11
cmp %r11,-8(%r10,%rax,8)
jne .Lgui_pages_next
lea hrgui_handles(%rip),%r10
mov -8(%r10,%rax,8),%rcx
test %rcx,%rcx
jz .Lgui_pages_next
lea hrgui_page_index(%rip),%r10
mov 72(%rsp),%r11
xor %edx,%edx
cmp %r11,-8(%r10,%rax,8)
jne .Lgui_pages_show
lea hrgui_page_hidden(%rip),%r10
cmpq $0,-8(%r10,%rax,8)
jne .Lgui_pages_show
mov $5,%edx
.Lgui_pages_show:
mov %rcx,88(%rsp)
mov %rdx,96(%rsp)""")
    call("ShowWindow")
    emit("""cmpq $5,96(%rsp)
jne .Lgui_pages_next
mov 88(%rsp),%rcx
xor %edx,%edx
xor %r8d,%r8d
xor %r9d,%r9d
movq $0,32(%rsp)
movq $0,40(%rsp)
movq $19,48(%rsp)""")
    call("SetWindowPos")
    emit(""".Lgui_pages_next:
incq 80(%rsp)
jmp .Lgui_pages_loop
.Lgui_pages_done:
leave
ret""")
    # Consume pending page on the next real child, never on a form.
    pro("hrgui_attach_pending",64)
    emit("""mov %rcx,32(%rsp)
lea hrgui_kinds(%rip),%r10
cmpq $13,-8(%r10,%rcx,8)
je .Lgui_pending_done
cmpq $17,-8(%r10,%rcx,8)
je .Lgui_pending_done
cmpq $18,-8(%r10,%rcx,8)
je .Lgui_pending_done
cmpq $11,-8(%r10,%rcx,8)
je .Lgui_pending_done
lea hrgui_parents(%rip),%r10
mov -8(%r10,%rcx,8),%r8
test %r8,%r8
jz .Lgui_pending_done
mov hrgui_pending_owner(%rip),%rax
test %rax,%rax
jz .Lgui_pending_done
movq $0,hrgui_pending_owner(%rip)
lea hrgui_handles(%rip),%r11
cmpq $0,-8(%r11,%rax,8)
je .Lgui_pending_done
cmp %r8,-8(%r10,%rax,8)
jne .Lgui_pending_done
lea hrgui_page_owner(%rip),%r10
mov %rax,-8(%r10,%rcx,8)
lea hrgui_page_index(%rip),%r10
mov hrgui_pending_index(%rip),%r11
mov %r11,-8(%r10,%rcx,8)
mov %rax,%rcx
call hrgui_apply_pages
.Lgui_pending_done:
leave
ret""")
    # Verify page IDs and index before modifying the registry.
    win("setctrlowner");get(3)
    number(3,1,"%rax");emit("mov %rax,96(%rsp)\nlea hrgui_kinds(%rip),%r10\nmov -8(%r10,%rax,8),%r11\ntest %r11,%r11\njz .Lgui_fail\ncmp $13,%r11\nje .Lgui_fail\ncmp $17,%r11\nje .Lgui_fail\ncmp $11,%r11\nje .Lgui_fail")
    number(3,2,"%rax");emit("mov %rax,104(%rsp)\ntest %rax,%rax\njz .Lgui_owner_clear")
    get(3,2);emit("mov %rax,112(%rsp)")
    number(3,2,"%rax");emit("lea hrgui_kinds(%rip),%r10\ncmpq $11,-8(%r10,%rax,8)\njne .Lgui_fail\nlea hrgui_parents(%rip),%r10\nmov -8(%r10,%rax,8),%r11\nmov 96(%rsp),%rax\ncmp %r11,-8(%r10,%rax,8)\njne .Lgui_fail")
    number(3,3,"%rax");emit("mov %rax,120(%rsp)\nmov 112(%rsp),%rcx\nmov $4868,%edx\nxor %r8d,%r8d\nxor %r9d,%r9d");call("SendMessageW")
    emit("""cmp %rax,120(%rsp)
jae .Lgui_fail
mov 96(%rsp),%rax
lea hrgui_page_owner(%rip),%r10
mov 104(%rsp),%rcx
mov %rcx,-8(%r10,%rax,8)
lea hrgui_page_index(%rip),%r10
mov 120(%rsp),%r11
mov %r11,-8(%r10,%rax,8)
call hrgui_apply_pages""");ret()
    emit(""".Lgui_owner_clear:
mov 96(%rsp),%rax
lea hrgui_page_owner(%rip),%r10
movq $0,-8(%r10,%rax,8)
lea hrgui_page_index(%rip),%r10
movq $0,-8(%r10,%rax,8)
lea hrgui_page_hidden(%rip),%r10
xor %edx,%edx
cmpq $0,-8(%r10,%rax,8)
jne .Lgui_owner_show
mov $5,%edx
.Lgui_owner_show:
lea hrgui_handles(%rip),%r10
mov -8(%r10,%rax,8),%rcx""");call("ShowWindow");ret()
    for name,table in [("getctrlowner","owner"),("getctrlpage","index")]:
        win(name);get(1);number(1,1,"%rax");emit(f"lea hrgui_page_{table}(%rip),%r10\nmov -8(%r10,%rax,8),%rdx\nxor %eax,%eax\nleave\nret")
    win("setpendingpageowner");number(2,1,"%rax");emit("movq $0,hrgui_pending_owner(%rip)\ntest %rax,%rax\njz .Lgui_pending_clear")
    get(2);kind(2,11);emit("mov %rax,%rcx\nmov $4868,%edx\nxor %r8d,%r8d\nxor %r9d,%r9d");call("SendMessageW")
    number(2,2,"%r8");emit("cmp %rax,%r8\njae .Lgui_fail\nmov %r8,hrgui_pending_index(%rip)");number(2,1,"%rax");emit("mov %rax,hrgui_pending_owner(%rip)\n.Lgui_pending_clear:");ret()
    win("tabcontrolsetsel");get(2);kind(2,11);emit("mov %rax,96(%rsp)\nmov %rax,%rcx\nmov $4868,%edx\nxor %r8d,%r8d\nxor %r9d,%r9d");call("SendMessageW")
    number(2,2,"%r8");emit("cmp %rax,%r8\njae .Lgui_fail\nmov 96(%rsp),%rcx\nmov $4876,%edx\nxor %r9d,%r9d");call("SendMessageW");number(2,1,"%rcx");emit("call hrgui_apply_pages");ret()
    win("tabclear");get(1);kind(1,11);emit("mov %rax,%rcx\nmov $4873,%edx\nxor %r8d,%r8d\nxor %r9d,%r9d");call("SendMessageW");check();number(1,1,"%rcx");emit("call hrgui_apply_pages");ret()
    # A native report list owns the actual grid cells, not a duplicate PRG cache.
    pro("hbc_fn_hrgui_stringgridnew",288)
    number(7,6,"%rax");emit("cmp $1,%rax\njl .Lgui_fail\ncmp $128,%rax\nja .Lgui_fail\nmov %rax,224(%rsp)")
    number(7,7,"%rax");emit("cmp $10000,%rax\nja .Lgui_fail\nmov %rax,232(%rsp)")
    # Borrow original first five tagged cells in the runtime calling convention.
    for i in range(1,6):
        off=32+16*(7-i)
        emit(f"mov {off}(%rbp),%rax\nmov %rax,{16+16*(5-i)}(%rsp)\nmov {off+8}(%rbp),%rax\nmov %rax,{24+16*(5-i)}(%rsp)")
    emit("movq $5,(%rsp)\nmovq $0,8(%rsp)\ncall hbc_fn_hrgui_browsenew\ntest %rax,%rax\njnz .Lgui_fail\nmov %rdx,240(%rsp)\nmov %rdx,%rdi\ncall hrgui_lookup");check()
    emit("mov %rax,96(%rsp)\nmov %rax,%rcx\nmov $4150,%edx\nmov $33,%r8d\nmov $33,%r9d");call("SendMessageW");emit("movq $0,104(%rsp)")
    for i in range(112,168,8):emit(f"movq $0,{i}(%rsp)")
    emit("movl $7,112(%rsp)\nmovl $100,120(%rsp)\nlea hrgui_class_empty(%rip),%rax\nmov %rax,128(%rsp)\n.Lgui_matrix_cols:\nmov 104(%rsp),%r8\ncmp 224(%rsp),%r8\njae .Lgui_matrix_row_init\nmov 96(%rsp),%rcx\nmov $4193,%edx\nlea 112(%rsp),%r9");call("SendMessageW")
    emit("test %eax,%eax\njs .Lgui_matrix_abort\nincq 104(%rsp)\njmp .Lgui_matrix_cols\n.Lgui_matrix_row_init:\nmov 240(%rsp),%rax\nlea hrgui_cols(%rip),%r10\nmov 104(%rsp),%r11\nmov %r11,-8(%r10,%rax,8)\nmovq $0,104(%rsp)")
    for i in range(112,208,8):
        emit(f"movq $0,{i}(%rsp)")
    emit("movl $1,112(%rsp)\nlea hrgui_class_empty(%rip),%rax\nmov %rax,136(%rsp)\n.Lgui_matrix_rows:\nmov 104(%rsp),%rax\ncmp 232(%rsp),%rax\njae .Lgui_matrix_done\nmov %eax,116(%rsp)\nmov 96(%rsp),%rcx\nmov $4173,%edx\nxor %r8d,%r8d\nlea 112(%rsp),%r9");call("SendMessageW")
    emit("test %eax,%eax\njs .Lgui_matrix_abort\nincq 104(%rsp)\njmp .Lgui_matrix_rows\n.Lgui_matrix_done:\nmov 240(%rsp),%rdx\nxor %eax,%eax\nleave\nret\n.Lgui_matrix_abort:\nmov 96(%rsp),%rcx");call("DestroyWindow");emit("mov 240(%rsp),%rax\nlea hrgui_handles(%rip),%r10\nmovq $0,-8(%r10,%rax,8)\njmp .Lgui_fail")
    # Public StringGrid coordinates are column,row; Browse is row,column.
    for name,argc,target in [("gridsetcell",4,"browsesetcell"),("gridgetcell",3,"browsegetcell")]:
        win(name);number(argc,2,"%rax");number(argc,3,"%rdx")
        for i in range(1,argc+1):
            j={2:3,3:2}.get(i,i);src=32+16*(argc-j);dst=16+16*(argc-i)
            emit(f"mov {src}(%rbp),%rax\nmov %rax,{dst}(%rsp)\nmov {src+8}(%rbp),%rax\nmov %rax,{dst+8}(%rsp)")
        emit(f"movq ${argc},(%rsp)\nmovq $0,8(%rsp)\ncall hbc_fn_hrgui_{target}\nleave\nret")

    # ASCII mask tokens 9=digit, A=letter, X=alnum, other UTF16 literal.
    # Copy only after verifying the length (63 UTF16 units plus terminator).
    # This is an internal jump-free leaf: bad length returns -1.
    g["label"]("hrgui_mask_store")
    emit("""xor %edx,%edx
.Lgui_mask_len:
cmpw $0,(%rax,%rdx,2)
je .Lgui_mask_copy
inc %edx
cmp $63,%edx
ja .Lgui_mask_long
jmp .Lgui_mask_len
.Lgui_mask_copy:
dec %rcx
shl $7,%rcx
lea hrgui_masks(%rip),%r10
add %rcx,%r10
xor %ecx,%ecx
.Lgui_mask_copy_loop:
movzwl (%rax,%rcx,2),%r11d
mov %r11w,(%r10,%rcx,2)
inc %ecx
test %r11d,%r11d
jnz .Lgui_mask_copy_loop
mov %edx,%eax
ret
.Lgui_mask_long:
mov $-1,%rax
ret""")
    win("maskvalid");get(1);kind(1,19);emit("mov %rax,%rcx\nlea hrgui_utf_out(%rip),%rdx\nmov $4096,%r8d");call("GetWindowTextW")
    emit("mov %eax,96(%rsp)");number(1,1,"%rax")
    emit("""dec %rax
shl $7,%rax
lea hrgui_masks(%rip),%r10
add %rax,%r10
lea hrgui_utf_out(%rip),%r11
xor %ecx,%ecx
cmpw $0,(%r10)
je .Lgui_mask_yes
.Lgui_mask_check:
movzwl (%r10,%rcx,2),%eax
test %eax,%eax
jz .Lgui_mask_end
cmp 96(%rsp),%ecx
jae .Lgui_mask_no
movzwl (%r11,%rcx,2),%edx
cmp $57,%eax
je .Lgui_mask_digit
cmp $65,%eax
je .Lgui_mask_alpha
cmp $88,%eax
jne .Lgui_mask_literal
cmp $48,%edx
jb .Lgui_mask_alpha
cmp $57,%edx
jbe .Lgui_mask_next
.Lgui_mask_alpha:
or $32,%edx
cmp $97,%edx
jb .Lgui_mask_no
cmp $122,%edx
ja .Lgui_mask_no
jmp .Lgui_mask_next
.Lgui_mask_digit:
cmp $48,%edx
jb .Lgui_mask_no
cmp $57,%edx
ja .Lgui_mask_no
jmp .Lgui_mask_next
.Lgui_mask_literal:
cmp %eax,%edx
jne .Lgui_mask_no
.Lgui_mask_next:
inc %ecx
jmp .Lgui_mask_check
.Lgui_mask_end:
cmp 96(%rsp),%ecx
jne .Lgui_mask_no
.Lgui_mask_yes:""");ret(3,"1")
    emit(".Lgui_mask_no:");ret(3,"0")
    # Shared property entry labels, use existing Set/GetProp frames.
    emit(".Lgui_mask_prop_set:");kind(3,19);wtext(3,3);number(3,1,"%rcx");emit("call hrgui_mask_store\ntest %rax,%rax\njs .Lgui_fail\nmov %rax,%r8\nmov 96(%rsp),%rcx\nmov $197,%edx\nxor %r9d,%r9d");call("SendMessageW");ret()
    emit(".Lgui_mask_prop_get:");kind(2,19);number(2,1,"%rax")
    emit("""dec %rax
shl $7,%rax
lea hrgui_masks(%rip),%r10
add %rax,%r10
lea hrgui_utf_out(%rip),%r11
xor %eax,%eax
.Lgui_mask_get_loop:
movzwl (%r10,%rax,2),%edx
mov %dx,(%r11,%rax,2)
test %edx,%edx
jz .Lgui_mask_get_done
inc %eax
jmp .Lgui_mask_get_loop
.Lgui_mask_get_done:
jmp hrgui_stringout""")
