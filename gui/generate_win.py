"""Generate the native Win64 GUI runtime. No C runtime or Harbour VM."""
from pathlib import Path
apis = ["InvalidateRect","DrawTextW","DrawFocusRect","RegisterClassExW","CreateWindowExW","DefWindowProcW","DestroyWindow","ShowWindow","UpdateWindow","GetMessageW","TranslateMessage","DispatchMessageW","SetWindowTextW","GetWindowTextW","IsWindow","EnableWindow","IsWindowEnabled","SendMessageW","MessageBoxW","LoadCursorW","GetDlgCtrlID","SetWindowPos","IsWindowVisible","SetFocus","CreateMenu","CreatePopupMenu","AppendMenuW","SetMenu","GetMenu","DrawMenuBar","DestroyMenu","SetTimer","KillTimer","LoadImageW","GetWindowRect","MapWindowPoints"]
controls = {
 "panel": ("HarbourRustGui",0x56000000,5),
 "dbtext": ("STATIC",0x50000000,6),
 "dbedit": ("EDIT",0x50810080,6),
 "dbcombo": ("COMBOBOX",0x50210242,5),
 "dbcheck": ("BUTTON",0x50010003,6),
 "label": ("STATIC",0x50000000,6),
 "maskedit": ("EDIT",0x50810080,6),
 "edit": ("EDIT",0x50810080,6),
 "memo": ("EDIT",0x50a11044,6),
 "button": ("BUTTON",0x50010000,6),
 "checkbox": ("BUTTON",0x50010003,6),
 "radiobutton": ("BUTTON",0x50010009,6),
 "groupbox": ("BUTTON",0x50000007,6),
 "combobox": ("COMBOBOX",0x50210203,5),
 "listbox": ("LISTBOX",0x50a10101,5),
 "browse": ("SysListView32",0x50810001,5),
 "listview": ("SysListView32",0x50810001,5),
 "progressbar": ("msctls_progress32",0x50000000,5),
 "treeview": ("SysTreeView32",0x50810007,5),
 "datetimepicker": ("SysDateTimePick32",0x50010000,5),
 "monthcalendar": ("SysMonthCal32",0x50010000,5),
 "tabcontrol": ("SysTabControl32",0x50010000,5),
 "bitbtn": ("BUTTON",0x50010000,6),
 "speedbtn": ("BUTTON",0x50010000,6),
 "richedit": ("RICHEDIT50W",0x50a11044,5),
 "dbgrid": ("SysListView32",0x50810001,5),
 "image": ("STATIC",0x5000000e,5),
 "shape": ("STATIC",0x50000007,5),
 "bevel": ("STATIC",0x50000012,5),
 "trackbar": ("msctls_trackbar32",0x50010001,5),
 "updown": ("msctls_updown32",0x50010000,5),
}
o=[]
def emit(s): o.append(s.strip()+"\n")
def label(n): emit(n+":")
def pro(n,frame=160):
 label(n); emit(f"push %rbp\nmov %rsp,%rbp\nsub ${frame},%rsp")
def ret(tag=1, payload="0"):
 emit(f"mov ${tag},%eax\nmov {payload if payload.startswith('%') else '$'+payload},%rdx\nleave\nret")
def call(n): emit(f"call *hrgui_api_{n}(%rip)")
def check(j=".Lgui_fail"): emit(f"test %rax,%rax\njz {j}")
def arg(n,i): return 32+16*(n-i)
def number(n,i,d,tag=0):
 a=arg(n,i);emit(f"cmpq ${tag},{a}(%rbp)\njne .Lgui_fail\nmov {a+8}(%rbp),{d}")
def wtext(n,i):
 emit(f"lea {arg(n,i)}(%rbp),%rdi\ncall hrgui_utf16");check()
def get(n,i=1):
 number(n,i,"%rdi");emit("call hrgui_lookup");check()
def kind(n,allowed):
 number(n,1,"%rdi")
 emit("lea hrgui_kinds(%rip),%r10\nmov -8(%r10,%rdi,8),%rdi")
 emit(f"cmp ${allowed},%rdi\njne .Lgui_fail")
def win(n):
 pro("hbc_fn_hrgui_"+n)
def nil():ret()
emit(".data\n.align 8\nhrgui_ready: .quad 0\nhrgui_count: .quad 0\nhrgui_running: .quad 0\nhrgui_click: .quad 0\nhrgui_module: .quad 0\nhrgui_error: .quad 0\nhrgui_form_stage: .quad 0\nhrgui_win_error: .quad 0\nhrgui_form_argtags: .quad 0,0,0\nhrgui_common: .quad 0\nhrgui_rich: .quad 0\nhrgui_eventkind: .quad 0\nhrgui_menu_count: .quad 0\nhrgui_node_count: .quad 0\nhrgui_delete_object: .quad 0\nhrgui_dialog_module: .quad 0")
emit(".bss\n.align 8\nhrgui_fonts: .zero 4096\nhrgui_font_log: .zero 96\nhrgui_font_chosen: .zero 8\nhrgui_dbfields: .zero 4096\nhrgui_dbmodes: .zero 4096\nhrgui_dbroots: .zero 4096\nhrgui_masks: .zero 65536\nhrgui_page_owner: .zero 4096\nhrgui_page_index: .zero 4096\nhrgui_page_hidden: .zero 4096\nhrgui_pending_owner: .zero 8\nhrgui_pending_index: .zero 8\nhrgui_handles: .zero 4096\nhrgui_parents: .zero 4096\nhrgui_blocks: .zero 4096\nhrgui_kinds: .zero 4096\nhrgui_cols: .zero 4096\nhrgui_changes: .zero 4096\nhrgui_results: .zero 4096\nhrgui_interval: .zero 4096\nhrgui_timer_on: .zero 4096\nhrgui_status: .zero 4096\nhrgui_popup_standalone: .zero 4096\nhrgui_menus: .zero 4096\nhrgui_menu_owner: .zero 4096\nhrgui_nodes: .zero 4096\nhrgui_node_owner: .zero 4096\nhrgui_bitmaps: .zero 4096\nhrgui_custom_colors: .zero 64\nhrgui_tab_scratch: .zero 40\nhrgui_utf: .zero 8200\nhrgui_utf_out: .zero 8192\nhrgui_bytes: .zero 16384")
for n in apis:emit(f"hrgui_api_{n}: .zero 8")
emit('.section .rdata,"r"\nhrgui_user32: .asciz "user32.dll"\nhrgui_kernel32: .asciz "kernel32.dll"\nhrgui_module_name: .asciz "GetModuleHandleW"\nhrgui_comctl: .asciz "comctl32.dll"\nhrgui_initcommon: .asciz "InitCommonControlsEx"\nhrgui_richedit_dll: .asciz "Msftedit.dll"\nhrgui_gdi: .asciz "gdi32.dll"\nhrgui_delete_name: .asciz "DeleteObject"\nhrgui_dialog_dll: .asciz "comdlg32.dll"\nhrgui_open_name: .asciz "GetOpenFileNameW"\nhrgui_save_name: .asciz "GetSaveFileNameW"\nhrgui_dialog_error: .asciz "CommDlgExtendedError"\nhrgui_color_name: .asciz "ChooseColorW"')
for n in apis:emit(f'hrgui_name_{n}: .asciz "{n}"')
for n in sorted({v[0] for v in controls.values()}|{"HarbourRustGui","HarbourRust","", "msctls_statusbar32","ToolbarWindow32"}):
 emit(".align 2");label("hrgui_class_"+(n or "empty"));emit(".byte "+",".join(str(x) for x in n.encode("utf-16le")+b"\0\0"))
for n in ["cText","lEnabled","lChecked","nItemIndex","OnClick"]:
 label("hrgui_prop_"+n);emit(".ascii \""+n+"\"")
emit(".text")
# Generic failure; all public entries use the same rbp frame convention.
label(".Lgui_fail");emit("movq $1,hrgui_error(%rip)");ret()
pro("hrgui_init",192)
emit("cmpq $1,hrgui_ready(%rip)\nje .Lgui_init_ok\nmovq $101,hrgui_form_stage(%rip)\nlea hrgui_user32(%rip),%rcx\ncall LoadLibraryA");check(".Lgui_init_bad")
emit("mov %rax,96(%rsp)")
for idx,n in enumerate(apis):
 emit(f"movq ${110+idx},hrgui_form_stage(%rip)\nmov 96(%rsp),%rcx\nlea hrgui_name_{n}(%rip),%rdx\ncall GetProcAddress");check(".Lgui_init_bad");emit(f"mov %rax,hrgui_api_{n}(%rip)")
emit("movq $150,hrgui_form_stage(%rip)\nlea hrgui_kernel32(%rip),%rcx\ncall LoadLibraryA");check(".Lgui_init_bad")
emit("movq $151,hrgui_form_stage(%rip)\nmov %rax,%rcx\nlea hrgui_module_name(%rip),%rdx\ncall GetProcAddress");check(".Lgui_init_bad")
emit("movq $152,hrgui_form_stage(%rip)\nxor %ecx,%ecx\ncall *%rax");check(".Lgui_init_bad")
emit("mov %rax,hrgui_module(%rip)")
# WNDCLASSEXW at rsp+104, size 80; callback address and cursor
for i in range(104,184,8):emit(f"movq $0,{i}(%rsp)")
emit("movl $80,104(%rsp)\nlea hrgui_wndproc(%rip),%rax\nmov %rax,112(%rsp)\nmov hrgui_module(%rip),%rax\nmov %rax,128(%rsp)\nxor %ecx,%ecx\nmov $32512,%edx")
call("LoadCursorW")
emit("mov %rax,144(%rsp)\nmovq $6,152(%rsp)\nlea hrgui_class_HarbourRustGui(%rip),%rax\nmov %rax,168(%rsp)\nlea 104(%rsp),%rcx")
emit("movq $153,hrgui_form_stage(%rip)");call("RegisterClassExW");emit("test %ax,%ax\njz .Lgui_init_bad")
emit("movq $1,hrgui_ready(%rip)\n.Lgui_init_ok:\nmov $1,%eax\nleave\nret\n.Lgui_init_bad:\ncall GetLastError\nmov %eax,%eax\nmov %rax,hrgui_win_error(%rip)\nxor %eax,%eax\nleave\nret")
pro("hrgui_common_init",64)
emit("cmpq $1,hrgui_common(%rip)\nje .Lgui_common_ok\nlea hrgui_comctl(%rip),%rcx\ncall LoadLibraryA");check(".Lgui_common_bad")
emit("mov %rax,%rcx\nlea hrgui_initcommon(%rip),%rdx\ncall GetProcAddress");check(".Lgui_common_bad")
emit("movl $8,32(%rsp)\nmovl $511,36(%rsp)\nlea 32(%rsp),%rcx\ncall *%rax\ntest %eax,%eax\njz .Lgui_common_bad\nmovq $1,hrgui_common(%rip)\n.Lgui_common_ok:\nmov $1,%eax\nleave\nret\n.Lgui_common_bad:\nxor %eax,%eax\nleave\nret")
from v2_win import emit_wndproc, emit_formloop, emit_events, emit_extra_properties, emit_v2
emit_wndproc(globals())
# lookup numeric ID -> HWND. no arbitrary HWND calls
label("hrgui_lookup");emit("cmp $1,%rdi\njl .Lgui_lookup_bad\ncmp hrgui_count(%rip),%rdi\nja .Lgui_lookup_bad\nlea hrgui_handles(%rip),%rax\nmov -8(%rax,%rdi,8),%rax\nret\n.Lgui_lookup_bad:\nxor %eax,%eax\nret")
# UTF8 cells have length prefix, not necessarily NUL. Max 4095 UTF16 units.
pro("hrgui_utf16",64)
emit("cmpq $4,(%rdi)\njne .Lgui_utf_bad\nmov 8(%rdi),%r8\ntest %r8,%r8\njz .Lgui_utf_bad\nmov -8(%r8),%r9\ncmp $16380,%r9\nja .Lgui_utf_bad\ntest %r9,%r9\njz .Lgui_utf_empty\nmov $65001,%ecx\nmov $8,%edx\nlea hrgui_utf(%rip),%rax\nmov %rax,32(%rsp)\nmovq $4095,40(%rsp)\ncall MultiByteToWideChar\ntest %eax,%eax\njle .Lgui_utf_bad\nlea hrgui_utf(%rip),%r10\nmovw $0,(%r10,%rax,2)\nmovw $0,2(%r10,%rax,2)\nmov %r10,%rax\nleave\nret\n.Lgui_utf_empty:\nlea hrgui_utf(%rip),%rax\nmovw $0,(%rax)\nmovw $0,2(%rax)\nleave\nret\n.Lgui_utf_bad:\nxor %eax,%eax\nleave\nret")
# CreateWindowExW arguments: [0..88] shadow/args; [96..] locals
win("formnew")
emit("movq $100,hrgui_form_stage(%rip)\nmovq $0,hrgui_win_error(%rip)\nlea hrgui_form_argtags(%rip),%r10")
for i in range(1,4):emit(f"mov {arg(3,i)}(%rbp),%rax\nmov %rax,{8*(i-1)}(%r10)")
emit("call hrgui_init");check();emit("movq $202,hrgui_form_stage(%rip)\ncmpq $512,hrgui_count(%rip)\njae .Lgui_fail")
emit("movq $203,hrgui_form_stage(%rip)")
wtext(3,1);emit("mov %rax,%r8\nxor %ecx,%ecx\nlea hrgui_class_HarbourRustGui(%rip),%rdx\nmov $0xcf0000,%r9d\nmovq $-2147483648,32(%rsp)\nmovq $-2147483648,40(%rsp)")
emit("movq $204,hrgui_form_stage(%rip)");number(3,2,"%rax");emit("mov %rax,48(%rsp)\nmovq $205,hrgui_form_stage(%rip)");number(3,3,"%rax");emit("mov %rax,56(%rsp)\nmovq $0,64(%rsp)\nmovq $0,72(%rsp)\nmov hrgui_module(%rip),%rax\nmov %rax,80(%rsp)\nmovq $0,88(%rsp)")
emit("movq $206,hrgui_form_stage(%rip)");call("CreateWindowExW");check(".Lgui_form_create_failed");emit("movq $0,hrgui_form_stage(%rip)\nmovq $0,96(%rsp)\nmovq $0,104(%rsp)\njmp hrgui_save\n.Lgui_form_create_failed:\ncall GetLastError\nmov %eax,%eax\nmov %rax,hrgui_win_error(%rip)\njmp .Lgui_fail")
for n,(cls,style,argc) in controls.items():
 win(n+"new")
 if n in ("browse","listview","dbgrid","progressbar","treeview","datetimepicker","monthcalendar","tabcontrol","trackbar","updown"):
  emit("call hrgui_common_init");check()
 if n=="richedit":
  emit("cmpq $1,hrgui_rich(%rip)\nje .Lgui_rich_ready\nlea hrgui_richedit_dll(%rip),%rcx\ncall LoadLibraryA");check();emit("movq $1,hrgui_rich(%rip)\n.Lgui_rich_ready:")
 get(argc);emit("mov %rax,64(%rsp)\nmovq $512,%rax\ncmp %rax,hrgui_count(%rip)\njae .Lgui_fail");number(argc,1,"%rax");emit(f"mov %rax,96(%rsp)\nlea hrgui_kinds(%rip),%r10\nmov -8(%r10,%rax,8),%rax\ntest %rax,%rax\njz .Lgui_parent_ok_{n}\ncmp $20,%rax\njne .Lgui_fail\n.Lgui_parent_ok_{n}:")
 if n=="maskedit":
  wtext(argc,2);emit("mov hrgui_count(%rip),%rcx\ninc %rcx\ncall hrgui_mask_store\ntest %rax,%rax\njs .Lgui_fail\nmov %rax,112(%rsp)\nlea hrgui_class_empty(%rip),%r8")
 elif argc==6:wtext(argc,2);emit("mov %rax,%r8")
 else:emit("lea hrgui_class_empty(%rip),%r8")
 emit(f"xor %ecx,%ecx\nlea hrgui_class_{cls}(%rip),%rdx\nmov ${style},%r9d")
 for i in range(4):
  number(argc,argc-3+i,"%rax");emit(f"mov %rax,{32+8*i}(%rsp)")
 emit("mov hrgui_count(%rip),%rax\ninc %rax\nmov %rax,72(%rsp)\nmov hrgui_module(%rip),%rax\nmov %rax,80(%rsp)\nmovq $0,88(%rsp)")
 call("CreateWindowExW");check()
 if n=="maskedit":
  emit("mov %rax,128(%rsp)\nmov %rax,%rcx\nmov $197,%edx\nmov 112(%rsp),%r8\nxor %r9d,%r9d");call("SendMessageW");emit("mov 128(%rsp),%rax")
 emit(f"movq ${dict(panel=20,dbtext=21,dbedit=22,edit=23,memo=24,dbcombo=1,dbcheck=3,maskedit=19,combobox=1,listbox=2,checkbox=3,radiobutton=3,button=4,bitbtn=4,speedbtn=4,browse=6,listview=6,dbgrid=6,progressbar=7,treeview=8,datetimepicker=9,monthcalendar=10,tabcontrol=11,image=12,trackbar=14,updown=15,richedit=16).get(n,5)},104(%rsp)");emit("jmp hrgui_save")
label("hrgui_save")
emit("mov hrgui_count(%rip),%rdx\nlea hrgui_handles(%rip),%r10\nmov %rax,(%r10,%rdx,8)\nlea hrgui_parents(%rip),%r10\nmov 96(%rsp),%rax\nmov %rax,(%r10,%rdx,8)\nlea hrgui_kinds(%rip),%r10\nmov 104(%rsp),%rax\nmov %rax,(%r10,%rdx,8)\ninc %rdx\nmov %rdx,hrgui_count(%rip)\nmov %rdx,120(%rsp)\nmov %rdx,%rcx\ncall hrgui_attach_pending\ncmpq $0,hrgui_theme(%rip)\njne .Ltheme_save_apply\nmov 120(%rsp),%rcx\ncall hrgui_theme_effective\ntest %rax,%rax\njz .Ltheme_save_done\n.Ltheme_save_apply:\nmov 120(%rsp),%rcx\ncall hrgui_theme_apply\n.Ltheme_save_done:\nmov 120(%rsp),%rdx\nxor %eax,%eax\nleave\nret")
for name,mode in [("formshow",5),("formhide",0)]:
 win(name);get(1);kind(1,0);emit(f"mov %rax,%rcx\nmov ${mode},%edx");call("ShowWindow");nil()
for name in ["formclose","formdestroy"]:
 win(name);get(1);kind(1,0);emit("mov %rax,%rcx");call("DestroyWindow");check();emit("call hrgui_cleanup_bitmaps");nil()
emit_formloop(globals())
# property name exact match (documented canonical names).
def prop(n,i,name,nextlabel):
 a=arg(n,i);emit(f"cmpq $4,{a}(%rbp)\njne .Lgui_fail\nmov {a+8}(%rbp),%rax\ncmpq ${len(name)},-8(%rax)\njne {nextlabel}")
 for ix,ch in enumerate(name):emit(f"cmpb ${ord(ch)},{ix}(%rax)\njne {nextlabel}")
emit_events(globals())
win("setprop");get(3);emit("mov %rax,96(%rsp)");prop(3,2,"cText",".Lgui_set_enabled");wtext(3,3);emit("mov %rax,%rdx\nmov 96(%rsp),%rcx");call("SetWindowTextW");nil()
emit(".Lgui_set_enabled:");prop(3,2,"nButtonStyle",".Lgui_set_enabled_legacy");emit('mov 72(%rbp),%rdi\nlea hrgui_kinds(%rip),%r10\ncmpq $4,-8(%r10,%rdi,8)\njne .Lgui_fail\ncmpq $0,32(%rbp)\njne .Lgui_fail\nmov 40(%rbp),%rax\ncmp $2,%rax\nja .Lgui_fail\nlea hrgui_button_styles(%rip),%r10\nmov %rax,-8(%r10,%rdi,8)\nmov 96(%rsp),%rcx\nxor %edx,%edx\nmov $1,%r8d\ncall *hrgui_api_InvalidateRect(%rip)\nmov $1,%eax\nxor %edx,%edx\nleave\nret');emit(".Lgui_set_enabled_legacy:");prop(3,2,"lEnabled",".Lgui_set_checked");number(3,1,"%rdi");emit("lea hrgui_kinds(%rip),%rax\ncmpq $13,-8(%rax,%rdi,8)\nje .Lgui_timer_enabled_set");number(3,3,"%rdx",3);emit("mov 96(%rsp),%rcx");call("EnableWindow");nil()
emit(".Lgui_set_checked:");prop(3,2,"lChecked",".Lgui_set_index");kind(3,3);number(3,3,"%r8",3);emit("mov 96(%rsp),%rcx\nmov $241,%edx\nxor %r9d,%r9d");call("SendMessageW");nil()
emit(".Lgui_set_index:");prop(3,2,"nItemIndex",".Lgui_set_extra")
number(3,1,"%rdi");emit("lea hrgui_kinds(%rip),%r10\nmov -8(%r10,%rdi,8),%rax\ncmp $1,%rax\nje .Lgui_set_comboindex\ncmp $2,%rax\njne .Lgui_fail\nmov $390,%edx\njmp .Lgui_set_idx_common\n.Lgui_set_comboindex:\nmov $334,%edx\n.Lgui_set_idx_common:")
number(3,3,"%r8");emit("dec %r8\nmov 96(%rsp),%rcx\nxor %r9d,%r9d");call("SendMessageW");nil()
emit_extra_properties(globals(), True)
win("getprop");get(2);emit("mov %rax,96(%rsp)");prop(2,2,"cText",".Lgui_get_enabled");emit("mov 96(%rsp),%rcx\nlea hrgui_utf_out(%rip),%rdx\nmov $4096,%r8d");call("GetWindowTextW")
emit("test %eax,%eax\njz .Lgui_get_empty\nmov %eax,%r9d\nmov $65001,%ecx\nxor %edx,%edx\nlea hrgui_utf_out(%rip),%r8\nlea hrgui_bytes(%rip),%rax\nmov %rax,32(%rsp)\nmovq $16384,40(%rsp)\nmovq $0,48(%rsp)\nmovq $0,56(%rsp)\ncall WideCharToMultiByte\ntest %eax,%eax\njle .Lgui_fail\nmov %eax,%esi\njmp .Lgui_get_copy\n.Lgui_get_empty:\nxor %esi,%esi\n.Lgui_get_copy:\nlea hrgui_bytes(%rip),%rdi\ncall hbc_strcpy\nmov %rax,%rdx\nmov $4,%eax\nleave\nret\n.Lgui_get_enabled:")
prop(2,2,"nButtonStyle",".Lgui_get_enabled_legacy");emit('mov 56(%rbp),%rdi\nlea hrgui_kinds(%rip),%r10\ncmpq $4,-8(%r10,%rdi,8)\njne .Lgui_fail\nlea hrgui_button_styles(%rip),%r10\nmov -8(%r10,%rdi,8),%rdx\nxor %eax,%eax\nleave\nret');emit(".Lgui_get_enabled_legacy:");prop(2,2,"lEnabled",".Lgui_get_checked");number(2,1,"%rdi");emit("lea hrgui_kinds(%rip),%rax\ncmpq $13,-8(%rax,%rdi,8)\nje .Lgui_timer_enabled_get");emit("mov 96(%rsp),%rcx");call("IsWindowEnabled");emit("test %eax,%eax\nsetne %al\nmovzbl %al,%edx\nmov $3,%eax\nleave\nret\n.Lgui_get_checked:")
prop(2,2,"lChecked",".Lgui_get_index");kind(2,3);emit("mov 96(%rsp),%rcx\nmov $240,%edx\nxor %r8d,%r8d\nxor %r9d,%r9d");call("SendMessageW");emit("cmp $1,%eax\nsete %al\nmovzbl %al,%edx\nmov $3,%eax\nleave\nret")
emit(".Lgui_get_index:");prop(2,2,"nItemIndex",".Lgui_get_extra")
number(2,1,"%rdi");emit("lea hrgui_kinds(%rip),%r10\nmov -8(%r10,%rdi,8),%rax\ncmp $1,%rax\nje .Lgui_get_comboindex\ncmp $2,%rax\njne .Lgui_fail\nmov $392,%edx\njmp .Lgui_get_idx_common\n.Lgui_get_comboindex:\nmov $327,%edx\n.Lgui_get_idx_common:\nmov 96(%rsp),%rcx\nxor %r8d,%r8d\nxor %r9d,%r9d");call("SendMessageW");emit("inc %rax\nmov %rax,%rdx\nxor %eax,%eax\nleave\nret")
emit_extra_properties(globals(), False)
for name,msg in [("comboadditem",323),("listadditem",384)]:
 win(name);get(2);emit("mov %rax,96(%rsp)");kind(2,1 if name.startswith("combo") else 2);wtext(2,2);emit(f"mov %rax,%r9\nmov 96(%rsp),%rcx\nmov ${msg},%edx\nxor %r8d,%r8d");call("SendMessageW");nil()
for name,msg in [("combosetindex",334),("listsetindex",390)]:
 win(name);get(2);emit("mov %rax,96(%rsp)");kind(2,1 if name.startswith("combo") else 2);number(2,2,"%r8");emit(f"dec %r8\nmov 96(%rsp),%rcx\nmov ${msg},%edx\nxor %r9d,%r9d");call("SendMessageW");nil()
# Native ListView report-mode Browse. Coordinates are zero based as in HBBuilder.
pro("hbc_fn_hrgui_browseaddcol",224);get(5);emit("mov %rax,96(%rsp)");kind(5,6)
number(5,1,"%rax");emit("lea hrgui_cols(%rip),%r10\nmov -8(%r10,%rax,8),%rax\ncmp $128,%rax\njae .Lgui_fail\nmov %rax,104(%rsp)")
for i in range(112,168,8):emit(f"movq $0,{i}(%rsp)")
wtext(5,2);emit("mov %rax,128(%rsp)\nmovl $7,112(%rsp)")
number(5,4,"%rax");emit("mov %eax,120(%rsp)")
number(5,5,"%rax");emit("cmp $2,%rax\nja .Lgui_fail\nmov %eax,116(%rsp)\nmov 96(%rsp),%rcx\nmov $4193,%edx\nmov 104(%rsp),%r8\nlea 112(%rsp),%r9")
call("SendMessageW");emit("test %eax,%eax\njs .Lgui_fail\nmov %eax,176(%rsp)");number(5,1,"%rdi");emit("lea hrgui_cols(%rip),%r10\nincq -8(%r10,%rdi,8)\nmov 176(%rsp),%edx\nxor %eax,%eax\nleave\nret")
win("browsecolcount");get(1);kind(1,6);number(1,1,"%rdi");emit("lea hrgui_cols(%rip),%rax\nmov -8(%rax,%rdi,8),%rdx\nxor %eax,%eax\nleave\nret")
def grid_validate(n):
 get(n);emit("mov %rax,96(%rsp)");kind(n,6)
 number(n,1,"%rdi");emit("lea hrgui_cols(%rip),%r10\nmov -8(%r10,%rdi,8),%r10")
 number(n,3,"%rax");emit("cmp %r10,%rax\njae .Lgui_fail\nmov %rax,104(%rsp)")
 number(n,2,"%rax");emit("cmp $10000,%rax\njae .Lgui_fail\nmov %rax,112(%rsp)")
 for i in range(120,208,8):emit(f"movq $0,{i}(%rsp)")
pro("hbc_fn_hrgui_browsesetcell",240);grid_validate(4)
# Grow rows through native ListView inserts, then set the subitem.
emit(".Lgui_gridgrow:\nmov 96(%rsp),%rcx\nmov $4100,%edx\nxor %r8d,%r8d\nxor %r9d,%r9d");call("SendMessageW")
emit("cmp 112(%rsp),%rax\nja .Lgui_gridwrite\nmov %eax,124(%rsp)\nmovl $1,120(%rsp)\nlea hrgui_class_empty(%rip),%rax\nmov %rax,144(%rsp)\nmov 96(%rsp),%rcx\nmov $4173,%edx\nxor %r8d,%r8d\nlea 120(%rsp),%r9");call("SendMessageW")
emit("test %eax,%eax\njs .Lgui_fail\ncmp 112(%rsp),%rax\nja .Lgui_fail\njmp .Lgui_gridgrow\n.Lgui_gridwrite:\nmov 104(%rsp),%eax\nmov %eax,128(%rsp)")
wtext(4,4);emit("mov %rax,144(%rsp)\nmov 96(%rsp),%rcx\nmov $4212,%edx\nmov 112(%rsp),%r8\nlea 120(%rsp),%r9");call("SendMessageW");check();nil()
pro("hbc_fn_hrgui_browsegetcell",240);grid_validate(3)
emit("mov 104(%rsp),%eax\nmov %eax,128(%rsp)\nlea hrgui_utf_out(%rip),%rax\nmov %rax,144(%rsp)\nmovl $4096,152(%rsp)\nmov 96(%rsp),%rcx\nmov $4211,%edx\nmov 112(%rsp),%r8\nlea 120(%rsp),%r9");call("SendMessageW")
emit("test %eax,%eax\njz .Lgui_grid_empty\nmov %eax,%r9d\nmov $65001,%ecx\nxor %edx,%edx\nlea hrgui_utf_out(%rip),%r8\nlea hrgui_bytes(%rip),%rax\nmov %rax,32(%rsp)\nmovq $16384,40(%rsp)\nmovq $0,48(%rsp)\nmovq $0,56(%rsp)\ncall WideCharToMultiByte\ntest %eax,%eax\njle .Lgui_fail\nmov %eax,%esi\njmp .Lgui_grid_copy\n.Lgui_grid_empty:\nxor %esi,%esi\n.Lgui_grid_copy:\nlea hrgui_bytes(%rip),%rdi\ncall hbc_strcpy\nmov %rax,%rdx\nmov $4,%eax\nleave\nret")
win("browserefresh");get(1);kind(1,6);emit("mov %rax,%rcx");call("UpdateWindow");nil()
win("progressset");get(2);kind(2,7);emit("mov %rax,%rcx");number(2,2,"%r8");emit("cmp $100,%r8\nja .Lgui_fail\nmov $1026,%edx\nxor %r9d,%r9d");call("SendMessageW");nil()
for name,style in [("msginfo",64),("msgyesno",36)]:
 win(name);emit("call hrgui_init");check();wtext(1,1);emit(f"mov %rax,%rdx\nmov hrgui_running(%rip),%rcx\nlea hrgui_class_HarbourRust(%rip),%r8\nmov ${style},%r9d");call("MessageBoxW")
 if name=="msgyesno":emit("cmp $6,%eax\nsete %al\nmovzbl %al,%edx\nmov $3,%eax\nleave\nret")
 else:nil()
# Form diagnostics are independent of the original sticky boolean error.
for name,slot in [("formstage","hrgui_form_stage"),("winerror","hrgui_win_error")]:
 win(name);emit(f"mov {slot}(%rip),%rdx\nxor %eax,%eax\nleave\nret")
win("formargtag");number(1,1,"%rax");emit("cmp $1,%rax\njl .Lgui_fail\ncmp $3,%rax\nja .Lgui_fail\nlea hrgui_form_argtags(%rip),%r10\nmov -8(%r10,%rax,8),%rdx\nxor %eax,%eax\nleave\nret")
win("error");emit("mov hrgui_error(%rip),%rdx\nmovq $0,hrgui_error(%rip)\nxor %eax,%eax\nleave\nret")
emit_v2(globals())
from v3_win import emit_v3
emit_v3(globals())
from v4_win import emit_v4
emit_v4(globals())
from v5_win import emit_v5
emit_v5(globals())
from v6_win import emit_v6
emit_v6(globals())
from v7_win import emit_v7
emit_v7(globals())
from v7_paint import emit_paint
emit_paint(globals())
from v7_header import emit_header
emit_header(globals())
from v7_font import emit_font
emit_font(globals())
Path(__file__).resolve().parents[1].joinpath("src/hrgui_win.s").write_text("".join(o),encoding="utf-8")
