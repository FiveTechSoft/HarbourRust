"""Second native Win64 increment; generator helpers receive V1's emit API.
No platform calls execute during generation.
"""
def emit_wndproc(g):
    emit,pro,call=g["emit"],g["pro"],g["call"]
    # Win64 WndProc; callbacks dispatched only from a PRG-owned loop. Each event
    # records a validated registry ID and event type. Coalesces notifications
    # during one dispatch, as V1 did for clicks.
    pro("hrgui_wndproc",64)
    emit("""mov %rcx,32(%rsp)
mov %rdx,40(%rsp)
mov %r8,48(%rsp)
mov %r9,56(%rsp)
cmp $43,%edx
je .Ltheme_button_draw
cmp $273,%edx
je .Lgui_wnd_cmd
cmp $275,%edx
je .Lgui_wnd_timer
cmp $78,%edx
je .Lgui_wnd_notify
cmp $2,%edx
je .Lgui_wnd_webdestroy
cmp $5,%edx
je .Lgui_wnd_websize
cmp $130,%edx
je .Lgui_wnd_destroy
jmp .Lgui_wnd_default
.Ltheme_button_draw:
mov %r9,%rcx
call hrgui_theme_paint_button
test %eax,%eax
jz .Lgui_wnd_default
leave
ret
.Lgui_wnd_cmd:
mov %r8d,%eax
and $65535,%eax
cmp $16384,%eax
ja .Lgui_wnd_menu
test %r9,%r9
jz .Lgui_wnd_default
mov %r9,%rcx""")
    call("GetDlgCtrlID")
    emit("""test %eax,%eax
jle .Lgui_wnd_default
cmp hrgui_count(%rip),%rax
ja .Lgui_wnd_default
lea hrgui_handles(%rip),%r10
mov 56(%rsp),%r11
cmp %r11,-8(%r10,%rax,8)
jne .Lgui_wnd_default
mov 48(%rsp),%r8d
shr $16,%r8d
test %r8d,%r8d
jz .Lgui_wnd_click
cmp $1,%r8d
je .Lgui_wnd_change
cmp $768,%r8d
je .Lgui_wnd_change
jmp .Lgui_wnd_default
.Lgui_wnd_menu:
mov 48(%rsp),%eax
and $65535,%eax
sub $16384,%eax
jle .Lgui_wnd_default
cmp hrgui_count(%rip),%rax
ja .Lgui_wnd_default
lea hrgui_kinds(%rip),%r10
cmpq $17,-8(%r10,%rax,8)
jne .Lgui_wnd_default
lea hrgui_handles(%rip),%r10
mov 32(%rsp),%r11
cmp %r11,-8(%r10,%rax,8)
jne .Lgui_wnd_default
jmp .Lgui_wnd_click
.Lgui_wnd_timer:
mov 48(%rsp),%rax
test %rax,%rax
jle .Lgui_wnd_default
cmp hrgui_count(%rip),%rax
ja .Lgui_wnd_default
lea hrgui_kinds(%rip),%r10
cmpq $13,-8(%r10,%rax,8)
jne .Lgui_wnd_default
lea hrgui_handles(%rip),%r10
mov 32(%rsp),%r11
cmp %r11,-8(%r10,%rax,8)
jne .Lgui_wnd_default
lea hrgui_timer_on(%rip),%r10
cmpq $1,-8(%r10,%rax,8)
jne .Lgui_wnd_default
jmp .Lgui_wnd_click
.Lgui_wnd_notify:
test %r9,%r9
jz .Lgui_wnd_default
mov 8(%r9),%rax
test %rax,%rax
jle .Lgui_wnd_default
cmp hrgui_count(%rip),%rax
ja .Lgui_wnd_default
lea hrgui_handles(%rip),%r10
mov (%r9),%r11
cmp %r11,-8(%r10,%rax,8)
jne .Lgui_wnd_default
# TCN_SELCHANGE, TVN_SELCHANGEDW, DTN_DATETIMECHANGE, MCN_SELCHANGE
mov 16(%r9),%r10d
cmp $-12,%r10d
je .Ltheme_customdraw
cmp $-551,%r10d
je .Lgui_wnd_tabchange
cmp $-451,%r10d
je .Lgui_wnd_change
cmp $-759,%r10d
je .Lgui_wnd_change
cmp $-749,%r10d
je .Lgui_wnd_change
jmp .Lgui_wnd_default
.Ltheme_customdraw:
lea hrgui_kinds(%rip),%r10
cmpq $6,-8(%r10,%rax,8)
jne .Lgui_wnd_default
mov %rax,%rcx
call hrgui_theme_effective
cmp $1,%rax
je .Ltheme_draw_light
cmp $2,%rax
je .Ltheme_draw_kmanager
cmp $3,%rax
jne .Lgui_wnd_default
mov $0x36302a,%r10d
mov $0x29241f,%r11d
jmp .Ltheme_draw_stage
.Ltheme_draw_kmanager:
mov $0xf8f6f4,%r10d
mov $0xffffff,%r11d
jmp .Ltheme_draw_stage
.Ltheme_draw_light:
mov $0xf8f6f4,%r10d
mov $0xffffff,%r11d
.Ltheme_draw_stage:
mov 56(%rsp),%r9
cmpl $1,24(%r9)
je .Ltheme_draw_pre
cmpl $0x10001,24(%r9)
jne .Lgui_wnd_default
testl $1,64(%r9)
jnz .Lgui_wnd_default
testq $1,56(%r9)
cmovz %r11d,%r10d
mov %r10d,84(%r9)
xor %eax,%eax
leave
ret
.Ltheme_draw_pre:
mov $32,%eax
leave
ret
.Lgui_wnd_tabchange:
mov %rax,%rcx
call hrgui_apply_pages
mov 56(%rsp),%r9
mov 8(%r9),%rax
jmp .Lgui_wnd_change
.Lgui_wnd_click:
lea hrgui_blocks(%rip),%r10
cmpq $0,-8(%r10,%rax,8)
je .Lgui_wnd_default
movq $0,hrgui_eventkind(%rip)
jmp .Lgui_wnd_record
.Lgui_wnd_change:
lea hrgui_changes(%rip),%r10
cmpq $0,-8(%r10,%rax,8)
je .Lgui_wnd_default
movq $1,hrgui_eventkind(%rip)
.Lgui_wnd_record:
mov %rax,hrgui_click(%rip)
xor %eax,%eax
leave
ret
.Lgui_wnd_webdestroy:
call hrgui_web_on_destroy
jmp .Lgui_wnd_default
.Lgui_wnd_websize:
call hrgui_web_on_size
jmp .Lgui_wnd_default
.Lgui_wnd_destroy:
call hrgui_web_on_destroy
mov 32(%rsp),%rcx
lea hrgui_handles(%rip),%r10
lea hrgui_blocks(%rip),%r11
xor %eax,%eax
.Lgui_wnd_scan:
cmp hrgui_count(%rip),%rax
jae .Lgui_wnd_default
cmp %rcx,(%r10,%rax,8)
jne .Lgui_wnd_next
movq $0,(%r10,%rax,8)
movq $0,(%r11,%rax,8)
lea hrgui_changes(%rip),%r8
movq $0,(%r8,%rax,8)
lea hrgui_parents(%rip),%r8
lea 1(%rax),%rdx
xor %r9d,%r9d
.Lgui_wnd_childscan:
cmp hrgui_count(%rip),%r9
jae .Lgui_wnd_default
mov (%r8,%r9,8),%rcx
test %rcx,%rcx
jz .Lgui_wnd_childnext
cmpq $0,-8(%r10,%rcx,8)
jne .Lgui_wnd_childnext
movq $0,(%r10,%r9,8)
movq $0,(%r11,%r9,8)
lea hrgui_changes(%rip),%rcx
movq $0,(%rcx,%r9,8)
.Lgui_wnd_childnext:
inc %r9d
jmp .Lgui_wnd_childscan
.Lgui_wnd_next:
inc %eax
jmp .Lgui_wnd_scan
.Lgui_wnd_default:
mov 32(%rsp),%rcx
mov 40(%rsp),%rdx
mov 48(%rsp),%r8
mov 56(%rsp),%r9""")
    call("DefWindowProcW");emit("leave\nret")

def emit_formloop(g):
    emit,pro,call,get,kind,number,ret,check=g["emit"],g["pro"],g["call"],g["get"],g["kind"],g["number"],g["ret"],g["check"]
    # Each loop owns its saved previous HWND and enable state. Main loop is
    # non-reentrant, while modal loop may nest. Modal owner is disabled/restored.
    pro("hbc_fn_hrgui_formrun",208)
    emit("cmpq $0,hrgui_running(%rip)\njne .Lgui_fail\nmovq $0,168(%rsp)\njmp hrgui_run_common")
    pro("hbc_fn_hrgui_formshowmodal",208)
    emit("movq $1,168(%rsp)\njmp hrgui_run_common")
    g["label"]("hrgui_run_common")
    get(1);kind(1,0)
    emit("""mov %rax,96(%rsp)
mov hrgui_running(%rip),%r10
cmp %rax,%r10
je .Lgui_fail
mov %r10,160(%rsp)
movq $0,176(%rsp)
mov %rax,hrgui_running(%rip)
test %r10,%r10
jz .Lgui_loop_show
mov %r10,%rcx""")
    call("IsWindowEnabled")
    emit("mov %rax,176(%rsp)\nmov 160(%rsp),%rcx\nxor %edx,%edx");call("EnableWindow")
    emit(".Lgui_loop_show:\nmov 96(%rsp),%rcx\nmov $5,%edx");call("ShowWindow")
    emit("mov 96(%rsp),%rcx");call("UpdateWindow")
    emit(".Lgui_loop:\nmov 96(%rsp),%rcx");call("IsWindow")
    emit("test %eax,%eax\njz .Lgui_loop_done\nlea 104(%rsp),%rcx\nxor %edx,%edx\nxor %r8d,%r8d\nxor %r9d,%r9d");call("GetMessageW")
    emit("test %eax,%eax\njle .Lgui_loop_done\nlea 104(%rsp),%rcx");call("TranslateMessage")
    emit("lea 104(%rsp),%rcx");call("DispatchMessageW")
    emit("""mov hrgui_click(%rip),%rax
movq $0,hrgui_click(%rip)
test %rax,%rax
jz .Lgui_loop
lea hrgui_handles(%rip),%r10
cmpq $0,-8(%r10,%rax,8)
je .Lgui_loop
lea hrgui_blocks(%rip),%r10
cmpq $0,hrgui_eventkind(%rip)
je .Lgui_loop_block
lea hrgui_changes(%rip),%r10
.Lgui_loop_block:
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_loop
call *%rax
jmp .Lgui_loop
.Lgui_loop_done:
mov 160(%rsp),%rax
mov %rax,hrgui_running(%rip)
test %rax,%rax
jz .Lgui_loop_result
mov %rax,%rcx""")
    call("IsWindow")
    emit("test %eax,%eax\njz .Lgui_loop_result\nmov 160(%rsp),%rcx\nmov 176(%rsp),%rdx");call("EnableWindow")
    emit(".Lgui_loop_result:\ncall hrgui_cleanup_bitmaps\ncmpq $0,168(%rsp)\nje .Lgui_loop_nil")
    number(1,1,"%rdi");emit("lea hrgui_results(%rip),%r10\nmov -8(%r10,%rdi,8),%rdx\nxor %eax,%eax\nleave\nret\n.Lgui_loop_nil:")
    ret()
    g["win"]("formresult")
    number(1,1,"%rdi");emit("cmp $1,%rdi\njl .Lgui_fail\ncmp hrgui_count(%rip),%rdi\nja .Lgui_fail\nlea hrgui_kinds(%rip),%r10\ncmpq $0,-8(%r10,%rdi,8)\njne .Lgui_fail\nlea hrgui_results(%rip),%r10\nmov -8(%r10,%rdi,8),%rdx\nxor %eax,%eax\nleave\nret")
    g["win"]("endmodal");get(2);kind(2,0);emit("cmp hrgui_running(%rip),%rax\njne .Lgui_fail\nmov %rax,96(%rsp)")
    number(2,1,"%rdi");number(2,2,"%rax");emit("lea hrgui_results(%rip),%r10\nmov %rax,-8(%r10,%rdi,8)\nmov 96(%rsp),%rcx");call("DestroyWindow");check();ret()

def emit_events(g):
    emit,win,get,number,prop,ret=g["emit"],g["win"],g["get"],g["number"],g["prop"],g["ret"]
    win("onevent");get(3)
    prop(3,2,"OnClick",".Lgui_event_change")
    number(3,1,"%rdi");emit("lea hrgui_kinds(%rip),%r10\nmov -8(%r10,%rdi,8),%rax\ncmp $4,%rax\nje .Lgui_event_click\ncmp $3,%rax\njne .Lgui_fail\n.Lgui_event_click:\nlea hrgui_blocks(%rip),%r10\njmp .Lgui_event_install\n.Lgui_event_change:")
    prop(3,2,"OnChange",".Lgui_event_timer")
    number(3,1,"%rdi");emit("lea hrgui_kinds(%rip),%r10\nmov -8(%r10,%rdi,8),%rax\ncmp $0,%rax\nje .Lgui_fail\ncmp $13,%rax\nje .Lgui_fail\ncmp $17,%rax\nje .Lgui_fail\nlea hrgui_changes(%rip),%r10\njmp .Lgui_event_install\n.Lgui_event_timer:")
    prop(3,2,"OnTimer",".Lgui_fail");number(3,1,"%rdi");emit("lea hrgui_kinds(%rip),%r10\ncmpq $13,-8(%r10,%rdi,8)\njne .Lgui_fail\nlea hrgui_blocks(%rip),%r10\n.Lgui_event_install:")
    number(3,3,"%rax",7);emit("test $1,%rax\njnz .Lgui_fail\ntest %rax,%rax\njz .Lgui_fail");number(3,1,"%rcx");emit("mov %rax,-8(%r10,%rcx,8)");ret()

def emit_extra_properties(g,setter):
    emit,prop,number,call,ret,check=g["emit"],g["prop"],g["number"],g["call"],g["ret"],g["check"]
    if setter:
        emit(".Lgui_set_extra:");prop(3,2,"lVisible",".Lgui_set_interval");number(3,3,"%rax",3)
        emit("mov %rax,104(%rsp)");number(3,1,"%rdi");emit("lea hrgui_page_hidden(%rip),%r10\nxor %eax,%eax\ncmpq $0,104(%rsp)\nsete %al\nmov %rax,-8(%r10,%rdi,8)\nlea hrgui_page_owner(%rip),%r10\nmov -8(%r10,%rdi,8),%rcx\ntest %rcx,%rcx\njz .Lgui_vis_direct\ncall hrgui_apply_pages\njmp .Lgui_vis_done\n.Lgui_vis_direct:\nmov 104(%rsp),%rax\nxor %edx,%edx\ntest %rax,%rax\njz .Lgui_vis_set\nmov $5,%edx\n.Lgui_vis_set:\nmov 96(%rsp),%rcx");call("ShowWindow");emit(".Lgui_vis_done:");ret()
        emit(".Lgui_set_interval:");prop(3,2,"nInterval",".Lgui_set_geometry");number(3,1,"%rdi");emit("lea hrgui_kinds(%rip),%r10\ncmpq $13,-8(%r10,%rdi,8)\njne .Lgui_fail");number(3,3,"%rax");emit("cmp $10,%rax\njl .Lgui_fail\ncmp $2147483647,%rax\nja .Lgui_fail\nlea hrgui_interval(%rip),%r10\nmov %rax,-8(%r10,%rdi,8)\nlea hrgui_timer_on(%rip),%r10\ncmpq $0,-8(%r10,%rdi,8)\nje .Lgui_timer_prop_done\nmov 96(%rsp),%rcx\nmov %rdi,%rdx\nmov %rax,%r8\nxor %r9d,%r9d");call("SetTimer");check();emit(".Lgui_timer_prop_done:");ret()
        emit(".Lgui_timer_enabled_set:");number(3,3,"%rax",3);number(3,1,"%rdx");emit("test %rax,%rax\njz .Lgui_timer_stop_prop\nlea hrgui_interval(%rip),%r10\nmov -8(%r10,%rdx,8),%r8\nmov 96(%rsp),%rcx\nxor %r9d,%r9d");call("SetTimer");check();number(3,1,"%rdx");emit("lea hrgui_timer_on(%rip),%r10\nmovq $1,-8(%r10,%rdx,8)");ret()
        emit(".Lgui_timer_stop_prop:\nmov 96(%rsp),%rcx");call("KillTimer");number(3,1,"%rdx");emit("lea hrgui_timer_on(%rip),%r10\nmovq $0,-8(%r10,%rdx,8)");ret()
        emit_geometry(g,True)
        emit_serial_items(g)
    else:
        emit(".Lgui_get_extra:");prop(2,2,"lVisible",".Lgui_get_interval");emit("mov 96(%rsp),%rcx");call("IsWindowVisible");emit("test %eax,%eax\nsetne %al\nmovzbl %al,%edx\nmov $3,%eax\nleave\nret")
        emit(".Lgui_get_interval:");prop(2,2,"nInterval",".Lgui_get_geometry");number(2,1,"%rdi");emit("lea hrgui_kinds(%rip),%r10\ncmpq $13,-8(%r10,%rdi,8)\njne .Lgui_fail\nlea hrgui_interval(%rip),%r10\nmov -8(%r10,%rdi,8),%rdx\nxor %eax,%eax\nleave\nret")
        emit(".Lgui_timer_enabled_get:");number(2,1,"%rdi");emit("lea hrgui_timer_on(%rip),%r10\nmov -8(%r10,%rdi,8),%rdx\nmov $3,%eax\nleave\nret")
        emit_geometry(g,False)

def emit_geometry(g,setter):
    emit,prop,number,call,ret,check=g["emit"],g["prop"],g["number"],g["call"],g["ret"],g["check"]
    pre="set" if setter else "get"
    argc=3 if setter else 2
    emit(f".Lgui_{pre}_geometry:")
    for i,name in enumerate(("nLeft","nTop","nWidth","nHeight")):
        if i:emit(f".Lgui_{pre}_geo_{i}:")
        following=f".Lgui_{pre}_geo_{i+1}" if i<3 else (".Lgui_set_serial" if setter else ".Lgui_get_matrix")
        prop(argc,2,name,following)
        emit(f"movq ${i},104(%rsp)\njmp .Lgui_{pre}_geo_rect")
    emit(f".Lgui_{pre}_geo_rect:")
    number(argc,1,"%rdi")
    emit("lea hrgui_kinds(%rip),%r10\ncmpq $13,-8(%r10,%rdi,8)\nje .Lgui_fail\ncmpq $17,-8(%r10,%rdi,8)\nje .Lgui_fail\nmov 96(%rsp),%rcx\nlea 112(%rsp),%rdx")
    call("GetWindowRect");check()
    number(argc,1,"%rdi");emit(f"lea hrgui_parents(%rip),%r10\nmov -8(%r10,%rdi,8),%rdi\ntest %rdi,%rdi\njz .Lgui_{pre}_geo_mapped\ncall hrgui_lookup");check()
    emit("mov %rax,%rdx\nxor %ecx,%ecx\nlea 112(%rsp),%r8\nmov $2,%r9d");call("MapWindowPoints")
    emit(f".Lgui_{pre}_geo_mapped:\nmov 112(%rsp),%eax\nsub %eax,120(%rsp)\nmov 116(%rsp),%eax\nsub %eax,124(%rsp)\nmov 104(%rsp),%rax")
    if setter:
        number(3,3,"%rdx")
        emit("cmp $2,%rax\njb .Lgui_geo_write\ncmp $1,%rdx\njl .Lgui_fail\n.Lgui_geo_write:\nmov %edx,112(%rsp,%rax,4)\nmov 96(%rsp),%rcx\nxor %edx,%edx\nmovslq 112(%rsp),%r8\nmovslq 116(%rsp),%r9\nmovslq 120(%rsp),%rax\nmov %rax,32(%rsp)\nmovslq 124(%rsp),%rax\nmov %rax,40(%rsp)\nmovq $20,48(%rsp)")
        call("SetWindowPos");check();ret()
    else:
        emit("movslq 112(%rsp,%rax,4),%rdx\nxor %eax,%eax\nleave\nret\n.Lgui_get_matrix:")
        prop(2,2,"nColCount",".Lgui_get_matrix_rows");g["kind"](2,6);number(2,1,"%rax");emit("lea hrgui_cols(%rip),%r10\nmov -8(%r10,%rax,8),%rdx\nxor %eax,%eax\nleave\nret\n.Lgui_get_matrix_rows:");prop(2,2,"nRowCount",".Lgui_get_mask");g["kind"](2,6);emit("mov 96(%rsp),%rcx\nmov $4100,%edx\nxor %r8d,%r8d\nxor %r9d,%r9d");call("SendMessageW");emit("mov %rax,%rdx\nxor %eax,%eax\nleave\nret\n.Lgui_get_mask:");prop(2,2,"cEditMask",".Lgui_fail");emit("jmp .Lgui_mask_prop_get")

def emit_serial_items(g):
    emit,prop,number,call,ret,check,wtext=g["emit"],g["prop"],g["number"],g["call"],g["ret"],g["check"],g["wtext"]
    # HarbourBuilder serializes Combo/List items as label|label, not an array
    # at this lower-level boundary. Tab labels use the same delimiter.
    emit(".Lgui_set_serial:");prop(3,2,"aItems",".Lgui_set_tabs")
    number(3,1,"%rdi");emit("lea hrgui_kinds(%rip),%r10\nmov -8(%r10,%rdi,8),%rax\ncmp $1,%rax\nje .Lgui_serial_combo\ncmp $2,%rax\njne .Lgui_fail\nmovq $388,104(%rsp)\nmovq $384,112(%rsp)\njmp .Lgui_serial_prepare\n.Lgui_serial_combo:\nmovq $331,104(%rsp)\nmovq $323,112(%rsp)\njmp .Lgui_serial_prepare\n.Lgui_set_tabs:")
    prop(3,2,"aTabs",".Lgui_set_mask");number(3,1,"%rdi");emit("lea hrgui_kinds(%rip),%r10\ncmpq $11,-8(%r10,%rdi,8)\njne .Lgui_fail\nmovq $4873,104(%rsp)\nmovq $4926,112(%rsp)\n.Lgui_serial_prepare:")
    wtext(3,3);emit("mov %rax,120(%rsp)\nmov 96(%rsp),%rcx\nmov 104(%rsp),%rdx\nxor %r8d,%r8d\nxor %r9d,%r9d");call("SendMessageW")
    emit("""mov 120(%rsp),%rax
cmpw $0,(%rax)
je .Lgui_serial_done
movq $0,128(%rsp)
.Lgui_serial_next:
mov 120(%rsp),%rax
mov %rax,%r10
.Lgui_serial_scan:
movzwl (%r10),%edx
cmp $124,%edx
je .Lgui_serial_split
test %edx,%edx
jz .Lgui_serial_last
add $2,%r10
jmp .Lgui_serial_scan
.Lgui_serial_split:
movw $0,(%r10)
add $2,%r10
mov %r10,120(%rsp)
jmp .Lgui_serial_send
.Lgui_serial_last:
movq $0,120(%rsp)
.Lgui_serial_send:
cmpq $4926,112(%rsp)
je .Lgui_serial_tab
mov %rax,%r9
mov 96(%rsp),%rcx
mov 112(%rsp),%rdx
xor %r8d,%r8d""")
    call("SendMessageW")
    emit("test %eax,%eax\njs .Lgui_fail\njmp .Lgui_serial_continue\n.Lgui_serial_tab:")
    # TCITEMW at 32..71: no stack args for SendMessageW; shadow used by
    # callee, so place struct in a dedicated global scratch (only GUI thread).
    emit("lea hrgui_tab_scratch(%rip),%r9\nmovq $1,(%r9)\nmovq $0,8(%r9)\nmov %rax,16(%r9)\nmovq $0,24(%r9)\nmovq $0,32(%r9)\nmov 96(%rsp),%rcx\nmov $4926,%edx\nmov 128(%rsp),%r8")
    call("SendMessageW")
    emit("test %eax,%eax\njs .Lgui_fail\n.Lgui_serial_continue:\nincq 128(%rsp)\ncmpq $0,120(%rsp)\njne .Lgui_serial_next\n.Lgui_serial_done:\ncmpq $4926,112(%rsp)\njne .Lgui_serial_ret");number(3,1,"%rcx");emit("call hrgui_apply_pages\n.Lgui_serial_ret:");ret()
    emit(".Lgui_set_mask:");prop(3,2,"cEditMask",".Lgui_fail");emit("jmp .Lgui_mask_prop_set")

def emit_v2(g):
    emit,win,pro,call,get,kind,number,wtext,check,ret,prop = (g[k] for k in ("emit","win","pro","call","get","kind","number","wtext","check","ret","prop"))
    def integer():
        emit("mov %rax,%rdx\nxor %eax,%eax\nleave\nret")
    def boolean():
        emit("test %eax,%eax\nsetne %al\nmovzbl %al,%edx\nmov $3,%eax\nleave\nret")
    def msg(n,argc,k,m,arg2=None,arg3=None,returns="int",require=False):
        win(n);get(argc);kind(argc,k);emit("mov %rax,%rcx")
        if arg2 is not None:number(argc,arg2,"%r8")
        else:emit("xor %r8d,%r8d")
        if arg3 is not None:number(argc,arg3,"%r9")
        else:emit("xor %r9d,%r9d")
        emit(f"mov ${m},%edx");call("SendMessageW")
        if require:check()
        if returns=="int":integer()
        elif returns=="bool":boolean()
        else:ret()
    # Return string from UTF-16 output buffer, using validated length in eax.
    def stringout():
        emit("jmp hrgui_stringout")
    g["label"]("hrgui_stringout")
    emit("""test %eax,%eax
js .Lgui_fail
jz .Lgui_string_empty
cmp $4095,%eax
ja .Lgui_fail
mov %eax,%r9d
mov $65001,%ecx
xor %edx,%edx
lea hrgui_utf_out(%rip),%r8
lea hrgui_bytes(%rip),%rax
mov %rax,32(%rsp)
movq $16384,40(%rsp)
movq $0,48(%rsp)
movq $0,56(%rsp)
call WideCharToMultiByte
test %eax,%eax
jle .Lgui_fail
mov %eax,%esi
jmp .Lgui_string_copy
.Lgui_string_empty:
xor %esi,%esi
.Lgui_string_copy:
lea hrgui_bytes(%rip),%rdi
call hbc_strcpy
mov %rax,%rdx
mov $4,%eax
leave
ret""")
    # Combo/List operations. Query item length before copy (Win32 text getters
    # do not receive buffer capacity). Both public indices are 1-based.
    for stem,k,count,lenmsg,getmsg,delmsg,clearmsg in [("combo",1,326,329,328,324,331),("list",2,395,394,393,386,388)]:
        msg(stem+"getcount",1,k,count)
        win(stem+"getitem");get(2);kind(2,k);emit("mov %rax,96(%rsp)")
        number(2,2,"%rax");emit("cmp $1,%rax\njl .Lgui_fail\ndec %rax\nmov %rax,104(%rsp)\nmov %rax,%r8\nmov 96(%rsp),%rcx\nxor %r9d,%r9d");emit(f"mov ${lenmsg},%edx");call("SendMessageW")
        emit("test %eax,%eax\njs .Lgui_fail\ncmp $4095,%eax\nja .Lgui_fail\nmov 96(%rsp),%rcx\nmov 104(%rsp),%r8\nlea hrgui_utf_out(%rip),%r9");emit(f"mov ${getmsg},%edx");call("SendMessageW");stringout()
        win(stem+"delete");get(2);kind(2,k);emit("mov %rax,%rcx");number(2,2,"%r8");emit(f"cmp $1,%r8\njl .Lgui_fail\ndec %r8\nmov ${delmsg},%edx\nxor %r9d,%r9d");call("SendMessageW");emit("test %eax,%eax\njs .Lgui_fail");integer()
        msg(stem+"clear",1,k,clearmsg,returns="nil")
    # Browse / ListView/ static DBGrid rows: same native report control.
    msg("browserowcount",1,6,4100)
    msg("browseclear",1,6,4105,returns="nil",require=True)
    msg("browsedeleterow",2,6,4104,2,returns="bool")
    win("browsegetselected");get(1);kind(1,6);emit("mov %rax,%rcx\nmov $4108,%edx\nmov $-1,%r8\nmov $2,%r9d");call("SendMessageW");integer()
    win("browsesetcolprop");get(4);kind(4,6);emit("mov %rax,96(%rsp)")
    number(4,1,"%rdi");emit("lea hrgui_cols(%rip),%r10\nmov -8(%r10,%rdi,8),%r10")
    number(4,2,"%rax");emit("cmp %r10,%rax\njae .Lgui_fail\nmov %rax,104(%rsp)")
    prop(4,3,"nWidth",".Lgui_fail");number(4,4,"%r9");emit("cmp $1,%r9\njl .Lgui_fail\nmov 96(%rsp),%rcx\nmov 104(%rsp),%r8\nmov $4126,%edx");call("SendMessageW");check();ret()
    # TabControl, individual titles, zero-based selection as original.
    pro("hbc_fn_hrgui_tabadd",208);get(2);kind(2,11);emit("mov %rax,96(%rsp)\nmov %rax,%rcx\nmov $4868,%edx\nxor %r8d,%r8d\nxor %r9d,%r9d");call("SendMessageW");emit("cmp $128,%rax\njae .Lgui_fail\nmov %rax,104(%rsp)")
    for i in range(112,160,8):emit(f"movq $0,{i}(%rsp)")
    wtext(2,2);emit("movl $1,112(%rsp)\nmov %rax,128(%rsp)\nmov 96(%rsp),%rcx\nmov $4926,%edx\nmov 104(%rsp),%r8\nlea 112(%rsp),%r9");call("SendMessageW");emit("test %eax,%eax\njs .Lgui_fail");integer()
    msg("tabgetsel",1,11,4875)
    # TreeView node registry: node handles never exposed as arbitrary pointers.
    pro("hbc_fn_hrgui_treeadd",256);get(3);kind(3,8);emit("mov %rax,96(%rsp)\ncmpq $512,hrgui_node_count(%rip)\njae .Lgui_fail")
    number(3,2,"%rax");emit("test %rax,%rax\njz .Lgui_tree_root\ncmp hrgui_node_count(%rip),%rax\nja .Lgui_fail\nlea hrgui_node_owner(%rip),%r10\nmov -8(%r10,%rax,8),%r10")
    number(3,1,"%rdi");emit("cmp %rdi,%r10\njne .Lgui_fail\nlea hrgui_nodes(%rip),%r10\nmov -8(%r10,%rax,8),%rax\ntest %rax,%rax\njz .Lgui_fail\njmp .Lgui_tree_parent\n.Lgui_tree_root:\nmov $-65536,%rax\n.Lgui_tree_parent:\nmov %rax,112(%rsp)\nmovq $-65534,120(%rsp)")
    for i in range(128,232,8):emit(f"movq $0,{i}(%rsp)")
    wtext(3,3);emit("movl $1,128(%rsp)\nmov %rax,152(%rsp)\nmov 96(%rsp),%rcx\nmov $4402,%edx\nxor %r8d,%r8d\nlea 112(%rsp),%r9");call("SendMessageW");check()
    emit("mov hrgui_node_count(%rip),%rdx\nlea hrgui_nodes(%rip),%r10\nmov %rax,(%r10,%rdx,8)")
    number(3,1,"%rax");emit("lea hrgui_node_owner(%rip),%r10\nmov %rax,(%r10,%rdx,8)\ninc %rdx\nmov %rdx,hrgui_node_count(%rip)\nxor %eax,%eax\nleave\nret")
    for n,ms,w in [("treeselect",4363,9),("treeexpand",4354,2)]:
        win(n);get(2);kind(2,8);emit("mov %rax,96(%rsp)")
        number(2,2,"%rax");emit("cmp $1,%rax\njl .Lgui_fail\ncmp hrgui_node_count(%rip),%rax\nja .Lgui_fail\nlea hrgui_node_owner(%rip),%r10\nmov -8(%r10,%rax,8),%r10")
        number(2,1,"%rdi");emit(f"cmp %rdi,%r10\njne .Lgui_fail\nlea hrgui_nodes(%rip),%r10\nmov -8(%r10,%rax,8),%r9\ntest %r9,%r9\njz .Lgui_fail\nmov 96(%rsp),%rcx\nmov ${ms},%edx\nmov ${w},%r8d");call("SendMessageW");boolean()
    win("treegetselected");get(1);kind(1,8);emit("mov %rax,%rcx\nmov $4362,%edx\nmov $9,%r8d\nxor %r9d,%r9d");call("SendMessageW")
    number(1,1,"%rdi");emit("test %rax,%rax\njz .Lgui_tree_sel_none\nlea hrgui_nodes(%rip),%r10\nlea hrgui_node_owner(%rip),%r11\nxor %edx,%edx\n.Lgui_tree_sel_scan:\ncmp hrgui_node_count(%rip),%rdx\njae .Lgui_tree_sel_none\ncmp %rdi,(%r11,%rdx,8)\njne .Lgui_tree_sel_next\ncmp %rax,(%r10,%rdx,8)\nje .Lgui_tree_sel_found\n.Lgui_tree_sel_next:\ninc %rdx\njmp .Lgui_tree_sel_scan\n.Lgui_tree_sel_found:\ninc %rdx\nxor %eax,%eax\nleave\nret\n.Lgui_tree_sel_none:");ret(0)
    win("treeclear");get(1);kind(1,8);emit("mov %rax,%rcx\nmov $4353,%edx\nxor %r8d,%r8d\nmov $-65536,%r9");call("SendMessageW");check();number(1,1,"%rdi")
    emit("lea hrgui_nodes(%rip),%r10\nlea hrgui_node_owner(%rip),%r11\nxor %edx,%edx\n.Lgui_tree_clear_loop:\ncmp hrgui_node_count(%rip),%rdx\njae .Lgui_tree_clear_done\ncmp %rdi,(%r11,%rdx,8)\njne .Lgui_tree_clear_next\nmovq $0,(%r10,%rdx,8)\n.Lgui_tree_clear_next:\ninc %rdx\njmp .Lgui_tree_clear_loop\n.Lgui_tree_clear_done:");ret()
    # DateTimePicker / MonthCalendar: date values explicit numbers; result YYYYMMDD.
    for n,argc in [("dateset",4),("dateget",1)]:
        win(n);get(argc);emit("mov %rax,96(%rsp)");number(argc,1,"%rdi")
        emit(f"lea hrgui_kinds(%rip),%r10\nmov -8(%r10,%rdi,8),%rax\ncmp $9,%rax\nje .Lgui_{n}_kind\ncmp $10,%rax\njne .Lgui_fail\n.Lgui_{n}_kind:\nmov %rax,104(%rsp)\nmovq $0,112(%rsp)\nmovq $0,120(%rsp)")
        if argc==4:
            for ix,mn,mx,offset in [(2,1601,9999,112),(3,1,12,114),(4,1,31,118)]:
                number(argc,ix,"%rax");emit(f"cmp ${mn},%rax\njl .Lgui_fail\ncmp ${mx},%rax\nja .Lgui_fail\nmov %ax,{offset}(%rsp)")
            emit("mov 96(%rsp),%rcx\nmov $4098,%edx\nxor %r8d,%r8d\nlea 112(%rsp),%r9");call("SendMessageW");boolean()
        else:
            emit("mov 96(%rsp),%rcx\nmov $4097,%edx\nxor %r8d,%r8d\nlea 112(%rsp),%r9");call("SendMessageW")
            emit("cmpq $9,104(%rsp)\njne .Lgui_calendar_date\ntest %eax,%eax\njnz .Lgui_fail\njmp .Lgui_date_pack\n.Lgui_calendar_date:\ntest %eax,%eax\njz .Lgui_fail\n.Lgui_date_pack:\nmovzwl 112(%rsp),%eax\nimul $10000,%eax\nmovzwl 114(%rsp),%edx\nimul $100,%edx\nadd %edx,%eax\nmovzwl 118(%rsp),%edx\nadd %edx,%eax");integer()
    # Other native common controls.
    msg("progressget",1,7,1032)
    win("trackset");get(2);kind(2,14);emit("mov %rax,%rcx\nmov $1029,%edx\nmov $1,%r8d");number(2,2,"%r9");emit("cmp $100,%r9\nja .Lgui_fail");call("SendMessageW");ret()
    msg("trackget",1,14,1024)
    win("move");get(5);number(5,1,"%rdi");emit("lea hrgui_kinds(%rip),%r10\ncmpq $13,-8(%r10,%rdi,8)\nje .Lgui_fail\ncmpq $17,-8(%r10,%rdi,8)\nje .Lgui_fail");emit("mov %rax,%rcx\nxor %edx,%edx");number(5,2,"%r8");number(5,3,"%r9");number(5,4,"%rax");emit("mov %rax,32(%rsp)");number(5,5,"%rax");emit("mov %rax,40(%rsp)\nmovq $20,48(%rsp)");call("SetWindowPos");boolean()
    win("formsetpos");get(3);kind(3,0);emit("mov %rax,%rcx\nxor %edx,%edx");number(3,2,"%r8");number(3,3,"%r9");emit("movq $0,32(%rsp)\nmovq $0,40(%rsp)\nmovq $21,48(%rsp)");call("SetWindowPos");boolean()
    win("focus");get(1);emit("mov %rax,%rcx");call("SetFocus");ret()
    # Timer registry entries borrow their form HWND but never destroy it.
    win("timernew");get(2);kind(2,0);emit("mov %rax,96(%rsp)\ncmpq $512,hrgui_count(%rip)\njae .Lgui_fail")
    number(2,2,"%rax");emit("cmp $10,%rax\njl .Lgui_fail\ncmp $2147483647,%rax\nja .Lgui_fail\nmov %rax,112(%rsp)\nmov hrgui_count(%rip),%rdx\ninc %rdx\nmov %rax,%r8\nmov 96(%rsp),%rcx\nxor %r9d,%r9d");call("SetTimer");check()
    number(2,1,"%rax");emit("mov %rax,96(%rsp)\nmovq $13,104(%rsp)\nmov 112(%rsp),%rax\nmov hrgui_count(%rip),%rdx\nlea hrgui_interval(%rip),%r10\nmov %rax,(%r10,%rdx,8)\nlea hrgui_timer_on(%rip),%r10\nmovq $1,(%r10,%rdx,8)")
    # recover borrowed HWND via parent ID
    emit("mov 96(%rsp),%rdi\ncall hrgui_lookup\njmp hrgui_save")
    # Main menu attached to HWND; popup handles resolved via a separate registry.
    win("menubarcreate");get(1);kind(1,0);emit("mov %rax,96(%rsp)\nmov %rax,%rcx");call("GetMenu");emit("test %rax,%rax\njnz .Lgui_menu_exists");call("CreateMenu");check()
    emit("mov %rax,104(%rsp)\nmov 96(%rsp),%rcx\nmov %rax,%rdx");call("SetMenu");emit("test %eax,%eax\njnz .Lgui_menu_attached\nmov 104(%rsp),%rcx");call("DestroyMenu");emit("jmp .Lgui_fail\n.Lgui_menu_attached:\nmov 96(%rsp),%rcx");call("DrawMenuBar");emit(".Lgui_menu_exists:");ret()
    win("menupopupadd");get(2);kind(2,0);emit("mov %rax,96(%rsp)\nmov %rax,%rcx");call("GetMenu");check();emit("mov %rax,104(%rsp)\ncmpq $512,hrgui_menu_count(%rip)\njae .Lgui_fail")
    wtext(2,2);emit("mov %rax,112(%rsp)");call("CreatePopupMenu");check()
    emit("mov %rax,120(%rsp)\nmov 104(%rsp),%rcx\nmov $16,%edx\nmov %rax,%r8\nmov 112(%rsp),%r9");call("AppendMenuW");emit("test %eax,%eax\njnz .Lgui_popup_added\nmov 120(%rsp),%rcx");call("DestroyMenu");emit("jmp .Lgui_fail\n.Lgui_popup_added:\nmov 96(%rsp),%rcx");call("DrawMenuBar")
    emit("mov hrgui_menu_count(%rip),%rdx\nlea hrgui_menus(%rip),%r10\nmov 120(%rsp),%rax\nmov %rax,(%r10,%rdx,8)")
    number(2,1,"%rax");emit("lea hrgui_menu_owner(%rip),%r10\nmov %rax,(%r10,%rdx,8)\ninc %rdx\nmov %rdx,hrgui_menu_count(%rip)\nxor %eax,%eax\nleave\nret")
    def menulook(argc):
        get(argc);kind(argc,0);emit("mov %rax,96(%rsp)");number(argc,2,"%rax");emit("cmp $1,%rax\njl .Lgui_fail\ncmp hrgui_menu_count(%rip),%rax\nja .Lgui_fail\nlea hrgui_menu_owner(%rip),%r10\nmov -8(%r10,%rax,8),%r10")
        number(argc,1,"%rdi");emit("cmp %rdi,%r10\njne .Lgui_fail\nlea hrgui_menus(%rip),%r10\nmov -8(%r10,%rax,8),%rax");check();emit("mov %rax,104(%rsp)")
    win("menuitemaddex");menulook(4);emit("cmpq $512,hrgui_count(%rip)\njae .Lgui_fail");number(4,4,"%rax",7);emit("test $1,%rax\njnz .Lgui_fail\ntest %rax,%rax\njz .Lgui_fail\nmov %rax,112(%rsp)")
    wtext(4,3);emit("mov %rax,%r9\nmov 104(%rsp),%rcx\nxor %edx,%edx\nmov hrgui_count(%rip),%r8\nadd $16385,%r8");call("AppendMenuW");check()
    emit("mov hrgui_count(%rip),%rdx\nlea hrgui_blocks(%rip),%r10\nmov 112(%rsp),%rax\nmov %rax,(%r10,%rdx,8)\nlea hrgui_kinds(%rip),%r10\nmovq $17,(%r10,%rdx,8)\nlea hrgui_handles(%rip),%r10\nmov 96(%rsp),%rax\nmov %rax,(%r10,%rdx,8)")
    number(4,1,"%rax");emit("lea hrgui_parents(%rip),%r10\nmov %rax,(%r10,%rdx,8)\ninc %rdx\nmov %rdx,hrgui_count(%rip)\nadd $16384,%rdx\nxor %eax,%eax\nleave\nret")
    win("menusepadd");menulook(2);emit("mov 104(%rsp),%rcx\nmov $2048,%edx\nxor %r8d,%r8d\nxor %r9d,%r9d");call("AppendMenuW");check();ret()
    # Form-owned status bar, one panel by default. Optional two-panel layout.
    win("statusbarcreate");get(1);kind(1,0);emit("mov %rax,64(%rsp)");number(1,1,"%rdi");emit("mov %rdi,96(%rsp)\nlea hrgui_status(%rip),%r10\ncmpq $0,-8(%r10,%rdi,8)\njne .Lgui_status_exists")
    emit("call hrgui_common_init");check()
    emit("xor %ecx,%ecx\nlea hrgui_class_msctls_statusbar32(%rip),%rdx\nlea hrgui_class_empty(%rip),%r8\nmov $0x50000100,%r9d\nmovq $0,32(%rsp)\nmovq $0,40(%rsp)\nmovq $1,48(%rsp)\nmovq $1,56(%rsp)\nmovq $0,72(%rsp)\nmov hrgui_module(%rip),%rax\nmov %rax,80(%rsp)\nmovq $0,88(%rsp)")
    # common init may clobber caller shadow only; args 64/96 preserved.
    call("CreateWindowExW");check();emit("mov 96(%rsp),%rdi\nlea hrgui_status(%rip),%r10\nmov %rax,-8(%r10,%rdi,8)\n.Lgui_status_exists:");ret()
    def status(argc):
        get(argc);kind(argc,0);number(argc,1,"%rdi");emit("lea hrgui_status(%rip),%r10\nmov -8(%r10,%rdi,8),%rax");check();emit("mov %rax,96(%rsp)")
    win("statusbarsettext");status(3);wtext(3,3);emit("mov %rax,%r9\nmov 96(%rsp),%rcx\nmov $1035,%edx");number(3,2,"%r8");emit("cmp $1,%r8\nja .Lgui_fail");call("SendMessageW");check();ret()
    win("statusparts");status(2);number(2,2,"%rax");emit("cmp $1,%rax\njl .Lgui_fail\nmov %eax,104(%rsp)\nmovl $-1,108(%rsp)\nmov 96(%rsp),%rcx\nmov $1028,%edx\nmov $2,%r8d\nlea 104(%rsp),%r9");call("SendMessageW");check();ret()
    # Native toolbar with text buttons, stable zero-based toolbar indices.
    # WM_COMMAND uses the same registered IDs as menus; no raw callback pointer.
    win("toolbarnew");get(1);kind(1,0);emit("mov %rax,64(%rsp)\ncmpq $512,hrgui_count(%rip)\njae .Lgui_fail");number(1,1,"%rax");emit("mov %rax,96(%rsp)\ncall hrgui_common_init");check()
    emit("xor %ecx,%ecx\nlea hrgui_class_ToolbarWindow32(%rip),%rdx\nlea hrgui_class_empty(%rip),%r8\nmov $0x50000900,%r9d\nmovq $0,32(%rsp)\nmovq $0,40(%rsp)\nmovq $1,48(%rsp)\nmovq $1,56(%rsp)\nmov hrgui_count(%rip),%rax\ninc %rax\nmov %rax,72(%rsp)\nmov hrgui_module(%rip),%rax\nmov %rax,80(%rsp)\nmovq $0,88(%rsp)")
    call("CreateWindowExW");check();emit("mov %rax,112(%rsp)\nmov %rax,%rcx\nmov $1054,%edx\nmov $32,%r8d\nxor %r9d,%r9d");call("SendMessageW")
    emit("mov 112(%rsp),%rax\nmovq $18,104(%rsp)\njmp hrgui_save")
    pro("hbc_fn_hrgui_toolbtnadd",208);get(3);kind(3,18);emit("mov %rax,96(%rsp)\ncmpq $512,hrgui_count(%rip)\njae .Lgui_fail\nmov %rax,%rcx\nmov $1048,%edx\nxor %r8d,%r8d\nxor %r9d,%r9d");call("SendMessageW");emit("test %eax,%eax\njs .Lgui_fail\nmov %rax,104(%rsp)")
    # 3rd parameter tooltip is accepted but tooltip implementation is pending.
    wtext(3,2);emit("mov %rax,%r9\nmov 96(%rsp),%rcx\nmov $1101,%edx\nxor %r8d,%r8d");call("SendMessageW");emit("test %eax,%eax\njs .Lgui_fail\nmov %rax,144(%rsp)")
    emit("movq $0,112(%rsp)\nmovq $0,120(%rsp)\nmovq $0,128(%rsp)\nmovq $0,136(%rsp)\nmovl $-2,112(%rsp)\nmov hrgui_count(%rip),%rax\nadd $16385,%rax\nmov %eax,116(%rsp)\nmovb $4,120(%rsp)\nmovb $80,121(%rsp)\nmov 144(%rsp),%rax\nmov %rax,136(%rsp)\nmov 96(%rsp),%rcx\nmov $1092,%edx\nmov $1,%r8d\nlea 112(%rsp),%r9");call("SendMessageW");check()
    # Store command on parent form: WndProc checks its owner.
    number(3,1,"%rdi");emit("lea hrgui_parents(%rip),%r10\nmov -8(%r10,%rdi,8),%rdi\nmov %rdi,152(%rsp)\ncall hrgui_lookup");check()
    emit("mov hrgui_count(%rip),%rdx\nlea hrgui_handles(%rip),%r10\nmov %rax,(%r10,%rdx,8)\nlea hrgui_parents(%rip),%r10\nmov 152(%rsp),%rax\nmov %rax,(%r10,%rdx,8)\nlea hrgui_kinds(%rip),%r10\nmovq $17,(%r10,%rdx,8)\nincq hrgui_count(%rip)\nmov 96(%rsp),%rcx\nmov $1057,%edx\nxor %r8d,%r8d\nxor %r9d,%r9d");call("SendMessageW");emit("mov 104(%rsp),%rdx\nxor %eax,%eax\nleave\nret")
    win("toolbtnaddsep");get(1);kind(1,18);emit("mov %rax,96(%rsp)\nmovq $0,104(%rsp)\nmovq $0,112(%rsp)\nmovq $0,120(%rsp)\nmovq $0,128(%rsp)\nmovl $8,104(%rsp)\nmovb $1,113(%rsp)\nmov %rax,%rcx\nmov $1092,%edx\nmov $1,%r8d\nlea 104(%rsp),%r9");call("SendMessageW");check();emit("mov 96(%rsp),%rcx\nmov $1057,%edx\nxor %r8d,%r8d\nxor %r9d,%r9d");call("SendMessageW");ret()
    win("toolbtnonclick");get(3);kind(3,18);emit("mov %rax,%rcx\nmov $1047,%edx");number(3,2,"%r8");emit("lea 104(%rsp),%r9");call("SendMessageW");check()
    emit("mov 108(%rsp),%eax\nsub $16384,%eax\njle .Lgui_fail\ncmp hrgui_count(%rip),%rax\nja .Lgui_fail\nlea hrgui_kinds(%rip),%r10\ncmpq $17,-8(%r10,%rax,8)\njne .Lgui_fail\nmov %rax,96(%rsp)")
    number(3,3,"%rax",7);emit("test $1,%rax\njnz .Lgui_fail\ntest %rax,%rax\njz .Lgui_fail\nmov 96(%rsp),%rdx\nlea hrgui_blocks(%rip),%r10\nmov %rax,-8(%r10,%rdx,8)");ret()
    # Bitmap files: native static image, no external codec. Release old bitmap
    # when replaced and release destroyed forms' bitmap handles after the loop.
    pro("hrgui_gdi_init",64)
    emit("cmpq $0,hrgui_delete_object(%rip)\njne .Lgui_gdi_ok\nlea hrgui_gdi(%rip),%rcx\ncall LoadLibraryA");check(".Lgui_gdi_bad")
    emit("mov %rax,%rcx\nlea hrgui_delete_name(%rip),%rdx\ncall GetProcAddress");check(".Lgui_gdi_bad")
    emit("mov %rax,hrgui_delete_object(%rip)\n.Lgui_gdi_ok:\nmov $1,%eax\nleave\nret\n.Lgui_gdi_bad:\nxor %eax,%eax\nleave\nret")
    win("imageload");get(2);kind(2,12);emit("mov %rax,96(%rsp)\ncall hrgui_gdi_init");check()
    wtext(2,2);emit("xor %ecx,%ecx\nmov %rax,%rdx\nxor %r8d,%r8d\nxor %r9d,%r9d\nmovq $0,32(%rsp)\nmovq $8208,40(%rsp)");call("LoadImageW");check()
    emit("mov %rax,104(%rsp)\nmov %rax,%r9\nmov 96(%rsp),%rcx\nmov $370,%edx\nxor %r8d,%r8d");call("SendMessageW")
    number(2,1,"%rdi");emit("lea hrgui_bitmaps(%rip),%r10\nmov -8(%r10,%rdi,8),%rcx\nmov 104(%rsp),%rax\nmov %rax,-8(%r10,%rdi,8)\ntest %rcx,%rcx\njz .Lgui_img_load_done\ncall *hrgui_delete_object(%rip)\n.Lgui_img_load_done:");ret(3,"1")
    win("imageclear");get(1);kind(1,12);emit("mov %rax,%rcx\nmov $370,%edx\nxor %r8d,%r8d\nxor %r9d,%r9d");call("SendMessageW")
    number(1,1,"%rdi");emit("lea hrgui_bitmaps(%rip),%r10\nmov -8(%r10,%rdi,8),%rcx\nmovq $0,-8(%r10,%rdi,8)\ntest %rcx,%rcx\njz .Lgui_img_clear_done\ncall *hrgui_delete_object(%rip)\n.Lgui_img_clear_done:");ret()
    pro("hrgui_cleanup_bitmaps",64)
    emit("cmpq $0,hrgui_delete_object(%rip)\nje .Lgui_bmp_clean_done\nmovq $0,32(%rsp)\n.Lgui_bmp_clean_loop:\nmov 32(%rsp),%rax\ncmp hrgui_count(%rip),%rax\njae .Lgui_bmp_clean_done\nlea hrgui_handles(%rip),%r10\ncmpq $0,(%r10,%rax,8)\njne .Lgui_bmp_clean_next\nlea hrgui_bitmaps(%rip),%r10\nmov (%r10,%rax,8),%rcx\ntest %rcx,%rcx\njz .Lgui_bmp_clean_next\nmovq $0,(%r10,%rax,8)\ncall *hrgui_delete_object(%rip)\n.Lgui_bmp_clean_next:\nincq 32(%rsp)\njmp .Lgui_bmp_clean_loop\n.Lgui_bmp_clean_done:\ncall hrgui_cleanup_popups\ncall hrgui_cleanup_fonts\nleave\nret")
    # Spin / UpDown range and value (32-bit messages, no buddy linkage yet).
    msg("updownrange",3,15,1135,2,3,returns="nil")
    msg("updownset",2,15,1137,arg3=2,returns="nil")
    msg("updownget",1,15,1138)
    # Common file and color dialogs are real native modal dialogs. Resolve
    # on demand so programs that don't invoke them need no comdlg32.
    pro("hrgui_dialog_init",64)
    emit("mov hrgui_dialog_module(%rip),%rax\ntest %rax,%rax\njnz .Lgui_dialog_init_done\nlea hrgui_dialog_dll(%rip),%rcx\ncall LoadLibraryA\nmov %rax,hrgui_dialog_module(%rip)\n.Lgui_dialog_init_done:\nleave\nret")
    for stem,flags in [("openfile",0x81808),("savefile",0x8080a)]:
        pro("hbc_fn_hrgui_"+stem,240);emit("call hrgui_dialog_init");check()
        wtext(1,1);emit("mov %rax,56(%rsp)")
        for i in range(64,216,8):emit(f"movq $0,{i}(%rsp)")
        emit("movl $152,64(%rsp)\nmov hrgui_running(%rip),%rax\nmov %rax,72(%rsp)\nlea hrgui_utf_out(%rip),%rax\nmovw $0,(%rax)\nmov %rax,112(%rsp)\nmovl $4096,120(%rsp)\nmov 56(%rsp),%rax\nmov %rax,152(%rsp)")
        emit(f"movl ${flags},160(%rsp)\nmov hrgui_dialog_module(%rip),%rcx\nlea hrgui_{'open' if stem=='openfile' else 'save'}_name(%rip),%rdx\ncall GetProcAddress");check()
        emit(f"lea 64(%rsp),%rcx\ncall *%rax\ntest %eax,%eax\njnz .Lgui_{stem}_read\nmov hrgui_dialog_module(%rip),%rcx\nlea hrgui_dialog_error(%rip),%rdx\ncall GetProcAddress");check()
        emit(f"call *%rax\ntest %eax,%eax\njnz .Lgui_fail\nxor %eax,%eax\njmp hrgui_stringout\n.Lgui_{stem}_read:\nlea hrgui_utf_out(%rip),%r10\nxor %eax,%eax\n.Lgui_{stem}_scan:\ncmp $4095,%eax\nja .Lgui_fail\ncmpw $0,(%r10,%rax,2)\nje hrgui_stringout\ninc %eax\njmp .Lgui_{stem}_scan")
    win("choosecolor");emit("call hrgui_dialog_init");check()
    for i in range(64,136,8):emit(f"movq $0,{i}(%rsp)")
    emit("movl $72,64(%rsp)\nmov hrgui_running(%rip),%rax\nmov %rax,72(%rsp)")
    number(1,1,"%rax");emit("cmp $16777215,%rax\nja .Lgui_fail\nmov %eax,88(%rsp)\nlea hrgui_custom_colors(%rip),%rax\nmov %rax,96(%rsp)\nmovl $3,104(%rsp)\nmov hrgui_dialog_module(%rip),%rcx\nlea hrgui_color_name(%rip),%rdx\ncall GetProcAddress");check()
    emit("lea 64(%rsp),%rcx\ncall *%rax\ntest %eax,%eax\njz .Lgui_color_cancel\nmov 88(%rsp),%edx\nxor %eax,%eax\nleave\nret\n.Lgui_color_cancel:");ret()
