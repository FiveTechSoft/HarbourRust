"""Win64 V4: actual child panel, data binding registry, native search and font."""
def emit_v4(g):
    emit,win,pro,call,get,kind,number,ret,check,wtext = (g[k] for k in ("emit","win","pro","call","get","kind","number","ret","check","wtext"))
    # Register a live widget against the root form and a one-based field.
    # No DBF symbols are linked by the GUI itself; the PRG adapter owns the
    # current workarea and explicitly refreshes/posts instead of hidden writes.
    win("dbbind");get(3);number(3,1,"%rax")
    emit("mov %rax,96(%rsp)\nlea hrgui_kinds(%rip),%r10\nmov -8(%r10,%rax,8),%r11")
    number(3,3,"%rcx")
    emit("""cmp $1,%rcx
je .Lgui_bind_text
cmp $2,%rcx
je .Lgui_bind_edit
cmp $3,%rcx
je .Lgui_bind_combo
cmp $4,%rcx
jne .Lgui_fail
cmp $3,%r11
jne .Lgui_fail
jmp .Lgui_bind_kind_ok
.Lgui_bind_text:
cmp $21,%r11
jne .Lgui_fail
jmp .Lgui_bind_kind_ok
.Lgui_bind_edit:
cmp $22,%r11
jne .Lgui_fail
jmp .Lgui_bind_kind_ok
.Lgui_bind_combo:
cmp $1,%r11
jne .Lgui_fail
.Lgui_bind_kind_ok:
mov %rcx,104(%rsp)""")
    number(3,2,"%rax")
    emit("""cmp $1,%rax
jl .Lgui_fail
cmp $2048,%rax
ja .Lgui_fail
mov %rax,112(%rsp)
mov 96(%rsp),%rax
lea hrgui_parents(%rip),%r10
.Lgui_bind_parent:
mov -8(%r10,%rax,8),%rdx
test %rdx,%rdx
jz .Lgui_bind_root
cmp %rax,%rdx
jae .Lgui_fail
mov %rdx,%rax
jmp .Lgui_bind_parent
.Lgui_bind_root:
lea hrgui_kinds(%rip),%r10
cmpq $0,-8(%r10,%rax,8)
jne .Lgui_fail
lea hrgui_handles(%rip),%r10
cmpq $0,-8(%r10,%rax,8)
je .Lgui_fail
mov 96(%rsp),%rcx
lea hrgui_dbroots(%rip),%r10
mov %rax,-8(%r10,%rcx,8)
lea hrgui_dbfields(%rip),%r10
mov 112(%rsp),%rax
mov %rax,-8(%r10,%rcx,8)
lea hrgui_dbmodes(%rip),%r10
mov 104(%rsp),%rax
mov %rax,-8(%r10,%rcx,8)""");ret(3,"1")
    win("dbunbind");get(1);number(1,1,"%rax")
    for table in ("dbroots","dbfields","dbmodes"):
        emit(f"lea hrgui_{table}(%rip),%r10\nmovq $0,-8(%r10,%rax,8)")
    ret(3,"1")
    for stem,table in [("dbfield","dbfields"),("dbmode","dbmodes")]:
        win(stem);get(1);number(1,1,"%rax")
        emit(f"lea hrgui_{table}(%rip),%r10\nmov -8(%r10,%rax,8),%rdx\nxor %eax,%eax\nleave\nret")
    win("dbnext");get(2);kind(2,0);number(2,1,"%r8");number(2,2,"%rax")
    emit("""cmp hrgui_count(%rip),%rax
ja .Lgui_fail
lea hrgui_dbroots(%rip),%r10
lea hrgui_handles(%rip),%r11
.Lgui_db_next:
inc %rax
cmp hrgui_count(%rip),%rax
ja .Lgui_db_none
cmp %r8,-8(%r10,%rax,8)
jne .Lgui_db_next
cmpq $0,-8(%r11,%rax,8)
je .Lgui_db_next
mov %rax,%rdx
xor %eax,%eax
leave
ret
.Lgui_db_none:""");ret(0,"0")
    win("activeform")
    emit("""mov hrgui_running(%rip),%r8
test %r8,%r8
jz .Lgui_active_none
lea hrgui_handles(%rip),%r10
lea hrgui_kinds(%rip),%r11
xor %eax,%eax
.Lgui_active_scan:
cmp hrgui_count(%rip),%rax
jae .Lgui_active_none
cmpq $0,(%r11,%rax,8)
jne .Lgui_active_next
cmp %r8,(%r10,%rax,8)
je .Lgui_active_found
.Lgui_active_next:
inc %rax
jmp .Lgui_active_scan
.Lgui_active_found:
lea 1(%rax),%rdx
xor %eax,%eax
leave
ret
.Lgui_active_none:""");ret(0,"0")
    # Real EDIT/RichEdit selection, Unicode UTF-16 offsets. Case-sensitive first
    # occurrence, starting from a caller-provided zero-based offset.
    # No modifications before a successful search.
    for name,argc in [("findtext",3),("replacetext",4)]:
        pro("hbc_fn_hrgui_"+name,192);get(argc);emit("mov %rax,96(%rsp)")
        number(argc,1,"%rax")
        emit("lea hrgui_kinds(%rip),%r10\nmov -8(%r10,%rax,8),%rax\ncmp $22,%rax\nje .Lgui_"+name+"_kind\ncmp $16,%rax\nje .Lgui_"+name+"_kind\ncmp $23,%rax\nje .Lgui_"+name+"_kind\ncmp $24,%rax\njne .Lgui_fail\n.Lgui_"+name+"_kind:")
        wtext(argc,2);emit("mov %rax,104(%rsp)\ncmpw $0,(%rax)\nje .Lgui_fail")
        number(argc,argc,"%rax");emit("cmp $4095,%rax\nja .Lgui_fail\nmov %rax,112(%rsp)\nmov 96(%rsp),%rcx\nlea hrgui_utf_out(%rip),%rdx\nmov $4096,%r8d");call("GetWindowTextW")
        emit(f"""mov %eax,120(%rsp)
mov 112(%rsp),%rax
lea hrgui_utf_out(%rip),%r10
mov 104(%rsp),%r11
.Lgui_{name}_outer:
cmp 120(%rsp),%eax
jae .Lgui_{name}_none
xor %ecx,%ecx
.Lgui_{name}_inner:
movzwl (%r11,%rcx,2),%edx
test %edx,%edx
jz .Lgui_{name}_match
lea (%rax,%rcx),%r8
cmp 120(%rsp),%r8d
jae .Lgui_{name}_none
cmp %dx,(%r10,%r8,2)
jne .Lgui_{name}_advance
inc %ecx
jmp .Lgui_{name}_inner
.Lgui_{name}_advance:
inc %eax
jmp .Lgui_{name}_outer
.Lgui_{name}_match:
mov %rax,128(%rsp)
lea (%rax,%rcx),%r9
mov %r9,136(%rsp)""")
        if name=="replacetext":
            wtext(argc,3);emit("mov %rax,144(%rsp)")
        emit("mov 96(%rsp),%rcx\nmov $177,%edx\nmov 128(%rsp),%r8\nmov 136(%rsp),%r9");call("SendMessageW")
        if name=="replacetext":
            emit("mov 96(%rsp),%rcx\nmov $194,%edx\nmov $1,%r8d\nmov 144(%rsp),%r9");call("SendMessageW")
        emit("mov 96(%rsp),%rcx\nmov $183,%edx\nxor %r8d,%r8d\nxor %r9d,%r9d");call("SendMessageW")
        emit("mov 96(%rsp),%rcx");call("SetFocus");emit(f"mov 128(%rsp),%rdx\nxor %eax,%eax\nleave\nret\n.Lgui_{name}_none:");ret(0,"-1")
    # Native ChooseFontW; returns the selected face, separate point/color/style
    # accessors. LOGFONTW and CHOOSEFONTW are Win64 native layouts.
    emit('.section .rdata,"r"\nhrgui_font_dialog_name: .asciz "ChooseFontW"\n.text')
    # separate persistent selection registers
    emit(".data\n.align 8\nhrgui_font_points10: .quad 0\nhrgui_font_color: .quad 0\nhrgui_font_style: .quad 0\n.text")
    pro("hbc_fn_hrgui_choosefont",272)
    emit("call hrgui_dialog_init");check()
    number(2,2,"%rax");emit("cmp $1,%rax\njl .Lgui_fail\ncmp $200,%rax\nja .Lgui_fail\nmov %rax,56(%rsp)")
    wtext(2,1);emit("mov %rax,48(%rsp)")
    for i in range(64,272,8):emit(f"movq $0,{i}(%rsp)")
    # CHOOSEFONT at 64, LOGFONT at 168
    emit("""movl $104,64(%rsp)
mov hrgui_running(%rip),%rax
mov %rax,72(%rsp)
lea 168(%rsp),%rax
mov %rax,88(%rsp)
movl $321,100(%rsp)
mov 56(%rsp),%rax
imul $10,%eax
mov %eax,96(%rsp)
mov 56(%rsp),%eax
imul $4,%eax
xor %edx,%edx
mov $3,%ecx
div %ecx
neg %eax
mov %eax,168(%rsp)
movl $400,184(%rsp)
movb $1,191(%rsp)
mov 48(%rsp),%r10
xor %eax,%eax
.Lgui_font_copy:
cmp $31,%eax
jae .Lgui_font_copy_done
movzwl (%r10,%rax,2),%edx
test %edx,%edx
jz .Lgui_font_copy_done
mov %dx,196(%rsp,%rax,2)
inc %eax
jmp .Lgui_font_copy
.Lgui_font_copy_done:
mov hrgui_dialog_module(%rip),%rcx
lea hrgui_font_dialog_name(%rip),%rdx
call GetProcAddress""");check()
    emit("lea 64(%rsp),%rcx\ncall *%rax\ntest %eax,%eax\njnz .Lgui_font_success\nmov hrgui_dialog_module(%rip),%rcx\nlea hrgui_dialog_error(%rip),%rdx\ncall GetProcAddress");check()
    emit("call *%rax\ntest %eax,%eax\njnz .Lgui_fail\nxor %eax,%eax\njmp hrgui_stringout\n.Lgui_font_success:\nmov 96(%rsp),%eax\nmov %rax,hrgui_font_points10(%rip)\nlea hrgui_font_log(%rip),%r10\nxor %eax,%eax\n.Lgui_font_save_log:\nmov 168(%rsp,%rax,8),%rdx\nmov %rdx,(%r10,%rax,8)\ninc %eax\ncmp $12,%eax\njb .Lgui_font_save_log\nmovq $1,hrgui_font_chosen(%rip)\nmov 104(%rsp),%eax\nmov %rax,hrgui_font_color(%rip)\nxor %eax,%eax\ncmpl $700,184(%rsp)\nsetge %al\nmovzbl 188(%rsp),%ecx\nshl $1,%ecx\nor %ecx,%eax\nmovzbl 189(%rsp),%ecx\nshl $2,%ecx\nor %ecx,%eax\nmov %rax,hrgui_font_style(%rip)\nlea hrgui_utf_out(%rip),%r10\nxor %eax,%eax\n.Lgui_font_out:\ncmp $31,%eax\njae .Lgui_font_out_done\nmovzwl 196(%rsp,%rax,2),%edx\ntest %edx,%edx\njz .Lgui_font_out_done\nmov %dx,(%r10,%rax,2)\ninc %eax\njmp .Lgui_font_out\n.Lgui_font_out_done:\nmovw $0,(%r10,%rax,2)\njmp hrgui_stringout")
    for name,slot in [("fontpoint10","points10"),("fontcolor","color"),("fontstyle","style")]:
        win(name);emit(f"mov hrgui_font_{slot}(%rip),%rdx\nxor %eax,%eax\nleave\nret")
    # Print a single text line via a user-confirmed Win32 PrintDlgW + GDI
    # document/page lifecycle. Print/spool errors are explicit, never success.
    emit('.section .rdata,"r"')
    for name in ("PrintDlgW","GlobalFree","StartDocW","StartPage","TextOutW","EndPage","EndDoc","AbortDoc","DeleteDC"):
        emit(f'hrgui_print_{name}: .asciz "{name}"')
    emit(".text")
    pro("hbc_fn_hrgui_printtext",640)
    # Stack: native PRINTDLGW 64..183, DOCINFOW 192..231, title 256..511,
    # library + result/length/text and resolved function pointers 512..639.
    for i in range(64,640,8):emit(f"movq $0,{i}(%rsp)")
    wtext(2,1);emit("""xor %edx,%edx
.Lgui_print_title_copy:
cmp $127,%edx
jae .Lgui_print_title_done
movzwl (%rax,%rdx,2),%ecx
mov %cx,256(%rsp,%rdx,2)
test %ecx,%ecx
jz .Lgui_print_title_done
inc %edx
jmp .Lgui_print_title_copy
.Lgui_print_title_done:
movw $0,256(%rsp,%rdx,2)""")
    wtext(2,2);emit("""mov %rax,512(%rsp)
xor %ecx,%ecx
.Lgui_print_text_len:
cmpw $0,(%rax,%rcx,2)
je .Lgui_print_text_ready
inc %ecx
jmp .Lgui_print_text_len
.Lgui_print_text_ready:
mov %rcx,520(%rsp)
lea hrgui_gdi(%rip),%rcx
call LoadLibraryA""");check();emit("mov %rax,528(%rsp)")
    for i,name in enumerate(("StartDocW","StartPage","TextOutW","EndPage","EndDoc","AbortDoc","DeleteDC")):
        emit(f"mov 528(%rsp),%rcx\nlea hrgui_print_{name}(%rip),%rdx\ncall GetProcAddress");check();emit(f"mov %rax,{544+i*8}(%rsp)")
    emit("lea hrgui_kernel32(%rip),%rcx\ncall LoadLibraryA");check()
    emit("mov %rax,%rcx\nlea hrgui_print_GlobalFree(%rip),%rdx\ncall GetProcAddress");check();emit("mov %rax,600(%rsp)")
    emit("call hrgui_dialog_init");check()
    emit("mov %rax,%rcx\nlea hrgui_print_PrintDlgW(%rip),%rdx\ncall GetProcAddress");check()
    emit("""movl $120,64(%rsp)
mov hrgui_running(%rip),%rcx
mov %rcx,72(%rsp)
movl $268,104(%rsp)
movw $1,116(%rsp)
lea 64(%rsp),%rcx
call *%rax
test %eax,%eax
jz .Lgui_print_cancel
cmpq $0,96(%rsp)
je .Lgui_print_failure
movl $40,192(%rsp)
lea 256(%rsp),%rax
mov %rax,200(%rsp)
mov 96(%rsp),%rcx
lea 192(%rsp),%rdx
call *544(%rsp)
test %eax,%eax
jle .Lgui_print_failure
mov 96(%rsp),%rcx
call *552(%rsp)
test %eax,%eax
jle .Lgui_print_abort
mov 96(%rsp),%rcx
mov $100,%edx
mov $100,%r8d
mov 512(%rsp),%r9
mov 520(%rsp),%rax
mov %rax,32(%rsp)
call *560(%rsp)
test %eax,%eax
jz .Lgui_print_abort
mov 96(%rsp),%rcx
call *568(%rsp)
test %eax,%eax
jle .Lgui_print_abort
mov 96(%rsp),%rcx
call *576(%rsp)
test %eax,%eax
jle .Lgui_print_abort
movq $1,536(%rsp)
jmp .Lgui_print_cleanup
.Lgui_print_abort:
mov 96(%rsp),%rcx
call *584(%rsp)
.Lgui_print_failure:
movq $2,536(%rsp)
jmp .Lgui_print_cleanup
.Lgui_print_cancel:
mov hrgui_dialog_module(%rip),%rcx
lea hrgui_dialog_error(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_print_failure
call *%rax
test %eax,%eax
jnz .Lgui_print_failure
.Lgui_print_cleanup:
mov 96(%rsp),%rcx
test %rcx,%rcx
jz .Lgui_print_free_mode
call *592(%rsp)
.Lgui_print_free_mode:
mov 80(%rsp),%rcx
test %rcx,%rcx
jz .Lgui_print_free_names
call *600(%rsp)
.Lgui_print_free_names:
mov 88(%rsp),%rcx
test %rcx,%rcx
jz .Lgui_print_return
call *600(%rsp)
.Lgui_print_return:
mov 536(%rsp),%rdx
cmp $2,%rdx
je .Lgui_fail
mov $3,%eax
leave
ret""")
    # Standalone popup menus share the existing command registry, and their
    # HMENU is released once the owning form is gone.
    emit('.section .rdata,"r"')
    for name in ("GetCursorPos","SetForegroundWindow","TrackPopupMenu"):
        emit(f'hrgui_popup_{name}: .asciz "{name}"')
    emit(".text")
    win("popupmenunew");get(1);kind(1,0);emit("cmpq $512,hrgui_menu_count(%rip)\njae .Lgui_fail");call("CreatePopupMenu");check()
    emit("mov hrgui_menu_count(%rip),%rdx\nlea hrgui_menus(%rip),%r10\nmov %rax,(%r10,%rdx,8)");number(1,1,"%rax")
    emit("lea hrgui_menu_owner(%rip),%r10\nmov %rax,(%r10,%rdx,8)\nlea hrgui_popup_standalone(%rip),%r10\nmovq $1,(%r10,%rdx,8)\ninc %rdx\nmov %rdx,hrgui_menu_count(%rip)\nxor %eax,%eax\nleave\nret")
    pro("hbc_fn_hrgui_popupmenushow",192)
    number(1,1,"%rax")
    emit("""cmp $1,%rax
jl .Lgui_fail
cmp hrgui_menu_count(%rip),%rax
ja .Lgui_fail
lea hrgui_popup_standalone(%rip),%r10
cmpq $1,-8(%r10,%rax,8)
jne .Lgui_fail
lea hrgui_menus(%rip),%r10
mov -8(%r10,%rax,8),%rax""");check()
    emit("mov %rax,96(%rsp)");number(1,1,"%rax")
    emit("lea hrgui_menu_owner(%rip),%r10\nmov -8(%r10,%rax,8),%rdi\ncall hrgui_lookup");check()
    emit("mov %rax,104(%rsp)\nlea hrgui_user32(%rip),%rcx\ncall LoadLibraryA");check()
    emit("mov %rax,112(%rsp)")
    for i,name in enumerate(("GetCursorPos","SetForegroundWindow","TrackPopupMenu")):
        emit(f"mov 112(%rsp),%rcx\nlea hrgui_popup_{name}(%rip),%rdx\ncall GetProcAddress");check();emit(f"mov %rax,{128+8*i}(%rsp)")
    emit("lea 120(%rsp),%rcx\ncall *128(%rsp)");check()
    emit("""mov 104(%rsp),%rcx
call *136(%rsp)
mov 96(%rsp),%rcx
mov $386,%edx
mov 120(%rsp),%r8d
mov 124(%rsp),%r9d
movq $0,32(%rsp)
mov 104(%rsp),%rax
mov %rax,40(%rsp)
movq $0,48(%rsp)
call *144(%rsp)
test %eax,%eax
jz .Lgui_popup_cancel
mov %eax,%eax
mov %rax,152(%rsp)
sub $16384,%rax
cmp $1,%rax
jl .Lgui_fail
cmp hrgui_count(%rip),%rax
ja .Lgui_fail
lea hrgui_handles(%rip),%r10
mov 104(%rsp),%r11
cmp %r11,-8(%r10,%rax,8)
jne .Lgui_fail
lea hrgui_kinds(%rip),%r10
cmpq $17,-8(%r10,%rax,8)
jne .Lgui_fail
lea hrgui_blocks(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_fail
call *%rax
mov 152(%rsp),%rdx
xor %eax,%eax
leave
ret
.Lgui_popup_cancel:""");ret(0,"0")
    pro("hrgui_cleanup_popups",64)
    emit("""movq $0,32(%rsp)
.Lgui_popup_cleanup_loop:
mov 32(%rsp),%rax
cmp hrgui_menu_count(%rip),%rax
jae .Lgui_popup_cleanup_done
lea hrgui_popup_standalone(%rip),%r10
cmpq $1,(%r10,%rax,8)
jne .Lgui_popup_cleanup_next
lea hrgui_menu_owner(%rip),%r10
mov (%r10,%rax,8),%rdx
lea hrgui_handles(%rip),%r10
cmpq $0,-8(%r10,%rdx,8)
jne .Lgui_popup_cleanup_next
lea hrgui_menus(%rip),%r10
mov (%r10,%rax,8),%rcx
movq $0,(%r10,%rax,8)
test %rcx,%rcx
jz .Lgui_popup_cleanup_next""");call("DestroyMenu")
    emit(""".Lgui_popup_cleanup_next:
incq 32(%rsp)
jmp .Lgui_popup_cleanup_loop
.Lgui_popup_cleanup_done:
leave
ret""")

    # Apply the last accepted LOGFONTW; the new HFONT is owned by its widget
    # until replacement or form destruction. No class-wide font mutation.
    emit('.section .rdata,"r"\nhrgui_create_font_name: .asciz "CreateFontIndirectW"\n.text')
    win("applyfont");get(1);emit("mov %rax,96(%rsp)");number(1,1,"%rax")
    emit("lea hrgui_kinds(%rip),%r10\nmov -8(%r10,%rax,8),%rax\ntest %rax,%rax\njz .Lgui_fail\ncmp $13,%rax\nje .Lgui_fail\ncmp $17,%rax\nje .Lgui_fail\ncmp $20,%rax\nje .Lgui_fail\ncmpq $1,hrgui_font_chosen(%rip)\njne .Lgui_fail\ncall hrgui_gdi_init");check()
    emit("lea hrgui_gdi(%rip),%rcx\ncall LoadLibraryA");check()
    emit("mov %rax,%rcx\nlea hrgui_create_font_name(%rip),%rdx\ncall GetProcAddress");check()
    emit("lea hrgui_font_log(%rip),%rcx\ncall *%rax");check()
    emit("mov %rax,104(%rsp)\nmov %rax,%r8\nmov 96(%rsp),%rcx\nmov $48,%edx\nmov $1,%r9d");call("SendMessageW")
    number(1,1,"%rax");emit("lea hrgui_fonts(%rip),%r10\nmov -8(%r10,%rax,8),%rcx\nmov 104(%rsp),%r11\nmov %r11,-8(%r10,%rax,8)\ntest %rcx,%rcx\njz .Lgui_font_apply_done\ncall *hrgui_delete_object(%rip)\n.Lgui_font_apply_done:");ret(3,"1")
    pro("hrgui_cleanup_fonts",64)
    emit("""cmpq $0,hrgui_delete_object(%rip)
je .Lgui_cleanup_fonts_done
movq $0,32(%rsp)
.Lgui_cleanup_fonts_loop:
mov 32(%rsp),%rax
cmp hrgui_count(%rip),%rax
jae .Lgui_cleanup_fonts_done
lea hrgui_handles(%rip),%r10
cmpq $0,(%r10,%rax,8)
jne .Lgui_cleanup_fonts_next
lea hrgui_fonts(%rip),%r10
mov (%r10,%rax,8),%rcx
movq $0,(%r10,%rax,8)
test %rcx,%rcx
jz .Lgui_cleanup_fonts_next
call *hrgui_delete_object(%rip)
.Lgui_cleanup_fonts_next:
incq 32(%rsp)
jmp .Lgui_cleanup_fonts_loop
.Lgui_cleanup_fonts_done:
leave
ret""")
