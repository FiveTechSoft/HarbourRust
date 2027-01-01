"""V6 Win64 WebView2 host: asynchronous COM, optional external Microsoft loader."""
from pathlib import Path
from uuid import UUID

def emit_v6(g):
    emit,win,pro,call,get,kind,number,ret,check,wtext=(g[k] for k in ("emit","win","pro","call","get","kind","number","ret","check","wtext"))
    # 16 monotonically allocated records, 16 KiB per record.  Never reuse
    # callback memory (late async completion after destruction is possible).
    # hwnd 0, status 8, controller 16, web 24, env callback 32, controller
    # callback 64, pending mode 96, HRESULT 104, id 112, text 128..8327.
    emit(".bss\n.align 8\nhrgui_web_count: .zero 8\nhrgui_web_records: .zero 262144\nhrgui_web_ids: .zero 4096\nhrgui_web_error: .zero 8\nhrgui_web_loader: .zero 8\nhrgui_web_create: .zero 8\nhrgui_web_getrect: .zero 8\nhrgui_web_memfree: .zero 8\nhrgui_web_coinitialized: .zero 8")
    for n in ("env","ctrl","script"):
        emit(f".align 8\nhrgui_web_vtbl_{n}: .zero 32")
    emit('.section .rdata,"r"')
    for label,string in [("ole","ole32.dll"),("loadex","LoadLibraryExW"),("create_name","CreateCoreWebView2EnvironmentWithOptions"),("coinit","CoInitializeEx"),("memfree_name","CoTaskMemFree"),("getrect_name","GetClientRect")]:
        emit(f'hrgui_web_{label}: .asciz "{string}"')
    def wide(label,s):
        units=list(s.encode("utf-16-le"))+[0,0]
        emit(".align 2\n"+label+":")
        for i in range(0,len(units),56):emit(".byte "+",".join(map(str,units[i:i+56])))
    wide("hrgui_web_loadername","WebView2Loader.dll")
    wide("hrgui_web_welcome","<html><body style='font-family:Segoe UI;padding:25px'><h2>HarbourRust WebView2</h2><p>Motor web listo.</p></body></html>")
    for name in ("map","globe","scene"):
        wide("hrgui_web_demo_"+name,Path(__file__).with_name("web_"+name+".html").read_text(encoding="utf-8"))
    emit(".align 8")
    for n,uid in [("unknown","00000000-0000-0000-c000-000000000046"),("env","4e8a3389-c9d8-4bd2-b6b5-124fee6cc14d"),("ctrl","6c4819f3-c9b7-4260-8127-c9f5bde7f68c"),("script","49511172-cc67-4bca-9923-137112f4c4cc")]:
        emit(f"hrgui_web_iid_{n}: .byte "+",".join(str(b) for b in UUID(uid).bytes_le))
    emit(".text")
    # Use restricted Windows DLL search: application directory and System32.
    # Microsoft loader is supplied by the developer/user, not bundled.
    pro("hrgui_web_init",96)
    emit("""cmpq $1,hrgui_web_coinitialized(%rip)
je .Lweb_init_ok
lea hrgui_kernel32(%rip),%rcx
call LoadLibraryA
test %rax,%rax
jz .Lweb_init_loader
mov %rax,%rcx
lea hrgui_web_loadex(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lweb_init_loader
lea hrgui_web_loadername(%rip),%rcx
xor %edx,%edx
mov $2560,%r8d
call *%rax
test %rax,%rax
jz .Lweb_init_loader
mov %rax,hrgui_web_loader(%rip)
mov %rax,%rcx
lea hrgui_web_create_name(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lweb_init_export
mov %rax,hrgui_web_create(%rip)
lea hrgui_user32(%rip),%rcx
call LoadLibraryA
test %rax,%rax
jz .Lweb_init_export
mov %rax,%rcx
lea hrgui_web_getrect_name(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lweb_init_export
mov %rax,hrgui_web_getrect(%rip)
lea hrgui_web_ole(%rip),%rcx
call LoadLibraryA
test %rax,%rax
jz .Lweb_init_export
mov %rax,32(%rsp)
mov %rax,%rcx
lea hrgui_web_memfree_name(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lweb_init_export
mov %rax,hrgui_web_memfree(%rip)
mov 32(%rsp),%rcx
lea hrgui_web_coinit(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lweb_init_export
xor %ecx,%ecx
mov $2,%edx
call *%rax
test %eax,%eax
js .Lweb_init_failed
movq $1,hrgui_web_coinitialized(%rip)""")
    for n in ("env","ctrl","script"):
        emit(f"lea hrgui_web_vtbl_{n}(%rip),%r10")
        for offset,fn in enumerate(("qi","addref","release",n+"_done")):
            emit(f"lea hrgui_web_{fn}(%rip),%rax\nmov %rax,{8*offset}(%r10)")
    emit(""".Lweb_init_ok:
movq $0,hrgui_web_error(%rip)
mov $1,%eax
leave
ret
.Lweb_init_loader:
mov $0x8007007e,%eax
jmp .Lweb_init_failed
.Lweb_init_export:
mov $0x8007007f,%eax
.Lweb_init_failed:
movslq %eax,%rax
mov %rax,hrgui_web_error(%rip)
xor %eax,%eax
leave
ret""")
    # IUnknown callback layout: vtable, refcount, record pointer, IID pointer.
    # Persistent storage; reference ownership still follows COM contract.
    emit("""hrgui_web_qi:
test %r8,%r8
jz .Lweb_qi_null
movq $0,(%r8)
test %rdx,%rdx
jz .Lweb_qi_no
mov (%rdx),%rax
mov 8(%rdx),%r9
lea hrgui_web_iid_unknown(%rip),%r10
cmp (%r10),%rax
jne .Lweb_qi_specific
cmp 8(%r10),%r9
je .Lweb_qi_yes
.Lweb_qi_specific:
mov 24(%rcx),%r10
cmp (%r10),%rax
jne .Lweb_qi_no
cmp 8(%r10),%r9
jne .Lweb_qi_no
.Lweb_qi_yes:
mov %rcx,(%r8)
incq 8(%rcx)
xor %eax,%eax
ret
.Lweb_qi_no:
mov $0x80004002,%eax
ret
.Lweb_qi_null:
mov $0x80004003,%eax
ret
hrgui_web_addref:
incq 8(%rcx)
mov 8(%rcx),%eax
ret
hrgui_web_release:
cmpq $0,8(%rcx)
je .Lweb_rel_done
decq 8(%rcx)
.Lweb_rel_done:
mov 8(%rcx),%eax
ret
hrgui_web_record:
cmp $1,%rdi
jl .Lweb_record_no
cmp $512,%rdi
ja .Lweb_record_no
lea hrgui_web_ids(%rip),%r10
mov -8(%r10,%rdi,8),%rax
test %rax,%rax
jz .Lweb_record_no
cmpq $0,(%rax)
je .Lweb_record_no
ret
.Lweb_record_no:
xor %eax,%eax
ret""")
    # Record lookup by HWND for WndProc. No WebView installed means count=0.
    emit("""hrgui_web_by_hwnd:
lea hrgui_web_records(%rip),%rax
xor %edx,%edx
.Lweb_by_scan:
cmp hrgui_web_count(%rip),%rdx
jae .Lweb_by_none
cmp (%rax),%rcx
je .Lweb_by_found
add $16384,%rax
inc %rdx
jmp .Lweb_by_scan
.Lweb_by_none:
xor %eax,%eax
.Lweb_by_found:
ret""")
    # Release references after marking status invalid, before closing to
    # withstand synchronous destruction/COM reentrancy.
    pro("hrgui_web_release_record",64)
    emit("""mov %rcx,32(%rsp)
mov 16(%rcx),%rax
mov %rax,40(%rsp)
mov 24(%rcx),%rax
mov %rax,48(%rsp)
movq $0,16(%rcx)
movq $0,24(%rcx)
mov 40(%rsp),%rcx
test %rcx,%rcx
jz .Lweb_release_core
mov (%rcx),%rax
call *192(%rax)
.Lweb_release_core:
mov 48(%rsp),%rcx
test %rcx,%rcx
jz .Lweb_release_controller
mov (%rcx),%rax
call *16(%rax)
.Lweb_release_controller:
mov 40(%rsp),%rcx
test %rcx,%rcx
jz .Lweb_release_done
mov (%rcx),%rax
call *16(%rax)
.Lweb_release_done:
leave
ret""")
    pro("hrgui_web_on_destroy",64)
    emit("""call hrgui_web_by_hwnd
test %rax,%rax
jz .Lweb_destroy_done
movq $0,(%rax)
movq $0,8(%rax)
movq $0,96(%rax)
mov %rax,%rcx
call hrgui_web_release_record
.Lweb_destroy_done:
leave
ret""")
    # Resize the child browser from the current real client rectangle.
    # put_Bounds takes a RECT by value, passed by reference in MS x64 ABI.
    pro("hrgui_web_resize_record",80)
    emit("""mov %rcx,32(%rsp)
mov (%rcx),%rcx
test %rcx,%rcx
jz .Lweb_resize_bad
lea 48(%rsp),%rdx
call *hrgui_web_getrect(%rip)
test %eax,%eax
jz .Lweb_resize_bad
mov 32(%rsp),%rax
mov 16(%rax),%rcx
test %rcx,%rcx
jz .Lweb_resize_bad
mov (%rcx),%rax
lea 48(%rsp),%rdx
call *48(%rax)
leave
ret
.Lweb_resize_bad:
mov $0x80004005,%eax
leave
ret""")
    pro("hrgui_web_on_size",64)
    emit("""call hrgui_web_by_hwnd
test %rax,%rax
jz .Lweb_size_done
cmpq $2,8(%rax)
jne .Lweb_size_done
mov %rax,%rcx
call hrgui_web_resize_record
.Lweb_size_done:
leave
ret""")
    # Environment callback (borrowed environment, used only during Invoke).
    pro("hrgui_web_env_done",64)
    emit("""mov 16(%rcx),%rax
mov %rax,32(%rsp)
cmpq $1,8(%rax)
jne .Lweb_env_done
test %edx,%edx
js .Lweb_env_hr
test %r8,%r8
jz .Lweb_env_bad
mov %r8,%rcx
mov (%rax),%rdx
lea 64(%rax),%r8
mov (%rcx),%rax
call *24(%rax)
test %eax,%eax
js .Lweb_env_failed
jmp .Lweb_env_done
.Lweb_env_hr:
mov %edx,%eax
jmp .Lweb_env_failed
.Lweb_env_bad:
mov $0x80004005,%eax
.Lweb_env_failed:
mov 32(%rsp),%rcx
cmpq $1,8(%rcx)
jne .Lweb_env_done
movslq %eax,%rax
mov %rax,104(%rcx)
mov %rax,hrgui_web_error(%rip)
movq $-1,8(%rcx)
.Lweb_env_done:
xor %eax,%eax
leave
ret""")
    # Controller callback takes ownership through AddRef, obtains WebView,
    # sizes it and runs exactly one queued navigation (last request wins).
    pro("hrgui_web_ctrl_done",80)
    emit("""mov 16(%rcx),%rax
mov %rax,32(%rsp)
mov %r8,40(%rsp)
cmpq $1,8(%rax)
jne .Lweb_ctrl_stale
test %edx,%edx
js .Lweb_ctrl_hr
test %r8,%r8
jz .Lweb_ctrl_bad
mov %r8,%rcx
mov (%rcx),%rax
call *8(%rax)
mov 32(%rsp),%rax
mov 40(%rsp),%rcx
mov %rcx,16(%rax)
lea 24(%rax),%rdx
mov (%rcx),%rax
call *200(%rax)
test %eax,%eax
js .Lweb_ctrl_failed
mov 32(%rsp),%rcx
cmpq $0,24(%rcx)
je .Lweb_ctrl_bad
call hrgui_web_resize_record
test %eax,%eax
js .Lweb_ctrl_failed
mov 32(%rsp),%rax
mov 16(%rax),%rcx
mov $1,%edx
mov (%rcx),%rax
call *32(%rax)
test %eax,%eax
js .Lweb_ctrl_failed
mov 32(%rsp),%rcx
movq $2,8(%rcx)
movq $0,104(%rcx)
mov 96(%rcx),%rax
movq $0,96(%rcx)
test %rax,%rax
jz .Lweb_ctrl_welcome
lea 128(%rcx),%rdx
cmp $1,%rax
je .Lweb_ctrl_url
cmp $2,%rax
je .Lweb_ctrl_html
cmp $3,%rax
je .Lweb_ctrl_map
cmp $4,%rax
je .Lweb_ctrl_globe
lea hrgui_web_demo_scene(%rip),%rdx
jmp .Lweb_ctrl_html
.Lweb_ctrl_map:
lea hrgui_web_demo_map(%rip),%rdx
jmp .Lweb_ctrl_html
.Lweb_ctrl_globe:
lea hrgui_web_demo_globe(%rip),%rdx
jmp .Lweb_ctrl_html
.Lweb_ctrl_welcome:
lea hrgui_web_welcome(%rip),%rdx
.Lweb_ctrl_html:
mov 24(%rcx),%rcx
mov (%rcx),%rax
call *48(%rax)
jmp .Lweb_ctrl_navigate_result
.Lweb_ctrl_url:
mov 24(%rcx),%rcx
mov (%rcx),%rax
call *40(%rax)
.Lweb_ctrl_navigate_result:
test %eax,%eax
jns .Lweb_ctrl_exit
mov 32(%rsp),%rcx
movslq %eax,%rax
mov %rax,104(%rcx)
mov %rax,hrgui_web_error(%rip)
jmp .Lweb_ctrl_exit
.Lweb_ctrl_hr:
mov %edx,%eax
jmp .Lweb_ctrl_failed
.Lweb_ctrl_bad:
mov $0x80004005,%eax
.Lweb_ctrl_failed:
mov 32(%rsp),%rcx
movslq %eax,%rax
mov %rax,104(%rcx)
mov %rax,hrgui_web_error(%rip)
movq $-1,8(%rcx)
call hrgui_web_release_record
jmp .Lweb_ctrl_exit
.Lweb_ctrl_stale:
mov 40(%rsp),%rcx
test %rcx,%rcx
jz .Lweb_ctrl_exit
mov (%rcx),%rax
call *192(%rax)
.Lweb_ctrl_exit:
xor %eax,%eax
leave
ret""")
    # Create a real HWND via the existing panel constructor. On missing
    # loader return NIL before allocating any HWND.
    pro("hbc_fn_hrgui_webviewnew",224)
    emit("cmpq $16,hrgui_web_count(%rip)\njae .Lgui_fail\ncall hrgui_web_init");check()
    for i in range(1,6):
        off=32+16*(5-i);dst=16+16*(5-i)
        emit(f"mov {off}(%rbp),%rax\nmov %rax,{dst}(%rsp)\nmov {off+8}(%rbp),%rax\nmov %rax,{dst+8}(%rsp)")
    emit("""movq $5,(%rsp)
movq $0,8(%rsp)
call hbc_fn_hrgui_panelnew
test %rax,%rax
jnz .Lgui_fail
mov %rdx,112(%rsp)
mov %rdx,%rdi
call hrgui_lookup""");check()
    emit("""mov hrgui_web_count(%rip),%rdx
shl $14,%rdx
lea hrgui_web_records(%rip),%r10
add %rdx,%r10
incq hrgui_web_count(%rip)
mov %rax,(%r10)
movq $1,8(%r10)
mov 112(%rsp),%rax
mov %rax,112(%r10)
lea hrgui_web_ids(%rip),%rdx
mov %r10,-8(%rdx,%rax,8)
mov %r10,120(%rsp)
lea hrgui_web_vtbl_env(%rip),%rax
mov %rax,32(%r10)
movq $1,40(%r10)
mov %r10,48(%r10)
lea hrgui_web_iid_env(%rip),%rax
mov %rax,56(%r10)
lea hrgui_web_vtbl_ctrl(%rip),%rax
mov %rax,64(%r10)
movq $1,72(%r10)
mov %r10,80(%r10)
lea hrgui_web_iid_ctrl(%rip),%rax
mov %rax,88(%r10)
lea hrgui_web_vtbl_script(%rip),%rax
mov %rax,8336(%r10)
movq $1,8344(%r10)
mov %r10,8352(%r10)
lea hrgui_web_iid_script(%rip),%rax
mov %rax,8360(%r10)
xor %ecx,%ecx
xor %edx,%edx
xor %r8d,%r8d
lea 32(%r10),%r9
call *hrgui_web_create(%rip)
test %eax,%eax
jns .Lweb_new_ok
mov 120(%rsp),%rcx
movslq %eax,%rax
mov %rax,104(%rcx)
mov %rax,hrgui_web_error(%rip)
movq $-1,8(%rcx)
.Lweb_new_ok:
mov 112(%rsp),%rdx
xor %eax,%eax
leave
ret""")
    def rec(argc,ready=False):
        get(argc);number(argc,1,"%rdi");emit("call hrgui_web_record");check()
        emit("mov %rax,96(%rsp)")
        if ready:emit("cmpq $2,8(%rax)\njne .Lgui_fail")
    def hrcheck():
        emit("test %eax,%eax\njns .Lweb_call_ok\nmov 96(%rsp),%rcx\nmovslq %eax,%rax\nmov %rax,104(%rcx)\nmov %rax,hrgui_web_error(%rip)\njmp .Lgui_fail")
    win("webviewstatus");rec(1);emit("mov 8(%rax),%rdx\nxor %eax,%eax\nleave\nret")
    win("webviewerror");rec(1);emit("mov 104(%rax),%rdx\nxor %eax,%eax\nleave\nret")
    win("weblastError".lower());emit("mov hrgui_web_error(%rip),%rdx\nxor %eax,%eax\nleave\nret")
    # Common navigation helper queues or dispatches. Input rcx=record,
    # rdx=UTF16 text, r8d=mode. Return HRESULT in eax.
    pro("hrgui_web_navigate",64)
    emit("""cmpq $1,8(%rcx)
je .Lweb_nav_queue
cmpq $2,8(%rcx)
jne .Lweb_nav_bad
mov 24(%rcx),%rcx
mov (%rcx),%rax
cmp $1,%r8d
je .Lweb_nav_url
call *48(%rax)
leave
ret
.Lweb_nav_url:
call *40(%rax)
leave
ret
.Lweb_nav_queue:
mov %r8,96(%rcx)
cmp $2,%r8d
ja .Lweb_nav_queued
xor %eax,%eax
.Lweb_nav_copy:
movzwl (%rdx,%rax,2),%r10d
mov %r10w,128(%rcx,%rax,2)
test %r10d,%r10d
jz .Lweb_nav_queued
inc %eax
jmp .Lweb_nav_copy
.Lweb_nav_queued:
xor %eax,%eax
leave
ret
.Lweb_nav_bad:
mov $0x80004005,%eax
leave
ret""")
    for name,argc,mode in [("webviewload",2,1),("webviewloadhtml",3,2),("webviewdemo",2,0)]:
        win(name);rec(argc)
        if mode==2:
            wtext(argc,3);emit("cmpw $0,(%rax)\njne .Lgui_fail") # base URL unsupported
        if mode:
            wtext(argc,2);emit(f"mov %rax,%rdx\nmov ${mode},%r8d")
        else:
            number(argc,2,"%rax");emit("cmp $1,%rax\njl .Lgui_fail\ncmp $3,%rax\nja .Lgui_fail\nlea 2(%rax),%r8\ncmp $1,%rax\nje .Lweb_demo_map\ncmp $2,%rax\nje .Lweb_demo_globe\nlea hrgui_web_demo_scene(%rip),%rdx\njmp .Lweb_demo_go\n.Lweb_demo_map:\nlea hrgui_web_demo_map(%rip),%rdx\njmp .Lweb_demo_go\n.Lweb_demo_globe:\nlea hrgui_web_demo_globe(%rip),%rdx\n.Lweb_demo_go:")
        emit(f"mov 96(%rsp),%rcx\ncall hrgui_web_navigate\njmp .Lweb_call_result")
    for n,slot in [("webviewgoback",40),("webviewgoforward",41),("webviewreload",31),("webviewstop",43)]:
        win(n);rec(1,True);emit(f"mov 24(%rax),%rcx\nmov (%rcx),%rax\ncall *{slot*8}(%rax)\njmp .Lweb_call_result")
    # One async JavaScript evaluation per control. Callback stores JSON
    # (max 3999 UTF16 units), separate from the normal navigation state.
    emit("""hrgui_web_script_done:
mov 16(%rcx),%rax
cmpq $2,8(%rax)
jne .Lweb_script_exit
cmpq $1,8368(%rax)
jne .Lweb_script_exit
test %edx,%edx
js .Lweb_script_hr
test %r8,%r8
jz .Lweb_script_bad
xor %ecx,%ecx
.Lweb_script_copy:
cmp $3999,%ecx
jae .Lweb_script_limit
movzwl (%r8,%rcx,2),%edx
mov %dx,8384(%rax,%rcx,2)
test %edx,%edx
jz .Lweb_script_ok
inc %ecx
jmp .Lweb_script_copy
.Lweb_script_limit:
cmpw $0,(%r8,%rcx,2)
jne .Lweb_script_bad
movw $0,8384(%rax,%rcx,2)
.Lweb_script_ok:
movq $2,8368(%rax)
jmp .Lweb_script_exit
.Lweb_script_bad:
mov $0x80004005,%edx
.Lweb_script_hr:
movslq %edx,%rdx
mov %rdx,104(%rax)
mov %rdx,hrgui_web_error(%rip)
movq $-1,8368(%rax)
movw $0,8384(%rax)
.Lweb_script_exit:
xor %eax,%eax
ret""")
    win("webviewevaljs");rec(2,True);emit("cmpq $1,8368(%rax)\nje .Lgui_fail")
    wtext(2,2);emit("""mov %rax,%rdx
mov 96(%rsp),%rax
movq $1,8368(%rax)
movw $0,8384(%rax)
mov 24(%rax),%rcx
lea 8336(%rax),%r8
mov (%rcx),%rax
call *232(%rax)
test %eax,%eax
jns .Lweb_call_result
mov 96(%rsp),%rcx
movq $-1,8368(%rcx)
jmp .Lweb_call_result""")
    win("webscriptstatus");rec(1);emit("mov 8368(%rax),%rdx\nxor %eax,%eax\nleave\nret")
    win("webscriptresult");rec(1);emit("""cmpq $2,8368(%rax)
jne .Lgui_fail
lea 8384(%rax),%r10
lea hrgui_utf_out(%rip),%r11
xor %eax,%eax
.Lweb_script_resultcopy:
movzwl (%r10,%rax,2),%ecx
mov %cx,(%r11,%rax,2)
test %ecx,%ecx
jz hrgui_stringout
inc %eax
jmp .Lweb_script_resultcopy""")
    emit(".Lweb_call_result:");hrcheck();emit(".Lweb_call_ok:\nmov 96(%rsp),%rcx\nmovq $0,104(%rcx)");ret(3,"1")
    for n,slot in [("webviewcangoback",38),("webviewcangoforward",39)]:
        win(n);rec(1,True);emit(f"movq $0,104(%rsp)\nmov 24(%rax),%rcx\nlea 104(%rsp),%rdx\nmov (%rcx),%rax\ncall *{slot*8}(%rax)\ntest %eax,%eax\njs .Lgui_fail\nxor %edx,%edx\ncmpl $0,104(%rsp)\nsetne %dl\nmov $3,%eax\nleave\nret")
    win("webviewgeturl");rec(1,True);emit("""movq $0,104(%rsp)
mov 24(%rax),%rcx
lea 104(%rsp),%rdx
mov (%rcx),%rax
call *32(%rax)
test %eax,%eax
js .Lgui_fail
mov 104(%rsp),%rax
test %rax,%rax
jz .Lgui_fail
lea hrgui_utf_out(%rip),%r10
xor %edx,%edx
.Lweb_url_copy:
cmp $4095,%edx
jae .Lweb_url_done
movzwl (%rax,%rdx,2),%ecx
mov %cx,(%r10,%rdx,2)
test %ecx,%ecx
jz .Lweb_url_done
inc %edx
jmp .Lweb_url_copy
.Lweb_url_done:
movw $0,(%r10,%rdx,2)
mov %rdx,112(%rsp)
mov 104(%rsp),%rcx
call *hrgui_web_memfree(%rip)
mov 112(%rsp),%eax
jmp hrgui_stringout""")
