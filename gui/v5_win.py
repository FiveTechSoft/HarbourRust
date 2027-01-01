"""V5: native Browse appearance/selection and paginated GDI reports."""

def emit_v5(g):
    emit,win,pro,call,get,kind,number,ret,check,wtext=(g[k] for k in ("emit","win","pro","call","get","kind","number","ret","check","wtext"))

    # Native list-view operations. The public handle/row/column are checked.
    pro("hbc_fn_hrgui_browseselect",224);get(2);kind(2,6)
    emit("mov %rax,96(%rsp)")
    number(2,2,"%rax");emit("cmp $-1,%rax\njl .Lgui_fail\nmov %rax,104(%rsp)\nmov 96(%rsp),%rcx\nmov $4100,%edx\nxor %r8d,%r8d\nxor %r9d,%r9d");call("SendMessageW")
    emit("cmpq $-1,104(%rsp)\nje .Lgui_v5_selclear\ncmp %rax,104(%rsp)\njae .Lgui_fail\n.Lgui_v5_selclear:")
    pro_struct = "movq $0,112(%rsp)\nmovq $0,120(%rsp)\nmovq $3,128(%rsp)"
    emit(pro_struct+"\nmov 96(%rsp),%rcx\nmov $4139,%edx\nmov $-1,%r8\nlea 112(%rsp),%r9");call("SendMessageW")
    check();emit("cmpq $-1,104(%rsp)\nje .Lgui_v5_seldone\nmovl $3,124(%rsp)\nmov 96(%rsp),%rcx\nmov $4139,%edx\nmov 104(%rsp),%r8\nlea 112(%rsp),%r9");call("SendMessageW");check()
    emit("mov 96(%rsp),%rcx\nmov $4115,%edx\nmov 104(%rsp),%r8\nxor %r9d,%r9d");call("SendMessageW");check()
    emit(".Lgui_v5_seldone:");ret(3,"1")
    win("browsestyle");get(3);kind(3,6);emit("mov %rax,96(%rsp)")
    number(3,2,"%rax",3);emit("cmp $1,%rax\nja .Lgui_fail\nmov %rax,104(%rsp)")
    number(3,3,"%rax",3);emit("cmp $1,%rax\nja .Lgui_fail\nshl $5,%rax\nor 104(%rsp),%rax\nmov %rax,%r9\nmov 96(%rsp),%rcx\nmov $4150,%edx\nmov $33,%r8d");call("SendMessageW");ret(3,"1")
    win("browsecolors");get(3);kind(3,6);emit("mov %rax,96(%rsp)")
    for i in (2,3):
        number(3,i,"%rax");emit(f"cmp $16777215,%rax\nja .Lgui_fail\nmov %rax,{104+8*(i-2)}(%rsp)")
    for msg,slot in [(4132,104),(4134,112),(4097,112)]:
        emit(f"mov 96(%rsp),%rcx\nmov ${msg},%edx\nxor %r8d,%r8d\nmov {slot}(%rsp),%r9");call("SendMessageW");check()
    ret(3,"1")
    for name,is_set in [("browsesetheader",True),("browsegetheader",False)]:
        argc=3 if is_set else 2
        pro("hbc_fn_hrgui_"+name,224);get(argc);kind(argc,6);emit("mov %rax,96(%rsp)")
        number(argc,1,"%rax");emit("lea hrgui_cols(%rip),%r10\nmov -8(%r10,%rax,8),%r10")
        number(argc,2,"%rax");emit("cmp %r10,%rax\njae .Lgui_fail\nmov %rax,104(%rsp)")
        for i in range(112,168,8):emit(f"movq $0,{i}(%rsp)")
        emit("movl $4,112(%rsp)")
        if is_set:
            wtext(argc,3);emit("mov %rax,128(%rsp)")
        else:
            emit("lea hrgui_utf_out(%rip),%rax\nmovw $0,(%rax)\nmov %rax,128(%rsp)\nmovl $4096,136(%rsp)")
        emit(f"mov 96(%rsp),%rcx\nmov ${4192 if is_set else 4191},%edx\nmov 104(%rsp),%r8\nlea 112(%rsp),%r9");call("SendMessageW");check()
        if is_set:ret(3,"1")
        else:
            emit("lea hrgui_utf_out(%rip),%r10\nxor %eax,%eax\n.Lgui_v5_headerlen:\ncmp $4095,%eax\njae hrgui_stringout\ncmpw $0,(%r10,%rax,2)\nje hrgui_stringout\ninc %eax\njmp .Lgui_v5_headerlen")

    # Both report entry points use a common synchronous printer job.
    # Static text storage is guarded across the modal printer dialog; no
    # PRG callback is invoked by the report renderer.
    emit(".bss\n.align 8\nhrgui_report_busy: .zero 8\nhrgui_report_text: .zero 8200\nhrgui_report_cell: .zero 8200\nhrgui_report_widths: .zero 1024\nhrgui_report_formats: .zero 1024")
    emit('.section .rdata,"r"')
    for name in ("GetDeviceCaps","GetTextMetricsW","DrawTextW"):
        emit(f'hrgui_report_{name}: .asciz "{name}"')
    emit(".text")
    # All frame slots 64..1023 are zeroed. PRINTDLG 64, DOCINFO 192,
    # fixed title 256, pointer table 512, geometry & cursor 640+, native
    # structures 800 and rectangle 928. Stack is below a page.
    for name,browse in [("printreport",False),("printbrowse",True)]:
        pro("hbc_fn_hrgui_"+name,1024)
        emit("cmpq $0,hrgui_report_busy(%rip)\njne .Lgui_fail")
        for i in range(64,1024,8):emit(f"movq $0,{i}(%rsp)")
        number(3,3,"%rax");emit("cmp $1000,%rax\nja .Lgui_fail\nmov %rax,640(%rsp)")
        if browse:
            get(3);kind(3,6);emit("mov %rax,648(%rsp)")
            number(3,1,"%rax");emit("lea hrgui_cols(%rip),%r10\nmov -8(%r10,%rax,8),%rax\ncmp $1,%rax\njl .Lgui_fail\ncmp $128,%rax\nja .Lgui_fail\nmov %rax,656(%rsp)")
            wtext(3,2)
        else:wtext(3,1)
        # Title copy, limit 127 UTF16, reject longer rather than split.
        emit(f"xor %edx,%edx\n.Lgui_v5_title_{name}:\nmovzwl (%rax,%rdx,2),%ecx\nmov %cx,256(%rsp,%rdx,2)\ntest %ecx,%ecx\njz .Lgui_v5_title_done_{name}\ncmp $127,%edx\njae .Lgui_fail\ninc %edx\njmp .Lgui_v5_title_{name}\n.Lgui_v5_title_done_{name}:")
        if not browse:
            wtext(3,2)
            emit("lea hrgui_report_text(%rip),%r10\nxor %edx,%edx\n.Lgui_v5_copytext:\nmovzwl (%rax,%rdx,2),%ecx\nmov %cx,(%r10,%rdx,2)\ntest %ecx,%ecx\njz .Lgui_v5_textdone\ninc %edx\njmp .Lgui_v5_copytext\n.Lgui_v5_textdone:")
        emit("movq $1,hrgui_report_busy(%rip)\njmp .Lgui_v5_printinit")

    # Resolved function pointers: StartDoc(512), StartPage(520),
    # EndPage(528), EndDoc(536), AbortDoc(544), DeleteDC(552),
    # GlobalFree(560), GetDeviceCaps(568), GetTextMetricsW(576),
    # DrawTextW(584). Library handle(592); result(600); started(608).
    emit(".Lgui_v5_printinit:\nlea hrgui_gdi(%rip),%rcx\ncall LoadLibraryA");check(".Lgui_v5_printfail");emit("mov %rax,592(%rsp)")
    for i,name in enumerate(("StartDocW","StartPage","EndPage","EndDoc","AbortDoc","DeleteDC")):
        emit(f"mov 592(%rsp),%rcx\nlea hrgui_print_{name}(%rip),%rdx\ncall GetProcAddress");check(".Lgui_v5_printfail");emit(f"mov %rax,{512+8*i}(%rsp)")
    for slot,name in ((568,"GetDeviceCaps"),(576,"GetTextMetricsW")):
        emit(f"mov 592(%rsp),%rcx\nlea hrgui_report_{name}(%rip),%rdx\ncall GetProcAddress");check(".Lgui_v5_printfail");emit(f"mov %rax,{slot}(%rsp)")
    emit("lea hrgui_user32(%rip),%rcx\ncall LoadLibraryA");check(".Lgui_v5_printfail")
    emit("mov %rax,%rcx\nlea hrgui_report_DrawTextW(%rip),%rdx\ncall GetProcAddress");check(".Lgui_v5_printfail");emit("mov %rax,584(%rsp)")
    emit("lea hrgui_kernel32(%rip),%rcx\ncall LoadLibraryA");check(".Lgui_v5_printfail")
    emit("mov %rax,%rcx\nlea hrgui_print_GlobalFree(%rip),%rdx\ncall GetProcAddress");check(".Lgui_v5_printfail");emit("mov %rax,560(%rsp)")
    emit("call hrgui_dialog_init");check(".Lgui_v5_printfail")
    emit("mov %rax,%rcx\nlea hrgui_print_PrintDlgW(%rip),%rdx\ncall GetProcAddress");check(".Lgui_v5_printfail")
    emit("""movl $120,64(%rsp)
mov hrgui_running(%rip),%rcx
mov %rcx,72(%rsp)
movl $268,104(%rsp)
movw $1,116(%rsp)
lea 64(%rsp),%rcx
call *%rax
test %eax,%eax
jz .Lgui_v5_printcancel
cmpq $0,96(%rsp)
je .Lgui_v5_printfail""")
    # Printable area and half-inch margins, current DC's actual text metrics.
    for cap,slot in ((8,664),(10,672),(88,680),(90,688)):
        emit(f"mov 96(%rsp),%rcx\nmov ${cap},%edx\ncall *568(%rsp)\ntest %eax,%eax\njle .Lgui_v5_printfail\nmov %eax,%eax\nmov %rax,{slot}(%rsp)")
    emit("""shrq $1,680(%rsp)
shrq $1,688(%rsp)
mov 680(%rsp),%rax
sub %rax,664(%rsp)
mov 664(%rsp),%rax
sub 680(%rsp),%rax
jle .Lgui_v5_printfail
mov 672(%rsp),%rax
sub 688(%rsp),%rax
sub 688(%rsp),%rax
jle .Lgui_v5_printfail
mov %rax,696(%rsp)
mov 96(%rsp),%rcx
lea 800(%rsp),%rdx
call *576(%rsp)
test %eax,%eax
jz .Lgui_v5_printfail
mov 800(%rsp),%eax
add 816(%rsp),%eax
test %eax,%eax
jle .Lgui_v5_printfail
add $4,%eax
mov %rax,704(%rsp)
mov 696(%rsp),%rax
xor %edx,%edx
divq 704(%rsp)
sub $2,%rax
jle .Lgui_v5_printfail
cmpq $0,640(%rsp)
je .Lgui_v5_fit
cmp 640(%rsp),%rax
jbe .Lgui_v5_fit
mov 640(%rsp),%rax
.Lgui_v5_fit:
mov %rax,640(%rsp)
cmpq $0,648(%rsp)
je .Lgui_v5_doc
mov 648(%rsp),%rcx""");call("IsWindow");check(".Lgui_v5_printfail")
    emit("mov 648(%rsp),%rcx\nmov $4100,%edx\nxor %r8d,%r8d\nxor %r9d,%r9d");call("SendMessageW")
    emit("""cmp $10000,%rax
ja .Lgui_v5_printfail
mov %rax,712(%rsp)
mov 664(%rsp),%rax
sub 680(%rsp),%rax
mov %rax,720(%rsp)
movq $0,784(%rsp)
movq $0,792(%rsp)
.Lgui_v5_measurecols:
mov 784(%rsp),%rax
cmp 656(%rsp),%rax
jae .Lgui_v5_doc
mov 648(%rsp),%rcx
mov $4125,%edx
mov %rax,%r8
xor %r9d,%r9d""");call("SendMessageW")
    emit("""cmp $1,%rax
jl .Lgui_v5_printfail
cmp $32768,%rax
ja .Lgui_v5_printfail
add %rax,792(%rsp)
mov 784(%rsp),%rax
lea hrgui_report_widths(%rip),%r10
mov 792(%rsp),%rdx
mov %rdx,(%r10,%rax,8)
incq 784(%rsp)
jmp .Lgui_v5_measurecols
.Lgui_v5_doc:
movl $40,192(%rsp)
lea 256(%rsp),%rax
mov %rax,200(%rsp)
mov 96(%rsp),%rcx
lea 192(%rsp),%rdx
call *512(%rsp)
test %eax,%eax
jle .Lgui_v5_printfail
movq $1,608(%rsp)
.Lgui_v5_page:
mov 96(%rsp),%rcx
call *520(%rsp)
test %eax,%eax
jle .Lgui_v5_printfail
mov 688(%rsp),%rax
mov %rax,728(%rsp)
mov 680(%rsp),%rax
mov %eax,928(%rsp)
mov 664(%rsp),%rax
mov %eax,936(%rsp)
lea 256(%rsp),%rax
mov %rax,744(%rsp)
movq $-1,752(%rsp)
movq $34852,760(%rsp)
call .Lgui_v5_draw
test %eax,%eax
jz .Lgui_v5_printfail
mov 704(%rsp),%rax
add %rax,728(%rsp)
cmpq $0,648(%rsp)
je .Lgui_v5_lineinit
movq $1,768(%rsp)
call .Lgui_v5_columns
test %eax,%eax
jz .Lgui_v5_printfail
.Lgui_v5_lineinit:
mov 704(%rsp),%rax
add %rax,728(%rsp)
movq $0,736(%rsp)
.Lgui_v5_body:
cmpq $0,648(%rsp)
je .Lgui_v5_textline
mov 776(%rsp),%rax
cmp 712(%rsp),%rax
jae .Lgui_v5_pageend
movq $0,768(%rsp)
call .Lgui_v5_columns
test %eax,%eax
jz .Lgui_v5_printfail
incq 776(%rsp)
jmp .Lgui_v5_rowdone
.Lgui_v5_textline:
lea hrgui_report_text(%rip),%r10
mov 776(%rsp),%rax
lea (%r10,%rax,2),%r10
cmpw $0,(%r10)
je .Lgui_v5_pageend
mov %r10,744(%rsp)
xor %eax,%eax
.Lgui_v5_line_scan:
movzwl (%r10,%rax,2),%edx
test %edx,%edx
jz .Lgui_v5_line_scanned
cmp $10,%edx
je .Lgui_v5_line_scanned
cmp $13,%edx
je .Lgui_v5_line_scanned
inc %eax
jmp .Lgui_v5_line_scan
.Lgui_v5_line_scanned:
mov %rax,752(%rsp)
add %rax,776(%rsp)
test %edx,%edx
jz .Lgui_v5_line_cursor
incq 776(%rsp)
cmp $13,%edx
jne .Lgui_v5_line_cursor
cmpw $10,2(%r10,%rax,2)
jne .Lgui_v5_line_cursor
incq 776(%rsp)
.Lgui_v5_line_cursor:
cmpq $0,752(%rsp)
je .Lgui_v5_rowdone
mov 680(%rsp),%rax
mov %eax,928(%rsp)
mov 664(%rsp),%rax
mov %eax,936(%rsp)
movq $34852,760(%rsp)
call .Lgui_v5_draw
test %eax,%eax
jz .Lgui_v5_printfail
.Lgui_v5_rowdone:
mov 704(%rsp),%rax
add %rax,728(%rsp)
incq 736(%rsp)
mov 736(%rsp),%rax
cmp 640(%rsp),%rax
jb .Lgui_v5_body
.Lgui_v5_pageend:
mov 96(%rsp),%rcx
call *528(%rsp)
test %eax,%eax
jle .Lgui_v5_printfail
mov 776(%rsp),%rax
cmpq $0,648(%rsp)
je .Lgui_v5_textmore
cmp 712(%rsp),%rax
jb .Lgui_v5_page
jmp .Lgui_v5_finish
.Lgui_v5_textmore:
lea hrgui_report_text(%rip),%r10
cmpw $0,(%r10,%rax,2)
jne .Lgui_v5_page
.Lgui_v5_finish:
mov 96(%rsp),%rcx
call *536(%rsp)
test %eax,%eax
jle .Lgui_v5_printfail
movq $0,608(%rsp)
movq $1,600(%rsp)
jmp .Lgui_v5_printcleanup
.Lgui_v5_printcancel:
mov hrgui_dialog_module(%rip),%rcx
lea hrgui_dialog_error(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_v5_printfail
call *%rax
test %eax,%eax
jnz .Lgui_v5_printfail
jmp .Lgui_v5_printcleanup
.Lgui_v5_printfail:
movq $2,600(%rsp)
cmpq $0,608(%rsp)
je .Lgui_v5_printcleanup
mov 96(%rsp),%rcx
call *544(%rsp)
.Lgui_v5_printcleanup:
mov 96(%rsp),%rcx
test %rcx,%rcx
jz .Lgui_v5_free1
call *552(%rsp)
.Lgui_v5_free1:
mov 80(%rsp),%rcx
test %rcx,%rcx
jz .Lgui_v5_free2
call *560(%rsp)
.Lgui_v5_free2:
mov 88(%rsp),%rcx
test %rcx,%rcx
jz .Lgui_v5_return
call *560(%rsp)
.Lgui_v5_return:
movq $0,hrgui_report_busy(%rip)
mov 600(%rsp),%rdx
cmp $2,%rdx
je .Lgui_fail
mov $3,%eax
leave
ret""")
    # Internal helpers use the fixed caller rbp and their own Win64
    # shadow space; this works both from the page loop and column loop.
    emit(""".Lgui_v5_draw:
sub $40,%rsp
mov -296(%rbp),%eax
mov %eax,-92(%rbp)
add -320(%rbp),%eax
mov %eax,-84(%rbp)
mov -928(%rbp),%rcx
mov -280(%rbp),%rdx
mov -272(%rbp),%r8
lea -96(%rbp),%r9
mov -264(%rbp),%rax
mov %rax,32(%rsp)
call *-440(%rbp)
add $40,%rsp
ret""")
    emit(""".Lgui_v5_columns:
sub $40,%rsp
movq $0,-240(%rbp)
.Lgui_v5_colloop:
mov -240(%rbp),%rax
cmp -368(%rbp),%rax
jae .Lgui_v5_colok
lea hrgui_report_cell(%rip),%r10
movw $0,(%r10)
cmpq $0,-256(%rbp)
je .Lgui_v5_coldata
movq $5,-224(%rbp)
movq $0,-216(%rbp)
mov %r10,-208(%rbp)
movl $4096,-200(%rbp)
movq $0,-192(%rbp)
movq $0,-184(%rbp)
movq $0,-176(%rbp)
mov -376(%rbp),%rcx
mov $4191,%edx
mov -240(%rbp),%r8
lea -224(%rbp),%r9""");call("SendMessageW")
    emit("""test %eax,%eax
jz .Lgui_v5_colbad
mov -220(%rbp),%eax
and $3,%eax
mov -240(%rbp),%rdx
lea hrgui_report_formats(%rip),%r10
mov %rax,(%r10,%rdx,8)
jmp .Lgui_v5_colready
.Lgui_v5_coldata:
movq $0,-224(%rbp)
mov -240(%rbp),%eax
mov %eax,-216(%rbp)
movq $0,-208(%rbp)
mov %r10,-200(%rbp)
movq $4096,-192(%rbp)
movq $0,-184(%rbp)
movq $0,-176(%rbp)
movq $0,-168(%rbp)
movq $0,-160(%rbp)
movq $0,-152(%rbp)
movq $0,-144(%rbp)
mov -376(%rbp),%rcx
mov $4211,%edx
mov -248(%rbp),%r8
lea -224(%rbp),%r9""");call("SendMessageW")
    emit("""test %eax,%eax
js .Lgui_v5_colbad
.Lgui_v5_colready:
lea hrgui_report_cell(%rip),%rax
cmpw $0,(%rax)
je .Lgui_v5_colnext
mov %rax,-280(%rbp)
movq $-1,-272(%rbp)
mov -240(%rbp),%rcx
lea hrgui_report_widths(%rip),%r10
xor %eax,%eax
test %rcx,%rcx
jz .Lgui_v5_colleft
mov -8(%r10,%rcx,8),%rax
.Lgui_v5_colleft:
imul -304(%rbp),%rax
xor %edx,%edx
divq -232(%rbp)
add -344(%rbp),%rax
mov %eax,-96(%rbp)
mov (%r10,%rcx,8),%rax
imul -304(%rbp),%rax
xor %edx,%edx
divq -232(%rbp)
add -344(%rbp),%rax
sub $3,%rax
cmp -96(%rbp),%eax
jle .Lgui_v5_colbad
mov %eax,-88(%rbp)
lea hrgui_report_formats(%rip),%r10
mov (%r10,%rcx,8),%rax
cmp $1,%rax
jne .Lgui_v5_notright
mov $2,%eax
jmp .Lgui_v5_align
.Lgui_v5_notright:
cmp $2,%rax
jne .Lgui_v5_leftalign
mov $1,%eax
jmp .Lgui_v5_align
.Lgui_v5_leftalign:
xor %eax,%eax
.Lgui_v5_align:
or $34852,%eax
mov %rax,-264(%rbp)
call .Lgui_v5_draw
test %eax,%eax
jz .Lgui_v5_colbad
.Lgui_v5_colnext:
incq -240(%rbp)
jmp .Lgui_v5_colloop
.Lgui_v5_colok:
mov $1,%eax
add $40,%rsp
ret
.Lgui_v5_colbad:
xor %eax,%eax
add $40,%rsp
ret""")
