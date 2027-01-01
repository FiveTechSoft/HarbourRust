.data
.align 8
hrgui_ready: .quad 0
hrgui_count: .quad 0
hrgui_running: .quad 0
# Immediate owner of the currently running modal; saved on the run stack.
hrgui_modal_owner: .quad 0
hrgui_modal_owner_enabled: .quad 0
hrgui_quit_pending: .quad 0
hrgui_click: .quad 0
hrgui_module: .quad 0
hrgui_error: .quad 0
hrgui_form_stage: .quad 0
hrgui_win_error: .quad 0
hrgui_form_argtags: .quad 0,0,0
hrgui_common: .quad 0
hrgui_rich: .quad 0
hrgui_eventkind: .quad 0
# B14D6: notification payload is copied, never retain NMITEMACTIVATE pointers.
hrgui_dbl_pending_row: .quad -1
hrgui_dbl_pending_col: .quad -1
hrgui_dbl_active: .quad 0
hrgui_dbl_row: .quad -1
hrgui_dbl_col: .quad -1
hrgui_menu_count: .quad 0
hrgui_node_count: .quad 0
hrgui_delete_object: .quad 0
hrgui_dialog_module: .quad 0
.bss
.align 8
hrgui_fonts: .zero 4096
hrgui_font_log: .zero 96
hrgui_font_chosen: .zero 8
hrgui_dbfields: .zero 4096
hrgui_dbmodes: .zero 4096
hrgui_dbroots: .zero 4096
hrgui_masks: .zero 65536
hrgui_page_owner: .zero 4096
hrgui_page_index: .zero 4096
hrgui_page_hidden: .zero 4096
hrgui_pending_owner: .zero 8
hrgui_pending_index: .zero 8
hrgui_private_forms: .zero 4096
hrgui_handles: .zero 4096
hrgui_parents: .zero 4096
hrgui_blocks: .zero 4096
# Button index -> password edit handle; never stores text.
hrgui_reveal_edits: .zero 4096
hrgui_kinds: .zero 4096
hrgui_cols: .zero 4096
# Nested redraw suppression for live, visible Browse controls.
hrgui_browse_updates: .zero 4096
hrgui_changes: .zero 4096
hrgui_dblblocks: .zero 4096
# Owner-data ListView: fixed registry only, no array of rows/cells.
hrgui_virtual_modes: .zero 4096
hrgui_virtual_counts: .zero 4096
hrgui_virtual_providers: .zero 4096
hrgui_virtual_active: .zero 8
hrgui_virtual_row: .zero 8
hrgui_virtual_col: .zero 8
hrgui_virtual_buffer: .zero 8
hrgui_virtual_capacity: .zero 8
hrgui_virtual_length: .zero 8
hrgui_results: .zero 4096
hrgui_interval: .zero 4096
hrgui_timer_on: .zero 4096
hrgui_status: .zero 4096
hrgui_popup_standalone: .zero 4096
hrgui_menus: .zero 4096
hrgui_menu_owner: .zero 4096
hrgui_nodes: .zero 4096
hrgui_node_owner: .zero 4096
hrgui_bitmaps: .zero 4096
hrgui_custom_colors: .zero 64
hrgui_tab_scratch: .zero 40
hrgui_utf: .zero 8200
hrgui_utf_out: .zero 8192
hrgui_bytes: .zero 16384
hrgui_api_InvalidateRect: .zero 8
hrgui_api_DrawTextW: .zero 8
hrgui_api_DrawFocusRect: .zero 8
hrgui_api_RegisterClassExW: .zero 8
hrgui_api_CreateWindowExW: .zero 8
hrgui_api_DefWindowProcW: .zero 8
hrgui_api_DestroyWindow: .zero 8
hrgui_api_ShowWindow: .zero 8
hrgui_api_UpdateWindow: .zero 8
hrgui_api_GetMessageW: .zero 8
hrgui_api_TranslateMessage: .zero 8
hrgui_api_DispatchMessageW: .zero 8
hrgui_api_SetWindowTextW: .zero 8
hrgui_api_GetWindowTextW: .zero 8
hrgui_api_IsWindow: .zero 8
hrgui_api_EnableWindow: .zero 8
hrgui_api_IsWindowEnabled: .zero 8
hrgui_api_SendMessageW: .zero 8
hrgui_api_MessageBoxW: .zero 8
hrgui_api_LoadCursorW: .zero 8
hrgui_api_GetDlgCtrlID: .zero 8
hrgui_api_SetWindowPos: .zero 8
hrgui_api_IsWindowVisible: .zero 8
hrgui_api_SetFocus: .zero 8
hrgui_api_CreateMenu: .zero 8
hrgui_api_CreatePopupMenu: .zero 8
hrgui_api_AppendMenuW: .zero 8
hrgui_api_SetMenu: .zero 8
hrgui_api_GetMenu: .zero 8
hrgui_api_DrawMenuBar: .zero 8
hrgui_api_DestroyMenu: .zero 8
hrgui_api_SetTimer: .zero 8
hrgui_api_KillTimer: .zero 8
hrgui_api_LoadImageW: .zero 8
hrgui_api_GetWindowRect: .zero 8
hrgui_api_MapWindowPoints: .zero 8
hrgui_api_SetWindowLongPtrW: .zero 8
hrgui_api_SetForegroundWindow: .zero 8
hrgui_api_SetActiveWindow: .zero 8
hrgui_api_IsIconic: .zero 8
.section .rdata,"r"
hrgui_reveal_show: .byte 77,0,111,0,115,0,116,0,114,0,97,0,114,0,0,0
hrgui_reveal_hide: .byte 79,0,99,0,117,0,108,0,116,0,97,0,114,0,0,0
hrgui_user32: .asciz "user32.dll"
hrgui_kernel32: .asciz "kernel32.dll"
hrgui_module_name: .asciz "GetModuleHandleW"
hrgui_comctl: .asciz "comctl32.dll"
hrgui_initcommon: .asciz "InitCommonControlsEx"
hrgui_richedit_dll: .asciz "Msftedit.dll"
hrgui_gdi: .asciz "gdi32.dll"
hrgui_delete_name: .asciz "DeleteObject"
hrgui_dialog_dll: .asciz "comdlg32.dll"
hrgui_open_name: .asciz "GetOpenFileNameW"
hrgui_save_name: .asciz "GetSaveFileNameW"
hrgui_dialog_error: .asciz "CommDlgExtendedError"
hrgui_color_name: .asciz "ChooseColorW"
hrgui_name_InvalidateRect: .asciz "InvalidateRect"
hrgui_name_DrawTextW: .asciz "DrawTextW"
hrgui_name_DrawFocusRect: .asciz "DrawFocusRect"
hrgui_name_RegisterClassExW: .asciz "RegisterClassExW"
hrgui_name_CreateWindowExW: .asciz "CreateWindowExW"
hrgui_name_DefWindowProcW: .asciz "DefWindowProcW"
hrgui_name_DestroyWindow: .asciz "DestroyWindow"
hrgui_name_ShowWindow: .asciz "ShowWindow"
hrgui_name_UpdateWindow: .asciz "UpdateWindow"
hrgui_name_GetMessageW: .asciz "GetMessageW"
hrgui_name_TranslateMessage: .asciz "TranslateMessage"
hrgui_name_DispatchMessageW: .asciz "DispatchMessageW"
hrgui_name_SetWindowTextW: .asciz "SetWindowTextW"
hrgui_name_GetWindowTextW: .asciz "GetWindowTextW"
hrgui_name_IsWindow: .asciz "IsWindow"
hrgui_name_EnableWindow: .asciz "EnableWindow"
hrgui_name_IsWindowEnabled: .asciz "IsWindowEnabled"
hrgui_name_SendMessageW: .asciz "SendMessageW"
hrgui_name_MessageBoxW: .asciz "MessageBoxW"
hrgui_name_LoadCursorW: .asciz "LoadCursorW"
hrgui_name_GetDlgCtrlID: .asciz "GetDlgCtrlID"
hrgui_name_SetWindowPos: .asciz "SetWindowPos"
hrgui_name_IsWindowVisible: .asciz "IsWindowVisible"
hrgui_name_SetFocus: .asciz "SetFocus"
hrgui_name_CreateMenu: .asciz "CreateMenu"
hrgui_name_CreatePopupMenu: .asciz "CreatePopupMenu"
hrgui_name_AppendMenuW: .asciz "AppendMenuW"
hrgui_name_SetMenu: .asciz "SetMenu"
hrgui_name_GetMenu: .asciz "GetMenu"
hrgui_name_DrawMenuBar: .asciz "DrawMenuBar"
hrgui_name_DestroyMenu: .asciz "DestroyMenu"
hrgui_name_SetTimer: .asciz "SetTimer"
hrgui_name_KillTimer: .asciz "KillTimer"
hrgui_name_LoadImageW: .asciz "LoadImageW"
hrgui_name_GetWindowRect: .asciz "GetWindowRect"
hrgui_name_MapWindowPoints: .asciz "MapWindowPoints"
hrgui_name_SetWindowLongPtrW: .asciz "SetWindowLongPtrW"
hrgui_name_SetForegroundWindow: .asciz "SetForegroundWindow"
hrgui_name_SetActiveWindow: .asciz "SetActiveWindow"
hrgui_name_IsIconic: .asciz "IsIconic"
.align 2
hrgui_class_empty:
.byte 0,0
.align 2
hrgui_class_BUTTON:
.byte 66,0,85,0,84,0,84,0,79,0,78,0,0,0
.align 2
hrgui_class_COMBOBOX:
.byte 67,0,79,0,77,0,66,0,79,0,66,0,79,0,88,0,0,0
.align 2
hrgui_class_EDIT:
.byte 69,0,68,0,73,0,84,0,0,0
.align 2
hrgui_class_HarbourRust:
.byte 72,0,97,0,114,0,98,0,111,0,117,0,114,0,82,0,117,0,115,0,116,0,0,0
.align 2
hrgui_class_HarbourRustGui:
.byte 72,0,97,0,114,0,98,0,111,0,117,0,114,0,82,0,117,0,115,0,116,0,71,0,117,0,105,0,0,0
.align 2
hrgui_class_LISTBOX:
.byte 76,0,73,0,83,0,84,0,66,0,79,0,88,0,0,0
.align 2
hrgui_class_RICHEDIT50W:
.byte 82,0,73,0,67,0,72,0,69,0,68,0,73,0,84,0,53,0,48,0,87,0,0,0
.align 2
hrgui_class_STATIC:
.byte 83,0,84,0,65,0,84,0,73,0,67,0,0,0
.align 2
hrgui_class_SysDateTimePick32:
.byte 83,0,121,0,115,0,68,0,97,0,116,0,101,0,84,0,105,0,109,0,101,0,80,0,105,0,99,0,107,0,51,0,50,0,0,0
.align 2
hrgui_class_SysListView32:
.byte 83,0,121,0,115,0,76,0,105,0,115,0,116,0,86,0,105,0,101,0,119,0,51,0,50,0,0,0
.align 2
hrgui_class_SysMonthCal32:
.byte 83,0,121,0,115,0,77,0,111,0,110,0,116,0,104,0,67,0,97,0,108,0,51,0,50,0,0,0
.align 2
hrgui_class_SysTabControl32:
.byte 83,0,121,0,115,0,84,0,97,0,98,0,67,0,111,0,110,0,116,0,114,0,111,0,108,0,51,0,50,0,0,0
.align 2
hrgui_class_SysTreeView32:
.byte 83,0,121,0,115,0,84,0,114,0,101,0,101,0,86,0,105,0,101,0,119,0,51,0,50,0,0,0
.align 2
hrgui_class_ToolbarWindow32:
.byte 84,0,111,0,111,0,108,0,98,0,97,0,114,0,87,0,105,0,110,0,100,0,111,0,119,0,51,0,50,0,0,0
.align 2
hrgui_class_msctls_progress32:
.byte 109,0,115,0,99,0,116,0,108,0,115,0,95,0,112,0,114,0,111,0,103,0,114,0,101,0,115,0,115,0,51,0,50,0,0,0
.align 2
hrgui_class_msctls_statusbar32:
.byte 109,0,115,0,99,0,116,0,108,0,115,0,95,0,115,0,116,0,97,0,116,0,117,0,115,0,98,0,97,0,114,0,51,0,50,0,0,0
.align 2
hrgui_class_msctls_trackbar32:
.byte 109,0,115,0,99,0,116,0,108,0,115,0,95,0,116,0,114,0,97,0,99,0,107,0,98,0,97,0,114,0,51,0,50,0,0,0
.align 2
hrgui_class_msctls_updown32:
.byte 109,0,115,0,99,0,116,0,108,0,115,0,95,0,117,0,112,0,100,0,111,0,119,0,110,0,51,0,50,0,0,0
hrgui_prop_cText:
.ascii "cText"
hrgui_prop_lEnabled:
.ascii "lEnabled"
hrgui_prop_lChecked:
.ascii "lChecked"
hrgui_prop_nItemIndex:
.ascii "nItemIndex"
hrgui_prop_OnClick:
.ascii "OnClick"
.text
.Lgui_fail:
movq $1,hrgui_error(%rip)
mov $1,%eax
mov $0,%rdx
leave
ret
hrgui_init:
push %rbp
mov %rsp,%rbp
sub $192,%rsp
cmpq $1,hrgui_ready(%rip)
je .Lgui_init_ok
movq $101,hrgui_form_stage(%rip)
lea hrgui_user32(%rip),%rcx
call LoadLibraryA
test %rax,%rax
jz .Lgui_init_bad
mov %rax,96(%rsp)
movq $110,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_InvalidateRect(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_InvalidateRect(%rip)
movq $111,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_DrawTextW(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_DrawTextW(%rip)
movq $112,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_DrawFocusRect(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_DrawFocusRect(%rip)
movq $113,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_RegisterClassExW(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_RegisterClassExW(%rip)
movq $114,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_CreateWindowExW(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_CreateWindowExW(%rip)
movq $115,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_DefWindowProcW(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_DefWindowProcW(%rip)
movq $116,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_DestroyWindow(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_DestroyWindow(%rip)
movq $117,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_ShowWindow(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_ShowWindow(%rip)
movq $118,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_UpdateWindow(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_UpdateWindow(%rip)
movq $119,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_GetMessageW(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_GetMessageW(%rip)
movq $120,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_TranslateMessage(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_TranslateMessage(%rip)
movq $121,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_DispatchMessageW(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_DispatchMessageW(%rip)
movq $122,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_SetWindowTextW(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_SetWindowTextW(%rip)
movq $123,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_GetWindowTextW(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_GetWindowTextW(%rip)
movq $124,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_IsWindow(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_IsWindow(%rip)
movq $125,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_EnableWindow(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_EnableWindow(%rip)
movq $126,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_IsWindowEnabled(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_IsWindowEnabled(%rip)
movq $127,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_SendMessageW(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_SendMessageW(%rip)
movq $128,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_MessageBoxW(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_MessageBoxW(%rip)
movq $129,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_LoadCursorW(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_LoadCursorW(%rip)
movq $130,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_GetDlgCtrlID(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_GetDlgCtrlID(%rip)
movq $131,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_SetWindowPos(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_SetWindowPos(%rip)
movq $132,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_IsWindowVisible(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_IsWindowVisible(%rip)
movq $133,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_SetFocus(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_SetFocus(%rip)
movq $134,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_CreateMenu(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_CreateMenu(%rip)
movq $135,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_CreatePopupMenu(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_CreatePopupMenu(%rip)
movq $136,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_AppendMenuW(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_AppendMenuW(%rip)
movq $137,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_SetMenu(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_SetMenu(%rip)
movq $138,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_GetMenu(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_GetMenu(%rip)
movq $139,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_DrawMenuBar(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_DrawMenuBar(%rip)
movq $140,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_DestroyMenu(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_DestroyMenu(%rip)
movq $141,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_SetTimer(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_SetTimer(%rip)
movq $142,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_KillTimer(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_KillTimer(%rip)
movq $143,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_LoadImageW(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_LoadImageW(%rip)
movq $144,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_GetWindowRect(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_GetWindowRect(%rip)
movq $145,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_MapWindowPoints(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_MapWindowPoints(%rip)
movq $146,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_SetWindowLongPtrW(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_SetWindowLongPtrW(%rip)
movq $147,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_SetForegroundWindow(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_SetForegroundWindow(%rip)
movq $148,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_SetActiveWindow(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_SetActiveWindow(%rip)
movq $149,hrgui_form_stage(%rip)
mov 96(%rsp),%rcx
lea hrgui_name_IsIconic(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_api_IsIconic(%rip)
movq $150,hrgui_form_stage(%rip)
lea hrgui_kernel32(%rip),%rcx
call LoadLibraryA
test %rax,%rax
jz .Lgui_init_bad
movq $151,hrgui_form_stage(%rip)
mov %rax,%rcx
lea hrgui_module_name(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_init_bad
movq $152,hrgui_form_stage(%rip)
xor %ecx,%ecx
call *%rax
test %rax,%rax
jz .Lgui_init_bad
mov %rax,hrgui_module(%rip)
movq $0,104(%rsp)
movq $0,112(%rsp)
movq $0,120(%rsp)
movq $0,128(%rsp)
movq $0,136(%rsp)
movq $0,144(%rsp)
movq $0,152(%rsp)
movq $0,160(%rsp)
movq $0,168(%rsp)
movq $0,176(%rsp)
movl $80,104(%rsp)
lea hrgui_wndproc(%rip),%rax
mov %rax,112(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,128(%rsp)
xor %ecx,%ecx
mov $32512,%edx
call *hrgui_api_LoadCursorW(%rip)
mov %rax,144(%rsp)
movq $6,152(%rsp)
lea hrgui_class_HarbourRustGui(%rip),%rax
mov %rax,168(%rsp)
lea 104(%rsp),%rcx
movq $153,hrgui_form_stage(%rip)
call *hrgui_api_RegisterClassExW(%rip)
test %ax,%ax
jz .Lgui_init_bad
movq $1,hrgui_ready(%rip)
.Lgui_init_ok:
mov $1,%eax
leave
ret
.Lgui_init_bad:
call GetLastError
mov %eax,%eax
mov %rax,hrgui_win_error(%rip)
xor %eax,%eax
leave
ret
hrgui_common_init:
push %rbp
mov %rsp,%rbp
sub $64,%rsp
cmpq $1,hrgui_common(%rip)
je .Lgui_common_ok
lea hrgui_comctl(%rip),%rcx
call LoadLibraryA
test %rax,%rax
jz .Lgui_common_bad
mov %rax,%rcx
lea hrgui_initcommon(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_common_bad
movl $8,32(%rsp)
movl $511,36(%rsp)
lea 32(%rsp),%rcx
call *%rax
test %eax,%eax
jz .Lgui_common_bad
movq $1,hrgui_common(%rip)
.Lgui_common_ok:
mov $1,%eax
leave
ret
.Lgui_common_bad:
xor %eax,%eax
leave
ret
hrgui_wndproc:
push %rbp
mov %rsp,%rbp
sub $112,%rsp
mov %rcx,32(%rsp)
mov %rdx,40(%rsp)
mov %r8,48(%rsp)
mov %r9,56(%rsp)
cmp $312,%edx
je .Lgui_wnd_labelcolor
cmp $309,%edx
je .Lgui_wnd_labelcolor
cmp $43,%edx
je .Ltheme_button_draw
cmp $273,%edx
je .Lgui_wnd_cmd
cmp $275,%edx
je .Lgui_wnd_timer
cmp $78,%edx
je .Lgui_wnd_notify
cmp $16,%edx
je .Lgui_wnd_close
cmp $2,%edx
je .Lgui_wnd_webdestroy
cmp $5,%edx
je .Lgui_wnd_websize
cmp $130,%edx
je .Lgui_wnd_destroy
jmp .Lgui_wnd_default
.Lgui_wnd_labelcolor:
test %r9,%r9
jz .Lgui_wnd_default
mov %r9,%rcx
call *hrgui_api_GetDlgCtrlID(%rip)
test %eax,%eax
jle .Lgui_wnd_default
mov %eax,%eax
cmp hrgui_count(%rip),%rax
ja .Lgui_wnd_default
lea hrgui_handles(%rip),%r10
mov 56(%rsp),%r11
cmp %r11,-8(%r10,%rax,8)
jne .Lgui_wnd_default
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
cmp $5,%rax
je .Lgui_label_paint
cmp $3,%rax
jne .Lgui_wnd_default
.Lgui_label_paint:
call hrgui_label_init
test %eax,%eax
jz .Lgui_wnd_default
mov 48(%rsp),%rcx
mov $1,%edx
call *hrgui_label_SetBkMode(%rip)
mov $8,%ecx
call *hrgui_label_GetSysColor(%rip)
mov %eax,%edx
mov 48(%rsp),%rcx
call *hrgui_label_SetTextColor(%rip)
mov $5,%ecx
call *hrgui_label_GetSysColorBrush(%rip)
test %rax,%rax
jz .Lgui_wnd_default
leave
ret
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
mov %r9,%rcx
call *hrgui_api_GetDlgCtrlID(%rip)
test %eax,%eax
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
cmp $-177,%r10d
je .Lgui_wnd_virtualinfo
cmp $-101,%r10d
je .Lgui_wnd_browsechange
cmp $-3,%r10d
je .Lgui_wnd_browsedbl
cmp $-551,%r10d
je .Lgui_wnd_tabchange
cmp $-451,%r10d
je .Lgui_wnd_change
cmp $-759,%r10d
je .Lgui_wnd_change
cmp $-749,%r10d
je .Lgui_wnd_change
jmp .Lgui_wnd_default
.Lgui_wnd_virtualinfo:
mov %rax,%rcx
mov %r9,%rdx
call hrgui_virtual_notify
xor %eax,%eax
leave
ret
# LVN_ITEMCHANGED (NMLISTVIEW, x64): only a newly selected data row.
# Do not dispatch focus-only, deselection, header or construction events.
# The existing event pump invokes the scoped ACTION after DispatchMessage.
.Lgui_wnd_browsechange:
lea hrgui_kinds(%rip),%r10
cmpq $6,-8(%r10,%rax,8)
jne .Lgui_wnd_default
mov 32(%rsp),%r10
cmp hrgui_running(%rip),%r10
jne .Lgui_wnd_default
cmpl $0,24(%r9)
jl .Lgui_wnd_default
testl $8,40(%r9)
jz .Lgui_wnd_default
testl $2,32(%r9)
jz .Lgui_wnd_default
testl $2,36(%r9)
jnz .Lgui_wnd_default
jmp .Lgui_wnd_change
# NM_DBLCLK (NMITEMACTIVATE). For subitems outside the primary label,
# use ptAction with LVM_SUBITEMHITTEST rather than trusting iItem/iSubItem.
# Copy the hit into the pending queue and invoke only after DispatchMessage.
.Lgui_wnd_browsedbl:
lea hrgui_kinds(%rip),%r10
cmpq $6,-8(%r10,%rax,8)
jne .Lgui_wnd_default
mov 32(%rsp),%r10
cmp hrgui_running(%rip),%r10
jne .Lgui_wnd_default
lea hrgui_dblblocks(%rip),%r10
cmpq $0,-8(%r10,%rax,8)
je .Lgui_wnd_default
mov %rax,64(%rsp)
mov 44(%r9),%eax
mov %eax,72(%rsp)
mov 48(%r9),%eax
mov %eax,76(%rsp)
movl $0,80(%rsp)
movl $-1,84(%rsp)
movl $-1,88(%rsp)
movl $-1,92(%rsp)
mov (%r9),%rcx
mov $4153,%edx
xor %r8d,%r8d
lea 72(%rsp),%r9
call *hrgui_api_SendMessageW(%rip)
test %eax,%eax
js .Lgui_wnd_default
cmp %eax,84(%rsp)
jne .Lgui_wnd_default
testl $14,80(%rsp)
jz .Lgui_wnd_default
movslq 88(%rsp),%r11
test %r11,%r11
js .Lgui_wnd_default
mov 64(%rsp),%r10
lea hrgui_cols(%rip),%rcx
cmp -8(%rcx,%r10,8),%r11
jae .Lgui_wnd_default
movslq %eax,%rax
mov %rax,hrgui_dbl_pending_row(%rip)
mov %r11,hrgui_dbl_pending_col(%rip)
mov %r10,%rax
movq $2,hrgui_eventkind(%rip)
jmp .Lgui_wnd_record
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
lea hrgui_reveal_edits(%rip),%r10
cmpq $0,-8(%r10,%rax,8)
jne .Lgui_wnd_click_record
lea hrgui_blocks(%rip),%r10
cmpq $0,-8(%r10,%rax,8)
je .Lgui_wnd_default
.Lgui_wnd_click_record:
movq $0,hrgui_eventkind(%rip)
jmp .Lgui_wnd_record
.Lgui_wnd_change:
cmpq $2,hrgui_eventkind(%rip)
jne .Lgui_wnd_change_register
cmpq $0,hrgui_click(%rip)
jne .Lgui_wnd_default
.Lgui_wnd_change_register:
lea hrgui_changes(%rip),%r10
cmpq $0,-8(%r10,%rax,8)
je .Lgui_wnd_default
movq $1,hrgui_eventkind(%rip)
.Lgui_wnd_record:
mov %rax,hrgui_click(%rip)
xor %eax,%eax
leave
ret
# WM_CLOSE for the active form follows the same path as an explicit close.
# Ignore close requests sent to a suspended/disabled ancestor.
.Lgui_wnd_close:
mov 32(%rsp),%rcx
cmp hrgui_running(%rip),%rcx
je .Lgui_wnd_close_active
call *hrgui_api_IsWindowEnabled(%rip)
test %eax,%eax
jz .Lgui_wnd_close_done
jmp .Lgui_wnd_default
.Lgui_wnd_close_active:
call hrgui_close_window
.Lgui_wnd_close_done:
xor %eax,%eax
leave
ret
.Lgui_wnd_webdestroy:
call hrgui_web_on_destroy
jmp .Lgui_wnd_default
.Lgui_wnd_websize:
# SIZE_MINIMIZED carries no useful layout.
cmpq $1,48(%rsp)
je .Lgui_wnd_websize_only
mov 56(%rsp),%rax
movzwl %ax,%edx
shr $16,%rax
movzwl %ax,%r8d
mov 32(%rsp),%rcx
call hrgui_layout_size
.Lgui_wnd_websize_only:
mov 32(%rsp),%rcx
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
jae .Lgui_wnd_destroy_finish
cmp %rcx,(%r10,%rax,8)
jne .Lgui_wnd_next
movq $0,(%r10,%rax,8)
movq $0,(%r11,%rax,8)
lea hrgui_virtual_providers(%rip),%r8
movq $0,(%r8,%rax,8)
lea hrgui_reveal_edits(%rip),%r8
movq $0,(%r8,%rax,8)
lea hrgui_changes(%rip),%r8
movq $0,(%r8,%rax,8)
lea hrgui_dblblocks(%rip),%r8
movq $0,(%r8,%rax,8)
lea hrgui_parents(%rip),%r8
lea 1(%rax),%rdx
xor %r9d,%r9d
.Lgui_wnd_childscan:
cmp hrgui_count(%rip),%r9
jae .Lgui_wnd_destroy_finish
mov (%r8,%r9,8),%rcx
test %rcx,%rcx
jz .Lgui_wnd_childnext
cmpq $0,-8(%r10,%rcx,8)
jne .Lgui_wnd_childnext
movq $0,(%r10,%r9,8)
movq $0,(%r11,%r9,8)
lea hrgui_virtual_providers(%rip),%rcx
movq $0,(%rcx,%r9,8)
lea hrgui_reveal_edits(%rip),%rcx
movq $0,(%rcx,%r9,8)
lea hrgui_changes(%rip),%rcx
movq $0,(%rcx,%r9,8)
lea hrgui_dblblocks(%rip),%rcx
movq $0,(%rcx,%r9,8)
.Lgui_wnd_childnext:
inc %r9d
jmp .Lgui_wnd_childscan
.Lgui_wnd_next:
inc %eax
jmp .Lgui_wnd_scan
.Lgui_wnd_destroy_finish:
mov 32(%rsp),%rcx
mov 40(%rsp),%rdx
mov 48(%rsp),%r8
mov 56(%rsp),%r9
call *hrgui_api_DefWindowProcW(%rip)
mov %rax,64(%rsp)
call hrgui_cleanup_bitmaps
mov 64(%rsp),%rax
leave
ret
.Lgui_wnd_default:
mov 32(%rsp),%rcx
mov 40(%rsp),%rdx
mov 48(%rsp),%r8
mov 56(%rsp),%r9
call *hrgui_api_DefWindowProcW(%rip)
leave
ret
hrgui_lookup:
cmp $1,%rdi
jl .Lgui_lookup_bad
cmp hrgui_count(%rip),%rdi
ja .Lgui_lookup_bad
lea hrgui_handles(%rip),%rax
mov -8(%rax,%rdi,8),%rax
ret
.Lgui_lookup_bad:
xor %eax,%eax
ret
hrgui_utf16:
push %rbp
mov %rsp,%rbp
sub $64,%rsp
cmpq $4,(%rdi)
jne .Lgui_utf_bad
mov 8(%rdi),%r8
test %r8,%r8
jz .Lgui_utf_bad
mov -8(%r8),%r9
cmp $16380,%r9
ja .Lgui_utf_bad
test %r9,%r9
jz .Lgui_utf_empty
mov $65001,%ecx
mov $8,%edx
lea hrgui_utf(%rip),%rax
mov %rax,32(%rsp)
movq $4095,40(%rsp)
call MultiByteToWideChar
test %eax,%eax
jle .Lgui_utf_bad
lea hrgui_utf(%rip),%r10
movw $0,(%r10,%rax,2)
movw $0,2(%r10,%rax,2)
mov %r10,%rax
leave
ret
.Lgui_utf_empty:
lea hrgui_utf(%rip),%rax
movw $0,(%rax)
movw $0,2(%rax)
leave
ret
.Lgui_utf_bad:
xor %eax,%eax
leave
ret
hbc_fn_hrgui_privateformnew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
movq $1,136(%rsp)
jmp .Lform_creation
hbc_fn_hrgui_formnew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
movq $0,136(%rsp)
.Lform_creation:
movq $100,hrgui_form_stage(%rip)
movq $0,hrgui_win_error(%rip)
lea hrgui_form_argtags(%rip),%r10
mov 64(%rbp),%rax
mov %rax,0(%r10)
mov 48(%rbp),%rax
mov %rax,8(%r10)
mov 32(%rbp),%rax
mov %rax,16(%r10)
call hrgui_init
test %rax,%rax
jz .Lgui_fail
movq $202,hrgui_form_stage(%rip)
cmpq $512,hrgui_count(%rip)
jae .Lgui_fail
movq $203,hrgui_form_stage(%rip)
lea 64(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,%r8
xor %ecx,%ecx
lea hrgui_class_HarbourRustGui(%rip),%rdx
mov $0xcf0000,%r9d
movq $-2147483648,32(%rsp)
movq $-2147483648,40(%rsp)
movq $204,hrgui_form_stage(%rip)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,48(%rsp)
movq $205,hrgui_form_stage(%rip)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,56(%rsp)
movq $0,64(%rsp)
movq $0,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
movq $206,hrgui_form_stage(%rip)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_form_create_failed
movq $0,hrgui_form_stage(%rip)
movq $0,96(%rsp)
movq $0,104(%rsp)
mov hrgui_count(%rip),%rdx
lea hrgui_private_forms(%rip),%r10
mov 136(%rsp),%r11
mov %r11,(%r10,%rdx,8)
jmp hrgui_save
.Lgui_form_create_failed:
call GetLastError
mov %eax,%eax
mov %rax,hrgui_win_error(%rip)
jmp .Lgui_fail
hbc_fn_hrgui_panelnew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
movq $512,%rax
cmp %rax,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_parent_ok_panel
cmp $20,%rax
jne .Lgui_fail
.Lgui_parent_ok_panel:
lea hrgui_class_empty(%rip),%r8
xor %ecx,%ecx
lea hrgui_class_HarbourRustGui(%rip),%rdx
mov $1442840576,%r9d
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
mov %rax,32(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,40(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,48(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,56(%rsp)
mov hrgui_count(%rip),%rax
inc %rax
mov %rax,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
movq $20,104(%rsp)
jmp hrgui_save
hbc_fn_hrgui_dbtextnew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,112(%rbp)
jne .Lgui_fail
mov 120(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
movq $512,%rax
cmp %rax,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,112(%rbp)
jne .Lgui_fail
mov 120(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_parent_ok_dbtext
cmp $20,%rax
jne .Lgui_fail
.Lgui_parent_ok_dbtext:
lea 96(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,%r8
xor %ecx,%ecx
lea hrgui_class_STATIC(%rip),%rdx
mov $1342177280,%r9d
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
mov %rax,32(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,40(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,48(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,56(%rsp)
mov hrgui_count(%rip),%rax
inc %rax
mov %rax,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
movq $21,104(%rsp)
jmp hrgui_save
hbc_fn_hrgui_dbeditnew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,112(%rbp)
jne .Lgui_fail
mov 120(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
movq $512,%rax
cmp %rax,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,112(%rbp)
jne .Lgui_fail
mov 120(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_parent_ok_dbedit
cmp $20,%rax
jne .Lgui_fail
.Lgui_parent_ok_dbedit:
lea 96(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,%r8
xor %ecx,%ecx
lea hrgui_class_EDIT(%rip),%rdx
mov $1350631552,%r9d
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
mov %rax,32(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,40(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,48(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,56(%rsp)
mov hrgui_count(%rip),%rax
inc %rax
mov %rax,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
movq $22,104(%rsp)
jmp hrgui_save
hbc_fn_hrgui_dbcombonew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
movq $512,%rax
cmp %rax,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_parent_ok_dbcombo
cmp $20,%rax
jne .Lgui_fail
.Lgui_parent_ok_dbcombo:
lea hrgui_class_empty(%rip),%r8
xor %ecx,%ecx
lea hrgui_class_COMBOBOX(%rip),%rdx
mov $1344340546,%r9d
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
mov %rax,32(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,40(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,48(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,56(%rsp)
mov hrgui_count(%rip),%rax
inc %rax
mov %rax,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
movq $1,104(%rsp)
jmp hrgui_save
hbc_fn_hrgui_dbchecknew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,112(%rbp)
jne .Lgui_fail
mov 120(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
movq $512,%rax
cmp %rax,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,112(%rbp)
jne .Lgui_fail
mov 120(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_parent_ok_dbcheck
cmp $20,%rax
jne .Lgui_fail
.Lgui_parent_ok_dbcheck:
lea 96(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,%r8
xor %ecx,%ecx
lea hrgui_class_BUTTON(%rip),%rdx
mov $1342242819,%r9d
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
mov %rax,32(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,40(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,48(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,56(%rsp)
mov hrgui_count(%rip),%rax
inc %rax
mov %rax,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
movq $3,104(%rsp)
jmp hrgui_save
hbc_fn_hrgui_labelnew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,112(%rbp)
jne .Lgui_fail
mov 120(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
movq $512,%rax
cmp %rax,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,112(%rbp)
jne .Lgui_fail
mov 120(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_parent_ok_label
cmp $20,%rax
jne .Lgui_fail
.Lgui_parent_ok_label:
lea 96(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,%r8
xor %ecx,%ecx
lea hrgui_class_STATIC(%rip),%rdx
mov $1342177280,%r9d
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
mov %rax,32(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,40(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,48(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,56(%rsp)
mov hrgui_count(%rip),%rax
inc %rax
mov %rax,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
movq $5,104(%rsp)
jmp hrgui_save
hbc_fn_hrgui_maskeditnew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,112(%rbp)
jne .Lgui_fail
mov 120(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
movq $512,%rax
cmp %rax,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,112(%rbp)
jne .Lgui_fail
mov 120(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_parent_ok_maskedit
cmp $20,%rax
jne .Lgui_fail
.Lgui_parent_ok_maskedit:
lea 96(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov hrgui_count(%rip),%rcx
inc %rcx
call hrgui_mask_store
test %rax,%rax
js .Lgui_fail
mov %rax,112(%rsp)
lea hrgui_class_empty(%rip),%r8
xor %ecx,%ecx
lea hrgui_class_EDIT(%rip),%rdx
mov $1350631552,%r9d
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
mov %rax,32(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,40(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,48(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,56(%rsp)
mov hrgui_count(%rip),%rax
inc %rax
mov %rax,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
mov %rax,128(%rsp)
mov %rax,%rcx
mov $197,%edx
mov 112(%rsp),%r8
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
mov 128(%rsp),%rax
movq $19,104(%rsp)
jmp hrgui_save
# Password edit uses the same handle kind and text APIs, with ES_PASSWORD.
hbc_fn_hrgui_passwordeditnew:
mov $32,%r11d
jmp .Lgui_edit_common
hbc_fn_hrgui_editnew:
xor %r11d,%r11d
.Lgui_edit_common:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
mov %r11d,112(%rsp)
cmpq $0,112(%rbp)
jne .Lgui_fail
mov 120(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
movq $512,%rax
cmp %rax,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,112(%rbp)
jne .Lgui_fail
mov 120(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_parent_ok_edit
cmp $20,%rax
jne .Lgui_fail
.Lgui_parent_ok_edit:
lea 96(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,%r8
xor %ecx,%ecx
lea hrgui_class_EDIT(%rip),%rdx
mov $1350631552,%r9d
or 112(%rsp),%r9d
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
mov %rax,32(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,40(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,48(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,56(%rsp)
mov hrgui_count(%rip),%rax
inc %rax
mov %rax,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
movq $23,104(%rsp)
jmp hrgui_save
hbc_fn_hrgui_memonew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,112(%rbp)
jne .Lgui_fail
mov 120(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
movq $512,%rax
cmp %rax,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,112(%rbp)
jne .Lgui_fail
mov 120(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_parent_ok_memo
cmp $20,%rax
jne .Lgui_fail
.Lgui_parent_ok_memo:
lea 96(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,%r8
xor %ecx,%ecx
lea hrgui_class_EDIT(%rip),%rdx
mov $1352732740,%r9d
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
mov %rax,32(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,40(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,48(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,56(%rsp)
mov hrgui_count(%rip),%rax
inc %rax
mov %rax,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
movq $24,104(%rsp)
jmp hrgui_save
hbc_fn_hrgui_buttonnew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,112(%rbp)
jne .Lgui_fail
mov 120(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
movq $512,%rax
cmp %rax,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,112(%rbp)
jne .Lgui_fail
mov 120(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_parent_ok_button
cmp $20,%rax
jne .Lgui_fail
.Lgui_parent_ok_button:
lea 96(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,%r8
xor %ecx,%ecx
lea hrgui_class_BUTTON(%rip),%rdx
mov $1342242816,%r9d
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
mov %rax,32(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,40(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,48(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,56(%rsp)
mov hrgui_count(%rip),%rax
inc %rax
mov %rax,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
movq $4,104(%rsp)
jmp hrgui_save
hbc_fn_hrgui_checkboxnew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,112(%rbp)
jne .Lgui_fail
mov 120(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
movq $512,%rax
cmp %rax,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,112(%rbp)
jne .Lgui_fail
mov 120(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_parent_ok_checkbox
cmp $20,%rax
jne .Lgui_fail
.Lgui_parent_ok_checkbox:
lea 96(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,%r8
xor %ecx,%ecx
lea hrgui_class_BUTTON(%rip),%rdx
mov $1342242819,%r9d
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
mov %rax,32(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,40(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,48(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,56(%rsp)
mov hrgui_count(%rip),%rax
inc %rax
mov %rax,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
movq $3,104(%rsp)
jmp hrgui_save
hbc_fn_hrgui_radiobuttonnew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,112(%rbp)
jne .Lgui_fail
mov 120(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
movq $512,%rax
cmp %rax,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,112(%rbp)
jne .Lgui_fail
mov 120(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_parent_ok_radiobutton
cmp $20,%rax
jne .Lgui_fail
.Lgui_parent_ok_radiobutton:
lea 96(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,%r8
xor %ecx,%ecx
lea hrgui_class_BUTTON(%rip),%rdx
mov $1342242825,%r9d
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
mov %rax,32(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,40(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,48(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,56(%rsp)
mov hrgui_count(%rip),%rax
inc %rax
mov %rax,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
movq $3,104(%rsp)
jmp hrgui_save
hbc_fn_hrgui_groupboxnew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,112(%rbp)
jne .Lgui_fail
mov 120(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
movq $512,%rax
cmp %rax,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,112(%rbp)
jne .Lgui_fail
mov 120(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_parent_ok_groupbox
cmp $20,%rax
jne .Lgui_fail
.Lgui_parent_ok_groupbox:
lea 96(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,%r8
xor %ecx,%ecx
lea hrgui_class_BUTTON(%rip),%rdx
mov $1342177287,%r9d
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
mov %rax,32(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,40(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,48(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,56(%rsp)
mov hrgui_count(%rip),%rax
inc %rax
mov %rax,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
movq $5,104(%rsp)
jmp hrgui_save
hbc_fn_hrgui_comboboxnew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
movq $512,%rax
cmp %rax,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_parent_ok_combobox
cmp $20,%rax
jne .Lgui_fail
.Lgui_parent_ok_combobox:
lea hrgui_class_empty(%rip),%r8
xor %ecx,%ecx
lea hrgui_class_COMBOBOX(%rip),%rdx
mov $1344340483,%r9d
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
mov %rax,32(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,40(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,48(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,56(%rsp)
mov hrgui_count(%rip),%rax
inc %rax
mov %rax,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
movq $1,104(%rsp)
jmp hrgui_save
hbc_fn_hrgui_listboxnew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
movq $512,%rax
cmp %rax,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_parent_ok_listbox
cmp $20,%rax
jne .Lgui_fail
.Lgui_parent_ok_listbox:
lea hrgui_class_empty(%rip),%r8
xor %ecx,%ecx
lea hrgui_class_LISTBOX(%rip),%rdx
mov $1352728833,%r9d
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
mov %rax,32(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,40(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,48(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,56(%rsp)
mov hrgui_count(%rip),%rax
inc %rax
mov %rax,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
movq $2,104(%rsp)
jmp hrgui_save
hbc_fn_hrgui_browsenew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
call hrgui_common_init
test %rax,%rax
jz .Lgui_fail
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
movq $512,%rax
cmp %rax,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_parent_ok_browse
cmp $20,%rax
jne .Lgui_fail
.Lgui_parent_ok_browse:
lea hrgui_class_empty(%rip),%r8
xor %ecx,%ecx
lea hrgui_class_SysListView32(%rip),%rdx
mov $1350631425,%r9d
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
mov %rax,32(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,40(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,48(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,56(%rsp)
mov hrgui_count(%rip),%rax
inc %rax
mov %rax,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
movq $6,104(%rsp)
jmp hrgui_save
hbc_fn_hrgui_virtualbrowsenew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
call hrgui_common_init
test %rax,%rax
jz .Lgui_fail
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
movq $512,%rax
cmp %rax,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_parent_ok_virtualbrowse
cmp $20,%rax
jne .Lgui_fail
.Lgui_parent_ok_virtualbrowse:
lea hrgui_class_empty(%rip),%r8
xor %ecx,%ecx
lea hrgui_class_SysListView32(%rip),%rdx
mov $1350635525,%r9d
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
mov %rax,32(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,40(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,48(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,56(%rsp)
mov hrgui_count(%rip),%rax
inc %rax
mov %rax,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
mov hrgui_count(%rip),%r10
lea hrgui_virtual_modes(%rip),%r11
movq $1,(%r11,%r10,8)
movq $6,104(%rsp)
jmp hrgui_save
hbc_fn_hrgui_listviewnew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
call hrgui_common_init
test %rax,%rax
jz .Lgui_fail
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
movq $512,%rax
cmp %rax,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_parent_ok_listview
cmp $20,%rax
jne .Lgui_fail
.Lgui_parent_ok_listview:
lea hrgui_class_empty(%rip),%r8
xor %ecx,%ecx
lea hrgui_class_SysListView32(%rip),%rdx
mov $1350631425,%r9d
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
mov %rax,32(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,40(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,48(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,56(%rsp)
mov hrgui_count(%rip),%rax
inc %rax
mov %rax,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
movq $6,104(%rsp)
jmp hrgui_save
hbc_fn_hrgui_progressbarnew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
call hrgui_common_init
test %rax,%rax
jz .Lgui_fail
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
movq $512,%rax
cmp %rax,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_parent_ok_progressbar
cmp $20,%rax
jne .Lgui_fail
.Lgui_parent_ok_progressbar:
lea hrgui_class_empty(%rip),%r8
xor %ecx,%ecx
lea hrgui_class_msctls_progress32(%rip),%rdx
mov $1342177280,%r9d
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
mov %rax,32(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,40(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,48(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,56(%rsp)
mov hrgui_count(%rip),%rax
inc %rax
mov %rax,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
movq $7,104(%rsp)
jmp hrgui_save
hbc_fn_hrgui_treeviewnew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
call hrgui_common_init
test %rax,%rax
jz .Lgui_fail
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
movq $512,%rax
cmp %rax,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_parent_ok_treeview
cmp $20,%rax
jne .Lgui_fail
.Lgui_parent_ok_treeview:
lea hrgui_class_empty(%rip),%r8
xor %ecx,%ecx
lea hrgui_class_SysTreeView32(%rip),%rdx
mov $1350631431,%r9d
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
mov %rax,32(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,40(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,48(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,56(%rsp)
mov hrgui_count(%rip),%rax
inc %rax
mov %rax,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
movq $8,104(%rsp)
jmp hrgui_save
hbc_fn_hrgui_datetimepickernew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
call hrgui_common_init
test %rax,%rax
jz .Lgui_fail
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
movq $512,%rax
cmp %rax,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_parent_ok_datetimepicker
cmp $20,%rax
jne .Lgui_fail
.Lgui_parent_ok_datetimepicker:
lea hrgui_class_empty(%rip),%r8
xor %ecx,%ecx
lea hrgui_class_SysDateTimePick32(%rip),%rdx
mov $1342242816,%r9d
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
mov %rax,32(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,40(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,48(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,56(%rsp)
mov hrgui_count(%rip),%rax
inc %rax
mov %rax,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
movq $9,104(%rsp)
jmp hrgui_save
hbc_fn_hrgui_monthcalendarnew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
call hrgui_common_init
test %rax,%rax
jz .Lgui_fail
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
movq $512,%rax
cmp %rax,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_parent_ok_monthcalendar
cmp $20,%rax
jne .Lgui_fail
.Lgui_parent_ok_monthcalendar:
lea hrgui_class_empty(%rip),%r8
xor %ecx,%ecx
lea hrgui_class_SysMonthCal32(%rip),%rdx
mov $1342242816,%r9d
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
mov %rax,32(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,40(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,48(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,56(%rsp)
mov hrgui_count(%rip),%rax
inc %rax
mov %rax,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
movq $10,104(%rsp)
jmp hrgui_save
hbc_fn_hrgui_tabcontrolnew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
call hrgui_common_init
test %rax,%rax
jz .Lgui_fail
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
movq $512,%rax
cmp %rax,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_parent_ok_tabcontrol
cmp $20,%rax
jne .Lgui_fail
.Lgui_parent_ok_tabcontrol:
lea hrgui_class_empty(%rip),%r8
xor %ecx,%ecx
lea hrgui_class_SysTabControl32(%rip),%rdx
mov $1342242816,%r9d
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
mov %rax,32(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,40(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,48(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,56(%rsp)
mov hrgui_count(%rip),%rax
inc %rax
mov %rax,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
movq $11,104(%rsp)
jmp hrgui_save
hbc_fn_hrgui_bitbtnnew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,112(%rbp)
jne .Lgui_fail
mov 120(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
movq $512,%rax
cmp %rax,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,112(%rbp)
jne .Lgui_fail
mov 120(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_parent_ok_bitbtn
cmp $20,%rax
jne .Lgui_fail
.Lgui_parent_ok_bitbtn:
lea 96(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,%r8
xor %ecx,%ecx
lea hrgui_class_BUTTON(%rip),%rdx
mov $1342242816,%r9d
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
mov %rax,32(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,40(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,48(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,56(%rsp)
mov hrgui_count(%rip),%rax
inc %rax
mov %rax,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
movq $4,104(%rsp)
jmp hrgui_save
hbc_fn_hrgui_speedbtnnew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,112(%rbp)
jne .Lgui_fail
mov 120(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
movq $512,%rax
cmp %rax,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,112(%rbp)
jne .Lgui_fail
mov 120(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_parent_ok_speedbtn
cmp $20,%rax
jne .Lgui_fail
.Lgui_parent_ok_speedbtn:
lea 96(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,%r8
xor %ecx,%ecx
lea hrgui_class_BUTTON(%rip),%rdx
mov $1342242816,%r9d
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
mov %rax,32(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,40(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,48(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,56(%rsp)
mov hrgui_count(%rip),%rax
inc %rax
mov %rax,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
movq $4,104(%rsp)
jmp hrgui_save
hbc_fn_hrgui_richeditnew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $1,hrgui_rich(%rip)
je .Lgui_rich_ready
lea hrgui_richedit_dll(%rip),%rcx
call LoadLibraryA
test %rax,%rax
jz .Lgui_fail
movq $1,hrgui_rich(%rip)
.Lgui_rich_ready:
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
movq $512,%rax
cmp %rax,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_parent_ok_richedit
cmp $20,%rax
jne .Lgui_fail
.Lgui_parent_ok_richedit:
lea hrgui_class_empty(%rip),%r8
xor %ecx,%ecx
lea hrgui_class_RICHEDIT50W(%rip),%rdx
mov $1352732740,%r9d
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
mov %rax,32(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,40(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,48(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,56(%rsp)
mov hrgui_count(%rip),%rax
inc %rax
mov %rax,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
movq $16,104(%rsp)
jmp hrgui_save
hbc_fn_hrgui_dbgridnew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
call hrgui_common_init
test %rax,%rax
jz .Lgui_fail
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
movq $512,%rax
cmp %rax,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_parent_ok_dbgrid
cmp $20,%rax
jne .Lgui_fail
.Lgui_parent_ok_dbgrid:
lea hrgui_class_empty(%rip),%r8
xor %ecx,%ecx
lea hrgui_class_SysListView32(%rip),%rdx
mov $1350631425,%r9d
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
mov %rax,32(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,40(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,48(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,56(%rsp)
mov hrgui_count(%rip),%rax
inc %rax
mov %rax,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
movq $6,104(%rsp)
jmp hrgui_save
hbc_fn_hrgui_imagenew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
movq $512,%rax
cmp %rax,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_parent_ok_image
cmp $20,%rax
jne .Lgui_fail
.Lgui_parent_ok_image:
lea hrgui_class_empty(%rip),%r8
xor %ecx,%ecx
lea hrgui_class_STATIC(%rip),%rdx
mov $1342177294,%r9d
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
mov %rax,32(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,40(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,48(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,56(%rsp)
mov hrgui_count(%rip),%rax
inc %rax
mov %rax,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
movq $12,104(%rsp)
jmp hrgui_save
hbc_fn_hrgui_shapenew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
movq $512,%rax
cmp %rax,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_parent_ok_shape
cmp $20,%rax
jne .Lgui_fail
.Lgui_parent_ok_shape:
lea hrgui_class_empty(%rip),%r8
xor %ecx,%ecx
lea hrgui_class_STATIC(%rip),%rdx
mov $1342177287,%r9d
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
mov %rax,32(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,40(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,48(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,56(%rsp)
mov hrgui_count(%rip),%rax
inc %rax
mov %rax,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
movq $5,104(%rsp)
jmp hrgui_save
hbc_fn_hrgui_bevelnew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
movq $512,%rax
cmp %rax,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_parent_ok_bevel
cmp $20,%rax
jne .Lgui_fail
.Lgui_parent_ok_bevel:
lea hrgui_class_empty(%rip),%r8
xor %ecx,%ecx
lea hrgui_class_STATIC(%rip),%rdx
mov $1342177298,%r9d
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
mov %rax,32(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,40(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,48(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,56(%rsp)
mov hrgui_count(%rip),%rax
inc %rax
mov %rax,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
movq $5,104(%rsp)
jmp hrgui_save
hbc_fn_hrgui_trackbarnew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
call hrgui_common_init
test %rax,%rax
jz .Lgui_fail
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
movq $512,%rax
cmp %rax,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_parent_ok_trackbar
cmp $20,%rax
jne .Lgui_fail
.Lgui_parent_ok_trackbar:
lea hrgui_class_empty(%rip),%r8
xor %ecx,%ecx
lea hrgui_class_msctls_trackbar32(%rip),%rdx
mov $1342242817,%r9d
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
mov %rax,32(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,40(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,48(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,56(%rsp)
mov hrgui_count(%rip),%rax
inc %rax
mov %rax,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
movq $14,104(%rsp)
jmp hrgui_save
hbc_fn_hrgui_updownnew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
call hrgui_common_init
test %rax,%rax
jz .Lgui_fail
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
movq $512,%rax
cmp %rax,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_parent_ok_updown
cmp $20,%rax
jne .Lgui_fail
.Lgui_parent_ok_updown:
lea hrgui_class_empty(%rip),%r8
xor %ecx,%ecx
lea hrgui_class_msctls_updown32(%rip),%rdx
mov $1342242816,%r9d
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
mov %rax,32(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,40(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,48(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,56(%rsp)
mov hrgui_count(%rip),%rax
inc %rax
mov %rax,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
movq $15,104(%rsp)
jmp hrgui_save
hrgui_save:
mov hrgui_count(%rip),%rdx
lea hrgui_handles(%rip),%r10
mov %rax,(%r10,%rdx,8)
lea hrgui_parents(%rip),%r10
mov 96(%rsp),%rax
mov %rax,(%r10,%rdx,8)
lea hrgui_kinds(%rip),%r10
mov 104(%rsp),%rax
mov %rax,(%r10,%rdx,8)
inc %rdx
mov %rdx,hrgui_count(%rip)
mov %rdx,120(%rsp)
mov %rdx,%rcx
call hrgui_attach_pending
cmpq $0,hrgui_theme(%rip)
jne .Ltheme_save_apply
mov 120(%rsp),%rcx
call hrgui_theme_effective
test %rax,%rax
jz .Ltheme_save_done
.Ltheme_save_apply:
mov 120(%rsp),%rcx
call hrgui_theme_apply
.Ltheme_save_done:
mov 120(%rsp),%rdx
xor %eax,%eax
leave
ret
hbc_fn_hrgui_formshow:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $0,%rdi
jne .Lgui_fail
mov %rax,%rcx
mov $5,%edx
mov 40(%rbp),%r10
lea hrgui_show_mode(%rip),%r11
cmpq $3,-8(%r11,%r10,8)
jne .Lgui_show_mode_ready
mov $3,%edx
.Lgui_show_mode_ready:
call *hrgui_api_ShowWindow(%rip)
mov $1,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_formhide:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $0,%rdi
jne .Lgui_fail
mov %rax,%rcx
mov $0,%edx
call *hrgui_api_ShowWindow(%rip)
mov $1,%eax
mov $0,%rdx
leave
ret
# Win32 modal contract: re-enable the previously enabled owner BEFORE
# destroying its modal. If destruction fails restore the disabled state.
# rcx = live HWND, returns BOOL. Do not close a disabled non-active ancestor.
hrgui_close_window:
push %rbp
mov %rsp,%rbp
sub $64,%rsp
mov %rcx,32(%rsp)
movq $0,40(%rsp)
cmp hrgui_running(%rip),%rcx
je .Lgui_close_active
call *hrgui_api_IsWindowEnabled(%rip)
test %eax,%eax
jz .Lgui_close_rejected
jmp .Lgui_close_destroy
.Lgui_close_active:
cmpq $0,hrgui_modal_owner_enabled(%rip)
je .Lgui_close_destroy
mov hrgui_modal_owner(%rip),%rcx
test %rcx,%rcx
jz .Lgui_close_destroy
call *hrgui_api_IsWindow(%rip)
test %eax,%eax
jz .Lgui_close_destroy
mov hrgui_modal_owner(%rip),%rcx
mov %rcx,40(%rsp)
mov $1,%edx
call *hrgui_api_EnableWindow(%rip)
.Lgui_close_destroy:
mov 32(%rsp),%rcx
call *hrgui_api_DestroyWindow(%rip)
test %eax,%eax
jnz .Lgui_close_success
mov 40(%rsp),%rcx
test %rcx,%rcx
jz .Lgui_close_rejected
xor %edx,%edx
call *hrgui_api_EnableWindow(%rip)
.Lgui_close_rejected:
xor %eax,%eax
leave
ret
.Lgui_close_success:
mov $1,%eax
leave
ret
hbc_fn_hrgui_formclose:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $0,%rdi
jne .Lgui_fail
mov %rax,%rcx
call hrgui_close_window
test %rax,%rax
jz .Lgui_fail
call hrgui_cleanup_bitmaps
mov $1,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_formdestroy:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $0,%rdi
jne .Lgui_fail
mov %rax,%rcx
call hrgui_close_window
test %rax,%rax
jz .Lgui_fail
call hrgui_cleanup_bitmaps
mov $1,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_formrun:
push %rbp
mov %rsp,%rbp
sub $240,%rsp
cmpq $0,hrgui_running(%rip)
jne .Lgui_fail
movq $0,168(%rsp)
jmp hrgui_run_common
hbc_fn_hrgui_formshowmodal:
push %rbp
mov %rsp,%rbp
sub $240,%rsp
movq $1,168(%rsp)
jmp hrgui_run_common
hrgui_run_common:
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $0,%rdi
jne .Lgui_fail
mov %rax,96(%rsp)
mov hrgui_running(%rip),%r10
cmp %rax,%r10
je .Lgui_fail
mov %r10,160(%rsp)
movq $0,176(%rsp)
movq $0,200(%rsp)
mov hrgui_modal_owner(%rip),%r11
mov %r11,184(%rsp)
mov hrgui_modal_owner_enabled(%rip),%r11
mov %r11,192(%rsp)
mov hrgui_dbl_active(%rip),%r11
mov %r11,208(%rsp)
mov hrgui_dbl_row(%rip),%r11
mov %r11,216(%rsp)
mov hrgui_dbl_col(%rip),%r11
mov %r11,224(%rsp)
movq $0,hrgui_dbl_active(%rip)
mov %rax,hrgui_running(%rip)
mov %r10,hrgui_modal_owner(%rip)
movq $0,hrgui_modal_owner_enabled(%rip)
test %r10,%r10
jz .Lgui_loop_show
# Associate the top-level dialog with its immediate owner at activation,
# even if the dialog was created long before opening it.
mov 96(%rsp),%rcx
mov $-8,%edx
mov 160(%rsp),%r8
call *hrgui_api_SetWindowLongPtrW(%rip)
mov 160(%rsp),%rcx
call *hrgui_api_IsWindowVisible(%rip)
mov %eax,%eax
mov %rax,200(%rsp)
mov 160(%rsp),%rcx
call *hrgui_api_IsWindowEnabled(%rip)
mov %eax,%eax
mov %rax,176(%rsp)
mov %rax,hrgui_modal_owner_enabled(%rip)
mov 160(%rsp),%rcx
xor %edx,%edx
call *hrgui_api_EnableWindow(%rip)
.Lgui_loop_show:
cmpq $0,hrgui_quit_pending(%rip)
jne .Lgui_loop_abort
mov 96(%rsp),%rcx
mov $5,%edx
mov 40(%rbp),%r10
lea hrgui_show_mode(%rip),%r11
cmpq $3,-8(%r11,%r10,8)
jne .Lgui_loop_show_mode_ready
mov $3,%edx
.Lgui_loop_show_mode_ready:
call *hrgui_api_ShowWindow(%rip)
mov 96(%rsp),%rcx
call *hrgui_api_UpdateWindow(%rip)
.Lgui_loop:
cmpq $0,hrgui_quit_pending(%rip)
jne .Lgui_loop_abort
mov 96(%rsp),%rcx
call *hrgui_api_IsWindow(%rip)
test %eax,%eax
jz .Lgui_loop_done
lea 104(%rsp),%rcx
xor %edx,%edx
xor %r8d,%r8d
xor %r9d,%r9d
call *hrgui_api_GetMessageW(%rip)
test %eax,%eax
jle .Lgui_loop_abort
lea 104(%rsp),%rcx
call *hrgui_api_TranslateMessage(%rip)
lea 104(%rsp),%rcx
call *hrgui_api_DispatchMessageW(%rip)
mov hrgui_click(%rip),%rax
movq $0,hrgui_click(%rip)
test %rax,%rax
jz .Lgui_loop
lea hrgui_handles(%rip),%r10
cmpq $0,-8(%r10,%rax,8)
je .Lgui_loop
cmpq $2,hrgui_eventkind(%rip)
je .Lgui_loop_dbl
cmpq $0,hrgui_eventkind(%rip)
jne .Lgui_loop_change
lea hrgui_reveal_edits(%rip),%r10
mov -8(%r10,%rax,8),%rdi
test %rdi,%rdi
jz .Lgui_loop_normal_click
call hrgui_reveal_click
jmp .Lgui_loop
.Lgui_loop_normal_click:
lea hrgui_blocks(%rip),%r10
jmp .Lgui_loop_block
.Lgui_loop_change:
lea hrgui_changes(%rip),%r10
.Lgui_loop_block:
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_loop
movq $0,hrgui_dbl_active(%rip)
call hrgui_invoke_event
jmp .Lgui_loop
.Lgui_loop_dbl:
lea hrgui_dblblocks(%rip),%r10
mov -8(%r10,%rax,8),%r11
test %r11,%r11
jz .Lgui_loop
# The message is consumed. Any nested dialog can process its own events.
mov %rax,hrgui_dbl_active(%rip)
mov hrgui_dbl_pending_row(%rip),%rax
mov %rax,hrgui_dbl_row(%rip)
mov hrgui_dbl_pending_col(%rip),%rax
mov %rax,hrgui_dbl_col(%rip)
mov %r11,%rax
call hrgui_invoke_event
movq $0,hrgui_dbl_active(%rip)
jmp .Lgui_loop
# WM_QUIT or GetMessage error is a request to unwind ALL nested loops.
# Do not consume the quit in the child and leave the root waiting forever.
.Lgui_loop_abort:
movq $1,hrgui_quit_pending(%rip)
mov 96(%rsp),%rcx
call *hrgui_api_IsWindow(%rip)
test %eax,%eax
jz .Lgui_loop_done
mov 96(%rsp),%rcx
call hrgui_close_window
.Lgui_loop_done:
mov 208(%rsp),%rax
mov %rax,hrgui_dbl_active(%rip)
mov 216(%rsp),%rax
mov %rax,hrgui_dbl_row(%rip)
mov 224(%rsp),%rax
mov %rax,hrgui_dbl_col(%rip)
mov 184(%rsp),%rax
mov %rax,hrgui_modal_owner(%rip)
mov 192(%rsp),%rax
mov %rax,hrgui_modal_owner_enabled(%rip)
mov 160(%rsp),%rax
mov %rax,hrgui_running(%rip)
test %rax,%rax
jz .Lgui_loop_result
mov %rax,%rcx
call *hrgui_api_IsWindow(%rip)
test %eax,%eax
jz .Lgui_loop_result
mov 160(%rsp),%rcx
mov 176(%rsp),%rdx
call *hrgui_api_EnableWindow(%rip)
cmpq $0,hrgui_quit_pending(%rip)
jne .Lgui_loop_result
cmpq $0,176(%rsp)
je .Lgui_loop_result
cmpq $0,200(%rsp)
je .Lgui_loop_result
# Restore the prior visible form if it was hidden/minimized and bring it
# forward without changing its normal/maximized layout unnecessarily.
mov 160(%rsp),%rcx
call *hrgui_api_IsIconic(%rip)
test %eax,%eax
jz .Lgui_loop_check_visible
mov 160(%rsp),%rcx
mov $9,%edx
call *hrgui_api_ShowWindow(%rip)
jmp .Lgui_loop_activate_owner
.Lgui_loop_check_visible:
mov 160(%rsp),%rcx
call *hrgui_api_IsWindowVisible(%rip)
test %eax,%eax
jnz .Lgui_loop_activate_owner
mov 160(%rsp),%rcx
mov $5,%edx
call *hrgui_api_ShowWindow(%rip)
.Lgui_loop_activate_owner:
mov 160(%rsp),%rcx
call *hrgui_api_SetActiveWindow(%rip)
mov 160(%rsp),%rcx
call *hrgui_api_SetForegroundWindow(%rip)
mov 160(%rsp),%rcx
call *hrgui_api_UpdateWindow(%rip)
.Lgui_loop_result:
call hrgui_cleanup_bitmaps
cmpq $0,168(%rsp)
je .Lgui_loop_nil
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
lea hrgui_results(%rip),%r10
mov -8(%r10,%rdi,8),%rdx
xor %eax,%eax
leave
ret
.Lgui_loop_nil:
mov $1,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_formresult:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
cmp $1,%rdi
jl .Lgui_fail
cmp hrgui_count(%rip),%rdi
ja .Lgui_fail
lea hrgui_kinds(%rip),%r10
cmpq $0,-8(%r10,%rdi,8)
jne .Lgui_fail
lea hrgui_results(%rip),%r10
mov -8(%r10,%rdi,8),%rdx
xor %eax,%eax
leave
ret
hbc_fn_hrgui_endmodal:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $0,%rdi
jne .Lgui_fail
cmp hrgui_running(%rip),%rax
jne .Lgui_fail
mov %rax,96(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
lea hrgui_results(%rip),%r10
mov %rax,-8(%r10,%rdi,8)
mov 96(%rsp),%rcx
call hrgui_close_window
test %rax,%rax
jz .Lgui_fail
mov $1,%eax
mov $0,%rdx
leave
ret
# Event value: aligned code address, or a compiler-owned aligned
# descriptor {code, owner-rbp} tagged with bit 0. Scoped descriptors can
# only be constructed at direct native registration sites.
hrgui_invoke_event:
test $1,%rax
jz .Lgui_event_plain
and $-2,%rax
mov 8(%rax),%r10
mov (%rax),%rax
jmp *%rax
.Lgui_event_plain:
xor %r10d,%r10d
jmp *%rax

# Called from the common owner epilogue BEFORE freeing locals. Clear
# every registry reference to this activation; no callbacks survive a
# frame exit, even if its form is still alive or registration was replaced.
# Input r10=owner frame. No heap allocation, no native calls.
hrgui_detach_frame:
lea hrgui_blocks(%rip),%r8
lea hrgui_changes(%rip),%r9
lea hrgui_dblblocks(%rip),%r11
xor %ecx,%ecx
.Lgui_detach_next:
cmp hrgui_count(%rip),%rcx
jae .Lgui_detach_done
mov (%r8,%rcx,8),%rax
test $1,%rax
jz .Lgui_detach_change
and $-2,%rax
cmp %r10,8(%rax)
jne .Lgui_detach_change
movq $0,(%r8,%rcx,8)
.Lgui_detach_change:
mov (%r9,%rcx,8),%rax
test $1,%rax
jz .Lgui_detach_dbl
and $-2,%rax
cmp %r10,8(%rax)
jne .Lgui_detach_dbl
movq $0,(%r9,%rcx,8)
.Lgui_detach_dbl:
mov (%r11,%rcx,8),%rax
test $1,%rax
jz .Lgui_detach_advance
and $-2,%rax
cmp %r10,8(%rax)
jne .Lgui_detach_advance
movq $0,(%r11,%rcx,8)
.Lgui_detach_advance:
lea hrgui_virtual_providers(%rip),%rax
mov (%rax,%rcx,8),%rdx
test $1,%rdx
jz .Lgui_detach_virtual_done
and $-2,%rdx
cmp %r10,8(%rdx)
jne .Lgui_detach_virtual_done
movq $0,(%rax,%rcx,8)
.Lgui_detach_virtual_done:
inc %rcx
jmp .Lgui_detach_next
.Lgui_detach_done:
ret

hbc_fn_hrgui_onevent:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $4,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
cmpq $7,-8(%rax)
jne .Lgui_event_change
cmpb $79,0(%rax)
jne .Lgui_event_change
cmpb $110,1(%rax)
jne .Lgui_event_change
cmpb $67,2(%rax)
jne .Lgui_event_change
cmpb $108,3(%rax)
jne .Lgui_event_change
cmpb $105,4(%rax)
jne .Lgui_event_change
cmpb $99,5(%rax)
jne .Lgui_event_change
cmpb $107,6(%rax)
jne .Lgui_event_change
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rax
cmp $4,%rax
je .Lgui_event_click
cmp $3,%rax
jne .Lgui_fail
.Lgui_event_click:
lea hrgui_reveal_edits(%rip),%r10
cmpq $0,-8(%r10,%rdi,8)
jne .Lgui_fail
lea hrgui_blocks(%rip),%r10
jmp .Lgui_event_install
.Lgui_event_change:
cmpq $4,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
cmpq $8,-8(%rax)
jne .Lgui_event_dbl
cmpb $79,0(%rax)
jne .Lgui_event_dbl
cmpb $110,1(%rax)
jne .Lgui_event_dbl
cmpb $67,2(%rax)
jne .Lgui_event_dbl
cmpb $104,3(%rax)
jne .Lgui_event_dbl
cmpb $97,4(%rax)
jne .Lgui_event_dbl
cmpb $110,5(%rax)
jne .Lgui_event_dbl
cmpb $103,6(%rax)
jne .Lgui_event_dbl
cmpb $101,7(%rax)
jne .Lgui_event_dbl
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rax
cmp $0,%rax
je .Lgui_fail
cmp $13,%rax
je .Lgui_fail
cmp $17,%rax
je .Lgui_fail
lea hrgui_changes(%rip),%r10
jmp .Lgui_event_install
.Lgui_event_dbl:
cmpq $4,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
cmpq $10,-8(%rax)
jne .Lgui_event_timer
cmpl $0x62446e4f,(%rax) # OnDb
jne .Lgui_event_timer
cmpl $0x696c436c,4(%rax) # lCli
jne .Lgui_event_timer
cmpw $0x6b63,8(%rax)
jne .Lgui_event_timer
mov 72(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
cmpq $6,-8(%r10,%rdi,8)
jne .Lgui_fail
lea hrgui_dblblocks(%rip),%r10
jmp .Lgui_event_install
.Lgui_event_timer:
cmpq $4,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
cmpq $7,-8(%rax)
jne .Lgui_fail
cmpb $79,0(%rax)
jne .Lgui_fail
cmpb $110,1(%rax)
jne .Lgui_fail
cmpb $84,2(%rax)
jne .Lgui_fail
cmpb $105,3(%rax)
jne .Lgui_fail
cmpb $109,4(%rax)
jne .Lgui_fail
cmpb $101,5(%rax)
jne .Lgui_fail
cmpb $114,6(%rax)
jne .Lgui_fail
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
cmpq $13,-8(%r10,%rdi,8)
jne .Lgui_fail
lea hrgui_blocks(%rip),%r10
.Lgui_event_install:
cmpq $7,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
test %rax,%rax
jz .Lgui_fail
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rcx
mov %rax,-8(%r10,%rcx,8)
mov $1,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_setprop:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
cmpq $4,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
cmpq $5,-8(%rax)
jne .Lgui_set_enabled
cmpb $99,0(%rax)
jne .Lgui_set_enabled
cmpb $84,1(%rax)
jne .Lgui_set_enabled
cmpb $101,2(%rax)
jne .Lgui_set_enabled
cmpb $120,3(%rax)
jne .Lgui_set_enabled
cmpb $116,4(%rax)
jne .Lgui_set_enabled
lea 32(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,%rdx
mov 96(%rsp),%rcx
call *hrgui_api_SetWindowTextW(%rip)
mov $1,%eax
mov $0,%rdx
leave
ret
.Lgui_set_enabled:
cmpq $4,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
cmpq $12,-8(%rax)
jne .Lgui_set_enabled_legacy
cmpb $110,0(%rax)
jne .Lgui_set_enabled_legacy
cmpb $66,1(%rax)
jne .Lgui_set_enabled_legacy
cmpb $117,2(%rax)
jne .Lgui_set_enabled_legacy
cmpb $116,3(%rax)
jne .Lgui_set_enabled_legacy
cmpb $116,4(%rax)
jne .Lgui_set_enabled_legacy
cmpb $111,5(%rax)
jne .Lgui_set_enabled_legacy
cmpb $110,6(%rax)
jne .Lgui_set_enabled_legacy
cmpb $83,7(%rax)
jne .Lgui_set_enabled_legacy
cmpb $116,8(%rax)
jne .Lgui_set_enabled_legacy
cmpb $121,9(%rax)
jne .Lgui_set_enabled_legacy
cmpb $108,10(%rax)
jne .Lgui_set_enabled_legacy
cmpb $101,11(%rax)
jne .Lgui_set_enabled_legacy
mov 72(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
cmpq $4,-8(%r10,%rdi,8)
jne .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmp $2,%rax
ja .Lgui_fail
lea hrgui_button_styles(%rip),%r10
mov %rax,-8(%r10,%rdi,8)
mov 96(%rsp),%rcx
xor %edx,%edx
mov $1,%r8d
call *hrgui_api_InvalidateRect(%rip)
mov $1,%eax
xor %edx,%edx
leave
ret
.Lgui_set_enabled_legacy:
cmpq $4,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
cmpq $8,-8(%rax)
jne .Lgui_set_checked
cmpb $108,0(%rax)
jne .Lgui_set_checked
cmpb $69,1(%rax)
jne .Lgui_set_checked
cmpb $110,2(%rax)
jne .Lgui_set_checked
cmpb $97,3(%rax)
jne .Lgui_set_checked
cmpb $98,4(%rax)
jne .Lgui_set_checked
cmpb $108,5(%rax)
jne .Lgui_set_checked
cmpb $101,6(%rax)
jne .Lgui_set_checked
cmpb $100,7(%rax)
jne .Lgui_set_checked
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
lea hrgui_kinds(%rip),%rax
cmpq $13,-8(%rax,%rdi,8)
je .Lgui_timer_enabled_set
cmpq $3,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdx
mov 96(%rsp),%rcx
call *hrgui_api_EnableWindow(%rip)
mov $1,%eax
mov $0,%rdx
leave
ret
.Lgui_set_checked:
cmpq $4,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
cmpq $8,-8(%rax)
jne .Lgui_set_index
cmpb $108,0(%rax)
jne .Lgui_set_index
cmpb $67,1(%rax)
jne .Lgui_set_index
cmpb $104,2(%rax)
jne .Lgui_set_index
cmpb $101,3(%rax)
jne .Lgui_set_index
cmpb $99,4(%rax)
jne .Lgui_set_index
cmpb $107,5(%rax)
jne .Lgui_set_index
cmpb $101,6(%rax)
jne .Lgui_set_index
cmpb $100,7(%rax)
jne .Lgui_set_index
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $3,%rdi
jne .Lgui_fail
cmpq $3,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%r8
mov 96(%rsp),%rcx
mov $241,%edx
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
mov $1,%eax
mov $0,%rdx
leave
ret
.Lgui_set_index:
cmpq $4,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
cmpq $10,-8(%rax)
jne .Lgui_set_extra
cmpb $110,0(%rax)
jne .Lgui_set_extra
cmpb $73,1(%rax)
jne .Lgui_set_extra
cmpb $116,2(%rax)
jne .Lgui_set_extra
cmpb $101,3(%rax)
jne .Lgui_set_extra
cmpb $109,4(%rax)
jne .Lgui_set_extra
cmpb $73,5(%rax)
jne .Lgui_set_extra
cmpb $110,6(%rax)
jne .Lgui_set_extra
cmpb $100,7(%rax)
jne .Lgui_set_extra
cmpb $101,8(%rax)
jne .Lgui_set_extra
cmpb $120,9(%rax)
jne .Lgui_set_extra
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rax
cmp $1,%rax
je .Lgui_set_comboindex
cmp $2,%rax
jne .Lgui_fail
mov $390,%edx
jmp .Lgui_set_idx_common
.Lgui_set_comboindex:
mov $334,%edx
.Lgui_set_idx_common:
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%r8
dec %r8
mov 96(%rsp),%rcx
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
mov $1,%eax
mov $0,%rdx
leave
ret
.Lgui_set_extra:
cmpq $4,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
cmpq $8,-8(%rax)
jne .Lgui_set_interval
cmpb $108,0(%rax)
jne .Lgui_set_interval
cmpb $86,1(%rax)
jne .Lgui_set_interval
cmpb $105,2(%rax)
jne .Lgui_set_interval
cmpb $115,3(%rax)
jne .Lgui_set_interval
cmpb $105,4(%rax)
jne .Lgui_set_interval
cmpb $98,5(%rax)
jne .Lgui_set_interval
cmpb $108,6(%rax)
jne .Lgui_set_interval
cmpb $101,7(%rax)
jne .Lgui_set_interval
cmpq $3,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,104(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
lea hrgui_page_hidden(%rip),%r10
xor %eax,%eax
cmpq $0,104(%rsp)
sete %al
mov %rax,-8(%r10,%rdi,8)
lea hrgui_page_owner(%rip),%r10
mov -8(%r10,%rdi,8),%rcx
test %rcx,%rcx
jz .Lgui_vis_direct
call hrgui_apply_pages
jmp .Lgui_vis_done
.Lgui_vis_direct:
mov 104(%rsp),%rax
xor %edx,%edx
test %rax,%rax
jz .Lgui_vis_set
mov $5,%edx
.Lgui_vis_set:
mov 96(%rsp),%rcx
call *hrgui_api_ShowWindow(%rip)
.Lgui_vis_done:
mov $1,%eax
mov $0,%rdx
leave
ret
.Lgui_set_interval:
cmpq $4,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
cmpq $9,-8(%rax)
jne .Lgui_set_geometry
cmpb $110,0(%rax)
jne .Lgui_set_geometry
cmpb $73,1(%rax)
jne .Lgui_set_geometry
cmpb $110,2(%rax)
jne .Lgui_set_geometry
cmpb $116,3(%rax)
jne .Lgui_set_geometry
cmpb $101,4(%rax)
jne .Lgui_set_geometry
cmpb $114,5(%rax)
jne .Lgui_set_geometry
cmpb $118,6(%rax)
jne .Lgui_set_geometry
cmpb $97,7(%rax)
jne .Lgui_set_geometry
cmpb $108,8(%rax)
jne .Lgui_set_geometry
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
cmpq $13,-8(%r10,%rdi,8)
jne .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmp $10,%rax
jl .Lgui_fail
cmp $2147483647,%rax
ja .Lgui_fail
lea hrgui_interval(%rip),%r10
mov %rax,-8(%r10,%rdi,8)
lea hrgui_timer_on(%rip),%r10
cmpq $0,-8(%r10,%rdi,8)
je .Lgui_timer_prop_done
mov 96(%rsp),%rcx
mov %rdi,%rdx
mov %rax,%r8
xor %r9d,%r9d
call *hrgui_api_SetTimer(%rip)
test %rax,%rax
jz .Lgui_fail
.Lgui_timer_prop_done:
mov $1,%eax
mov $0,%rdx
leave
ret
.Lgui_timer_enabled_set:
cmpq $3,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdx
test %rax,%rax
jz .Lgui_timer_stop_prop
lea hrgui_interval(%rip),%r10
mov -8(%r10,%rdx,8),%r8
mov 96(%rsp),%rcx
xor %r9d,%r9d
call *hrgui_api_SetTimer(%rip)
test %rax,%rax
jz .Lgui_fail
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdx
lea hrgui_timer_on(%rip),%r10
movq $1,-8(%r10,%rdx,8)
mov $1,%eax
mov $0,%rdx
leave
ret
.Lgui_timer_stop_prop:
mov 96(%rsp),%rcx
call *hrgui_api_KillTimer(%rip)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdx
lea hrgui_timer_on(%rip),%r10
movq $0,-8(%r10,%rdx,8)
mov $1,%eax
mov $0,%rdx
leave
ret
.Lgui_set_geometry:
cmpq $4,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
cmpq $5,-8(%rax)
jne .Lgui_set_geo_1
cmpb $110,0(%rax)
jne .Lgui_set_geo_1
cmpb $76,1(%rax)
jne .Lgui_set_geo_1
cmpb $101,2(%rax)
jne .Lgui_set_geo_1
cmpb $102,3(%rax)
jne .Lgui_set_geo_1
cmpb $116,4(%rax)
jne .Lgui_set_geo_1
movq $0,104(%rsp)
jmp .Lgui_set_geo_rect
.Lgui_set_geo_1:
cmpq $4,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
cmpq $4,-8(%rax)
jne .Lgui_set_geo_2
cmpb $110,0(%rax)
jne .Lgui_set_geo_2
cmpb $84,1(%rax)
jne .Lgui_set_geo_2
cmpb $111,2(%rax)
jne .Lgui_set_geo_2
cmpb $112,3(%rax)
jne .Lgui_set_geo_2
movq $1,104(%rsp)
jmp .Lgui_set_geo_rect
.Lgui_set_geo_2:
cmpq $4,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
cmpq $6,-8(%rax)
jne .Lgui_set_geo_3
cmpb $110,0(%rax)
jne .Lgui_set_geo_3
cmpb $87,1(%rax)
jne .Lgui_set_geo_3
cmpb $105,2(%rax)
jne .Lgui_set_geo_3
cmpb $100,3(%rax)
jne .Lgui_set_geo_3
cmpb $116,4(%rax)
jne .Lgui_set_geo_3
cmpb $104,5(%rax)
jne .Lgui_set_geo_3
movq $2,104(%rsp)
jmp .Lgui_set_geo_rect
.Lgui_set_geo_3:
cmpq $4,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
cmpq $7,-8(%rax)
jne .Lgui_set_serial
cmpb $110,0(%rax)
jne .Lgui_set_serial
cmpb $72,1(%rax)
jne .Lgui_set_serial
cmpb $101,2(%rax)
jne .Lgui_set_serial
cmpb $105,3(%rax)
jne .Lgui_set_serial
cmpb $103,4(%rax)
jne .Lgui_set_serial
cmpb $104,5(%rax)
jne .Lgui_set_serial
cmpb $116,6(%rax)
jne .Lgui_set_serial
movq $3,104(%rsp)
jmp .Lgui_set_geo_rect
.Lgui_set_geo_rect:
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
cmpq $13,-8(%r10,%rdi,8)
je .Lgui_fail
cmpq $17,-8(%r10,%rdi,8)
je .Lgui_fail
mov 96(%rsp),%rcx
lea 112(%rsp),%rdx
call *hrgui_api_GetWindowRect(%rip)
test %rax,%rax
jz .Lgui_fail
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
lea hrgui_parents(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
test %rdi,%rdi
jz .Lgui_set_geo_mapped
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,%rdx
xor %ecx,%ecx
lea 112(%rsp),%r8
mov $2,%r9d
call *hrgui_api_MapWindowPoints(%rip)
.Lgui_set_geo_mapped:
mov 112(%rsp),%eax
sub %eax,120(%rsp)
mov 116(%rsp),%eax
sub %eax,124(%rsp)
mov 104(%rsp),%rax
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdx
cmp $2,%rax
jb .Lgui_geo_write
cmp $1,%rdx
jl .Lgui_fail
.Lgui_geo_write:
mov %edx,112(%rsp,%rax,4)
mov 96(%rsp),%rcx
xor %edx,%edx
movslq 112(%rsp),%r8
movslq 116(%rsp),%r9
movslq 120(%rsp),%rax
mov %rax,32(%rsp)
movslq 124(%rsp),%rax
mov %rax,40(%rsp)
movq $20,48(%rsp)
call *hrgui_api_SetWindowPos(%rip)
test %rax,%rax
jz .Lgui_fail
mov $1,%eax
mov $0,%rdx
leave
ret
.Lgui_set_serial:
cmpq $4,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
cmpq $6,-8(%rax)
jne .Lgui_set_tabs
cmpb $97,0(%rax)
jne .Lgui_set_tabs
cmpb $73,1(%rax)
jne .Lgui_set_tabs
cmpb $116,2(%rax)
jne .Lgui_set_tabs
cmpb $101,3(%rax)
jne .Lgui_set_tabs
cmpb $109,4(%rax)
jne .Lgui_set_tabs
cmpb $115,5(%rax)
jne .Lgui_set_tabs
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rax
cmp $1,%rax
je .Lgui_serial_combo
cmp $2,%rax
jne .Lgui_fail
movq $388,104(%rsp)
movq $384,112(%rsp)
jmp .Lgui_serial_prepare
.Lgui_serial_combo:
movq $331,104(%rsp)
movq $323,112(%rsp)
jmp .Lgui_serial_prepare
.Lgui_set_tabs:
cmpq $4,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
cmpq $5,-8(%rax)
jne .Lgui_set_mask
cmpb $97,0(%rax)
jne .Lgui_set_mask
cmpb $84,1(%rax)
jne .Lgui_set_mask
cmpb $97,2(%rax)
jne .Lgui_set_mask
cmpb $98,3(%rax)
jne .Lgui_set_mask
cmpb $115,4(%rax)
jne .Lgui_set_mask
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
cmpq $11,-8(%r10,%rdi,8)
jne .Lgui_fail
movq $4873,104(%rsp)
movq $4926,112(%rsp)
.Lgui_serial_prepare:
lea 32(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,120(%rsp)
mov 96(%rsp),%rcx
mov 104(%rsp),%rdx
xor %r8d,%r8d
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
mov 120(%rsp),%rax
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
xor %r8d,%r8d
call *hrgui_api_SendMessageW(%rip)
test %eax,%eax
js .Lgui_fail
jmp .Lgui_serial_continue
.Lgui_serial_tab:
lea hrgui_tab_scratch(%rip),%r9
movq $1,(%r9)
movq $0,8(%r9)
mov %rax,16(%r9)
movq $0,24(%r9)
movq $0,32(%r9)
mov 96(%rsp),%rcx
mov $4926,%edx
mov 128(%rsp),%r8
call *hrgui_api_SendMessageW(%rip)
test %eax,%eax
js .Lgui_fail
.Lgui_serial_continue:
incq 128(%rsp)
cmpq $0,120(%rsp)
jne .Lgui_serial_next
.Lgui_serial_done:
cmpq $4926,112(%rsp)
jne .Lgui_serial_ret
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rcx
call hrgui_apply_pages
.Lgui_serial_ret:
mov $1,%eax
mov $0,%rdx
leave
ret
.Lgui_set_mask:
cmpq $4,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
cmpq $9,-8(%rax)
jne .Lgui_fail
cmpb $99,0(%rax)
jne .Lgui_fail
cmpb $69,1(%rax)
jne .Lgui_fail
cmpb $100,2(%rax)
jne .Lgui_fail
cmpb $105,3(%rax)
jne .Lgui_fail
cmpb $116,4(%rax)
jne .Lgui_fail
cmpb $77,5(%rax)
jne .Lgui_fail
cmpb $97,6(%rax)
jne .Lgui_fail
cmpb $115,7(%rax)
jne .Lgui_fail
cmpb $107,8(%rax)
jne .Lgui_fail
jmp .Lgui_mask_prop_set
hbc_fn_hrgui_getprop:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
cmpq $4,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmpq $5,-8(%rax)
jne .Lgui_get_enabled
cmpb $99,0(%rax)
jne .Lgui_get_enabled
cmpb $84,1(%rax)
jne .Lgui_get_enabled
cmpb $101,2(%rax)
jne .Lgui_get_enabled
cmpb $120,3(%rax)
jne .Lgui_get_enabled
cmpb $116,4(%rax)
jne .Lgui_get_enabled
mov 96(%rsp),%rcx
lea hrgui_utf_out(%rip),%rdx
mov $4096,%r8d
call *hrgui_api_GetWindowTextW(%rip)
test %eax,%eax
jz .Lgui_get_empty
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
jmp .Lgui_get_copy
.Lgui_get_empty:
xor %esi,%esi
.Lgui_get_copy:
lea hrgui_bytes(%rip),%rdi
call hbc_strcpy
mov %rax,%rdx
mov $4,%eax
leave
ret
.Lgui_get_enabled:
cmpq $4,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmpq $12,-8(%rax)
jne .Lgui_get_enabled_legacy
cmpb $110,0(%rax)
jne .Lgui_get_enabled_legacy
cmpb $66,1(%rax)
jne .Lgui_get_enabled_legacy
cmpb $117,2(%rax)
jne .Lgui_get_enabled_legacy
cmpb $116,3(%rax)
jne .Lgui_get_enabled_legacy
cmpb $116,4(%rax)
jne .Lgui_get_enabled_legacy
cmpb $111,5(%rax)
jne .Lgui_get_enabled_legacy
cmpb $110,6(%rax)
jne .Lgui_get_enabled_legacy
cmpb $83,7(%rax)
jne .Lgui_get_enabled_legacy
cmpb $116,8(%rax)
jne .Lgui_get_enabled_legacy
cmpb $121,9(%rax)
jne .Lgui_get_enabled_legacy
cmpb $108,10(%rax)
jne .Lgui_get_enabled_legacy
cmpb $101,11(%rax)
jne .Lgui_get_enabled_legacy
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
cmpq $4,-8(%r10,%rdi,8)
jne .Lgui_fail
lea hrgui_button_styles(%rip),%r10
mov -8(%r10,%rdi,8),%rdx
xor %eax,%eax
leave
ret
.Lgui_get_enabled_legacy:
cmpq $4,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmpq $8,-8(%rax)
jne .Lgui_get_checked
cmpb $108,0(%rax)
jne .Lgui_get_checked
cmpb $69,1(%rax)
jne .Lgui_get_checked
cmpb $110,2(%rax)
jne .Lgui_get_checked
cmpb $97,3(%rax)
jne .Lgui_get_checked
cmpb $98,4(%rax)
jne .Lgui_get_checked
cmpb $108,5(%rax)
jne .Lgui_get_checked
cmpb $101,6(%rax)
jne .Lgui_get_checked
cmpb $100,7(%rax)
jne .Lgui_get_checked
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%rax
cmpq $13,-8(%rax,%rdi,8)
je .Lgui_timer_enabled_get
mov 96(%rsp),%rcx
call *hrgui_api_IsWindowEnabled(%rip)
test %eax,%eax
setne %al
movzbl %al,%edx
mov $3,%eax
leave
ret
.Lgui_get_checked:
cmpq $4,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmpq $8,-8(%rax)
jne .Lgui_get_index
cmpb $108,0(%rax)
jne .Lgui_get_index
cmpb $67,1(%rax)
jne .Lgui_get_index
cmpb $104,2(%rax)
jne .Lgui_get_index
cmpb $101,3(%rax)
jne .Lgui_get_index
cmpb $99,4(%rax)
jne .Lgui_get_index
cmpb $107,5(%rax)
jne .Lgui_get_index
cmpb $101,6(%rax)
jne .Lgui_get_index
cmpb $100,7(%rax)
jne .Lgui_get_index
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $3,%rdi
jne .Lgui_fail
mov 96(%rsp),%rcx
mov $240,%edx
xor %r8d,%r8d
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
cmp $1,%eax
sete %al
movzbl %al,%edx
mov $3,%eax
leave
ret
.Lgui_get_index:
cmpq $4,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmpq $10,-8(%rax)
jne .Lgui_get_extra
cmpb $110,0(%rax)
jne .Lgui_get_extra
cmpb $73,1(%rax)
jne .Lgui_get_extra
cmpb $116,2(%rax)
jne .Lgui_get_extra
cmpb $101,3(%rax)
jne .Lgui_get_extra
cmpb $109,4(%rax)
jne .Lgui_get_extra
cmpb $73,5(%rax)
jne .Lgui_get_extra
cmpb $110,6(%rax)
jne .Lgui_get_extra
cmpb $100,7(%rax)
jne .Lgui_get_extra
cmpb $101,8(%rax)
jne .Lgui_get_extra
cmpb $120,9(%rax)
jne .Lgui_get_extra
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rax
cmp $1,%rax
je .Lgui_get_comboindex
cmp $2,%rax
jne .Lgui_fail
mov $392,%edx
jmp .Lgui_get_idx_common
.Lgui_get_comboindex:
mov $327,%edx
.Lgui_get_idx_common:
mov 96(%rsp),%rcx
xor %r8d,%r8d
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
inc %rax
mov %rax,%rdx
xor %eax,%eax
leave
ret
.Lgui_get_extra:
cmpq $4,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmpq $8,-8(%rax)
jne .Lgui_get_interval
cmpb $108,0(%rax)
jne .Lgui_get_interval
cmpb $86,1(%rax)
jne .Lgui_get_interval
cmpb $105,2(%rax)
jne .Lgui_get_interval
cmpb $115,3(%rax)
jne .Lgui_get_interval
cmpb $105,4(%rax)
jne .Lgui_get_interval
cmpb $98,5(%rax)
jne .Lgui_get_interval
cmpb $108,6(%rax)
jne .Lgui_get_interval
cmpb $101,7(%rax)
jne .Lgui_get_interval
mov 96(%rsp),%rcx
call *hrgui_api_IsWindowVisible(%rip)
test %eax,%eax
setne %al
movzbl %al,%edx
mov $3,%eax
leave
ret
.Lgui_get_interval:
cmpq $4,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmpq $9,-8(%rax)
jne .Lgui_get_geometry
cmpb $110,0(%rax)
jne .Lgui_get_geometry
cmpb $73,1(%rax)
jne .Lgui_get_geometry
cmpb $110,2(%rax)
jne .Lgui_get_geometry
cmpb $116,3(%rax)
jne .Lgui_get_geometry
cmpb $101,4(%rax)
jne .Lgui_get_geometry
cmpb $114,5(%rax)
jne .Lgui_get_geometry
cmpb $118,6(%rax)
jne .Lgui_get_geometry
cmpb $97,7(%rax)
jne .Lgui_get_geometry
cmpb $108,8(%rax)
jne .Lgui_get_geometry
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
cmpq $13,-8(%r10,%rdi,8)
jne .Lgui_fail
lea hrgui_interval(%rip),%r10
mov -8(%r10,%rdi,8),%rdx
xor %eax,%eax
leave
ret
.Lgui_timer_enabled_get:
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_timer_on(%rip),%r10
mov -8(%r10,%rdi,8),%rdx
mov $3,%eax
leave
ret
.Lgui_get_geometry:
cmpq $4,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmpq $5,-8(%rax)
jne .Lgui_get_geo_1
cmpb $110,0(%rax)
jne .Lgui_get_geo_1
cmpb $76,1(%rax)
jne .Lgui_get_geo_1
cmpb $101,2(%rax)
jne .Lgui_get_geo_1
cmpb $102,3(%rax)
jne .Lgui_get_geo_1
cmpb $116,4(%rax)
jne .Lgui_get_geo_1
movq $0,104(%rsp)
jmp .Lgui_get_geo_rect
.Lgui_get_geo_1:
cmpq $4,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmpq $4,-8(%rax)
jne .Lgui_get_geo_2
cmpb $110,0(%rax)
jne .Lgui_get_geo_2
cmpb $84,1(%rax)
jne .Lgui_get_geo_2
cmpb $111,2(%rax)
jne .Lgui_get_geo_2
cmpb $112,3(%rax)
jne .Lgui_get_geo_2
movq $1,104(%rsp)
jmp .Lgui_get_geo_rect
.Lgui_get_geo_2:
cmpq $4,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmpq $6,-8(%rax)
jne .Lgui_get_geo_3
cmpb $110,0(%rax)
jne .Lgui_get_geo_3
cmpb $87,1(%rax)
jne .Lgui_get_geo_3
cmpb $105,2(%rax)
jne .Lgui_get_geo_3
cmpb $100,3(%rax)
jne .Lgui_get_geo_3
cmpb $116,4(%rax)
jne .Lgui_get_geo_3
cmpb $104,5(%rax)
jne .Lgui_get_geo_3
movq $2,104(%rsp)
jmp .Lgui_get_geo_rect
.Lgui_get_geo_3:
cmpq $4,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmpq $7,-8(%rax)
jne .Lgui_get_matrix
cmpb $110,0(%rax)
jne .Lgui_get_matrix
cmpb $72,1(%rax)
jne .Lgui_get_matrix
cmpb $101,2(%rax)
jne .Lgui_get_matrix
cmpb $105,3(%rax)
jne .Lgui_get_matrix
cmpb $103,4(%rax)
jne .Lgui_get_matrix
cmpb $104,5(%rax)
jne .Lgui_get_matrix
cmpb $116,6(%rax)
jne .Lgui_get_matrix
movq $3,104(%rsp)
jmp .Lgui_get_geo_rect
.Lgui_get_geo_rect:
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
cmpq $13,-8(%r10,%rdi,8)
je .Lgui_fail
cmpq $17,-8(%r10,%rdi,8)
je .Lgui_fail
mov 96(%rsp),%rcx
lea 112(%rsp),%rdx
call *hrgui_api_GetWindowRect(%rip)
test %rax,%rax
jz .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_parents(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
test %rdi,%rdi
jz .Lgui_get_geo_mapped
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,%rdx
xor %ecx,%ecx
lea 112(%rsp),%r8
mov $2,%r9d
call *hrgui_api_MapWindowPoints(%rip)
.Lgui_get_geo_mapped:
mov 112(%rsp),%eax
sub %eax,120(%rsp)
mov 116(%rsp),%eax
sub %eax,124(%rsp)
mov 104(%rsp),%rax
movslq 112(%rsp,%rax,4),%rdx
xor %eax,%eax
leave
ret
.Lgui_get_matrix:
cmpq $4,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmpq $9,-8(%rax)
jne .Lgui_get_matrix_rows
cmpb $110,0(%rax)
jne .Lgui_get_matrix_rows
cmpb $67,1(%rax)
jne .Lgui_get_matrix_rows
cmpb $111,2(%rax)
jne .Lgui_get_matrix_rows
cmpb $108,3(%rax)
jne .Lgui_get_matrix_rows
cmpb $67,4(%rax)
jne .Lgui_get_matrix_rows
cmpb $111,5(%rax)
jne .Lgui_get_matrix_rows
cmpb $117,6(%rax)
jne .Lgui_get_matrix_rows
cmpb $110,7(%rax)
jne .Lgui_get_matrix_rows
cmpb $116,8(%rax)
jne .Lgui_get_matrix_rows
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $6,%rdi
jne .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
lea hrgui_cols(%rip),%r10
mov -8(%r10,%rax,8),%rdx
xor %eax,%eax
leave
ret
.Lgui_get_matrix_rows:
cmpq $4,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmpq $9,-8(%rax)
jne .Lgui_get_mask
cmpb $110,0(%rax)
jne .Lgui_get_mask
cmpb $82,1(%rax)
jne .Lgui_get_mask
cmpb $111,2(%rax)
jne .Lgui_get_mask
cmpb $119,3(%rax)
jne .Lgui_get_mask
cmpb $67,4(%rax)
jne .Lgui_get_mask
cmpb $111,5(%rax)
jne .Lgui_get_mask
cmpb $117,6(%rax)
jne .Lgui_get_mask
cmpb $110,7(%rax)
jne .Lgui_get_mask
cmpb $116,8(%rax)
jne .Lgui_get_mask
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $6,%rdi
jne .Lgui_fail
mov 96(%rsp),%rcx
mov $4100,%edx
xor %r8d,%r8d
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
mov %rax,%rdx
xor %eax,%eax
leave
ret
.Lgui_get_mask:
cmpq $4,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmpq $9,-8(%rax)
jne .Lgui_fail
cmpb $99,0(%rax)
jne .Lgui_fail
cmpb $69,1(%rax)
jne .Lgui_fail
cmpb $100,2(%rax)
jne .Lgui_fail
cmpb $105,3(%rax)
jne .Lgui_fail
cmpb $116,4(%rax)
jne .Lgui_fail
cmpb $77,5(%rax)
jne .Lgui_fail
cmpb $97,6(%rax)
jne .Lgui_fail
cmpb $115,7(%rax)
jne .Lgui_fail
cmpb $107,8(%rax)
jne .Lgui_fail
jmp .Lgui_mask_prop_get
hbc_fn_hrgui_comboadditem:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $1,%rdi
jne .Lgui_fail
lea 32(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,%r9
mov 96(%rsp),%rcx
mov $323,%edx
xor %r8d,%r8d
call *hrgui_api_SendMessageW(%rip)
mov $1,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_listadditem:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $2,%rdi
jne .Lgui_fail
lea 32(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,%r9
mov 96(%rsp),%rcx
mov $384,%edx
xor %r8d,%r8d
call *hrgui_api_SendMessageW(%rip)
mov $1,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_combosetindex:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $1,%rdi
jne .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%r8
dec %r8
mov 96(%rsp),%rcx
mov $334,%edx
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
mov $1,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_listsetindex:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $2,%rdi
jne .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%r8
dec %r8
mov 96(%rsp),%rcx
mov $390,%edx
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
mov $1,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_browseaddcol:
push %rbp
mov %rsp,%rbp
sub $224,%rsp
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $6,%rdi
jne .Lgui_fail
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rax
lea hrgui_cols(%rip),%r10
mov -8(%r10,%rax,8),%rax
cmp $128,%rax
jae .Lgui_fail
mov %rax,104(%rsp)
movq $0,112(%rsp)
movq $0,120(%rsp)
movq $0,128(%rsp)
movq $0,136(%rsp)
movq $0,144(%rsp)
movq $0,152(%rsp)
movq $0,160(%rsp)
lea 80(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,128(%rsp)
movl $7,112(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %eax,120(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmp $2,%rax
ja .Lgui_fail
mov %eax,116(%rsp)
mov 96(%rsp),%rcx
mov $4193,%edx
mov 104(%rsp),%r8
lea 112(%rsp),%r9
call *hrgui_api_SendMessageW(%rip)
test %eax,%eax
js .Lgui_fail
mov %eax,176(%rsp)
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rdi
lea hrgui_cols(%rip),%r10
incq -8(%r10,%rdi,8)
mov 176(%rsp),%edx
xor %eax,%eax
leave
ret
# Copied B14D6 coordinates, scoped to exact callback control.
hbc_fn_hrgui_browsedblrow:
mov hrgui_dbl_row(%rip),%rdx
jmp .Lgui_dbl_get
hbc_fn_hrgui_browsedblcol:
mov hrgui_dbl_col(%rip),%rdx
.Lgui_dbl_get:
cmpq $0,24(%rsp) # handle tag at 32(%rbp) after standard prologue
jne .Lgui_dbl_none
mov 32(%rsp),%rdi
test %rdi,%rdi
jle .Lgui_dbl_none
cmp hrgui_dbl_active(%rip),%rdi
jne .Lgui_dbl_none
cmp hrgui_count(%rip),%rdi
ja .Lgui_dbl_none
lea hrgui_handles(%rip),%rax
cmpq $0,-8(%rax,%rdi,8)
je .Lgui_dbl_none
xor %eax,%eax
ret
.Lgui_dbl_none:
mov $-1,%rdx
xor %eax,%eax
ret
hbc_fn_hrgui_browsecolcount:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $6,%rdi
jne .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
lea hrgui_cols(%rip),%rax
mov -8(%rax,%rdi,8),%rdx
xor %eax,%eax
leave
ret
hbc_fn_hrgui_browsesetcell:
push %rbp
mov %rsp,%rbp
sub $240,%rsp
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $6,%rdi
jne .Lgui_fail
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rdi
lea hrgui_virtual_modes(%rip),%r10
cmpq $0,-8(%r10,%rdi,8)
jne .Lgui_fail
lea hrgui_cols(%rip),%r10
mov -8(%r10,%rdi,8),%r10
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
cmp %r10,%rax
jae .Lgui_fail
mov %rax,104(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
cmp $10000,%rax
jae .Lgui_fail
mov %rax,112(%rsp)
movq $0,120(%rsp)
movq $0,128(%rsp)
movq $0,136(%rsp)
movq $0,144(%rsp)
movq $0,152(%rsp)
movq $0,160(%rsp)
movq $0,168(%rsp)
movq $0,176(%rsp)
movq $0,184(%rsp)
movq $0,192(%rsp)
movq $0,200(%rsp)
.Lgui_gridgrow:
mov 96(%rsp),%rcx
mov $4100,%edx
xor %r8d,%r8d
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
cmp 112(%rsp),%rax
ja .Lgui_gridwrite
mov %eax,124(%rsp)
movl $1,120(%rsp)
lea hrgui_class_empty(%rip),%rax
mov %rax,144(%rsp)
mov 96(%rsp),%rcx
mov $4173,%edx
xor %r8d,%r8d
lea 120(%rsp),%r9
call *hrgui_api_SendMessageW(%rip)
test %eax,%eax
js .Lgui_fail
cmp 112(%rsp),%rax
ja .Lgui_fail
jmp .Lgui_gridgrow
.Lgui_gridwrite:
mov 104(%rsp),%eax
mov %eax,128(%rsp)
lea 32(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,144(%rsp)
mov 96(%rsp),%rcx
mov $4212,%edx
mov 112(%rsp),%r8
lea 120(%rsp),%r9
call *hrgui_api_SendMessageW(%rip)
test %rax,%rax
jz .Lgui_fail
mov $1,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_browsegetcell:
push %rbp
mov %rsp,%rbp
sub $240,%rsp
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $6,%rdi
jne .Lgui_fail
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
lea hrgui_virtual_modes(%rip),%r10
cmpq $0,-8(%r10,%rdi,8)
jne .Lgui_virtual_getcell
lea hrgui_cols(%rip),%r10
mov -8(%r10,%rdi,8),%r10
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmp %r10,%rax
jae .Lgui_fail
mov %rax,104(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
cmp $10000,%rax
jae .Lgui_fail
mov %rax,112(%rsp)
movq $0,120(%rsp)
movq $0,128(%rsp)
movq $0,136(%rsp)
movq $0,144(%rsp)
movq $0,152(%rsp)
movq $0,160(%rsp)
movq $0,168(%rsp)
movq $0,176(%rsp)
movq $0,184(%rsp)
movq $0,192(%rsp)
movq $0,200(%rsp)
mov 104(%rsp),%eax
mov %eax,128(%rsp)
lea hrgui_utf_out(%rip),%rax
mov %rax,144(%rsp)
movl $4096,152(%rsp)
mov 96(%rsp),%rcx
mov $4211,%edx
mov 112(%rsp),%r8
lea 120(%rsp),%r9
call *hrgui_api_SendMessageW(%rip)
test %eax,%eax
jz .Lgui_grid_empty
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
jmp .Lgui_grid_copy
.Lgui_virtual_getcell:
# rdi is validated registry ID. Validate requested column and row.
lea hrgui_cols(%rip),%r10
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmp -8(%r10,%rdi,8),%rax
jae .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
cmp $100000000,%rax
jae .Lgui_fail
mov 96(%rsp),%rcx
mov $4100,%edx
xor %r8d,%r8d
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
cmp %rax,56(%rbp)
jae .Lgui_fail
mov 72(%rbp),%rcx
mov 56(%rbp),%rdx
mov 40(%rbp),%r8
lea hrgui_utf_out(%rip),%r9
mov $4096,%r10d
call hrgui_virtual_fill
jmp hrgui_stringout
.Lgui_grid_empty:
xor %esi,%esi
.Lgui_grid_copy:
lea hrgui_bytes(%rip),%rdi
call hbc_strcpy
mov %rax,%rdx
mov $4,%eax
leave
ret
# HrGuiBrowseUpdate(handle, lBegin): paired redraw suspension.
# Hidden controls do not need suppression, and must not be made visible.
hbc_fn_hrgui_browseupdate:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
cmpq $3,32(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
lea hrgui_kinds(%rip),%r10
cmpq $6,-8(%r10,%rdi,8)
jne .Lgui_fail
mov %rax,96(%rsp)
mov %rax,%rcx
call *hrgui_api_IsWindow(%rip)
test %eax,%eax
jz .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_browse_updates(%rip),%r10
cmpq $0,40(%rbp)
je .Lgui_browse_update_end
cmpq $0,-8(%r10,%rdi,8)
jne .Lgui_browse_update_nest
mov 96(%rsp),%rcx
call *hrgui_api_IsWindowVisible(%rip)
test %eax,%eax
jz .Lgui_browse_update_done
mov 96(%rsp),%rcx
mov $11,%edx
xor %r8d,%r8d
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
mov 56(%rbp),%rdi
lea hrgui_browse_updates(%rip),%r10
.Lgui_browse_update_nest:
incq -8(%r10,%rdi,8)
jmp .Lgui_browse_update_done
.Lgui_browse_update_end:
cmpq $0,-8(%r10,%rdi,8)
je .Lgui_browse_update_done
decq -8(%r10,%rdi,8)
jnz .Lgui_browse_update_done
mov 96(%rsp),%rcx
mov $11,%edx
mov $1,%r8d
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
mov 96(%rsp),%rcx
xor %edx,%edx
mov $1,%r8d
call *hrgui_api_InvalidateRect(%rip)
mov 96(%rsp),%rcx
call *hrgui_api_UpdateWindow(%rip)
.Lgui_browse_update_done:
mov $1,%eax
xor %edx,%edx
leave
ret
hbc_fn_hrgui_browserefresh:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $6,%rdi
jne .Lgui_fail
mov %rax,%rcx
call *hrgui_api_UpdateWindow(%rip)
mov $1,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_progressset:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $7,%rdi
jne .Lgui_fail
mov %rax,%rcx
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%r8
cmp $100,%r8
ja .Lgui_fail
mov $1026,%edx
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
mov $1,%eax
mov $0,%rdx
leave
ret
# MB_ICONERROR requests the configured Windows error sound, if enabled.
hbc_fn_hrgui_msgstop:
mov $16,%r11d
jmp .Lgui_msg_common
hbc_fn_hrgui_msginfo:
mov $64,%r11d
.Lgui_msg_common:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
mov %r11d,112(%rsp)
call hrgui_init
test %rax,%rax
jz .Lgui_fail
lea 32(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,%rdx
mov hrgui_running(%rip),%rcx
lea hrgui_class_HarbourRust(%rip),%r8
mov 112(%rsp),%r9d
call *hrgui_api_MessageBoxW(%rip)
mov $1,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_msgyesno:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
call hrgui_init
test %rax,%rax
jz .Lgui_fail
lea 32(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,%rdx
mov hrgui_running(%rip),%rcx
lea hrgui_class_HarbourRust(%rip),%r8
mov $36,%r9d
call *hrgui_api_MessageBoxW(%rip)
cmp $6,%eax
sete %al
movzbl %al,%edx
mov $3,%eax
leave
ret
hbc_fn_hrgui_formstage:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
mov hrgui_form_stage(%rip),%rdx
xor %eax,%eax
leave
ret
hbc_fn_hrgui_winerror:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
mov hrgui_win_error(%rip),%rdx
xor %eax,%eax
leave
ret
hbc_fn_hrgui_formargtag:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmp $1,%rax
jl .Lgui_fail
cmp $3,%rax
ja .Lgui_fail
lea hrgui_form_argtags(%rip),%r10
mov -8(%r10,%rax,8),%rdx
xor %eax,%eax
leave
ret
hbc_fn_hrgui_error:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
mov hrgui_error(%rip),%rdx
movq $0,hrgui_error(%rip)
xor %eax,%eax
leave
ret
hrgui_stringout:
test %eax,%eax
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
ret
hbc_fn_hrgui_combogetcount:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $1,%rdi
jne .Lgui_fail
mov %rax,%rcx
xor %r8d,%r8d
xor %r9d,%r9d
mov $326,%edx
call *hrgui_api_SendMessageW(%rip)
mov %rax,%rdx
xor %eax,%eax
leave
ret
hbc_fn_hrgui_combogetitem:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $1,%rdi
jne .Lgui_fail
mov %rax,96(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmp $1,%rax
jl .Lgui_fail
dec %rax
mov %rax,104(%rsp)
mov %rax,%r8
mov 96(%rsp),%rcx
xor %r9d,%r9d
mov $329,%edx
call *hrgui_api_SendMessageW(%rip)
test %eax,%eax
js .Lgui_fail
cmp $4095,%eax
ja .Lgui_fail
mov 96(%rsp),%rcx
mov 104(%rsp),%r8
lea hrgui_utf_out(%rip),%r9
mov $328,%edx
call *hrgui_api_SendMessageW(%rip)
jmp hrgui_stringout
hbc_fn_hrgui_combodelete:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $1,%rdi
jne .Lgui_fail
mov %rax,%rcx
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%r8
cmp $1,%r8
jl .Lgui_fail
dec %r8
mov $324,%edx
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
test %eax,%eax
js .Lgui_fail
mov %rax,%rdx
xor %eax,%eax
leave
ret
hbc_fn_hrgui_comboclear:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $1,%rdi
jne .Lgui_fail
mov %rax,%rcx
xor %r8d,%r8d
xor %r9d,%r9d
mov $331,%edx
call *hrgui_api_SendMessageW(%rip)
mov $1,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_listgetcount:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $2,%rdi
jne .Lgui_fail
mov %rax,%rcx
xor %r8d,%r8d
xor %r9d,%r9d
mov $395,%edx
call *hrgui_api_SendMessageW(%rip)
mov %rax,%rdx
xor %eax,%eax
leave
ret
hbc_fn_hrgui_listgetitem:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $2,%rdi
jne .Lgui_fail
mov %rax,96(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmp $1,%rax
jl .Lgui_fail
dec %rax
mov %rax,104(%rsp)
mov %rax,%r8
mov 96(%rsp),%rcx
xor %r9d,%r9d
mov $394,%edx
call *hrgui_api_SendMessageW(%rip)
test %eax,%eax
js .Lgui_fail
cmp $4095,%eax
ja .Lgui_fail
mov 96(%rsp),%rcx
mov 104(%rsp),%r8
lea hrgui_utf_out(%rip),%r9
mov $393,%edx
call *hrgui_api_SendMessageW(%rip)
jmp hrgui_stringout
hbc_fn_hrgui_listdelete:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $2,%rdi
jne .Lgui_fail
mov %rax,%rcx
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%r8
cmp $1,%r8
jl .Lgui_fail
dec %r8
mov $386,%edx
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
test %eax,%eax
js .Lgui_fail
mov %rax,%rdx
xor %eax,%eax
leave
ret
hbc_fn_hrgui_listclear:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $2,%rdi
jne .Lgui_fail
mov %rax,%rcx
xor %r8d,%r8d
xor %r9d,%r9d
mov $388,%edx
call *hrgui_api_SendMessageW(%rip)
mov $1,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_browserowcount:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $6,%rdi
jne .Lgui_fail
mov %rax,%rcx
xor %r8d,%r8d
xor %r9d,%r9d
mov $4100,%edx
call *hrgui_api_SendMessageW(%rip)
mov %rax,%rdx
xor %eax,%eax
leave
ret
hbc_fn_hrgui_browseclear:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $6,%rdi
jne .Lgui_fail
mov 40(%rbp),%r10
lea hrgui_virtual_modes(%rip),%r11
cmpq $0,-8(%r11,%r10,8)
jne .Lgui_fail
mov %rax,%rcx
xor %r8d,%r8d
xor %r9d,%r9d
mov $4105,%edx
call *hrgui_api_SendMessageW(%rip)
test %rax,%rax
jz .Lgui_fail
mov $1,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_browsedeleterow:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $6,%rdi
jne .Lgui_fail
mov 56(%rbp),%r10
lea hrgui_virtual_modes(%rip),%r11
cmpq $0,-8(%r11,%r10,8)
jne .Lgui_fail
mov %rax,%rcx
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%r8
xor %r9d,%r9d
mov $4104,%edx
call *hrgui_api_SendMessageW(%rip)
test %eax,%eax
setne %al
movzbl %al,%edx
mov $3,%eax
leave
ret
hbc_fn_hrgui_browsegetselected:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $6,%rdi
jne .Lgui_fail
mov %rax,%rcx
mov $4108,%edx
mov $-1,%r8
mov $2,%r9d
call *hrgui_api_SendMessageW(%rip)
mov %rax,%rdx
xor %eax,%eax
leave
ret
hbc_fn_hrgui_browsesetcolprop:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $6,%rdi
jne .Lgui_fail
mov %rax,96(%rsp)
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rdi
lea hrgui_cols(%rip),%r10
mov -8(%r10,%rdi,8),%r10
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
cmp %r10,%rax
jae .Lgui_fail
mov %rax,104(%rsp)
cmpq $4,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
cmpq $6,-8(%rax)
jne .Lgui_fail
cmpb $110,0(%rax)
jne .Lgui_fail
cmpb $87,1(%rax)
jne .Lgui_fail
cmpb $105,2(%rax)
jne .Lgui_fail
cmpb $100,3(%rax)
jne .Lgui_fail
cmpb $116,4(%rax)
jne .Lgui_fail
cmpb $104,5(%rax)
jne .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%r9
cmp $1,%r9
jl .Lgui_fail
mov 96(%rsp),%rcx
mov 104(%rsp),%r8
mov $4126,%edx
call *hrgui_api_SendMessageW(%rip)
test %rax,%rax
jz .Lgui_fail
mov $1,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_tabadd:
push %rbp
mov %rsp,%rbp
sub $208,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $11,%rdi
jne .Lgui_fail
mov %rax,96(%rsp)
mov %rax,%rcx
mov $4868,%edx
xor %r8d,%r8d
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
cmp $128,%rax
jae .Lgui_fail
mov %rax,104(%rsp)
movq $0,112(%rsp)
movq $0,120(%rsp)
movq $0,128(%rsp)
movq $0,136(%rsp)
movq $0,144(%rsp)
movq $0,152(%rsp)
lea 32(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
movl $1,112(%rsp)
mov %rax,128(%rsp)
mov 96(%rsp),%rcx
mov $4926,%edx
mov 104(%rsp),%r8
lea 112(%rsp),%r9
call *hrgui_api_SendMessageW(%rip)
test %eax,%eax
js .Lgui_fail
mov %rax,%rdx
xor %eax,%eax
leave
ret
hbc_fn_hrgui_tabgetsel:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $11,%rdi
jne .Lgui_fail
mov %rax,%rcx
xor %r8d,%r8d
xor %r9d,%r9d
mov $4875,%edx
call *hrgui_api_SendMessageW(%rip)
mov %rax,%rdx
xor %eax,%eax
leave
ret
hbc_fn_hrgui_treeadd:
push %rbp
mov %rsp,%rbp
sub $256,%rsp
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $8,%rdi
jne .Lgui_fail
mov %rax,96(%rsp)
cmpq $512,hrgui_node_count(%rip)
jae .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
test %rax,%rax
jz .Lgui_tree_root
cmp hrgui_node_count(%rip),%rax
ja .Lgui_fail
lea hrgui_node_owner(%rip),%r10
mov -8(%r10,%rax,8),%r10
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
cmp %rdi,%r10
jne .Lgui_fail
lea hrgui_nodes(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_fail
jmp .Lgui_tree_parent
.Lgui_tree_root:
mov $-65536,%rax
.Lgui_tree_parent:
mov %rax,112(%rsp)
movq $-65534,120(%rsp)
movq $0,128(%rsp)
movq $0,136(%rsp)
movq $0,144(%rsp)
movq $0,152(%rsp)
movq $0,160(%rsp)
movq $0,168(%rsp)
movq $0,176(%rsp)
movq $0,184(%rsp)
movq $0,192(%rsp)
movq $0,200(%rsp)
movq $0,208(%rsp)
movq $0,216(%rsp)
movq $0,224(%rsp)
lea 32(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
movl $1,128(%rsp)
mov %rax,152(%rsp)
mov 96(%rsp),%rcx
mov $4402,%edx
xor %r8d,%r8d
lea 112(%rsp),%r9
call *hrgui_api_SendMessageW(%rip)
test %rax,%rax
jz .Lgui_fail
mov hrgui_node_count(%rip),%rdx
lea hrgui_nodes(%rip),%r10
mov %rax,(%r10,%rdx,8)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
lea hrgui_node_owner(%rip),%r10
mov %rax,(%r10,%rdx,8)
inc %rdx
mov %rdx,hrgui_node_count(%rip)
xor %eax,%eax
leave
ret
hbc_fn_hrgui_treeselect:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $8,%rdi
jne .Lgui_fail
mov %rax,96(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmp $1,%rax
jl .Lgui_fail
cmp hrgui_node_count(%rip),%rax
ja .Lgui_fail
lea hrgui_node_owner(%rip),%r10
mov -8(%r10,%rax,8),%r10
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
cmp %rdi,%r10
jne .Lgui_fail
lea hrgui_nodes(%rip),%r10
mov -8(%r10,%rax,8),%r9
test %r9,%r9
jz .Lgui_fail
mov 96(%rsp),%rcx
mov $4363,%edx
mov $9,%r8d
call *hrgui_api_SendMessageW(%rip)
test %eax,%eax
setne %al
movzbl %al,%edx
mov $3,%eax
leave
ret
hbc_fn_hrgui_treeexpand:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $8,%rdi
jne .Lgui_fail
mov %rax,96(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmp $1,%rax
jl .Lgui_fail
cmp hrgui_node_count(%rip),%rax
ja .Lgui_fail
lea hrgui_node_owner(%rip),%r10
mov -8(%r10,%rax,8),%r10
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
cmp %rdi,%r10
jne .Lgui_fail
lea hrgui_nodes(%rip),%r10
mov -8(%r10,%rax,8),%r9
test %r9,%r9
jz .Lgui_fail
mov 96(%rsp),%rcx
mov $4354,%edx
mov $2,%r8d
call *hrgui_api_SendMessageW(%rip)
test %eax,%eax
setne %al
movzbl %al,%edx
mov $3,%eax
leave
ret
hbc_fn_hrgui_treegetselected:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $8,%rdi
jne .Lgui_fail
mov %rax,%rcx
mov $4362,%edx
mov $9,%r8d
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
test %rax,%rax
jz .Lgui_tree_sel_none
lea hrgui_nodes(%rip),%r10
lea hrgui_node_owner(%rip),%r11
xor %edx,%edx
.Lgui_tree_sel_scan:
cmp hrgui_node_count(%rip),%rdx
jae .Lgui_tree_sel_none
cmp %rdi,(%r11,%rdx,8)
jne .Lgui_tree_sel_next
cmp %rax,(%r10,%rdx,8)
je .Lgui_tree_sel_found
.Lgui_tree_sel_next:
inc %rdx
jmp .Lgui_tree_sel_scan
.Lgui_tree_sel_found:
inc %rdx
xor %eax,%eax
leave
ret
.Lgui_tree_sel_none:
mov $0,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_treeclear:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $8,%rdi
jne .Lgui_fail
mov %rax,%rcx
mov $4353,%edx
xor %r8d,%r8d
mov $-65536,%r9
call *hrgui_api_SendMessageW(%rip)
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
lea hrgui_nodes(%rip),%r10
lea hrgui_node_owner(%rip),%r11
xor %edx,%edx
.Lgui_tree_clear_loop:
cmp hrgui_node_count(%rip),%rdx
jae .Lgui_tree_clear_done
cmp %rdi,(%r11,%rdx,8)
jne .Lgui_tree_clear_next
movq $0,(%r10,%rdx,8)
.Lgui_tree_clear_next:
inc %rdx
jmp .Lgui_tree_clear_loop
.Lgui_tree_clear_done:
mov $1,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_dateset:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rax
cmp $9,%rax
je .Lgui_dateset_kind
cmp $10,%rax
jne .Lgui_fail
.Lgui_dateset_kind:
mov %rax,104(%rsp)
movq $0,112(%rsp)
movq $0,120(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
cmp $1601,%rax
jl .Lgui_fail
cmp $9999,%rax
ja .Lgui_fail
mov %ax,112(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
cmp $1,%rax
jl .Lgui_fail
cmp $12,%rax
ja .Lgui_fail
mov %ax,114(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmp $1,%rax
jl .Lgui_fail
cmp $31,%rax
ja .Lgui_fail
mov %ax,118(%rsp)
mov 96(%rsp),%rcx
mov $4098,%edx
xor %r8d,%r8d
lea 112(%rsp),%r9
call *hrgui_api_SendMessageW(%rip)
test %eax,%eax
setne %al
movzbl %al,%edx
mov $3,%eax
leave
ret
hbc_fn_hrgui_dateget:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rax
cmp $9,%rax
je .Lgui_dateget_kind
cmp $10,%rax
jne .Lgui_fail
.Lgui_dateget_kind:
mov %rax,104(%rsp)
movq $0,112(%rsp)
movq $0,120(%rsp)
mov 96(%rsp),%rcx
mov $4097,%edx
xor %r8d,%r8d
lea 112(%rsp),%r9
call *hrgui_api_SendMessageW(%rip)
cmpq $9,104(%rsp)
jne .Lgui_calendar_date
test %eax,%eax
jnz .Lgui_fail
jmp .Lgui_date_pack
.Lgui_calendar_date:
test %eax,%eax
jz .Lgui_fail
.Lgui_date_pack:
movzwl 112(%rsp),%eax
imul $10000,%eax
movzwl 114(%rsp),%edx
imul $100,%edx
add %edx,%eax
movzwl 118(%rsp),%edx
add %edx,%eax
mov %rax,%rdx
xor %eax,%eax
leave
ret
hbc_fn_hrgui_progressget:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $7,%rdi
jne .Lgui_fail
mov %rax,%rcx
xor %r8d,%r8d
xor %r9d,%r9d
mov $1032,%edx
call *hrgui_api_SendMessageW(%rip)
mov %rax,%rdx
xor %eax,%eax
leave
ret
hbc_fn_hrgui_trackset:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $14,%rdi
jne .Lgui_fail
mov %rax,%rcx
mov $1029,%edx
mov $1,%r8d
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%r9
cmp $100,%r9
ja .Lgui_fail
call *hrgui_api_SendMessageW(%rip)
mov $1,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_trackget:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $14,%rdi
jne .Lgui_fail
mov %rax,%rcx
xor %r8d,%r8d
xor %r9d,%r9d
mov $1024,%edx
call *hrgui_api_SendMessageW(%rip)
mov %rax,%rdx
xor %eax,%eax
leave
ret
hbc_fn_hrgui_move:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,96(%rbp)
jne .Lgui_fail
mov 104(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
cmpq $13,-8(%r10,%rdi,8)
je .Lgui_fail
cmpq $17,-8(%r10,%rdi,8)
je .Lgui_fail
mov %rax,%rcx
xor %edx,%edx
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%r8
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%r9
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,32(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,40(%rsp)
movq $20,48(%rsp)
call *hrgui_api_SetWindowPos(%rip)
test %eax,%eax
setne %al
movzbl %al,%edx
mov $3,%eax
leave
ret
hbc_fn_hrgui_formsetpos:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $0,%rdi
jne .Lgui_fail
mov %rax,%rcx
xor %edx,%edx
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%r8
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%r9
movq $0,32(%rsp)
movq $0,40(%rsp)
movq $21,48(%rsp)
call *hrgui_api_SetWindowPos(%rip)
test %eax,%eax
setne %al
movzbl %al,%edx
mov $3,%eax
leave
ret
# Bind a regular button to one password EDIT on the same form.
# Arguments: edit, button. No PRG frame pointer or duplicate text storage.
hbc_fn_hrgui_bindreveal:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
lea hrgui_kinds(%rip),%r10
cmpq $23,-8(%r10,%rdi,8)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
lea hrgui_kinds(%rip),%r10
cmpq $4,-8(%r10,%rdi,8)
jne .Lgui_fail
lea hrgui_parents(%rip),%r10
mov 56(%rbp),%rax
mov -8(%r10,%rax,8),%rcx
cmp -8(%r10,%rdi,8),%rcx
jne .Lgui_fail
lea hrgui_reveal_edits(%rip),%r10
cmpq $0,-8(%r10,%rdi,8)
jne .Lgui_fail
lea hrgui_blocks(%rip),%r11
cmpq $0,-8(%r11,%rdi,8)
jne .Lgui_fail
mov %rax,-8(%r10,%rdi,8)
# Set the initial state and label through the same path as a reset.
sub $48,%rsp
movq $2,(%rsp)
movq $0,8(%rsp)
movq $0,16(%rsp)
movq $0,24(%rsp)
movq $0,32(%rsp)
mov %rax,40(%rsp)
call hbc_fn_hrgui_passwordvisibility
add $48,%rsp
mov $3,%eax
mov $1,%edx
leave
ret

# Input rdi = edit handle. Use compiler call ABI for toggle, then focus.
hrgui_reveal_click:
push %rbp
mov %rsp,%rbp
sub $64,%rsp
mov %rdi,-8(%rbp)
sub $48,%rsp
movq $2,(%rsp)
movq $0,8(%rsp)
movq $0,16(%rsp)
movq $2,24(%rsp)
movq $0,32(%rsp)
mov %rdi,40(%rsp)
call hbc_fn_hrgui_passwordvisibility
add $48,%rsp
test %rax,%rax
jnz .Lgui_reveal_done
mov -8(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_reveal_done
mov %rax,%rcx
call *hrgui_api_SetFocus(%rip)
.Lgui_reveal_done:
leave
ret

# Password visibility on the original EDIT; no duplicate plaintext control.
# mode: 0 mask, 1 reveal, 2 toggle. Returns numeric visibility or NIL.
hbc_fn_hrgui_passwordvisibility:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
lea hrgui_kinds(%rip),%r10
cmpq $23,-8(%r10,%rdi,8)
jne .Lgui_fail
mov %rax,96(%rsp)
mov 40(%rbp),%rax
cmp $2,%rax
ja .Lgui_fail
mov %rax,104(%rsp)
cmp $2,%rax
jne .Lpassword_visibility_set
mov 96(%rsp),%rcx
mov $210,%edx
xor %r8d,%r8d
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
xor %edx,%edx
test %rax,%rax
setne %dl
mov %rdx,104(%rsp)
.Lpassword_visibility_set:
mov 96(%rsp),%rcx
mov $204,%edx
mov $42,%r8d
cmpq $0,104(%rsp)
je .Lpassword_visibility_send
xor %r8d,%r8d
.Lpassword_visibility_send:
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
mov 96(%rsp),%rcx
xor %edx,%edx
mov $1,%r8d
call *hrgui_api_InvalidateRect(%rip)
movq $0,112(%rsp)
.Lgui_reveal_labels:
mov 112(%rsp),%rax
cmp hrgui_count(%rip),%rax
jae .Lgui_reveal_labels_done
lea hrgui_reveal_edits(%rip),%r10
mov 56(%rbp),%rcx
cmp %rcx,(%r10,%rax,8)
jne .Lgui_reveal_labels_next
lea hrgui_handles(%rip),%r10
mov (%r10,%rax,8),%rcx
test %rcx,%rcx
jz .Lgui_reveal_labels_next
lea hrgui_reveal_show(%rip),%rdx
cmpq $0,104(%rsp)
je .Lgui_reveal_label_set
lea hrgui_reveal_hide(%rip),%rdx
.Lgui_reveal_label_set:
call *hrgui_api_SetWindowTextW(%rip)
.Lgui_reveal_labels_next:
incq 112(%rsp)
jmp .Lgui_reveal_labels
.Lgui_reveal_labels_done:
mov 104(%rsp),%rdx
xor %eax,%eax
leave
ret
hbc_fn_hrgui_focus:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,%rcx
call *hrgui_api_SetFocus(%rip)
mov $1,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_timernew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $0,%rdi
jne .Lgui_fail
mov %rax,96(%rsp)
cmpq $512,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmp $10,%rax
jl .Lgui_fail
cmp $2147483647,%rax
ja .Lgui_fail
mov %rax,112(%rsp)
mov hrgui_count(%rip),%rdx
inc %rdx
mov %rax,%r8
mov 96(%rsp),%rcx
xor %r9d,%r9d
call *hrgui_api_SetTimer(%rip)
test %rax,%rax
jz .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,96(%rsp)
movq $13,104(%rsp)
mov 112(%rsp),%rax
mov hrgui_count(%rip),%rdx
lea hrgui_interval(%rip),%r10
mov %rax,(%r10,%rdx,8)
lea hrgui_timer_on(%rip),%r10
movq $1,(%r10,%rdx,8)
mov 96(%rsp),%rdi
call hrgui_lookup
jmp hrgui_save
hbc_fn_hrgui_menubarcreate:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $0,%rdi
jne .Lgui_fail
mov %rax,96(%rsp)
mov %rax,%rcx
call *hrgui_api_GetMenu(%rip)
test %rax,%rax
jnz .Lgui_menu_exists
call *hrgui_api_CreateMenu(%rip)
test %rax,%rax
jz .Lgui_fail
mov %rax,104(%rsp)
mov 96(%rsp),%rcx
mov %rax,%rdx
call *hrgui_api_SetMenu(%rip)
test %eax,%eax
jnz .Lgui_menu_attached
mov 104(%rsp),%rcx
call *hrgui_api_DestroyMenu(%rip)
jmp .Lgui_fail
.Lgui_menu_attached:
mov 96(%rsp),%rcx
call *hrgui_api_DrawMenuBar(%rip)
.Lgui_menu_exists:
mov $1,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_menupopupadd:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $0,%rdi
jne .Lgui_fail
mov %rax,96(%rsp)
mov %rax,%rcx
call *hrgui_api_GetMenu(%rip)
test %rax,%rax
jz .Lgui_fail
mov %rax,104(%rsp)
cmpq $512,hrgui_menu_count(%rip)
jae .Lgui_fail
lea 32(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,112(%rsp)
call *hrgui_api_CreatePopupMenu(%rip)
test %rax,%rax
jz .Lgui_fail
mov %rax,120(%rsp)
mov 104(%rsp),%rcx
mov $16,%edx
mov %rax,%r8
mov 112(%rsp),%r9
call *hrgui_api_AppendMenuW(%rip)
test %eax,%eax
jnz .Lgui_popup_added
mov 120(%rsp),%rcx
call *hrgui_api_DestroyMenu(%rip)
jmp .Lgui_fail
.Lgui_popup_added:
mov 96(%rsp),%rcx
call *hrgui_api_DrawMenuBar(%rip)
mov hrgui_menu_count(%rip),%rdx
lea hrgui_menus(%rip),%r10
mov 120(%rsp),%rax
mov %rax,(%r10,%rdx,8)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
lea hrgui_menu_owner(%rip),%r10
mov %rax,(%r10,%rdx,8)
inc %rdx
mov %rdx,hrgui_menu_count(%rip)
xor %eax,%eax
leave
ret
hbc_fn_hrgui_menuitemaddex:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $0,%rdi
jne .Lgui_fail
mov %rax,96(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
cmp $1,%rax
jl .Lgui_fail
cmp hrgui_menu_count(%rip),%rax
ja .Lgui_fail
lea hrgui_menu_owner(%rip),%r10
mov -8(%r10,%rax,8),%r10
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rdi
cmp %rdi,%r10
jne .Lgui_fail
lea hrgui_menus(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_fail
mov %rax,104(%rsp)
cmpq $512,hrgui_count(%rip)
jae .Lgui_fail
cmpq $7,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
test %rax,%rax
jz .Lgui_fail
mov %rax,112(%rsp)
lea 48(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,%r9
mov 104(%rsp),%rcx
xor %edx,%edx
mov hrgui_count(%rip),%r8
add $16385,%r8
call *hrgui_api_AppendMenuW(%rip)
test %rax,%rax
jz .Lgui_fail
mov hrgui_count(%rip),%rdx
lea hrgui_blocks(%rip),%r10
mov 112(%rsp),%rax
mov %rax,(%r10,%rdx,8)
lea hrgui_kinds(%rip),%r10
movq $17,(%r10,%rdx,8)
lea hrgui_handles(%rip),%r10
mov 96(%rsp),%rax
mov %rax,(%r10,%rdx,8)
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
lea hrgui_parents(%rip),%r10
mov %rax,(%r10,%rdx,8)
inc %rdx
mov %rdx,hrgui_count(%rip)
add $16384,%rdx
xor %eax,%eax
leave
ret
hbc_fn_hrgui_menusepadd:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $0,%rdi
jne .Lgui_fail
mov %rax,96(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmp $1,%rax
jl .Lgui_fail
cmp hrgui_menu_count(%rip),%rax
ja .Lgui_fail
lea hrgui_menu_owner(%rip),%r10
mov -8(%r10,%rax,8),%r10
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
cmp %rdi,%r10
jne .Lgui_fail
lea hrgui_menus(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_fail
mov %rax,104(%rsp)
mov 104(%rsp),%rcx
mov $2048,%edx
xor %r8d,%r8d
xor %r9d,%r9d
call *hrgui_api_AppendMenuW(%rip)
test %rax,%rax
jz .Lgui_fail
mov $1,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_statusbarcreate:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $0,%rdi
jne .Lgui_fail
mov %rax,64(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
mov %rdi,96(%rsp)
lea hrgui_status(%rip),%r10
cmpq $0,-8(%r10,%rdi,8)
jne .Lgui_status_exists
call hrgui_common_init
test %rax,%rax
jz .Lgui_fail
xor %ecx,%ecx
lea hrgui_class_msctls_statusbar32(%rip),%rdx
lea hrgui_class_empty(%rip),%r8
mov $0x50000100,%r9d
movq $0,32(%rsp)
movq $0,40(%rsp)
movq $1,48(%rsp)
movq $1,56(%rsp)
movq $0,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
mov 96(%rsp),%rdi
lea hrgui_status(%rip),%r10
mov %rax,-8(%r10,%rdi,8)
.Lgui_status_exists:
mov $1,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_statusbarsettext:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $0,%rdi
jne .Lgui_fail
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
lea hrgui_status(%rip),%r10
mov -8(%r10,%rdi,8),%rax
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
lea 32(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,%r9
mov 96(%rsp),%rcx
mov $1035,%edx
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%r8
cmp $1,%r8
ja .Lgui_fail
call *hrgui_api_SendMessageW(%rip)
test %rax,%rax
jz .Lgui_fail
mov $1,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_statusparts:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $0,%rdi
jne .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_status(%rip),%r10
mov -8(%r10,%rdi,8),%rax
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmp $1,%rax
jl .Lgui_fail
mov %eax,104(%rsp)
movl $-1,108(%rsp)
mov 96(%rsp),%rcx
mov $1028,%edx
mov $2,%r8d
lea 104(%rsp),%r9
call *hrgui_api_SendMessageW(%rip)
test %rax,%rax
jz .Lgui_fail
mov $1,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_toolbarnew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $0,%rdi
jne .Lgui_fail
mov %rax,64(%rsp)
cmpq $512,hrgui_count(%rip)
jae .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,96(%rsp)
call hrgui_common_init
test %rax,%rax
jz .Lgui_fail
xor %ecx,%ecx
lea hrgui_class_ToolbarWindow32(%rip),%rdx
lea hrgui_class_empty(%rip),%r8
mov $0x50000900,%r9d
movq $0,32(%rsp)
movq $0,40(%rsp)
movq $1,48(%rsp)
movq $1,56(%rsp)
mov hrgui_count(%rip),%rax
inc %rax
mov %rax,72(%rsp)
mov hrgui_module(%rip),%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
call *hrgui_api_CreateWindowExW(%rip)
test %rax,%rax
jz .Lgui_fail
mov %rax,112(%rsp)
mov %rax,%rcx
mov $1054,%edx
mov $32,%r8d
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
mov 112(%rsp),%rax
movq $18,104(%rsp)
jmp hrgui_save
hbc_fn_hrgui_toolbtnadd:
push %rbp
mov %rsp,%rbp
sub $208,%rsp
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $18,%rdi
jne .Lgui_fail
mov %rax,96(%rsp)
cmpq $512,hrgui_count(%rip)
jae .Lgui_fail
mov %rax,%rcx
mov $1048,%edx
xor %r8d,%r8d
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
test %eax,%eax
js .Lgui_fail
mov %rax,104(%rsp)
lea 48(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,%r9
mov 96(%rsp),%rcx
mov $1101,%edx
xor %r8d,%r8d
call *hrgui_api_SendMessageW(%rip)
test %eax,%eax
js .Lgui_fail
mov %rax,144(%rsp)
movq $0,112(%rsp)
movq $0,120(%rsp)
movq $0,128(%rsp)
movq $0,136(%rsp)
movl $-2,112(%rsp)
mov hrgui_count(%rip),%rax
add $16385,%rax
mov %eax,116(%rsp)
movb $4,120(%rsp)
movb $80,121(%rsp)
mov 144(%rsp),%rax
mov %rax,136(%rsp)
mov 96(%rsp),%rcx
mov $1092,%edx
mov $1,%r8d
lea 112(%rsp),%r9
call *hrgui_api_SendMessageW(%rip)
test %rax,%rax
jz .Lgui_fail
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
lea hrgui_parents(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
mov %rdi,152(%rsp)
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov hrgui_count(%rip),%rdx
lea hrgui_handles(%rip),%r10
mov %rax,(%r10,%rdx,8)
lea hrgui_parents(%rip),%r10
mov 152(%rsp),%rax
mov %rax,(%r10,%rdx,8)
lea hrgui_kinds(%rip),%r10
movq $17,(%r10,%rdx,8)
incq hrgui_count(%rip)
mov 96(%rsp),%rcx
mov $1057,%edx
xor %r8d,%r8d
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
mov 104(%rsp),%rdx
xor %eax,%eax
leave
ret
hbc_fn_hrgui_toolbtnaddsep:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $18,%rdi
jne .Lgui_fail
mov %rax,96(%rsp)
movq $0,104(%rsp)
movq $0,112(%rsp)
movq $0,120(%rsp)
movq $0,128(%rsp)
movl $8,104(%rsp)
movb $1,113(%rsp)
mov %rax,%rcx
mov $1092,%edx
mov $1,%r8d
lea 104(%rsp),%r9
call *hrgui_api_SendMessageW(%rip)
test %rax,%rax
jz .Lgui_fail
mov 96(%rsp),%rcx
mov $1057,%edx
xor %r8d,%r8d
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
mov $1,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_toolbtnonclick:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $18,%rdi
jne .Lgui_fail
mov %rax,%rcx
mov $1047,%edx
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%r8
lea 104(%rsp),%r9
call *hrgui_api_SendMessageW(%rip)
test %rax,%rax
jz .Lgui_fail
mov 108(%rsp),%eax
sub $16384,%eax
jle .Lgui_fail
cmp hrgui_count(%rip),%rax
ja .Lgui_fail
lea hrgui_kinds(%rip),%r10
cmpq $17,-8(%r10,%rax,8)
jne .Lgui_fail
mov %rax,96(%rsp)
cmpq $7,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
test %rax,%rax
jz .Lgui_fail
mov 96(%rsp),%rdx
lea hrgui_blocks(%rip),%r10
mov %rax,-8(%r10,%rdx,8)
mov $1,%eax
mov $0,%rdx
leave
ret
hrgui_gdi_init:
push %rbp
mov %rsp,%rbp
sub $64,%rsp
cmpq $0,hrgui_delete_object(%rip)
jne .Lgui_gdi_ok
lea hrgui_gdi(%rip),%rcx
call LoadLibraryA
test %rax,%rax
jz .Lgui_gdi_bad
mov %rax,%rcx
lea hrgui_delete_name(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_gdi_bad
mov %rax,hrgui_delete_object(%rip)
.Lgui_gdi_ok:
mov $1,%eax
leave
ret
.Lgui_gdi_bad:
xor %eax,%eax
leave
ret
hbc_fn_hrgui_imageload:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $12,%rdi
jne .Lgui_fail
mov %rax,96(%rsp)
call hrgui_gdi_init
test %rax,%rax
jz .Lgui_fail
lea 32(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
xor %ecx,%ecx
mov %rax,%rdx
xor %r8d,%r8d
xor %r9d,%r9d
movq $0,32(%rsp)
movq $8208,40(%rsp)
call *hrgui_api_LoadImageW(%rip)
test %rax,%rax
jz .Lgui_fail
mov %rax,104(%rsp)
mov %rax,%r9
mov 96(%rsp),%rcx
mov $370,%edx
xor %r8d,%r8d
call *hrgui_api_SendMessageW(%rip)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_bitmaps(%rip),%r10
mov -8(%r10,%rdi,8),%rcx
mov 104(%rsp),%rax
mov %rax,-8(%r10,%rdi,8)
test %rcx,%rcx
jz .Lgui_img_load_done
call *hrgui_delete_object(%rip)
.Lgui_img_load_done:
mov $3,%eax
mov $1,%rdx
leave
ret
hbc_fn_hrgui_imageclear:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $12,%rdi
jne .Lgui_fail
mov %rax,%rcx
mov $370,%edx
xor %r8d,%r8d
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
lea hrgui_bitmaps(%rip),%r10
mov -8(%r10,%rdi,8),%rcx
movq $0,-8(%r10,%rdi,8)
test %rcx,%rcx
jz .Lgui_img_clear_done
call *hrgui_delete_object(%rip)
.Lgui_img_clear_done:
mov $1,%eax
mov $0,%rdx
leave
ret
hrgui_cleanup_bitmaps:
push %rbp
mov %rsp,%rbp
sub $64,%rsp
cmpq $0,hrgui_delete_object(%rip)
je .Lgui_bmp_clean_done
movq $0,32(%rsp)
.Lgui_bmp_clean_loop:
mov 32(%rsp),%rax
cmp hrgui_count(%rip),%rax
jae .Lgui_bmp_clean_done
lea hrgui_handles(%rip),%r10
cmpq $0,(%r10,%rax,8)
jne .Lgui_bmp_clean_next
lea hrgui_bitmaps(%rip),%r10
mov (%r10,%rax,8),%rcx
test %rcx,%rcx
jz .Lgui_bmp_clean_next
movq $0,(%r10,%rax,8)
call *hrgui_delete_object(%rip)
.Lgui_bmp_clean_next:
incq 32(%rsp)
jmp .Lgui_bmp_clean_loop
.Lgui_bmp_clean_done:
call hrgui_cleanup_popups
call hrgui_cleanup_fonts
call hrgui_retire_aux
leave
ret
hbc_fn_hrgui_updownrange:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $15,%rdi
jne .Lgui_fail
mov %rax,%rcx
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%r8
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%r9
mov $1135,%edx
call *hrgui_api_SendMessageW(%rip)
mov $1,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_updownset:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $15,%rdi
jne .Lgui_fail
mov %rax,%rcx
xor %r8d,%r8d
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%r9
mov $1137,%edx
call *hrgui_api_SendMessageW(%rip)
mov $1,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_updownget:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $15,%rdi
jne .Lgui_fail
mov %rax,%rcx
xor %r8d,%r8d
xor %r9d,%r9d
mov $1138,%edx
call *hrgui_api_SendMessageW(%rip)
mov %rax,%rdx
xor %eax,%eax
leave
ret
hrgui_dialog_init:
push %rbp
mov %rsp,%rbp
sub $64,%rsp
mov hrgui_dialog_module(%rip),%rax
test %rax,%rax
jnz .Lgui_dialog_init_done
lea hrgui_dialog_dll(%rip),%rcx
call LoadLibraryA
mov %rax,hrgui_dialog_module(%rip)
.Lgui_dialog_init_done:
leave
ret
hbc_fn_hrgui_openfile:
push %rbp
mov %rsp,%rbp
sub $240,%rsp
call hrgui_dialog_init
test %rax,%rax
jz .Lgui_fail
lea 32(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,56(%rsp)
movq $0,64(%rsp)
movq $0,72(%rsp)
movq $0,80(%rsp)
movq $0,88(%rsp)
movq $0,96(%rsp)
movq $0,104(%rsp)
movq $0,112(%rsp)
movq $0,120(%rsp)
movq $0,128(%rsp)
movq $0,136(%rsp)
movq $0,144(%rsp)
movq $0,152(%rsp)
movq $0,160(%rsp)
movq $0,168(%rsp)
movq $0,176(%rsp)
movq $0,184(%rsp)
movq $0,192(%rsp)
movq $0,200(%rsp)
movq $0,208(%rsp)
movl $152,64(%rsp)
mov hrgui_running(%rip),%rax
mov %rax,72(%rsp)
lea hrgui_utf_out(%rip),%rax
movw $0,(%rax)
mov %rax,112(%rsp)
movl $4096,120(%rsp)
mov 56(%rsp),%rax
mov %rax,152(%rsp)
movl $530440,160(%rsp)
mov hrgui_dialog_module(%rip),%rcx
lea hrgui_open_name(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_fail
lea 64(%rsp),%rcx
call *%rax
test %eax,%eax
jnz .Lgui_openfile_read
mov hrgui_dialog_module(%rip),%rcx
lea hrgui_dialog_error(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_fail
call *%rax
test %eax,%eax
jnz .Lgui_fail
xor %eax,%eax
jmp hrgui_stringout
.Lgui_openfile_read:
lea hrgui_utf_out(%rip),%r10
xor %eax,%eax
.Lgui_openfile_scan:
cmp $4095,%eax
ja .Lgui_fail
cmpw $0,(%r10,%rax,2)
je hrgui_stringout
inc %eax
jmp .Lgui_openfile_scan
hbc_fn_hrgui_savefile:
push %rbp
mov %rsp,%rbp
sub $240,%rsp
call hrgui_dialog_init
test %rax,%rax
jz .Lgui_fail
lea 32(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,56(%rsp)
movq $0,64(%rsp)
movq $0,72(%rsp)
movq $0,80(%rsp)
movq $0,88(%rsp)
movq $0,96(%rsp)
movq $0,104(%rsp)
movq $0,112(%rsp)
movq $0,120(%rsp)
movq $0,128(%rsp)
movq $0,136(%rsp)
movq $0,144(%rsp)
movq $0,152(%rsp)
movq $0,160(%rsp)
movq $0,168(%rsp)
movq $0,176(%rsp)
movq $0,184(%rsp)
movq $0,192(%rsp)
movq $0,200(%rsp)
movq $0,208(%rsp)
movl $152,64(%rsp)
mov hrgui_running(%rip),%rax
mov %rax,72(%rsp)
lea hrgui_utf_out(%rip),%rax
movw $0,(%rax)
mov %rax,112(%rsp)
movl $4096,120(%rsp)
mov 56(%rsp),%rax
mov %rax,152(%rsp)
movl $526346,160(%rsp)
mov hrgui_dialog_module(%rip),%rcx
lea hrgui_save_name(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_fail
lea 64(%rsp),%rcx
call *%rax
test %eax,%eax
jnz .Lgui_savefile_read
mov hrgui_dialog_module(%rip),%rcx
lea hrgui_dialog_error(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_fail
call *%rax
test %eax,%eax
jnz .Lgui_fail
xor %eax,%eax
jmp hrgui_stringout
.Lgui_savefile_read:
lea hrgui_utf_out(%rip),%r10
xor %eax,%eax
.Lgui_savefile_scan:
cmp $4095,%eax
ja .Lgui_fail
cmpw $0,(%r10,%rax,2)
je hrgui_stringout
inc %eax
jmp .Lgui_savefile_scan
hbc_fn_hrgui_choosecolor:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
call hrgui_dialog_init
test %rax,%rax
jz .Lgui_fail
movq $0,64(%rsp)
movq $0,72(%rsp)
movq $0,80(%rsp)
movq $0,88(%rsp)
movq $0,96(%rsp)
movq $0,104(%rsp)
movq $0,112(%rsp)
movq $0,120(%rsp)
movq $0,128(%rsp)
movl $72,64(%rsp)
mov hrgui_running(%rip),%rax
mov %rax,72(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmp $16777215,%rax
ja .Lgui_fail
mov %eax,88(%rsp)
lea hrgui_custom_colors(%rip),%rax
mov %rax,96(%rsp)
movl $3,104(%rsp)
mov hrgui_dialog_module(%rip),%rcx
lea hrgui_color_name(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_fail
lea 64(%rsp),%rcx
call *%rax
test %eax,%eax
jz .Lgui_color_cancel
mov 88(%rsp),%edx
xor %eax,%eax
leave
ret
.Lgui_color_cancel:
mov $1,%eax
mov $0,%rdx
leave
ret
hrgui_apply_pages:
push %rbp
mov %rsp,%rbp
sub $112,%rsp
mov %rcx,64(%rsp)
lea hrgui_handles(%rip),%r10
mov -8(%r10,%rcx,8),%rcx
test %rcx,%rcx
jz .Lgui_pages_done
mov $4875,%edx
xor %r8d,%r8d
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
movslq %eax,%rax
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
mov %rdx,96(%rsp)
call *hrgui_api_ShowWindow(%rip)
cmpq $5,96(%rsp)
jne .Lgui_pages_next
mov 88(%rsp),%rcx
xor %edx,%edx
xor %r8d,%r8d
xor %r9d,%r9d
movq $0,32(%rsp)
movq $0,40(%rsp)
movq $19,48(%rsp)
call *hrgui_api_SetWindowPos(%rip)
.Lgui_pages_next:
incq 80(%rsp)
jmp .Lgui_pages_loop
.Lgui_pages_done:
leave
ret
hrgui_attach_pending:
push %rbp
mov %rsp,%rbp
sub $64,%rsp
mov %rcx,32(%rsp)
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
ret
hbc_fn_hrgui_setctrlowner:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%r11
test %r11,%r11
jz .Lgui_fail
cmp $13,%r11
je .Lgui_fail
cmp $17,%r11
je .Lgui_fail
cmp $11,%r11
je .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,104(%rsp)
test %rax,%rax
jz .Lgui_owner_clear
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,112(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
lea hrgui_kinds(%rip),%r10
cmpq $11,-8(%r10,%rax,8)
jne .Lgui_fail
lea hrgui_parents(%rip),%r10
mov -8(%r10,%rax,8),%r11
mov 96(%rsp),%rax
cmp %r11,-8(%r10,%rax,8)
jne .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
mov %rax,120(%rsp)
mov 112(%rsp),%rcx
mov $4868,%edx
xor %r8d,%r8d
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
cmp %rax,120(%rsp)
jae .Lgui_fail
mov 96(%rsp),%rax
lea hrgui_page_owner(%rip),%r10
mov 104(%rsp),%rcx
mov %rcx,-8(%r10,%rax,8)
lea hrgui_page_index(%rip),%r10
mov 120(%rsp),%r11
mov %r11,-8(%r10,%rax,8)
call hrgui_apply_pages
mov $1,%eax
mov $0,%rdx
leave
ret
.Lgui_owner_clear:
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
mov -8(%r10,%rax,8),%rcx
call *hrgui_api_ShowWindow(%rip)
mov $1,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_getctrlowner:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
lea hrgui_page_owner(%rip),%r10
mov -8(%r10,%rax,8),%rdx
xor %eax,%eax
leave
ret
hbc_fn_hrgui_getctrlpage:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
lea hrgui_page_index(%rip),%r10
mov -8(%r10,%rax,8),%rdx
xor %eax,%eax
leave
ret
hbc_fn_hrgui_setpendingpageowner:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
movq $0,hrgui_pending_owner(%rip)
test %rax,%rax
jz .Lgui_pending_clear
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $11,%rdi
jne .Lgui_fail
mov %rax,%rcx
mov $4868,%edx
xor %r8d,%r8d
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%r8
cmp %rax,%r8
jae .Lgui_fail
mov %r8,hrgui_pending_index(%rip)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
mov %rax,hrgui_pending_owner(%rip)
.Lgui_pending_clear:
mov $1,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_tabcontrolsetsel:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $11,%rdi
jne .Lgui_fail
mov %rax,96(%rsp)
mov %rax,%rcx
mov $4868,%edx
xor %r8d,%r8d
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%r8
cmp %rax,%r8
jae .Lgui_fail
mov 96(%rsp),%rcx
mov $4876,%edx
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rcx
call hrgui_apply_pages
mov $1,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_tabclear:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $11,%rdi
jne .Lgui_fail
mov %rax,%rcx
mov $4873,%edx
xor %r8d,%r8d
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rcx
call hrgui_apply_pages
mov $1,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_stringgridnew:
push %rbp
mov %rsp,%rbp
sub $288,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
cmp $1,%rax
jl .Lgui_fail
cmp $128,%rax
ja .Lgui_fail
mov %rax,224(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmp $10000,%rax
ja .Lgui_fail
mov %rax,232(%rsp)
mov 128(%rbp),%rax
mov %rax,80(%rsp)
mov 136(%rbp),%rax
mov %rax,88(%rsp)
mov 112(%rbp),%rax
mov %rax,64(%rsp)
mov 120(%rbp),%rax
mov %rax,72(%rsp)
mov 96(%rbp),%rax
mov %rax,48(%rsp)
mov 104(%rbp),%rax
mov %rax,56(%rsp)
mov 80(%rbp),%rax
mov %rax,32(%rsp)
mov 88(%rbp),%rax
mov %rax,40(%rsp)
mov 64(%rbp),%rax
mov %rax,16(%rsp)
mov 72(%rbp),%rax
mov %rax,24(%rsp)
movq $5,(%rsp)
movq $0,8(%rsp)
call hbc_fn_hrgui_browsenew
test %rax,%rax
jnz .Lgui_fail
mov %rdx,240(%rsp)
mov %rdx,%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
mov %rax,%rcx
mov $4150,%edx
mov $33,%r8d
mov $33,%r9d
call *hrgui_api_SendMessageW(%rip)
movq $0,104(%rsp)
movq $0,112(%rsp)
movq $0,120(%rsp)
movq $0,128(%rsp)
movq $0,136(%rsp)
movq $0,144(%rsp)
movq $0,152(%rsp)
movq $0,160(%rsp)
movl $7,112(%rsp)
movl $100,120(%rsp)
lea hrgui_class_empty(%rip),%rax
mov %rax,128(%rsp)
.Lgui_matrix_cols:
mov 104(%rsp),%r8
cmp 224(%rsp),%r8
jae .Lgui_matrix_row_init
mov 96(%rsp),%rcx
mov $4193,%edx
lea 112(%rsp),%r9
call *hrgui_api_SendMessageW(%rip)
test %eax,%eax
js .Lgui_matrix_abort
incq 104(%rsp)
jmp .Lgui_matrix_cols
.Lgui_matrix_row_init:
mov 240(%rsp),%rax
lea hrgui_cols(%rip),%r10
mov 104(%rsp),%r11
mov %r11,-8(%r10,%rax,8)
movq $0,104(%rsp)
movq $0,112(%rsp)
movq $0,120(%rsp)
movq $0,128(%rsp)
movq $0,136(%rsp)
movq $0,144(%rsp)
movq $0,152(%rsp)
movq $0,160(%rsp)
movq $0,168(%rsp)
movq $0,176(%rsp)
movq $0,184(%rsp)
movq $0,192(%rsp)
movq $0,200(%rsp)
movl $1,112(%rsp)
lea hrgui_class_empty(%rip),%rax
mov %rax,136(%rsp)
.Lgui_matrix_rows:
mov 104(%rsp),%rax
cmp 232(%rsp),%rax
jae .Lgui_matrix_done
mov %eax,116(%rsp)
mov 96(%rsp),%rcx
mov $4173,%edx
xor %r8d,%r8d
lea 112(%rsp),%r9
call *hrgui_api_SendMessageW(%rip)
test %eax,%eax
js .Lgui_matrix_abort
incq 104(%rsp)
jmp .Lgui_matrix_rows
.Lgui_matrix_done:
mov 240(%rsp),%rdx
xor %eax,%eax
leave
ret
.Lgui_matrix_abort:
mov 96(%rsp),%rcx
call *hrgui_api_DestroyWindow(%rip)
mov 240(%rsp),%rax
lea hrgui_handles(%rip),%r10
movq $0,-8(%r10,%rax,8)
jmp .Lgui_fail
hbc_fn_hrgui_gridsetcell:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdx
mov 80(%rbp),%rax
mov %rax,64(%rsp)
mov 88(%rbp),%rax
mov %rax,72(%rsp)
mov 48(%rbp),%rax
mov %rax,48(%rsp)
mov 56(%rbp),%rax
mov %rax,56(%rsp)
mov 64(%rbp),%rax
mov %rax,32(%rsp)
mov 72(%rbp),%rax
mov %rax,40(%rsp)
mov 32(%rbp),%rax
mov %rax,16(%rsp)
mov 40(%rbp),%rax
mov %rax,24(%rsp)
movq $4,(%rsp)
movq $0,8(%rsp)
call hbc_fn_hrgui_browsesetcell
leave
ret
hbc_fn_hrgui_gridgetcell:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdx
mov 64(%rbp),%rax
mov %rax,48(%rsp)
mov 72(%rbp),%rax
mov %rax,56(%rsp)
mov 32(%rbp),%rax
mov %rax,32(%rsp)
mov 40(%rbp),%rax
mov %rax,40(%rsp)
mov 48(%rbp),%rax
mov %rax,16(%rsp)
mov 56(%rbp),%rax
mov %rax,24(%rsp)
movq $3,(%rsp)
movq $0,8(%rsp)
call hbc_fn_hrgui_browsegetcell
leave
ret
hrgui_mask_store:
xor %edx,%edx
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
ret
hbc_fn_hrgui_maskvalid:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $19,%rdi
jne .Lgui_fail
mov %rax,%rcx
lea hrgui_utf_out(%rip),%rdx
mov $4096,%r8d
call *hrgui_api_GetWindowTextW(%rip)
mov %eax,96(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
dec %rax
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
.Lgui_mask_yes:
mov $3,%eax
mov $1,%rdx
leave
ret
.Lgui_mask_no:
mov $3,%eax
mov $0,%rdx
leave
ret
.Lgui_mask_prop_set:
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $19,%rdi
jne .Lgui_fail
lea 32(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rcx
call hrgui_mask_store
test %rax,%rax
js .Lgui_fail
mov %rax,%r8
mov 96(%rsp),%rcx
mov $197,%edx
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
mov $1,%eax
mov $0,%rdx
leave
ret
.Lgui_mask_prop_get:
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $19,%rdi
jne .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
dec %rax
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
jmp hrgui_stringout
hbc_fn_hrgui_dbbind:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
mov %rax,96(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%r11
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rcx
cmp $1,%rcx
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
mov %rcx,104(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
cmp $1,%rax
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
mov %rax,-8(%r10,%rcx,8)
mov $3,%eax
mov $1,%rdx
leave
ret
hbc_fn_hrgui_dbunbind:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
lea hrgui_dbroots(%rip),%r10
movq $0,-8(%r10,%rax,8)
lea hrgui_dbfields(%rip),%r10
movq $0,-8(%r10,%rax,8)
lea hrgui_dbmodes(%rip),%r10
movq $0,-8(%r10,%rax,8)
mov $3,%eax
mov $1,%rdx
leave
ret
hbc_fn_hrgui_dbfield:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
lea hrgui_dbfields(%rip),%r10
mov -8(%r10,%rax,8),%rdx
xor %eax,%eax
leave
ret
hbc_fn_hrgui_dbmode:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
lea hrgui_dbmodes(%rip),%r10
mov -8(%r10,%rax,8),%rdx
xor %eax,%eax
leave
ret
hbc_fn_hrgui_dbnext:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $0,%rdi
jne .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%r8
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmp hrgui_count(%rip),%rax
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
.Lgui_db_none:
mov $0,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_activeform:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
mov hrgui_running(%rip),%r8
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
.Lgui_active_none:
mov $0,%eax
mov $0,%rdx
leave
ret
hbc_fn_hrgui_findtext:
push %rbp
mov %rsp,%rbp
sub $192,%rsp
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
cmp $22,%rax
je .Lgui_findtext_kind
cmp $16,%rax
je .Lgui_findtext_kind
cmp $23,%rax
je .Lgui_findtext_kind
cmp $24,%rax
jne .Lgui_fail
.Lgui_findtext_kind:
lea 48(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,104(%rsp)
cmpw $0,(%rax)
je .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmp $4095,%rax
ja .Lgui_fail
mov %rax,112(%rsp)
mov 96(%rsp),%rcx
lea hrgui_utf_out(%rip),%rdx
mov $4096,%r8d
call *hrgui_api_GetWindowTextW(%rip)
mov %eax,120(%rsp)
mov 112(%rsp),%rax
lea hrgui_utf_out(%rip),%r10
mov 104(%rsp),%r11
.Lgui_findtext_outer:
cmp 120(%rsp),%eax
jae .Lgui_findtext_none
xor %ecx,%ecx
.Lgui_findtext_inner:
movzwl (%r11,%rcx,2),%edx
test %edx,%edx
jz .Lgui_findtext_match
lea (%rax,%rcx),%r8
cmp 120(%rsp),%r8d
jae .Lgui_findtext_none
cmp %dx,(%r10,%r8,2)
jne .Lgui_findtext_advance
inc %ecx
jmp .Lgui_findtext_inner
.Lgui_findtext_advance:
inc %eax
jmp .Lgui_findtext_outer
.Lgui_findtext_match:
mov %rax,128(%rsp)
lea (%rax,%rcx),%r9
mov %r9,136(%rsp)
mov 96(%rsp),%rcx
mov $177,%edx
mov 128(%rsp),%r8
mov 136(%rsp),%r9
call *hrgui_api_SendMessageW(%rip)
mov 96(%rsp),%rcx
mov $183,%edx
xor %r8d,%r8d
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
mov 96(%rsp),%rcx
call *hrgui_api_SetFocus(%rip)
mov 128(%rsp),%rdx
xor %eax,%eax
leave
ret
.Lgui_findtext_none:
mov $0,%eax
mov $-1,%rdx
leave
ret
hbc_fn_hrgui_replacetext:
push %rbp
mov %rsp,%rbp
sub $192,%rsp
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
cmpq $0,80(%rbp)
jne .Lgui_fail
mov 88(%rbp),%rax
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
cmp $22,%rax
je .Lgui_replacetext_kind
cmp $16,%rax
je .Lgui_replacetext_kind
cmp $23,%rax
je .Lgui_replacetext_kind
cmp $24,%rax
jne .Lgui_fail
.Lgui_replacetext_kind:
lea 64(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,104(%rsp)
cmpw $0,(%rax)
je .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmp $4095,%rax
ja .Lgui_fail
mov %rax,112(%rsp)
mov 96(%rsp),%rcx
lea hrgui_utf_out(%rip),%rdx
mov $4096,%r8d
call *hrgui_api_GetWindowTextW(%rip)
mov %eax,120(%rsp)
mov 112(%rsp),%rax
lea hrgui_utf_out(%rip),%r10
mov 104(%rsp),%r11
.Lgui_replacetext_outer:
cmp 120(%rsp),%eax
jae .Lgui_replacetext_none
xor %ecx,%ecx
.Lgui_replacetext_inner:
movzwl (%r11,%rcx,2),%edx
test %edx,%edx
jz .Lgui_replacetext_match
lea (%rax,%rcx),%r8
cmp 120(%rsp),%r8d
jae .Lgui_replacetext_none
cmp %dx,(%r10,%r8,2)
jne .Lgui_replacetext_advance
inc %ecx
jmp .Lgui_replacetext_inner
.Lgui_replacetext_advance:
inc %eax
jmp .Lgui_replacetext_outer
.Lgui_replacetext_match:
mov %rax,128(%rsp)
lea (%rax,%rcx),%r9
mov %r9,136(%rsp)
lea 48(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,144(%rsp)
mov 96(%rsp),%rcx
mov $177,%edx
mov 128(%rsp),%r8
mov 136(%rsp),%r9
call *hrgui_api_SendMessageW(%rip)
mov 96(%rsp),%rcx
mov $194,%edx
mov $1,%r8d
mov 144(%rsp),%r9
call *hrgui_api_SendMessageW(%rip)
mov 96(%rsp),%rcx
mov $183,%edx
xor %r8d,%r8d
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
mov 96(%rsp),%rcx
call *hrgui_api_SetFocus(%rip)
mov 128(%rsp),%rdx
xor %eax,%eax
leave
ret
.Lgui_replacetext_none:
mov $0,%eax
mov $-1,%rdx
leave
ret
.section .rdata,"r"
hrgui_font_dialog_name: .asciz "ChooseFontW"
.text
.data
.align 8
hrgui_font_points10: .quad 0
hrgui_font_color: .quad 0
hrgui_font_style: .quad 0
.text
hbc_fn_hrgui_choosefont:
push %rbp
mov %rsp,%rbp
sub $272,%rsp
call hrgui_dialog_init
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmp $1,%rax
jl .Lgui_fail
cmp $200,%rax
ja .Lgui_fail
mov %rax,56(%rsp)
lea 48(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,48(%rsp)
movq $0,64(%rsp)
movq $0,72(%rsp)
movq $0,80(%rsp)
movq $0,88(%rsp)
movq $0,96(%rsp)
movq $0,104(%rsp)
movq $0,112(%rsp)
movq $0,120(%rsp)
movq $0,128(%rsp)
movq $0,136(%rsp)
movq $0,144(%rsp)
movq $0,152(%rsp)
movq $0,160(%rsp)
movq $0,168(%rsp)
movq $0,176(%rsp)
movq $0,184(%rsp)
movq $0,192(%rsp)
movq $0,200(%rsp)
movq $0,208(%rsp)
movq $0,216(%rsp)
movq $0,224(%rsp)
movq $0,232(%rsp)
movq $0,240(%rsp)
movq $0,248(%rsp)
movq $0,256(%rsp)
movq $0,264(%rsp)
movl $104,64(%rsp)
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
call GetProcAddress
test %rax,%rax
jz .Lgui_fail
lea 64(%rsp),%rcx
call *%rax
test %eax,%eax
jnz .Lgui_font_success
mov hrgui_dialog_module(%rip),%rcx
lea hrgui_dialog_error(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_fail
call *%rax
test %eax,%eax
jnz .Lgui_fail
xor %eax,%eax
jmp hrgui_stringout
.Lgui_font_success:
mov 96(%rsp),%eax
mov %rax,hrgui_font_points10(%rip)
lea hrgui_font_log(%rip),%r10
xor %eax,%eax
.Lgui_font_save_log:
mov 168(%rsp,%rax,8),%rdx
mov %rdx,(%r10,%rax,8)
inc %eax
cmp $12,%eax
jb .Lgui_font_save_log
movq $1,hrgui_font_chosen(%rip)
mov 104(%rsp),%eax
mov %rax,hrgui_font_color(%rip)
xor %eax,%eax
cmpl $700,184(%rsp)
setge %al
movzbl 188(%rsp),%ecx
shl $1,%ecx
or %ecx,%eax
movzbl 189(%rsp),%ecx
shl $2,%ecx
or %ecx,%eax
mov %rax,hrgui_font_style(%rip)
lea hrgui_utf_out(%rip),%r10
xor %eax,%eax
.Lgui_font_out:
cmp $31,%eax
jae .Lgui_font_out_done
movzwl 196(%rsp,%rax,2),%edx
test %edx,%edx
jz .Lgui_font_out_done
mov %dx,(%r10,%rax,2)
inc %eax
jmp .Lgui_font_out
.Lgui_font_out_done:
movw $0,(%r10,%rax,2)
jmp hrgui_stringout
hbc_fn_hrgui_fontpoint10:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
mov hrgui_font_points10(%rip),%rdx
xor %eax,%eax
leave
ret
hbc_fn_hrgui_fontcolor:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
mov hrgui_font_color(%rip),%rdx
xor %eax,%eax
leave
ret
hbc_fn_hrgui_fontstyle:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
mov hrgui_font_style(%rip),%rdx
xor %eax,%eax
leave
ret
.section .rdata,"r"
hrgui_print_PrintDlgW: .asciz "PrintDlgW"
hrgui_print_GlobalFree: .asciz "GlobalFree"
hrgui_print_StartDocW: .asciz "StartDocW"
hrgui_print_StartPage: .asciz "StartPage"
hrgui_print_TextOutW: .asciz "TextOutW"
hrgui_print_EndPage: .asciz "EndPage"
hrgui_print_EndDoc: .asciz "EndDoc"
hrgui_print_AbortDoc: .asciz "AbortDoc"
hrgui_print_DeleteDC: .asciz "DeleteDC"
.text
hbc_fn_hrgui_printtext:
push %rbp
mov %rsp,%rbp
sub $640,%rsp
movq $0,64(%rsp)
movq $0,72(%rsp)
movq $0,80(%rsp)
movq $0,88(%rsp)
movq $0,96(%rsp)
movq $0,104(%rsp)
movq $0,112(%rsp)
movq $0,120(%rsp)
movq $0,128(%rsp)
movq $0,136(%rsp)
movq $0,144(%rsp)
movq $0,152(%rsp)
movq $0,160(%rsp)
movq $0,168(%rsp)
movq $0,176(%rsp)
movq $0,184(%rsp)
movq $0,192(%rsp)
movq $0,200(%rsp)
movq $0,208(%rsp)
movq $0,216(%rsp)
movq $0,224(%rsp)
movq $0,232(%rsp)
movq $0,240(%rsp)
movq $0,248(%rsp)
movq $0,256(%rsp)
movq $0,264(%rsp)
movq $0,272(%rsp)
movq $0,280(%rsp)
movq $0,288(%rsp)
movq $0,296(%rsp)
movq $0,304(%rsp)
movq $0,312(%rsp)
movq $0,320(%rsp)
movq $0,328(%rsp)
movq $0,336(%rsp)
movq $0,344(%rsp)
movq $0,352(%rsp)
movq $0,360(%rsp)
movq $0,368(%rsp)
movq $0,376(%rsp)
movq $0,384(%rsp)
movq $0,392(%rsp)
movq $0,400(%rsp)
movq $0,408(%rsp)
movq $0,416(%rsp)
movq $0,424(%rsp)
movq $0,432(%rsp)
movq $0,440(%rsp)
movq $0,448(%rsp)
movq $0,456(%rsp)
movq $0,464(%rsp)
movq $0,472(%rsp)
movq $0,480(%rsp)
movq $0,488(%rsp)
movq $0,496(%rsp)
movq $0,504(%rsp)
movq $0,512(%rsp)
movq $0,520(%rsp)
movq $0,528(%rsp)
movq $0,536(%rsp)
movq $0,544(%rsp)
movq $0,552(%rsp)
movq $0,560(%rsp)
movq $0,568(%rsp)
movq $0,576(%rsp)
movq $0,584(%rsp)
movq $0,592(%rsp)
movq $0,600(%rsp)
movq $0,608(%rsp)
movq $0,616(%rsp)
movq $0,624(%rsp)
movq $0,632(%rsp)
lea 48(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
xor %edx,%edx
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
movw $0,256(%rsp,%rdx,2)
lea 32(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,512(%rsp)
xor %ecx,%ecx
.Lgui_print_text_len:
cmpw $0,(%rax,%rcx,2)
je .Lgui_print_text_ready
inc %ecx
jmp .Lgui_print_text_len
.Lgui_print_text_ready:
mov %rcx,520(%rsp)
lea hrgui_gdi(%rip),%rcx
call LoadLibraryA
test %rax,%rax
jz .Lgui_fail
mov %rax,528(%rsp)
mov 528(%rsp),%rcx
lea hrgui_print_StartDocW(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_fail
mov %rax,544(%rsp)
mov 528(%rsp),%rcx
lea hrgui_print_StartPage(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_fail
mov %rax,552(%rsp)
mov 528(%rsp),%rcx
lea hrgui_print_TextOutW(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_fail
mov %rax,560(%rsp)
mov 528(%rsp),%rcx
lea hrgui_print_EndPage(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_fail
mov %rax,568(%rsp)
mov 528(%rsp),%rcx
lea hrgui_print_EndDoc(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_fail
mov %rax,576(%rsp)
mov 528(%rsp),%rcx
lea hrgui_print_AbortDoc(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_fail
mov %rax,584(%rsp)
mov 528(%rsp),%rcx
lea hrgui_print_DeleteDC(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_fail
mov %rax,592(%rsp)
lea hrgui_kernel32(%rip),%rcx
call LoadLibraryA
test %rax,%rax
jz .Lgui_fail
mov %rax,%rcx
lea hrgui_print_GlobalFree(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_fail
mov %rax,600(%rsp)
call hrgui_dialog_init
test %rax,%rax
jz .Lgui_fail
mov %rax,%rcx
lea hrgui_print_PrintDlgW(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_fail
movl $120,64(%rsp)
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
ret
.section .rdata,"r"
hrgui_popup_GetCursorPos: .asciz "GetCursorPos"
hrgui_popup_SetForegroundWindow: .asciz "SetForegroundWindow"
hrgui_popup_TrackPopupMenu: .asciz "TrackPopupMenu"
.text
hbc_fn_hrgui_popupmenunew:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $0,%rdi
jne .Lgui_fail
cmpq $512,hrgui_menu_count(%rip)
jae .Lgui_fail
call *hrgui_api_CreatePopupMenu(%rip)
test %rax,%rax
jz .Lgui_fail
mov hrgui_menu_count(%rip),%rdx
lea hrgui_menus(%rip),%r10
mov %rax,(%r10,%rdx,8)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
lea hrgui_menu_owner(%rip),%r10
mov %rax,(%r10,%rdx,8)
lea hrgui_popup_standalone(%rip),%r10
movq $1,(%r10,%rdx,8)
inc %rdx
mov %rdx,hrgui_menu_count(%rip)
xor %eax,%eax
leave
ret
hbc_fn_hrgui_popupmenushow:
push %rbp
mov %rsp,%rbp
sub $192,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmp $1,%rax
jl .Lgui_fail
cmp hrgui_menu_count(%rip),%rax
ja .Lgui_fail
lea hrgui_popup_standalone(%rip),%r10
cmpq $1,-8(%r10,%rax,8)
jne .Lgui_fail
lea hrgui_menus(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
lea hrgui_menu_owner(%rip),%r10
mov -8(%r10,%rax,8),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,104(%rsp)
lea hrgui_user32(%rip),%rcx
call LoadLibraryA
test %rax,%rax
jz .Lgui_fail
mov %rax,112(%rsp)
mov 112(%rsp),%rcx
lea hrgui_popup_GetCursorPos(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_fail
mov %rax,128(%rsp)
mov 112(%rsp),%rcx
lea hrgui_popup_SetForegroundWindow(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_fail
mov %rax,136(%rsp)
mov 112(%rsp),%rcx
lea hrgui_popup_TrackPopupMenu(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_fail
mov %rax,144(%rsp)
lea 120(%rsp),%rcx
call *128(%rsp)
test %rax,%rax
jz .Lgui_fail
mov 104(%rsp),%rcx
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
# A popup action is not the outer double-click callback.
mov hrgui_dbl_active(%rip),%r10
mov %r10,160(%rsp)
movq $0,hrgui_dbl_active(%rip)
call hrgui_invoke_event
mov 160(%rsp),%r10
mov %r10,hrgui_dbl_active(%rip)
mov 152(%rsp),%rdx
xor %eax,%eax
leave
ret
.Lgui_popup_cancel:
mov $0,%eax
mov $0,%rdx
leave
ret
hrgui_cleanup_popups:
push %rbp
mov %rsp,%rbp
sub $64,%rsp
movq $0,32(%rsp)
.Lgui_popup_cleanup_loop:
mov 32(%rsp),%rax
cmp hrgui_menu_count(%rip),%rax
jae .Lgui_popup_cleanup_done
lea hrgui_menu_owner(%rip),%r10
mov (%r10,%rax,8),%rdx
test %rdx,%rdx
jz .Lgui_popup_cleanup_next
lea hrgui_handles(%rip),%r10
cmpq $0,-8(%r10,%rdx,8)
jne .Lgui_popup_cleanup_next
lea hrgui_menus(%rip),%r10
mov (%r10,%rax,8),%rcx
movq $0,(%r10,%rax,8)
lea hrgui_popup_standalone(%rip),%r10
cmpq $1,(%r10,%rax,8)
jne .Lgui_popup_cleanup_next
movq $0,(%r10,%rax,8)
test %rcx,%rcx
jz .Lgui_popup_cleanup_next
call *hrgui_api_DestroyMenu(%rip)
.Lgui_popup_cleanup_next:
incq 32(%rsp)
jmp .Lgui_popup_cleanup_loop
.Lgui_popup_cleanup_done:
leave
ret
.section .rdata,"r"
hrgui_create_font_name: .asciz "CreateFontIndirectW"
.text
hbc_fn_hrgui_applyfont:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rax,8),%rax
test %rax,%rax
jz .Lgui_fail
cmp $13,%rax
je .Lgui_fail
cmp $17,%rax
je .Lgui_fail
cmp $20,%rax
je .Lgui_fail
cmpq $1,hrgui_font_chosen(%rip)
jne .Lgui_fail
call hrgui_gdi_init
test %rax,%rax
jz .Lgui_fail
lea hrgui_gdi(%rip),%rcx
call LoadLibraryA
test %rax,%rax
jz .Lgui_fail
mov %rax,%rcx
lea hrgui_create_font_name(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_fail
lea hrgui_font_log(%rip),%rcx
call *%rax
test %rax,%rax
jz .Lgui_fail
mov %rax,104(%rsp)
mov %rax,%r8
mov 96(%rsp),%rcx
mov $48,%edx
mov $1,%r9d
call *hrgui_api_SendMessageW(%rip)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
lea hrgui_fonts(%rip),%r10
mov -8(%r10,%rax,8),%rcx
mov 104(%rsp),%r11
mov %r11,-8(%r10,%rax,8)
test %rcx,%rcx
jz .Lgui_font_apply_done
call *hrgui_delete_object(%rip)
.Lgui_font_apply_done:
mov $3,%eax
mov $1,%rdx
leave
ret
hrgui_cleanup_fonts:
push %rbp
mov %rsp,%rbp
sub $64,%rsp
cmpq $0,hrgui_delete_object(%rip)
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
ret
hbc_fn_hrgui_browseselect:
push %rbp
mov %rsp,%rbp
sub $224,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $6,%rdi
jne .Lgui_fail
mov %rax,96(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmp $-1,%rax
jl .Lgui_fail
mov %rax,104(%rsp)
mov 96(%rsp),%rcx
mov $4100,%edx
xor %r8d,%r8d
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
cmpq $-1,104(%rsp)
je .Lgui_v5_selclear
cmp %rax,104(%rsp)
jae .Lgui_fail
.Lgui_v5_selclear:
movq $0,112(%rsp)
movq $0,120(%rsp)
movq $3,128(%rsp)
mov 96(%rsp),%rcx
mov $4139,%edx
mov $-1,%r8
lea 112(%rsp),%r9
call *hrgui_api_SendMessageW(%rip)
test %rax,%rax
jz .Lgui_fail
cmpq $-1,104(%rsp)
je .Lgui_v5_seldone
movl $3,124(%rsp)
mov 96(%rsp),%rcx
mov $4139,%edx
mov 104(%rsp),%r8
lea 112(%rsp),%r9
call *hrgui_api_SendMessageW(%rip)
test %rax,%rax
jz .Lgui_fail
mov 96(%rsp),%rcx
mov $4115,%edx
mov 104(%rsp),%r8
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
test %rax,%rax
jz .Lgui_fail
.Lgui_v5_seldone:
mov $3,%eax
mov $1,%rdx
leave
ret
hbc_fn_hrgui_browsestyle:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $6,%rdi
jne .Lgui_fail
mov %rax,96(%rsp)
cmpq $3,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
cmp $1,%rax
ja .Lgui_fail
mov %rax,104(%rsp)
cmpq $3,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmp $1,%rax
ja .Lgui_fail
shl $5,%rax
or 104(%rsp),%rax
mov %rax,%r9
mov 96(%rsp),%rcx
mov $4150,%edx
mov $33,%r8d
call *hrgui_api_SendMessageW(%rip)
mov $3,%eax
mov $1,%rdx
leave
ret
hbc_fn_hrgui_browsecolors:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $6,%rdi
jne .Lgui_fail
mov %rax,96(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
cmp $16777215,%rax
ja .Lgui_fail
mov %rax,104(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmp $16777215,%rax
ja .Lgui_fail
mov %rax,112(%rsp)
mov 96(%rsp),%rcx
mov $4132,%edx
xor %r8d,%r8d
mov 104(%rsp),%r9
call *hrgui_api_SendMessageW(%rip)
test %rax,%rax
jz .Lgui_fail
mov 96(%rsp),%rcx
mov $4134,%edx
xor %r8d,%r8d
mov 112(%rsp),%r9
call *hrgui_api_SendMessageW(%rip)
test %rax,%rax
jz .Lgui_fail
mov 96(%rsp),%rcx
mov $4097,%edx
xor %r8d,%r8d
mov 112(%rsp),%r9
call *hrgui_api_SendMessageW(%rip)
test %rax,%rax
jz .Lgui_fail
mov $3,%eax
mov $1,%rdx
leave
ret
hbc_fn_hrgui_browsesetheader:
push %rbp
mov %rsp,%rbp
sub $224,%rsp
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $6,%rdi
jne .Lgui_fail
mov %rax,96(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
lea hrgui_cols(%rip),%r10
mov -8(%r10,%rax,8),%r10
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
cmp %r10,%rax
jae .Lgui_fail
mov %rax,104(%rsp)
movq $0,112(%rsp)
movq $0,120(%rsp)
movq $0,128(%rsp)
movq $0,136(%rsp)
movq $0,144(%rsp)
movq $0,152(%rsp)
movq $0,160(%rsp)
movl $4,112(%rsp)
lea 32(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,128(%rsp)
mov 96(%rsp),%rcx
mov $4192,%edx
mov 104(%rsp),%r8
lea 112(%rsp),%r9
call *hrgui_api_SendMessageW(%rip)
test %rax,%rax
jz .Lgui_fail
mov $3,%eax
mov $1,%rdx
leave
ret
hbc_fn_hrgui_browsegetheader:
push %rbp
mov %rsp,%rbp
sub $224,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $6,%rdi
jne .Lgui_fail
mov %rax,96(%rsp)
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
lea hrgui_cols(%rip),%r10
mov -8(%r10,%rax,8),%r10
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmp %r10,%rax
jae .Lgui_fail
mov %rax,104(%rsp)
movq $0,112(%rsp)
movq $0,120(%rsp)
movq $0,128(%rsp)
movq $0,136(%rsp)
movq $0,144(%rsp)
movq $0,152(%rsp)
movq $0,160(%rsp)
movl $4,112(%rsp)
lea hrgui_utf_out(%rip),%rax
movw $0,(%rax)
mov %rax,128(%rsp)
movl $4096,136(%rsp)
mov 96(%rsp),%rcx
mov $4191,%edx
mov 104(%rsp),%r8
lea 112(%rsp),%r9
call *hrgui_api_SendMessageW(%rip)
test %rax,%rax
jz .Lgui_fail
lea hrgui_utf_out(%rip),%r10
xor %eax,%eax
.Lgui_v5_headerlen:
cmp $4095,%eax
jae hrgui_stringout
cmpw $0,(%r10,%rax,2)
je hrgui_stringout
inc %eax
jmp .Lgui_v5_headerlen
.bss
.align 8
hrgui_report_busy: .zero 8
hrgui_report_text: .zero 8200
hrgui_report_cell: .zero 8200
hrgui_report_widths: .zero 1024
hrgui_report_formats: .zero 1024
.section .rdata,"r"
hrgui_report_GetDeviceCaps: .asciz "GetDeviceCaps"
hrgui_report_GetTextMetricsW: .asciz "GetTextMetricsW"
hrgui_report_DrawTextW: .asciz "DrawTextW"
.text
hbc_fn_hrgui_printreport:
push %rbp
mov %rsp,%rbp
sub $1024,%rsp
cmpq $0,hrgui_report_busy(%rip)
jne .Lgui_fail
movq $0,64(%rsp)
movq $0,72(%rsp)
movq $0,80(%rsp)
movq $0,88(%rsp)
movq $0,96(%rsp)
movq $0,104(%rsp)
movq $0,112(%rsp)
movq $0,120(%rsp)
movq $0,128(%rsp)
movq $0,136(%rsp)
movq $0,144(%rsp)
movq $0,152(%rsp)
movq $0,160(%rsp)
movq $0,168(%rsp)
movq $0,176(%rsp)
movq $0,184(%rsp)
movq $0,192(%rsp)
movq $0,200(%rsp)
movq $0,208(%rsp)
movq $0,216(%rsp)
movq $0,224(%rsp)
movq $0,232(%rsp)
movq $0,240(%rsp)
movq $0,248(%rsp)
movq $0,256(%rsp)
movq $0,264(%rsp)
movq $0,272(%rsp)
movq $0,280(%rsp)
movq $0,288(%rsp)
movq $0,296(%rsp)
movq $0,304(%rsp)
movq $0,312(%rsp)
movq $0,320(%rsp)
movq $0,328(%rsp)
movq $0,336(%rsp)
movq $0,344(%rsp)
movq $0,352(%rsp)
movq $0,360(%rsp)
movq $0,368(%rsp)
movq $0,376(%rsp)
movq $0,384(%rsp)
movq $0,392(%rsp)
movq $0,400(%rsp)
movq $0,408(%rsp)
movq $0,416(%rsp)
movq $0,424(%rsp)
movq $0,432(%rsp)
movq $0,440(%rsp)
movq $0,448(%rsp)
movq $0,456(%rsp)
movq $0,464(%rsp)
movq $0,472(%rsp)
movq $0,480(%rsp)
movq $0,488(%rsp)
movq $0,496(%rsp)
movq $0,504(%rsp)
movq $0,512(%rsp)
movq $0,520(%rsp)
movq $0,528(%rsp)
movq $0,536(%rsp)
movq $0,544(%rsp)
movq $0,552(%rsp)
movq $0,560(%rsp)
movq $0,568(%rsp)
movq $0,576(%rsp)
movq $0,584(%rsp)
movq $0,592(%rsp)
movq $0,600(%rsp)
movq $0,608(%rsp)
movq $0,616(%rsp)
movq $0,624(%rsp)
movq $0,632(%rsp)
movq $0,640(%rsp)
movq $0,648(%rsp)
movq $0,656(%rsp)
movq $0,664(%rsp)
movq $0,672(%rsp)
movq $0,680(%rsp)
movq $0,688(%rsp)
movq $0,696(%rsp)
movq $0,704(%rsp)
movq $0,712(%rsp)
movq $0,720(%rsp)
movq $0,728(%rsp)
movq $0,736(%rsp)
movq $0,744(%rsp)
movq $0,752(%rsp)
movq $0,760(%rsp)
movq $0,768(%rsp)
movq $0,776(%rsp)
movq $0,784(%rsp)
movq $0,792(%rsp)
movq $0,800(%rsp)
movq $0,808(%rsp)
movq $0,816(%rsp)
movq $0,824(%rsp)
movq $0,832(%rsp)
movq $0,840(%rsp)
movq $0,848(%rsp)
movq $0,856(%rsp)
movq $0,864(%rsp)
movq $0,872(%rsp)
movq $0,880(%rsp)
movq $0,888(%rsp)
movq $0,896(%rsp)
movq $0,904(%rsp)
movq $0,912(%rsp)
movq $0,920(%rsp)
movq $0,928(%rsp)
movq $0,936(%rsp)
movq $0,944(%rsp)
movq $0,952(%rsp)
movq $0,960(%rsp)
movq $0,968(%rsp)
movq $0,976(%rsp)
movq $0,984(%rsp)
movq $0,992(%rsp)
movq $0,1000(%rsp)
movq $0,1008(%rsp)
movq $0,1016(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmp $1000,%rax
ja .Lgui_fail
mov %rax,640(%rsp)
lea 64(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
xor %edx,%edx
.Lgui_v5_title_printreport:
movzwl (%rax,%rdx,2),%ecx
mov %cx,256(%rsp,%rdx,2)
test %ecx,%ecx
jz .Lgui_v5_title_done_printreport
cmp $127,%edx
jae .Lgui_fail
inc %edx
jmp .Lgui_v5_title_printreport
.Lgui_v5_title_done_printreport:
lea 48(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
lea hrgui_report_text(%rip),%r10
xor %edx,%edx
.Lgui_v5_copytext:
movzwl (%rax,%rdx,2),%ecx
mov %cx,(%r10,%rdx,2)
test %ecx,%ecx
jz .Lgui_v5_textdone
inc %edx
jmp .Lgui_v5_copytext
.Lgui_v5_textdone:
movq $1,hrgui_report_busy(%rip)
jmp .Lgui_v5_printinit
hbc_fn_hrgui_printbrowse:
push %rbp
mov %rsp,%rbp
sub $1024,%rsp
cmpq $0,hrgui_report_busy(%rip)
jne .Lgui_fail
movq $0,64(%rsp)
movq $0,72(%rsp)
movq $0,80(%rsp)
movq $0,88(%rsp)
movq $0,96(%rsp)
movq $0,104(%rsp)
movq $0,112(%rsp)
movq $0,120(%rsp)
movq $0,128(%rsp)
movq $0,136(%rsp)
movq $0,144(%rsp)
movq $0,152(%rsp)
movq $0,160(%rsp)
movq $0,168(%rsp)
movq $0,176(%rsp)
movq $0,184(%rsp)
movq $0,192(%rsp)
movq $0,200(%rsp)
movq $0,208(%rsp)
movq $0,216(%rsp)
movq $0,224(%rsp)
movq $0,232(%rsp)
movq $0,240(%rsp)
movq $0,248(%rsp)
movq $0,256(%rsp)
movq $0,264(%rsp)
movq $0,272(%rsp)
movq $0,280(%rsp)
movq $0,288(%rsp)
movq $0,296(%rsp)
movq $0,304(%rsp)
movq $0,312(%rsp)
movq $0,320(%rsp)
movq $0,328(%rsp)
movq $0,336(%rsp)
movq $0,344(%rsp)
movq $0,352(%rsp)
movq $0,360(%rsp)
movq $0,368(%rsp)
movq $0,376(%rsp)
movq $0,384(%rsp)
movq $0,392(%rsp)
movq $0,400(%rsp)
movq $0,408(%rsp)
movq $0,416(%rsp)
movq $0,424(%rsp)
movq $0,432(%rsp)
movq $0,440(%rsp)
movq $0,448(%rsp)
movq $0,456(%rsp)
movq $0,464(%rsp)
movq $0,472(%rsp)
movq $0,480(%rsp)
movq $0,488(%rsp)
movq $0,496(%rsp)
movq $0,504(%rsp)
movq $0,512(%rsp)
movq $0,520(%rsp)
movq $0,528(%rsp)
movq $0,536(%rsp)
movq $0,544(%rsp)
movq $0,552(%rsp)
movq $0,560(%rsp)
movq $0,568(%rsp)
movq $0,576(%rsp)
movq $0,584(%rsp)
movq $0,592(%rsp)
movq $0,600(%rsp)
movq $0,608(%rsp)
movq $0,616(%rsp)
movq $0,624(%rsp)
movq $0,632(%rsp)
movq $0,640(%rsp)
movq $0,648(%rsp)
movq $0,656(%rsp)
movq $0,664(%rsp)
movq $0,672(%rsp)
movq $0,680(%rsp)
movq $0,688(%rsp)
movq $0,696(%rsp)
movq $0,704(%rsp)
movq $0,712(%rsp)
movq $0,720(%rsp)
movq $0,728(%rsp)
movq $0,736(%rsp)
movq $0,744(%rsp)
movq $0,752(%rsp)
movq $0,760(%rsp)
movq $0,768(%rsp)
movq $0,776(%rsp)
movq $0,784(%rsp)
movq $0,792(%rsp)
movq $0,800(%rsp)
movq $0,808(%rsp)
movq $0,816(%rsp)
movq $0,824(%rsp)
movq $0,832(%rsp)
movq $0,840(%rsp)
movq $0,848(%rsp)
movq $0,856(%rsp)
movq $0,864(%rsp)
movq $0,872(%rsp)
movq $0,880(%rsp)
movq $0,888(%rsp)
movq $0,896(%rsp)
movq $0,904(%rsp)
movq $0,912(%rsp)
movq $0,920(%rsp)
movq $0,928(%rsp)
movq $0,936(%rsp)
movq $0,944(%rsp)
movq $0,952(%rsp)
movq $0,960(%rsp)
movq $0,968(%rsp)
movq $0,976(%rsp)
movq $0,984(%rsp)
movq $0,992(%rsp)
movq $0,1000(%rsp)
movq $0,1008(%rsp)
movq $0,1016(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmp $1000,%rax
ja .Lgui_fail
mov %rax,640(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $6,%rdi
jne .Lgui_fail
mov %rax,648(%rsp)
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rax
lea hrgui_cols(%rip),%r10
mov -8(%r10,%rax,8),%rax
cmp $1,%rax
jl .Lgui_fail
cmp $128,%rax
ja .Lgui_fail
mov %rax,656(%rsp)
lea 48(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
xor %edx,%edx
.Lgui_v5_title_printbrowse:
movzwl (%rax,%rdx,2),%ecx
mov %cx,256(%rsp,%rdx,2)
test %ecx,%ecx
jz .Lgui_v5_title_done_printbrowse
cmp $127,%edx
jae .Lgui_fail
inc %edx
jmp .Lgui_v5_title_printbrowse
.Lgui_v5_title_done_printbrowse:
movq $1,hrgui_report_busy(%rip)
jmp .Lgui_v5_printinit
.Lgui_v5_printinit:
lea hrgui_gdi(%rip),%rcx
call LoadLibraryA
test %rax,%rax
jz .Lgui_v5_printfail
mov %rax,592(%rsp)
mov 592(%rsp),%rcx
lea hrgui_print_StartDocW(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_v5_printfail
mov %rax,512(%rsp)
mov 592(%rsp),%rcx
lea hrgui_print_StartPage(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_v5_printfail
mov %rax,520(%rsp)
mov 592(%rsp),%rcx
lea hrgui_print_EndPage(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_v5_printfail
mov %rax,528(%rsp)
mov 592(%rsp),%rcx
lea hrgui_print_EndDoc(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_v5_printfail
mov %rax,536(%rsp)
mov 592(%rsp),%rcx
lea hrgui_print_AbortDoc(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_v5_printfail
mov %rax,544(%rsp)
mov 592(%rsp),%rcx
lea hrgui_print_DeleteDC(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_v5_printfail
mov %rax,552(%rsp)
mov 592(%rsp),%rcx
lea hrgui_report_GetDeviceCaps(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_v5_printfail
mov %rax,568(%rsp)
mov 592(%rsp),%rcx
lea hrgui_report_GetTextMetricsW(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_v5_printfail
mov %rax,576(%rsp)
lea hrgui_user32(%rip),%rcx
call LoadLibraryA
test %rax,%rax
jz .Lgui_v5_printfail
mov %rax,%rcx
lea hrgui_report_DrawTextW(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_v5_printfail
mov %rax,584(%rsp)
lea hrgui_kernel32(%rip),%rcx
call LoadLibraryA
test %rax,%rax
jz .Lgui_v5_printfail
mov %rax,%rcx
lea hrgui_print_GlobalFree(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_v5_printfail
mov %rax,560(%rsp)
call hrgui_dialog_init
test %rax,%rax
jz .Lgui_v5_printfail
mov %rax,%rcx
lea hrgui_print_PrintDlgW(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lgui_v5_printfail
movl $120,64(%rsp)
mov hrgui_running(%rip),%rcx
mov %rcx,72(%rsp)
movl $268,104(%rsp)
movw $1,116(%rsp)
lea 64(%rsp),%rcx
call *%rax
test %eax,%eax
jz .Lgui_v5_printcancel
cmpq $0,96(%rsp)
je .Lgui_v5_printfail
mov 96(%rsp),%rcx
mov $8,%edx
call *568(%rsp)
test %eax,%eax
jle .Lgui_v5_printfail
mov %eax,%eax
mov %rax,664(%rsp)
mov 96(%rsp),%rcx
mov $10,%edx
call *568(%rsp)
test %eax,%eax
jle .Lgui_v5_printfail
mov %eax,%eax
mov %rax,672(%rsp)
mov 96(%rsp),%rcx
mov $88,%edx
call *568(%rsp)
test %eax,%eax
jle .Lgui_v5_printfail
mov %eax,%eax
mov %rax,680(%rsp)
mov 96(%rsp),%rcx
mov $90,%edx
call *568(%rsp)
test %eax,%eax
jle .Lgui_v5_printfail
mov %eax,%eax
mov %rax,688(%rsp)
shrq $1,680(%rsp)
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
mov 648(%rsp),%rcx
call *hrgui_api_IsWindow(%rip)
test %rax,%rax
jz .Lgui_v5_printfail
mov 648(%rsp),%rcx
mov $4100,%edx
xor %r8d,%r8d
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
cmp $10000,%rax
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
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
cmp $1,%rax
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
ret
.Lgui_v5_draw:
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
ret
.Lgui_v5_columns:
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
lea -224(%rbp),%r9
call *hrgui_api_SendMessageW(%rip)
test %eax,%eax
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
lea -224(%rbp),%r9
call *hrgui_api_SendMessageW(%rip)
test %eax,%eax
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
ret
.bss
.align 8
hrgui_web_count: .zero 8
hrgui_web_records: .zero 262144
hrgui_web_ids: .zero 4096
hrgui_web_error: .zero 8
hrgui_web_loader: .zero 8
hrgui_web_create: .zero 8
hrgui_web_getrect: .zero 8
hrgui_web_memfree: .zero 8
hrgui_web_coinitialized: .zero 8
.align 8
hrgui_web_vtbl_env: .zero 32
.align 8
hrgui_web_vtbl_ctrl: .zero 32
.align 8
hrgui_web_vtbl_script: .zero 32
.section .rdata,"r"
hrgui_web_ole: .asciz "ole32.dll"
hrgui_web_loadex: .asciz "LoadLibraryExW"
hrgui_web_create_name: .asciz "CreateCoreWebView2EnvironmentWithOptions"
hrgui_web_coinit: .asciz "CoInitializeEx"
hrgui_web_memfree_name: .asciz "CoTaskMemFree"
hrgui_web_getrect_name: .asciz "GetClientRect"
.align 2
hrgui_web_loadername:
.byte 87,0,101,0,98,0,86,0,105,0,101,0,119,0,50,0,76,0,111,0,97,0,100,0,101,0,114,0,46,0,100,0,108,0,108,0,0,0
.align 2
hrgui_web_welcome:
.byte 60,0,104,0,116,0,109,0,108,0,62,0,60,0,98,0,111,0,100,0,121,0,32,0,115,0,116,0,121,0,108,0,101,0,61,0,39,0,102,0,111,0,110,0,116,0,45,0,102,0,97,0,109,0,105,0
.byte 108,0,121,0,58,0,83,0,101,0,103,0,111,0,101,0,32,0,85,0,73,0,59,0,112,0,97,0,100,0,100,0,105,0,110,0,103,0,58,0,50,0,53,0,112,0,120,0,39,0,62,0,60,0,104,0
.byte 50,0,62,0,72,0,97,0,114,0,98,0,111,0,117,0,114,0,82,0,117,0,115,0,116,0,32,0,87,0,101,0,98,0,86,0,105,0,101,0,119,0,50,0,60,0,47,0,104,0,50,0,62,0,60,0
.byte 112,0,62,0,77,0,111,0,116,0,111,0,114,0,32,0,119,0,101,0,98,0,32,0,108,0,105,0,115,0,116,0,111,0,46,0,60,0,47,0,112,0,62,0,60,0,47,0,98,0,111,0,100,0,121,0
.byte 62,0,60,0,47,0,104,0,116,0,109,0,108,0,62,0,0,0
.align 2
hrgui_web_demo_map:
.byte 60,0,33,0,100,0,111,0,99,0,116,0,121,0,112,0,101,0,32,0,104,0,116,0,109,0,108,0,62,0,60,0,104,0,116,0,109,0,108,0,32,0,108,0,97,0,110,0,103,0,61,0,34,0,101,0
.byte 115,0,34,0,62,0,60,0,109,0,101,0,116,0,97,0,32,0,99,0,104,0,97,0,114,0,115,0,101,0,116,0,61,0,34,0,117,0,116,0,102,0,45,0,56,0,34,0,62,0,60,0,116,0,105,0
.byte 116,0,108,0,101,0,62,0,77,0,97,0,112,0,97,0,32,0,100,0,101,0,32,0,99,0,111,0,111,0,114,0,100,0,101,0,110,0,97,0,100,0,97,0,115,0,60,0,47,0,116,0,105,0,116,0
.byte 108,0,101,0,62,0,10,0,60,0,115,0,116,0,121,0,108,0,101,0,62,0,42,0,123,0,98,0,111,0,120,0,45,0,115,0,105,0,122,0,105,0,110,0,103,0,58,0,98,0,111,0,114,0,100,0
.byte 101,0,114,0,45,0,98,0,111,0,120,0,125,0,98,0,111,0,100,0,121,0,123,0,109,0,97,0,114,0,103,0,105,0,110,0,58,0,48,0,59,0,98,0,97,0,99,0,107,0,103,0,114,0,111,0
.byte 117,0,110,0,100,0,58,0,35,0,102,0,52,0,102,0,55,0,102,0,97,0,59,0,99,0,111,0,108,0,111,0,114,0,58,0,35,0,49,0,56,0,51,0,51,0,52,0,97,0,59,0,102,0,111,0
.byte 110,0,116,0,58,0,49,0,52,0,112,0,120,0,32,0,83,0,101,0,103,0,111,0,101,0,32,0,85,0,73,0,44,0,115,0,97,0,110,0,115,0,45,0,115,0,101,0,114,0,105,0,102,0,125,0
.byte 104,0,101,0,97,0,100,0,101,0,114,0,123,0,112,0,97,0,100,0,100,0,105,0,110,0,103,0,58,0,49,0,50,0,112,0,120,0,32,0,49,0,54,0,112,0,120,0,59,0,100,0,105,0,115,0
.byte 112,0,108,0,97,0,121,0,58,0,102,0,108,0,101,0,120,0,59,0,103,0,97,0,112,0,58,0,56,0,112,0,120,0,59,0,97,0,108,0,105,0,103,0,110,0,45,0,105,0,116,0,101,0,109,0
.byte 115,0,58,0,99,0,101,0,110,0,116,0,101,0,114,0,59,0,102,0,108,0,101,0,120,0,45,0,119,0,114,0,97,0,112,0,58,0,119,0,114,0,97,0,112,0,125,0,98,0,117,0,116,0,116,0
.byte 111,0,110,0,123,0,98,0,111,0,114,0,100,0,101,0,114,0,58,0,49,0,112,0,120,0,32,0,115,0,111,0,108,0,105,0,100,0,32,0,35,0,97,0,57,0,98,0,98,0,99,0,57,0,59,0
.byte 98,0,97,0,99,0,107,0,103,0,114,0,111,0,117,0,110,0,100,0,58,0,119,0,104,0,105,0,116,0,101,0,59,0,99,0,111,0,108,0,111,0,114,0,58,0,35,0,49,0,56,0,51,0,51,0
.byte 52,0,97,0,59,0,98,0,111,0,114,0,100,0,101,0,114,0,45,0,114,0,97,0,100,0,105,0,117,0,115,0,58,0,53,0,112,0,120,0,59,0,112,0,97,0,100,0,100,0,105,0,110,0,103,0
.byte 58,0,54,0,112,0,120,0,32,0,49,0,48,0,112,0,120,0,125,0,99,0,97,0,110,0,118,0,97,0,115,0,123,0,100,0,105,0,115,0,112,0,108,0,97,0,121,0,58,0,98,0,108,0,111,0
.byte 99,0,107,0,59,0,119,0,105,0,100,0,116,0,104,0,58,0,49,0,48,0,48,0,37,0,59,0,104,0,101,0,105,0,103,0,104,0,116,0,58,0,99,0,97,0,108,0,99,0,40,0,49,0,48,0
.byte 48,0,118,0,104,0,32,0,45,0,32,0,57,0,50,0,112,0,120,0,41,0,59,0,109,0,105,0,110,0,45,0,104,0,101,0,105,0,103,0,104,0,116,0,58,0,49,0,56,0,48,0,112,0,120,0
.byte 59,0,98,0,97,0,99,0,107,0,103,0,114,0,111,0,117,0,110,0,100,0,58,0,35,0,101,0,53,0,101,0,101,0,102,0,52,0,59,0,116,0,111,0,117,0,99,0,104,0,45,0,97,0,99,0
.byte 116,0,105,0,111,0,110,0,58,0,110,0,111,0,110,0,101,0,125,0,102,0,111,0,111,0,116,0,101,0,114,0,123,0,112,0,97,0,100,0,100,0,105,0,110,0,103,0,58,0,56,0,112,0,120,0
.byte 32,0,49,0,54,0,112,0,120,0,59,0,102,0,111,0,110,0,116,0,45,0,115,0,105,0,122,0,101,0,58,0,49,0,50,0,112,0,120,0,125,0,60,0,47,0,115,0,116,0,121,0,108,0,101,0
.byte 62,0,10,0,60,0,104,0,101,0,97,0,100,0,101,0,114,0,62,0,60,0,115,0,116,0,114,0,111,0,110,0,103,0,62,0,77,0,97,0,112,0,97,0,32,0,100,0,101,0,32,0,99,0,111,0
.byte 111,0,114,0,100,0,101,0,110,0,97,0,100,0,97,0,115,0,60,0,47,0,115,0,116,0,114,0,111,0,110,0,103,0,62,0,60,0,98,0,117,0,116,0,116,0,111,0,110,0,32,0,105,0,100,0
.byte 61,0,34,0,122,0,105,0,110,0,34,0,62,0,43,0,60,0,47,0,98,0,117,0,116,0,116,0,111,0,110,0,62,0,60,0,98,0,117,0,116,0,116,0,111,0,110,0,32,0,105,0,100,0,61,0
.byte 34,0,122,0,111,0,117,0,116,0,34,0,62,0,18,34,60,0,47,0,98,0,117,0,116,0,116,0,111,0,110,0,62,0,60,0,98,0,117,0,116,0,116,0,111,0,110,0,32,0,105,0,100,0,61,0
.byte 34,0,114,0,101,0,115,0,101,0,116,0,34,0,62,0,82,0,101,0,115,0,116,0,97,0,98,0,108,0,101,0,99,0,101,0,114,0,60,0,47,0,98,0,117,0,116,0,116,0,111,0,110,0,62,0
.byte 60,0,115,0,112,0,97,0,110,0,32,0,105,0,100,0,61,0,34,0,105,0,110,0,102,0,111,0,34,0,62,0,60,0,47,0,115,0,112,0,97,0,110,0,62,0,60,0,47,0,104,0,101,0,97,0
.byte 100,0,101,0,114,0,62,0,60,0,99,0,97,0,110,0,118,0,97,0,115,0,32,0,105,0,100,0,61,0,34,0,99,0,34,0,62,0,60,0,47,0,99,0,97,0,110,0,118,0,97,0,115,0,62,0
.byte 60,0,102,0,111,0,111,0,116,0,101,0,114,0,62,0,67,0,117,0,97,0,100,0,114,0,237,0,99,0,117,0,108,0,97,0,32,0,103,0,101,0,111,0,103,0,114,0,225,0,102,0,105,0,99,0
.byte 97,0,32,0,115,0,105,0,110,0,32,0,99,0,97,0,114,0,116,0,111,0,103,0,114,0,97,0,102,0,237,0,97,0,32,0,118,0,105,0,97,0,108,0,46,0,32,0,65,0,114,0,114,0,97,0
.byte 115,0,116,0,114,0,97,0,32,0,112,0,97,0,114,0,97,0,32,0,109,0,111,0,118,0,101,0,114,0,59,0,32,0,114,0,117,0,101,0,100,0,97,0,32,0,112,0,97,0,114,0,97,0,32,0
.byte 97,0,109,0,112,0,108,0,105,0,97,0,114,0,46,0,32,0,67,0,111,0,111,0,114,0,100,0,101,0,110,0,97,0,100,0,97,0,115,0,32,0,105,0,108,0,117,0,115,0,116,0,114,0,97,0
.byte 116,0,105,0,118,0,97,0,115,0,46,0,60,0,47,0,102,0,111,0,111,0,116,0,101,0,114,0,62,0,10,0,60,0,115,0,99,0,114,0,105,0,112,0,116,0,62,0,10,0,99,0,111,0,110,0
.byte 115,0,116,0,32,0,99,0,61,0,100,0,111,0,99,0,117,0,109,0,101,0,110,0,116,0,46,0,113,0,117,0,101,0,114,0,121,0,83,0,101,0,108,0,101,0,99,0,116,0,111,0,114,0,40,0
.byte 39,0,35,0,99,0,39,0,41,0,44,0,103,0,61,0,99,0,46,0,103,0,101,0,116,0,67,0,111,0,110,0,116,0,101,0,120,0,116,0,40,0,39,0,50,0,100,0,39,0,41,0,44,0,105,0
.byte 110,0,102,0,111,0,61,0,100,0,111,0,99,0,117,0,109,0,101,0,110,0,116,0,46,0,113,0,117,0,101,0,114,0,121,0,83,0,101,0,108,0,101,0,99,0,116,0,111,0,114,0,40,0,39,0
.byte 35,0,105,0,110,0,102,0,111,0,39,0,41,0,59,0,10,0,99,0,111,0,110,0,115,0,116,0,32,0,112,0,105,0,110,0,115,0,61,0,91,0,91,0,45,0,49,0,48,0,57,0,46,0,57,0
.byte 51,0,44,0,50,0,55,0,46,0,52,0,57,0,44,0,39,0,67,0,105,0,117,0,100,0,97,0,100,0,32,0,79,0,98,0,114,0,101,0,103,0,243,0,110,0,39,0,93,0,44,0,91,0,45,0
.byte 57,0,57,0,46,0,49,0,51,0,44,0,49,0,57,0,46,0,52,0,51,0,44,0,39,0,67,0,105,0,117,0,100,0,97,0,100,0,32,0,100,0,101,0,32,0,77,0,233,0,120,0,105,0,99,0
.byte 111,0,39,0,93,0,44,0,91,0,45,0,49,0,49,0,48,0,46,0,57,0,53,0,44,0,50,0,57,0,46,0,48,0,55,0,44,0,39,0,72,0,101,0,114,0,109,0,111,0,115,0,105,0,108,0
.byte 108,0,111,0,39,0,93,0,44,0,91,0,45,0,51,0,46,0,55,0,48,0,44,0,52,0,48,0,46,0,52,0,50,0,44,0,39,0,77,0,97,0,100,0,114,0,105,0,100,0,39,0,93,0,93,0
.byte 59,0,10,0,108,0,101,0,116,0,32,0,108,0,111,0,110,0,61,0,45,0,56,0,48,0,44,0,108,0,97,0,116,0,61,0,50,0,55,0,44,0,122,0,61,0,49,0,44,0,100,0,114,0,97,0
.byte 103,0,61,0,110,0,117,0,108,0,108,0,44,0,119,0,61,0,49,0,44,0,104,0,61,0,49,0,44,0,115,0,61,0,49,0,59,0,10,0,102,0,117,0,110,0,99,0,116,0,105,0,111,0,110,0
.byte 32,0,114,0,101,0,110,0,100,0,101,0,114,0,40,0,41,0,123,0,108,0,101,0,116,0,32,0,114,0,61,0,99,0,46,0,103,0,101,0,116,0,66,0,111,0,117,0,110,0,100,0,105,0,110,0
.byte 103,0,67,0,108,0,105,0,101,0,110,0,116,0,82,0,101,0,99,0,116,0,40,0,41,0,44,0,100,0,61,0,100,0,101,0,118,0,105,0,99,0,101,0,80,0,105,0,120,0,101,0,108,0,82,0
.byte 97,0,116,0,105,0,111,0,124,0,124,0,49,0,59,0,119,0,61,0,114,0,46,0,119,0,105,0,100,0,116,0,104,0,59,0,104,0,61,0,114,0,46,0,104,0,101,0,105,0,103,0,104,0,116,0
.byte 59,0,99,0,46,0,119,0,105,0,100,0,116,0,104,0,61,0,77,0,97,0,116,0,104,0,46,0,114,0,111,0,117,0,110,0,100,0,40,0,119,0,42,0,100,0,41,0,59,0,99,0,46,0,104,0
.byte 101,0,105,0,103,0,104,0,116,0,61,0,77,0,97,0,116,0,104,0,46,0,114,0,111,0,117,0,110,0,100,0,40,0,104,0,42,0,100,0,41,0,59,0,103,0,46,0,115,0,101,0,116,0,84,0
.byte 114,0,97,0,110,0,115,0,102,0,111,0,114,0,109,0,40,0,100,0,44,0,48,0,44,0,48,0,44,0,100,0,44,0,48,0,44,0,48,0,41,0,59,0,115,0,61,0,77,0,97,0,116,0,104,0
.byte 46,0,109,0,105,0,110,0,40,0,119,0,47,0,51,0,54,0,48,0,44,0,104,0,47,0,49,0,56,0,48,0,41,0,42,0,122,0,59,0,103,0,46,0,99,0,108,0,101,0,97,0,114,0,82,0
.byte 101,0,99,0,116,0,40,0,48,0,44,0,48,0,44,0,119,0,44,0,104,0,41,0,59,0,108,0,101,0,116,0,32,0,120,0,61,0,97,0,61,0,62,0,119,0,47,0,50,0,43,0,40,0,97,0
.byte 45,0,108,0,111,0,110,0,41,0,42,0,115,0,44,0,121,0,61,0,97,0,61,0,62,0,104,0,47,0,50,0,45,0,40,0,97,0,45,0,108,0,97,0,116,0,41,0,42,0,115,0,59,0,10,0
.byte 108,0,101,0,116,0,32,0,115,0,116,0,101,0,112,0,61,0,122,0,62,0,61,0,56,0,63,0,53,0,58,0,122,0,62,0,61,0,51,0,63,0,49,0,53,0,58,0,51,0,48,0,59,0,103,0
.byte 46,0,108,0,105,0,110,0,101,0,87,0,105,0,100,0,116,0,104,0,61,0,49,0,59,0,103,0,46,0,115,0,116,0,114,0,111,0,107,0,101,0,83,0,116,0,121,0,108,0,101,0,61,0,39,0
.byte 35,0,98,0,52,0,99,0,56,0,100,0,54,0,39,0,59,0,103,0,46,0,102,0,105,0,108,0,108,0,83,0,116,0,121,0,108,0,101,0,61,0,39,0,35,0,53,0,53,0,55,0,50,0,56,0
.byte 54,0,39,0,59,0,103,0,46,0,102,0,111,0,110,0,116,0,61,0,39,0,49,0,49,0,112,0,120,0,32,0,83,0,101,0,103,0,111,0,101,0,32,0,85,0,73,0,39,0,59,0,10,0,102,0
.byte 111,0,114,0,40,0,108,0,101,0,116,0,32,0,97,0,61,0,45,0,49,0,56,0,48,0,59,0,97,0,60,0,61,0,49,0,56,0,48,0,59,0,97,0,43,0,61,0,115,0,116,0,101,0,112,0
.byte 41,0,123,0,103,0,46,0,98,0,101,0,103,0,105,0,110,0,80,0,97,0,116,0,104,0,40,0,41,0,59,0,103,0,46,0,109,0,111,0,118,0,101,0,84,0,111,0,40,0,120,0,40,0,97,0
.byte 41,0,44,0,121,0,40,0,45,0,57,0,48,0,41,0,41,0,59,0,103,0,46,0,108,0,105,0,110,0,101,0,84,0,111,0,40,0,120,0,40,0,97,0,41,0,44,0,121,0,40,0,57,0,48,0
.byte 41,0,41,0,59,0,103,0,46,0,115,0,116,0,114,0,111,0,107,0,101,0,40,0,41,0,59,0,105,0,102,0,40,0,120,0,40,0,97,0,41,0,62,0,52,0,38,0,38,0,120,0,40,0,97,0
.byte 41,0,60,0,119,0,45,0,51,0,48,0,41,0,103,0,46,0,102,0,105,0,108,0,108,0,84,0,101,0,120,0,116,0,40,0,97,0,43,0,39,0,176,0,39,0,44,0,120,0,40,0,97,0,41,0
.byte 43,0,51,0,44,0,49,0,53,0,41,0,125,0,10,0,102,0,111,0,114,0,40,0,108,0,101,0,116,0,32,0,97,0,61,0,45,0,57,0,48,0,59,0,97,0,60,0,61,0,57,0,48,0,59,0
.byte 97,0,43,0,61,0,115,0,116,0,101,0,112,0,41,0,123,0,103,0,46,0,98,0,101,0,103,0,105,0,110,0,80,0,97,0,116,0,104,0,40,0,41,0,59,0,103,0,46,0,109,0,111,0,118,0
.byte 101,0,84,0,111,0,40,0,120,0,40,0,45,0,49,0,56,0,48,0,41,0,44,0,121,0,40,0,97,0,41,0,41,0,59,0,103,0,46,0,108,0,105,0,110,0,101,0,84,0,111,0,40,0,120,0
.byte 40,0,49,0,56,0,48,0,41,0,44,0,121,0,40,0,97,0,41,0,41,0,59,0,103,0,46,0,115,0,116,0,114,0,111,0,107,0,101,0,40,0,41,0,59,0,105,0,102,0,40,0,121,0,40,0
.byte 97,0,41,0,62,0,50,0,48,0,38,0,38,0,121,0,40,0,97,0,41,0,60,0,104,0,45,0,54,0,41,0,103,0,46,0,102,0,105,0,108,0,108,0,84,0,101,0,120,0,116,0,40,0,97,0
.byte 43,0,39,0,176,0,39,0,44,0,53,0,44,0,121,0,40,0,97,0,41,0,45,0,51,0,41,0,125,0,10,0,102,0,111,0,114,0,40,0,108,0,101,0,116,0,32,0,91,0,97,0,44,0,98,0
.byte 44,0,110,0,97,0,109,0,101,0,93,0,32,0,111,0,102,0,32,0,112,0,105,0,110,0,115,0,41,0,123,0,108,0,101,0,116,0,32,0,112,0,120,0,61,0,120,0,40,0,97,0,41,0,44,0
.byte 112,0,121,0,61,0,121,0,40,0,98,0,41,0,59,0,105,0,102,0,40,0,112,0,120,0,60,0,48,0,124,0,124,0,112,0,120,0,62,0,119,0,124,0,124,0,112,0,121,0,60,0,48,0,124,0
.byte 124,0,112,0,121,0,62,0,104,0,41,0,99,0,111,0,110,0,116,0,105,0,110,0,117,0,101,0,59,0,103,0,46,0,98,0,101,0,103,0,105,0,110,0,80,0,97,0,116,0,104,0,40,0,41,0
.byte 59,0,103,0,46,0,97,0,114,0,99,0,40,0,112,0,120,0,44,0,112,0,121,0,44,0,53,0,44,0,48,0,44,0,77,0,97,0,116,0,104,0,46,0,80,0,73,0,42,0,50,0,41,0,59,0
.byte 103,0,46,0,102,0,105,0,108,0,108,0,83,0,116,0,121,0,108,0,101,0,61,0,39,0,35,0,99,0,101,0,52,0,102,0,51,0,53,0,39,0,59,0,103,0,46,0,102,0,105,0,108,0,108,0
.byte 40,0,41,0,59,0,103,0,46,0,102,0,105,0,108,0,108,0,83,0,116,0,121,0,108,0,101,0,61,0,39,0,35,0,49,0,57,0,51,0,56,0,52,0,101,0,39,0,59,0,103,0,46,0,102,0
.byte 105,0,108,0,108,0,84,0,101,0,120,0,116,0,40,0,110,0,97,0,109,0,101,0,44,0,112,0,120,0,43,0,56,0,44,0,112,0,121,0,45,0,54,0,41,0,125,0,105,0,110,0,102,0,111,0
.byte 46,0,116,0,101,0,120,0,116,0,67,0,111,0,110,0,116,0,101,0,110,0,116,0,61,0,39,0,67,0,101,0,110,0,116,0,114,0,111,0,32,0,39,0,43,0,108,0,97,0,116,0,46,0,116,0
.byte 111,0,70,0,105,0,120,0,101,0,100,0,40,0,50,0,41,0,43,0,39,0,176,0,44,0,32,0,39,0,43,0,108,0,111,0,110,0,46,0,116,0,111,0,70,0,105,0,120,0,101,0,100,0,40,0
.byte 50,0,41,0,43,0,39,0,176,0,32,0,183,0,32,0,39,0,43,0,122,0,46,0,116,0,111,0,70,0,105,0,120,0,101,0,100,0,40,0,49,0,41,0,43,0,39,0,120,0,39,0,125,0,10,0
.byte 102,0,117,0,110,0,99,0,116,0,105,0,111,0,110,0,32,0,122,0,111,0,111,0,109,0,40,0,107,0,41,0,123,0,122,0,61,0,77,0,97,0,116,0,104,0,46,0,109,0,97,0,120,0,40,0
.byte 46,0,54,0,44,0,77,0,97,0,116,0,104,0,46,0,109,0,105,0,110,0,40,0,50,0,53,0,44,0,122,0,42,0,107,0,41,0,41,0,59,0,114,0,101,0,110,0,100,0,101,0,114,0,40,0
.byte 41,0,125,0,10,0,100,0,111,0,99,0,117,0,109,0,101,0,110,0,116,0,46,0,113,0,117,0,101,0,114,0,121,0,83,0,101,0,108,0,101,0,99,0,116,0,111,0,114,0,40,0,39,0,35,0
.byte 122,0,105,0,110,0,39,0,41,0,46,0,111,0,110,0,99,0,108,0,105,0,99,0,107,0,61,0,40,0,41,0,61,0,62,0,122,0,111,0,111,0,109,0,40,0,49,0,46,0,51,0,41,0,59,0
.byte 100,0,111,0,99,0,117,0,109,0,101,0,110,0,116,0,46,0,113,0,117,0,101,0,114,0,121,0,83,0,101,0,108,0,101,0,99,0,116,0,111,0,114,0,40,0,39,0,35,0,122,0,111,0,117,0
.byte 116,0,39,0,41,0,46,0,111,0,110,0,99,0,108,0,105,0,99,0,107,0,61,0,40,0,41,0,61,0,62,0,122,0,111,0,111,0,109,0,40,0,49,0,47,0,49,0,46,0,51,0,41,0,59,0
.byte 100,0,111,0,99,0,117,0,109,0,101,0,110,0,116,0,46,0,113,0,117,0,101,0,114,0,121,0,83,0,101,0,108,0,101,0,99,0,116,0,111,0,114,0,40,0,39,0,35,0,114,0,101,0,115,0
.byte 101,0,116,0,39,0,41,0,46,0,111,0,110,0,99,0,108,0,105,0,99,0,107,0,61,0,40,0,41,0,61,0,62,0,123,0,108,0,111,0,110,0,61,0,45,0,56,0,48,0,59,0,108,0,97,0
.byte 116,0,61,0,50,0,55,0,59,0,122,0,61,0,49,0,59,0,114,0,101,0,110,0,100,0,101,0,114,0,40,0,41,0,125,0,59,0,10,0,99,0,46,0,97,0,100,0,100,0,69,0,118,0,101,0
.byte 110,0,116,0,76,0,105,0,115,0,116,0,101,0,110,0,101,0,114,0,40,0,39,0,112,0,111,0,105,0,110,0,116,0,101,0,114,0,100,0,111,0,119,0,110,0,39,0,44,0,101,0,61,0,62,0
.byte 123,0,100,0,114,0,97,0,103,0,61,0,91,0,101,0,46,0,99,0,108,0,105,0,101,0,110,0,116,0,88,0,44,0,101,0,46,0,99,0,108,0,105,0,101,0,110,0,116,0,89,0,44,0,108,0
.byte 111,0,110,0,44,0,108,0,97,0,116,0,93,0,59,0,99,0,46,0,115,0,101,0,116,0,80,0,111,0,105,0,110,0,116,0,101,0,114,0,67,0,97,0,112,0,116,0,117,0,114,0,101,0,40,0
.byte 101,0,46,0,112,0,111,0,105,0,110,0,116,0,101,0,114,0,73,0,100,0,41,0,125,0,41,0,59,0,99,0,46,0,97,0,100,0,100,0,69,0,118,0,101,0,110,0,116,0,76,0,105,0,115,0
.byte 116,0,101,0,110,0,101,0,114,0,40,0,39,0,112,0,111,0,105,0,110,0,116,0,101,0,114,0,109,0,111,0,118,0,101,0,39,0,44,0,101,0,61,0,62,0,123,0,105,0,102,0,40,0,33,0
.byte 100,0,114,0,97,0,103,0,41,0,114,0,101,0,116,0,117,0,114,0,110,0,59,0,108,0,111,0,110,0,61,0,77,0,97,0,116,0,104,0,46,0,109,0,97,0,120,0,40,0,45,0,49,0,56,0
.byte 48,0,44,0,77,0,97,0,116,0,104,0,46,0,109,0,105,0,110,0,40,0,49,0,56,0,48,0,44,0,100,0,114,0,97,0,103,0,91,0,50,0,93,0,45,0,40,0,101,0,46,0,99,0,108,0
.byte 105,0,101,0,110,0,116,0,88,0,45,0,100,0,114,0,97,0,103,0,91,0,48,0,93,0,41,0,47,0,115,0,41,0,41,0,59,0,108,0,97,0,116,0,61,0,77,0,97,0,116,0,104,0,46,0
.byte 109,0,97,0,120,0,40,0,45,0,57,0,48,0,44,0,77,0,97,0,116,0,104,0,46,0,109,0,105,0,110,0,40,0,57,0,48,0,44,0,100,0,114,0,97,0,103,0,91,0,51,0,93,0,43,0
.byte 40,0,101,0,46,0,99,0,108,0,105,0,101,0,110,0,116,0,89,0,45,0,100,0,114,0,97,0,103,0,91,0,49,0,93,0,41,0,47,0,115,0,41,0,41,0,59,0,114,0,101,0,110,0,100,0
.byte 101,0,114,0,40,0,41,0,125,0,41,0,59,0,99,0,46,0,97,0,100,0,100,0,69,0,118,0,101,0,110,0,116,0,76,0,105,0,115,0,116,0,101,0,110,0,101,0,114,0,40,0,39,0,112,0
.byte 111,0,105,0,110,0,116,0,101,0,114,0,117,0,112,0,39,0,44,0,40,0,41,0,61,0,62,0,100,0,114,0,97,0,103,0,61,0,110,0,117,0,108,0,108,0,41,0,59,0,99,0,46,0,97,0
.byte 100,0,100,0,69,0,118,0,101,0,110,0,116,0,76,0,105,0,115,0,116,0,101,0,110,0,101,0,114,0,40,0,39,0,112,0,111,0,105,0,110,0,116,0,101,0,114,0,99,0,97,0,110,0,99,0
.byte 101,0,108,0,39,0,44,0,40,0,41,0,61,0,62,0,100,0,114,0,97,0,103,0,61,0,110,0,117,0,108,0,108,0,41,0,59,0,99,0,46,0,97,0,100,0,100,0,69,0,118,0,101,0,110,0
.byte 116,0,76,0,105,0,115,0,116,0,101,0,110,0,101,0,114,0,40,0,39,0,119,0,104,0,101,0,101,0,108,0,39,0,44,0,101,0,61,0,62,0,123,0,101,0,46,0,112,0,114,0,101,0,118,0
.byte 101,0,110,0,116,0,68,0,101,0,102,0,97,0,117,0,108,0,116,0,40,0,41,0,59,0,122,0,111,0,111,0,109,0,40,0,101,0,46,0,100,0,101,0,108,0,116,0,97,0,89,0,60,0,48,0
.byte 63,0,49,0,46,0,49,0,53,0,58,0,49,0,47,0,49,0,46,0,49,0,53,0,41,0,125,0,44,0,123,0,112,0,97,0,115,0,115,0,105,0,118,0,101,0,58,0,102,0,97,0,108,0,115,0
.byte 101,0,125,0,41,0,59,0,119,0,105,0,110,0,100,0,111,0,119,0,46,0,104,0,114,0,77,0,97,0,112,0,83,0,101,0,116,0,82,0,101,0,103,0,105,0,111,0,110,0,61,0,40,0,97,0
.byte 44,0,98,0,44,0,107,0,41,0,61,0,62,0,123,0,105,0,102,0,40,0,33,0,91,0,97,0,44,0,98,0,44,0,107,0,93,0,46,0,101,0,118,0,101,0,114,0,121,0,40,0,78,0,117,0
.byte 109,0,98,0,101,0,114,0,46,0,105,0,115,0,70,0,105,0,110,0,105,0,116,0,101,0,41,0,124,0,124,0,77,0,97,0,116,0,104,0,46,0,97,0,98,0,115,0,40,0,97,0,41,0,62,0
.byte 49,0,56,0,48,0,124,0,124,0,77,0,97,0,116,0,104,0,46,0,97,0,98,0,115,0,40,0,98,0,41,0,62,0,57,0,48,0,124,0,124,0,107,0,60,0,46,0,54,0,124,0,124,0,107,0
.byte 62,0,50,0,53,0,41,0,114,0,101,0,116,0,117,0,114,0,110,0,32,0,102,0,97,0,108,0,115,0,101,0,59,0,108,0,111,0,110,0,61,0,97,0,59,0,108,0,97,0,116,0,61,0,98,0
.byte 59,0,122,0,61,0,107,0,59,0,114,0,101,0,110,0,100,0,101,0,114,0,40,0,41,0,59,0,114,0,101,0,116,0,117,0,114,0,110,0,32,0,116,0,114,0,117,0,101,0,125,0,59,0,10,0
.byte 119,0,105,0,110,0,100,0,111,0,119,0,46,0,104,0,114,0,77,0,97,0,112,0,65,0,100,0,100,0,80,0,105,0,110,0,61,0,40,0,97,0,44,0,98,0,44,0,110,0,97,0,109,0,101,0
.byte 41,0,61,0,62,0,123,0,105,0,102,0,40,0,33,0,91,0,97,0,44,0,98,0,93,0,46,0,101,0,118,0,101,0,114,0,121,0,40,0,78,0,117,0,109,0,98,0,101,0,114,0,46,0,105,0
.byte 115,0,70,0,105,0,110,0,105,0,116,0,101,0,41,0,124,0,124,0,77,0,97,0,116,0,104,0,46,0,97,0,98,0,115,0,40,0,97,0,41,0,62,0,49,0,56,0,48,0,124,0,124,0,77,0
.byte 97,0,116,0,104,0,46,0,97,0,98,0,115,0,40,0,98,0,41,0,62,0,57,0,48,0,124,0,124,0,116,0,121,0,112,0,101,0,111,0,102,0,32,0,110,0,97,0,109,0,101,0,33,0,61,0
.byte 61,0,39,0,115,0,116,0,114,0,105,0,110,0,103,0,39,0,124,0,124,0,110,0,97,0,109,0,101,0,46,0,108,0,101,0,110,0,103,0,116,0,104,0,62,0,49,0,50,0,48,0,124,0,124,0
.byte 112,0,105,0,110,0,115,0,46,0,108,0,101,0,110,0,103,0,116,0,104,0,62,0,61,0,53,0,48,0,48,0,41,0,114,0,101,0,116,0,117,0,114,0,110,0,32,0,102,0,97,0,108,0,115,0
.byte 101,0,59,0,112,0,105,0,110,0,115,0,46,0,112,0,117,0,115,0,104,0,40,0,91,0,97,0,44,0,98,0,44,0,110,0,97,0,109,0,101,0,93,0,41,0,59,0,114,0,101,0,110,0,100,0
.byte 101,0,114,0,40,0,41,0,59,0,114,0,101,0,116,0,117,0,114,0,110,0,32,0,116,0,114,0,117,0,101,0,125,0,59,0,10,0,119,0,105,0,110,0,100,0,111,0,119,0,46,0,104,0,114,0
.byte 77,0,97,0,112,0,67,0,108,0,101,0,97,0,114,0,80,0,105,0,110,0,115,0,61,0,40,0,41,0,61,0,62,0,123,0,112,0,105,0,110,0,115,0,46,0,108,0,101,0,110,0,103,0,116,0
.byte 104,0,61,0,48,0,59,0,114,0,101,0,110,0,100,0,101,0,114,0,40,0,41,0,59,0,114,0,101,0,116,0,117,0,114,0,110,0,32,0,116,0,114,0,117,0,101,0,125,0,59,0,10,0,97,0
.byte 100,0,100,0,69,0,118,0,101,0,110,0,116,0,76,0,105,0,115,0,116,0,101,0,110,0,101,0,114,0,40,0,39,0,114,0,101,0,115,0,105,0,122,0,101,0,39,0,44,0,114,0,101,0,110,0
.byte 100,0,101,0,114,0,41,0,59,0,114,0,101,0,110,0,100,0,101,0,114,0,40,0,41,0,59,0,10,0,60,0,47,0,115,0,99,0,114,0,105,0,112,0,116,0,62,0,60,0,47,0,104,0,116,0
.byte 109,0,108,0,62,0,10,0,0,0
.align 2
hrgui_web_demo_globe:
.byte 60,0,33,0,100,0,111,0,99,0,116,0,121,0,112,0,101,0,32,0,104,0,116,0,109,0,108,0,62,0,60,0,104,0,116,0,109,0,108,0,32,0,108,0,97,0,110,0,103,0,61,0,34,0,101,0
.byte 115,0,34,0,62,0,60,0,109,0,101,0,116,0,97,0,32,0,99,0,104,0,97,0,114,0,115,0,101,0,116,0,61,0,34,0,117,0,116,0,102,0,45,0,56,0,34,0,62,0,60,0,116,0,105,0
.byte 116,0,108,0,101,0,62,0,71,0,108,0,111,0,98,0,111,0,32,0,103,0,101,0,111,0,103,0,114,0,225,0,102,0,105,0,99,0,111,0,60,0,47,0,116,0,105,0,116,0,108,0,101,0,62,0
.byte 10,0,60,0,115,0,116,0,121,0,108,0,101,0,62,0,98,0,111,0,100,0,121,0,123,0,109,0,97,0,114,0,103,0,105,0,110,0,58,0,48,0,59,0,98,0,97,0,99,0,107,0,103,0,114,0
.byte 111,0,117,0,110,0,100,0,58,0,35,0,49,0,48,0,49,0,101,0,51,0,48,0,59,0,99,0,111,0,108,0,111,0,114,0,58,0,35,0,101,0,102,0,102,0,53,0,102,0,97,0,59,0,102,0
.byte 111,0,110,0,116,0,58,0,49,0,52,0,112,0,120,0,32,0,83,0,101,0,103,0,111,0,101,0,32,0,85,0,73,0,44,0,115,0,97,0,110,0,115,0,45,0,115,0,101,0,114,0,105,0,102,0
.byte 125,0,104,0,101,0,97,0,100,0,101,0,114,0,123,0,112,0,97,0,100,0,100,0,105,0,110,0,103,0,58,0,49,0,52,0,112,0,120,0,59,0,100,0,105,0,115,0,112,0,108,0,97,0,121,0
.byte 58,0,102,0,108,0,101,0,120,0,59,0,97,0,108,0,105,0,103,0,110,0,45,0,105,0,116,0,101,0,109,0,115,0,58,0,99,0,101,0,110,0,116,0,101,0,114,0,59,0,103,0,97,0,112,0
.byte 58,0,49,0,53,0,112,0,120,0,125,0,98,0,117,0,116,0,116,0,111,0,110,0,123,0,112,0,97,0,100,0,100,0,105,0,110,0,103,0,58,0,54,0,112,0,120,0,32,0,49,0,48,0,112,0
.byte 120,0,59,0,98,0,111,0,114,0,100,0,101,0,114,0,58,0,49,0,112,0,120,0,32,0,115,0,111,0,108,0,105,0,100,0,32,0,35,0,54,0,98,0,57,0,51,0,98,0,49,0,59,0,98,0
.byte 111,0,114,0,100,0,101,0,114,0,45,0,114,0,97,0,100,0,105,0,117,0,115,0,58,0,53,0,112,0,120,0,59,0,99,0,111,0,108,0,111,0,114,0,58,0,35,0,102,0,102,0,102,0,59,0
.byte 98,0,97,0,99,0,107,0,103,0,114,0,111,0,117,0,110,0,100,0,58,0,35,0,50,0,52,0,52,0,56,0,54,0,52,0,125,0,99,0,97,0,110,0,118,0,97,0,115,0,123,0,100,0,105,0
.byte 115,0,112,0,108,0,97,0,121,0,58,0,98,0,108,0,111,0,99,0,107,0,59,0,119,0,105,0,100,0,116,0,104,0,58,0,49,0,48,0,48,0,37,0,59,0,104,0,101,0,105,0,103,0,104,0
.byte 116,0,58,0,99,0,97,0,108,0,99,0,40,0,49,0,48,0,48,0,118,0,104,0,32,0,45,0,32,0,56,0,53,0,112,0,120,0,41,0,59,0,109,0,105,0,110,0,45,0,104,0,101,0,105,0
.byte 103,0,104,0,116,0,58,0,49,0,54,0,48,0,112,0,120,0,59,0,116,0,111,0,117,0,99,0,104,0,45,0,97,0,99,0,116,0,105,0,111,0,110,0,58,0,110,0,111,0,110,0,101,0,125,0
.byte 102,0,111,0,111,0,116,0,101,0,114,0,123,0,112,0,97,0,100,0,100,0,105,0,110,0,103,0,58,0,56,0,112,0,120,0,32,0,49,0,52,0,112,0,120,0,59,0,99,0,111,0,108,0,111,0
.byte 114,0,58,0,35,0,98,0,100,0,99,0,101,0,100,0,101,0,59,0,102,0,111,0,110,0,116,0,45,0,115,0,105,0,122,0,101,0,58,0,49,0,50,0,112,0,120,0,125,0,60,0,47,0,115,0
.byte 116,0,121,0,108,0,101,0,62,0,10,0,60,0,104,0,101,0,97,0,100,0,101,0,114,0,62,0,60,0,115,0,116,0,114,0,111,0,110,0,103,0,62,0,71,0,108,0,111,0,98,0,111,0,32,0
.byte 100,0,101,0,32,0,99,0,111,0,111,0,114,0,100,0,101,0,110,0,97,0,100,0,97,0,115,0,32,0,51,0,68,0,60,0,47,0,115,0,116,0,114,0,111,0,110,0,103,0,62,0,60,0,98,0
.byte 117,0,116,0,116,0,111,0,110,0,32,0,105,0,100,0,61,0,34,0,116,0,111,0,103,0,103,0,108,0,101,0,34,0,62,0,80,0,97,0,117,0,115,0,97,0,114,0,32,0,114,0,111,0,116,0
.byte 97,0,99,0,105,0,243,0,110,0,60,0,47,0,98,0,117,0,116,0,116,0,111,0,110,0,62,0,60,0,47,0,104,0,101,0,97,0,100,0,101,0,114,0,62,0,60,0,99,0,97,0,110,0,118,0
.byte 97,0,115,0,32,0,105,0,100,0,61,0,34,0,99,0,34,0,62,0,60,0,47,0,99,0,97,0,110,0,118,0,97,0,115,0,62,0,60,0,102,0,111,0,111,0,116,0,101,0,114,0,62,0,80,0
.byte 114,0,111,0,121,0,101,0,99,0,99,0,105,0,243,0,110,0,32,0,111,0,114,0,116,0,111,0,103,0,114,0,225,0,102,0,105,0,99,0,97,0,32,0,100,0,101,0,32,0,108,0,97,0,32,0
.byte 101,0,115,0,102,0,101,0,114,0,97,0,59,0,32,0,115,0,105,0,110,0,32,0,105,0,109,0,225,0,103,0,101,0,110,0,101,0,115,0,32,0,115,0,97,0,116,0,101,0,108,0,105,0,116,0
.byte 97,0,108,0,101,0,115,0,46,0,32,0,65,0,114,0,114,0,97,0,115,0,116,0,114,0,97,0,32,0,112,0,97,0,114,0,97,0,32,0,103,0,105,0,114,0,97,0,114,0,46,0,60,0,47,0
.byte 102,0,111,0,111,0,116,0,101,0,114,0,62,0,10,0,60,0,115,0,99,0,114,0,105,0,112,0,116,0,62,0,10,0,99,0,111,0,110,0,115,0,116,0,32,0,99,0,61,0,100,0,111,0,99,0
.byte 117,0,109,0,101,0,110,0,116,0,46,0,113,0,117,0,101,0,114,0,121,0,83,0,101,0,108,0,101,0,99,0,116,0,111,0,114,0,40,0,39,0,35,0,99,0,39,0,41,0,44,0,103,0,61,0
.byte 99,0,46,0,103,0,101,0,116,0,67,0,111,0,110,0,116,0,101,0,120,0,116,0,40,0,39,0,50,0,100,0,39,0,41,0,44,0,98,0,116,0,110,0,61,0,100,0,111,0,99,0,117,0,109,0
.byte 101,0,110,0,116,0,46,0,113,0,117,0,101,0,114,0,121,0,83,0,101,0,108,0,101,0,99,0,116,0,111,0,114,0,40,0,39,0,35,0,116,0,111,0,103,0,103,0,108,0,101,0,39,0,41,0
.byte 44,0,114,0,97,0,100,0,61,0,77,0,97,0,116,0,104,0,46,0,80,0,73,0,47,0,49,0,56,0,48,0,59,0,10,0,108,0,101,0,116,0,32,0,121,0,97,0,119,0,61,0,45,0,49,0
.byte 48,0,48,0,42,0,114,0,97,0,100,0,44,0,112,0,105,0,116,0,99,0,104,0,61,0,48,0,46,0,49,0,53,0,44,0,97,0,117,0,116,0,111,0,61,0,116,0,114,0,117,0,101,0,44,0
.byte 100,0,114,0,97,0,103,0,61,0,110,0,117,0,108,0,108,0,44,0,87,0,44,0,72,0,44,0,82,0,59,0,10,0,99,0,111,0,110,0,115,0,116,0,32,0,112,0,105,0,110,0,115,0,61,0
.byte 91,0,91,0,45,0,49,0,48,0,57,0,46,0,57,0,51,0,44,0,50,0,55,0,46,0,52,0,57,0,44,0,39,0,79,0,98,0,114,0,101,0,103,0,243,0,110,0,39,0,93,0,44,0,91,0
.byte 45,0,57,0,57,0,46,0,49,0,51,0,44,0,49,0,57,0,46,0,52,0,51,0,44,0,39,0,77,0,233,0,120,0,105,0,99,0,111,0,39,0,93,0,44,0,91,0,45,0,51,0,46,0,55,0
.byte 48,0,44,0,52,0,48,0,46,0,52,0,50,0,44,0,39,0,77,0,97,0,100,0,114,0,105,0,100,0,39,0,93,0,93,0,59,0,10,0,102,0,117,0,110,0,99,0,116,0,105,0,111,0,110,0
.byte 32,0,112,0,114,0,111,0,106,0,101,0,99,0,116,0,40,0,97,0,44,0,98,0,41,0,123,0,97,0,61,0,97,0,42,0,114,0,97,0,100,0,45,0,121,0,97,0,119,0,59,0,98,0,61,0
.byte 98,0,42,0,114,0,97,0,100,0,59,0,108,0,101,0,116,0,32,0,120,0,61,0,77,0,97,0,116,0,104,0,46,0,99,0,111,0,115,0,40,0,98,0,41,0,42,0,77,0,97,0,116,0,104,0
.byte 46,0,115,0,105,0,110,0,40,0,97,0,41,0,44,0,121,0,61,0,77,0,97,0,116,0,104,0,46,0,115,0,105,0,110,0,40,0,98,0,41,0,44,0,122,0,61,0,77,0,97,0,116,0,104,0
.byte 46,0,99,0,111,0,115,0,40,0,98,0,41,0,42,0,77,0,97,0,116,0,104,0,46,0,99,0,111,0,115,0,40,0,97,0,41,0,59,0,114,0,101,0,116,0,117,0,114,0,110,0,32,0,91,0
.byte 87,0,47,0,50,0,43,0,82,0,42,0,120,0,44,0,72,0,47,0,50,0,45,0,82,0,42,0,40,0,121,0,42,0,77,0,97,0,116,0,104,0,46,0,99,0,111,0,115,0,40,0,112,0,105,0
.byte 116,0,99,0,104,0,41,0,45,0,122,0,42,0,77,0,97,0,116,0,104,0,46,0,115,0,105,0,110,0,40,0,112,0,105,0,116,0,99,0,104,0,41,0,41,0,44,0,121,0,42,0,77,0,97,0
.byte 116,0,104,0,46,0,115,0,105,0,110,0,40,0,112,0,105,0,116,0,99,0,104,0,41,0,43,0,122,0,42,0,77,0,97,0,116,0,104,0,46,0,99,0,111,0,115,0,40,0,112,0,105,0,116,0
.byte 99,0,104,0,41,0,93,0,125,0,10,0,102,0,117,0,110,0,99,0,116,0,105,0,111,0,110,0,32,0,112,0,97,0,116,0,104,0,40,0,112,0,111,0,105,0,110,0,116,0,115,0,41,0,123,0
.byte 103,0,46,0,98,0,101,0,103,0,105,0,110,0,80,0,97,0,116,0,104,0,40,0,41,0,59,0,108,0,101,0,116,0,32,0,112,0,114,0,101,0,118,0,61,0,102,0,97,0,108,0,115,0,101,0
.byte 59,0,102,0,111,0,114,0,40,0,108,0,101,0,116,0,32,0,112,0,32,0,111,0,102,0,32,0,112,0,111,0,105,0,110,0,116,0,115,0,41,0,123,0,108,0,101,0,116,0,32,0,91,0,120,0
.byte 44,0,121,0,44,0,122,0,93,0,61,0,112,0,114,0,111,0,106,0,101,0,99,0,116,0,40,0,46,0,46,0,46,0,112,0,41,0,59,0,105,0,102,0,40,0,122,0,60,0,48,0,41,0,123,0
.byte 112,0,114,0,101,0,118,0,61,0,102,0,97,0,108,0,115,0,101,0,59,0,99,0,111,0,110,0,116,0,105,0,110,0,117,0,101,0,125,0,105,0,102,0,40,0,112,0,114,0,101,0,118,0,41,0
.byte 103,0,46,0,108,0,105,0,110,0,101,0,84,0,111,0,40,0,120,0,44,0,121,0,41,0,59,0,101,0,108,0,115,0,101,0,32,0,103,0,46,0,109,0,111,0,118,0,101,0,84,0,111,0,40,0
.byte 120,0,44,0,121,0,41,0,59,0,112,0,114,0,101,0,118,0,61,0,116,0,114,0,117,0,101,0,125,0,103,0,46,0,115,0,116,0,114,0,111,0,107,0,101,0,40,0,41,0,125,0,10,0,102,0
.byte 117,0,110,0,99,0,116,0,105,0,111,0,110,0,32,0,100,0,114,0,97,0,119,0,40,0,41,0,123,0,108,0,101,0,116,0,32,0,114,0,61,0,99,0,46,0,103,0,101,0,116,0,66,0,111,0
.byte 117,0,110,0,100,0,105,0,110,0,103,0,67,0,108,0,105,0,101,0,110,0,116,0,82,0,101,0,99,0,116,0,40,0,41,0,44,0,100,0,61,0,100,0,101,0,118,0,105,0,99,0,101,0,80,0
.byte 105,0,120,0,101,0,108,0,82,0,97,0,116,0,105,0,111,0,124,0,124,0,49,0,59,0,87,0,61,0,114,0,46,0,119,0,105,0,100,0,116,0,104,0,59,0,72,0,61,0,114,0,46,0,104,0
.byte 101,0,105,0,103,0,104,0,116,0,59,0,105,0,102,0,40,0,99,0,46,0,119,0,105,0,100,0,116,0,104,0,33,0,61,0,61,0,77,0,97,0,116,0,104,0,46,0,114,0,111,0,117,0,110,0
.byte 100,0,40,0,87,0,42,0,100,0,41,0,124,0,124,0,99,0,46,0,104,0,101,0,105,0,103,0,104,0,116,0,33,0,61,0,61,0,77,0,97,0,116,0,104,0,46,0,114,0,111,0,117,0,110,0
.byte 100,0,40,0,72,0,42,0,100,0,41,0,41,0,123,0,99,0,46,0,119,0,105,0,100,0,116,0,104,0,61,0,77,0,97,0,116,0,104,0,46,0,114,0,111,0,117,0,110,0,100,0,40,0,87,0
.byte 42,0,100,0,41,0,59,0,99,0,46,0,104,0,101,0,105,0,103,0,104,0,116,0,61,0,77,0,97,0,116,0,104,0,46,0,114,0,111,0,117,0,110,0,100,0,40,0,72,0,42,0,100,0,41,0
.byte 125,0,103,0,46,0,115,0,101,0,116,0,84,0,114,0,97,0,110,0,115,0,102,0,111,0,114,0,109,0,40,0,100,0,44,0,48,0,44,0,48,0,44,0,100,0,44,0,48,0,44,0,48,0,41,0
.byte 59,0,82,0,61,0,77,0,97,0,116,0,104,0,46,0,109,0,97,0,120,0,40,0,53,0,44,0,77,0,97,0,116,0,104,0,46,0,109,0,105,0,110,0,40,0,87,0,44,0,72,0,41,0,42,0
.byte 46,0,52,0,51,0,41,0,59,0,103,0,46,0,99,0,108,0,101,0,97,0,114,0,82,0,101,0,99,0,116,0,40,0,48,0,44,0,48,0,44,0,87,0,44,0,72,0,41,0,59,0,108,0,101,0
.byte 116,0,32,0,103,0,114,0,97,0,100,0,61,0,103,0,46,0,99,0,114,0,101,0,97,0,116,0,101,0,82,0,97,0,100,0,105,0,97,0,108,0,71,0,114,0,97,0,100,0,105,0,101,0,110,0
.byte 116,0,40,0,87,0,47,0,50,0,45,0,82,0,42,0,46,0,51,0,44,0,72,0,47,0,50,0,45,0,82,0,42,0,46,0,51,0,44,0,82,0,42,0,46,0,48,0,56,0,44,0,87,0,47,0
.byte 50,0,44,0,72,0,47,0,50,0,44,0,82,0,41,0,59,0,103,0,114,0,97,0,100,0,46,0,97,0,100,0,100,0,67,0,111,0,108,0,111,0,114,0,83,0,116,0,111,0,112,0,40,0,48,0
.byte 44,0,39,0,35,0,52,0,55,0,56,0,57,0,98,0,50,0,39,0,41,0,59,0,103,0,114,0,97,0,100,0,46,0,97,0,100,0,100,0,67,0,111,0,108,0,111,0,114,0,83,0,116,0,111,0
.byte 112,0,40,0,49,0,44,0,39,0,35,0,49,0,54,0,51,0,102,0,54,0,97,0,39,0,41,0,59,0,103,0,46,0,102,0,105,0,108,0,108,0,83,0,116,0,121,0,108,0,101,0,61,0,103,0
.byte 114,0,97,0,100,0,59,0,103,0,46,0,98,0,101,0,103,0,105,0,110,0,80,0,97,0,116,0,104,0,40,0,41,0,59,0,103,0,46,0,97,0,114,0,99,0,40,0,87,0,47,0,50,0,44,0
.byte 72,0,47,0,50,0,44,0,82,0,44,0,48,0,44,0,77,0,97,0,116,0,104,0,46,0,80,0,73,0,42,0,50,0,41,0,59,0,103,0,46,0,102,0,105,0,108,0,108,0,40,0,41,0,59,0
.byte 103,0,46,0,115,0,116,0,114,0,111,0,107,0,101,0,83,0,116,0,121,0,108,0,101,0,61,0,39,0,35,0,56,0,98,0,98,0,100,0,100,0,52,0,39,0,59,0,103,0,46,0,108,0,105,0
.byte 110,0,101,0,87,0,105,0,100,0,116,0,104,0,61,0,46,0,56,0,59,0,102,0,111,0,114,0,40,0,108,0,101,0,116,0,32,0,97,0,61,0,45,0,49,0,56,0,48,0,59,0,97,0,60,0
.byte 49,0,56,0,48,0,59,0,97,0,43,0,61,0,51,0,48,0,41,0,123,0,108,0,101,0,116,0,32,0,112,0,116,0,115,0,61,0,91,0,93,0,59,0,102,0,111,0,114,0,40,0,108,0,101,0
.byte 116,0,32,0,98,0,61,0,45,0,57,0,48,0,59,0,98,0,60,0,61,0,57,0,48,0,59,0,98,0,43,0,61,0,50,0,41,0,112,0,116,0,115,0,46,0,112,0,117,0,115,0,104,0,40,0
.byte 91,0,97,0,44,0,98,0,93,0,41,0,59,0,112,0,97,0,116,0,104,0,40,0,112,0,116,0,115,0,41,0,125,0,102,0,111,0,114,0,40,0,108,0,101,0,116,0,32,0,98,0,61,0,45,0
.byte 54,0,48,0,59,0,98,0,60,0,61,0,54,0,48,0,59,0,98,0,43,0,61,0,51,0,48,0,41,0,123,0,108,0,101,0,116,0,32,0,112,0,116,0,115,0,61,0,91,0,93,0,59,0,102,0
.byte 111,0,114,0,40,0,108,0,101,0,116,0,32,0,97,0,61,0,45,0,49,0,56,0,48,0,59,0,97,0,60,0,61,0,49,0,56,0,48,0,59,0,97,0,43,0,61,0,50,0,41,0,112,0,116,0
.byte 115,0,46,0,112,0,117,0,115,0,104,0,40,0,91,0,97,0,44,0,98,0,93,0,41,0,59,0,112,0,97,0,116,0,104,0,40,0,112,0,116,0,115,0,41,0,125,0,103,0,46,0,102,0,111,0
.byte 110,0,116,0,61,0,39,0,49,0,50,0,112,0,120,0,32,0,83,0,101,0,103,0,111,0,101,0,32,0,85,0,73,0,39,0,59,0,102,0,111,0,114,0,40,0,108,0,101,0,116,0,32,0,91,0
.byte 97,0,44,0,98,0,44,0,110,0,93,0,32,0,111,0,102,0,32,0,112,0,105,0,110,0,115,0,41,0,123,0,108,0,101,0,116,0,32,0,91,0,120,0,44,0,121,0,44,0,122,0,93,0,61,0
.byte 112,0,114,0,111,0,106,0,101,0,99,0,116,0,40,0,97,0,44,0,98,0,41,0,59,0,105,0,102,0,40,0,122,0,60,0,48,0,41,0,99,0,111,0,110,0,116,0,105,0,110,0,117,0,101,0
.byte 59,0,103,0,46,0,102,0,105,0,108,0,108,0,83,0,116,0,121,0,108,0,101,0,61,0,39,0,35,0,102,0,102,0,98,0,100,0,54,0,57,0,39,0,59,0,103,0,46,0,98,0,101,0,103,0
.byte 105,0,110,0,80,0,97,0,116,0,104,0,40,0,41,0,59,0,103,0,46,0,97,0,114,0,99,0,40,0,120,0,44,0,121,0,44,0,52,0,44,0,48,0,44,0,77,0,97,0,116,0,104,0,46,0
.byte 80,0,73,0,42,0,50,0,41,0,59,0,103,0,46,0,102,0,105,0,108,0,108,0,40,0,41,0,59,0,103,0,46,0,102,0,105,0,108,0,108,0,83,0,116,0,121,0,108,0,101,0,61,0,39,0
.byte 35,0,102,0,102,0,102,0,39,0,59,0,103,0,46,0,102,0,105,0,108,0,108,0,84,0,101,0,120,0,116,0,40,0,110,0,44,0,120,0,43,0,55,0,44,0,121,0,45,0,53,0,41,0,125,0
.byte 125,0,10,0,108,0,101,0,116,0,32,0,108,0,97,0,115,0,116,0,61,0,48,0,59,0,102,0,117,0,110,0,99,0,116,0,105,0,111,0,110,0,32,0,116,0,105,0,99,0,107,0,40,0,116,0
.byte 41,0,123,0,105,0,102,0,40,0,97,0,117,0,116,0,111,0,38,0,38,0,33,0,100,0,114,0,97,0,103,0,38,0,38,0,108,0,97,0,115,0,116,0,41,0,121,0,97,0,119,0,43,0,61,0
.byte 77,0,97,0,116,0,104,0,46,0,109,0,105,0,110,0,40,0,116,0,45,0,108,0,97,0,115,0,116,0,44,0,53,0,48,0,41,0,42,0,46,0,48,0,48,0,48,0,50,0,53,0,59,0,108,0
.byte 97,0,115,0,116,0,61,0,116,0,59,0,100,0,114,0,97,0,119,0,40,0,41,0,59,0,114,0,101,0,113,0,117,0,101,0,115,0,116,0,65,0,110,0,105,0,109,0,97,0,116,0,105,0,111,0
.byte 110,0,70,0,114,0,97,0,109,0,101,0,40,0,116,0,105,0,99,0,107,0,41,0,125,0,114,0,101,0,113,0,117,0,101,0,115,0,116,0,65,0,110,0,105,0,109,0,97,0,116,0,105,0,111,0
.byte 110,0,70,0,114,0,97,0,109,0,101,0,40,0,116,0,105,0,99,0,107,0,41,0,59,0,10,0,119,0,105,0,110,0,100,0,111,0,119,0,46,0,104,0,114,0,71,0,108,0,111,0,98,0,101,0
.byte 83,0,101,0,116,0,82,0,101,0,103,0,105,0,111,0,110,0,61,0,40,0,97,0,44,0,98,0,41,0,61,0,62,0,123,0,105,0,102,0,40,0,33,0,91,0,97,0,44,0,98,0,93,0,46,0
.byte 101,0,118,0,101,0,114,0,121,0,40,0,78,0,117,0,109,0,98,0,101,0,114,0,46,0,105,0,115,0,70,0,105,0,110,0,105,0,116,0,101,0,41,0,124,0,124,0,77,0,97,0,116,0,104,0
.byte 46,0,97,0,98,0,115,0,40,0,97,0,41,0,62,0,49,0,56,0,48,0,124,0,124,0,77,0,97,0,116,0,104,0,46,0,97,0,98,0,115,0,40,0,98,0,41,0,62,0,57,0,48,0,41,0
.byte 114,0,101,0,116,0,117,0,114,0,110,0,32,0,102,0,97,0,108,0,115,0,101,0,59,0,121,0,97,0,119,0,61,0,97,0,42,0,114,0,97,0,100,0,59,0,112,0,105,0,116,0,99,0,104,0
.byte 61,0,98,0,42,0,114,0,97,0,100,0,59,0,114,0,101,0,116,0,117,0,114,0,110,0,32,0,116,0,114,0,117,0,101,0,125,0,59,0,119,0,105,0,110,0,100,0,111,0,119,0,46,0,104,0
.byte 114,0,71,0,108,0,111,0,98,0,101,0,65,0,117,0,116,0,111,0,82,0,111,0,116,0,97,0,116,0,101,0,61,0,40,0,111,0,110,0,41,0,61,0,62,0,123,0,97,0,117,0,116,0,111,0
.byte 61,0,33,0,33,0,111,0,110,0,59,0,98,0,116,0,110,0,46,0,116,0,101,0,120,0,116,0,67,0,111,0,110,0,116,0,101,0,110,0,116,0,61,0,97,0,117,0,116,0,111,0,63,0,39,0
.byte 80,0,97,0,117,0,115,0,97,0,114,0,32,0,114,0,111,0,116,0,97,0,99,0,105,0,243,0,110,0,39,0,58,0,39,0,71,0,105,0,114,0,97,0,114,0,32,0,97,0,117,0,116,0,111,0
.byte 109,0,225,0,116,0,105,0,99,0,97,0,109,0,101,0,110,0,116,0,101,0,39,0,59,0,114,0,101,0,116,0,117,0,114,0,110,0,32,0,97,0,117,0,116,0,111,0,125,0,59,0,10,0,98,0
.byte 116,0,110,0,46,0,111,0,110,0,99,0,108,0,105,0,99,0,107,0,61,0,40,0,41,0,61,0,62,0,123,0,97,0,117,0,116,0,111,0,61,0,33,0,97,0,117,0,116,0,111,0,59,0,98,0
.byte 116,0,110,0,46,0,116,0,101,0,120,0,116,0,67,0,111,0,110,0,116,0,101,0,110,0,116,0,61,0,97,0,117,0,116,0,111,0,63,0,39,0,80,0,97,0,117,0,115,0,97,0,114,0,32,0
.byte 114,0,111,0,116,0,97,0,99,0,105,0,243,0,110,0,39,0,58,0,39,0,71,0,105,0,114,0,97,0,114,0,32,0,97,0,117,0,116,0,111,0,109,0,225,0,116,0,105,0,99,0,97,0,109,0
.byte 101,0,110,0,116,0,101,0,39,0,125,0,59,0,10,0,99,0,46,0,97,0,100,0,100,0,69,0,118,0,101,0,110,0,116,0,76,0,105,0,115,0,116,0,101,0,110,0,101,0,114,0,40,0,39,0
.byte 112,0,111,0,105,0,110,0,116,0,101,0,114,0,100,0,111,0,119,0,110,0,39,0,44,0,101,0,61,0,62,0,123,0,100,0,114,0,97,0,103,0,61,0,91,0,101,0,46,0,99,0,108,0,105,0
.byte 101,0,110,0,116,0,88,0,44,0,101,0,46,0,99,0,108,0,105,0,101,0,110,0,116,0,89,0,44,0,121,0,97,0,119,0,44,0,112,0,105,0,116,0,99,0,104,0,93,0,59,0,99,0,46,0
.byte 115,0,101,0,116,0,80,0,111,0,105,0,110,0,116,0,101,0,114,0,67,0,97,0,112,0,116,0,117,0,114,0,101,0,40,0,101,0,46,0,112,0,111,0,105,0,110,0,116,0,101,0,114,0,73,0
.byte 100,0,41,0,125,0,41,0,59,0,99,0,46,0,97,0,100,0,100,0,69,0,118,0,101,0,110,0,116,0,76,0,105,0,115,0,116,0,101,0,110,0,101,0,114,0,40,0,39,0,112,0,111,0,105,0
.byte 110,0,116,0,101,0,114,0,109,0,111,0,118,0,101,0,39,0,44,0,101,0,61,0,62,0,123,0,105,0,102,0,40,0,33,0,100,0,114,0,97,0,103,0,41,0,114,0,101,0,116,0,117,0,114,0
.byte 110,0,59,0,121,0,97,0,119,0,61,0,100,0,114,0,97,0,103,0,91,0,50,0,93,0,45,0,40,0,101,0,46,0,99,0,108,0,105,0,101,0,110,0,116,0,88,0,45,0,100,0,114,0,97,0
.byte 103,0,91,0,48,0,93,0,41,0,42,0,46,0,48,0,48,0,56,0,59,0,112,0,105,0,116,0,99,0,104,0,61,0,77,0,97,0,116,0,104,0,46,0,109,0,97,0,120,0,40,0,45,0,49,0
.byte 46,0,52,0,53,0,44,0,77,0,97,0,116,0,104,0,46,0,109,0,105,0,110,0,40,0,49,0,46,0,52,0,53,0,44,0,100,0,114,0,97,0,103,0,91,0,51,0,93,0,43,0,40,0,101,0
.byte 46,0,99,0,108,0,105,0,101,0,110,0,116,0,89,0,45,0,100,0,114,0,97,0,103,0,91,0,49,0,93,0,41,0,42,0,46,0,48,0,48,0,56,0,41,0,41,0,125,0,41,0,59,0,99,0
.byte 46,0,97,0,100,0,100,0,69,0,118,0,101,0,110,0,116,0,76,0,105,0,115,0,116,0,101,0,110,0,101,0,114,0,40,0,39,0,112,0,111,0,105,0,110,0,116,0,101,0,114,0,117,0,112,0
.byte 39,0,44,0,40,0,41,0,61,0,62,0,100,0,114,0,97,0,103,0,61,0,110,0,117,0,108,0,108,0,41,0,59,0,99,0,46,0,97,0,100,0,100,0,69,0,118,0,101,0,110,0,116,0,76,0
.byte 105,0,115,0,116,0,101,0,110,0,101,0,114,0,40,0,39,0,112,0,111,0,105,0,110,0,116,0,101,0,114,0,99,0,97,0,110,0,99,0,101,0,108,0,39,0,44,0,40,0,41,0,61,0,62,0
.byte 100,0,114,0,97,0,103,0,61,0,110,0,117,0,108,0,108,0,41,0,59,0,10,0,60,0,47,0,115,0,99,0,114,0,105,0,112,0,116,0,62,0,60,0,47,0,104,0,116,0,109,0,108,0,62,0
.byte 10,0,0,0
.align 2
hrgui_web_demo_scene:
.byte 60,0,33,0,100,0,111,0,99,0,116,0,121,0,112,0,101,0,32,0,104,0,116,0,109,0,108,0,62,0,60,0,104,0,116,0,109,0,108,0,32,0,108,0,97,0,110,0,103,0,61,0,34,0,101,0
.byte 115,0,34,0,62,0,60,0,109,0,101,0,116,0,97,0,32,0,99,0,104,0,97,0,114,0,115,0,101,0,116,0,61,0,34,0,117,0,116,0,102,0,45,0,56,0,34,0,62,0,60,0,116,0,105,0
.byte 116,0,108,0,101,0,62,0,69,0,115,0,99,0,101,0,110,0,97,0,32,0,51,0,68,0,60,0,47,0,116,0,105,0,116,0,108,0,101,0,62,0,10,0,60,0,115,0,116,0,121,0,108,0,101,0
.byte 62,0,98,0,111,0,100,0,121,0,123,0,109,0,97,0,114,0,103,0,105,0,110,0,58,0,48,0,59,0,98,0,97,0,99,0,107,0,103,0,114,0,111,0,117,0,110,0,100,0,58,0,35,0,49,0
.byte 49,0,49,0,98,0,50,0,57,0,59,0,99,0,111,0,108,0,111,0,114,0,58,0,35,0,102,0,52,0,102,0,55,0,102,0,97,0,59,0,102,0,111,0,110,0,116,0,58,0,49,0,52,0,112,0
.byte 120,0,32,0,83,0,101,0,103,0,111,0,101,0,32,0,85,0,73,0,44,0,115,0,97,0,110,0,115,0,45,0,115,0,101,0,114,0,105,0,102,0,125,0,104,0,101,0,97,0,100,0,101,0,114,0
.byte 123,0,100,0,105,0,115,0,112,0,108,0,97,0,121,0,58,0,102,0,108,0,101,0,120,0,59,0,103,0,97,0,112,0,58,0,49,0,50,0,112,0,120,0,59,0,97,0,108,0,105,0,103,0,110,0
.byte 45,0,105,0,116,0,101,0,109,0,115,0,58,0,99,0,101,0,110,0,116,0,101,0,114,0,59,0,112,0,97,0,100,0,100,0,105,0,110,0,103,0,58,0,49,0,50,0,112,0,120,0,59,0,102,0
.byte 108,0,101,0,120,0,45,0,119,0,114,0,97,0,112,0,58,0,119,0,114,0,97,0,112,0,125,0,98,0,117,0,116,0,116,0,111,0,110,0,44,0,115,0,101,0,108,0,101,0,99,0,116,0,123,0
.byte 98,0,111,0,114,0,100,0,101,0,114,0,58,0,49,0,112,0,120,0,32,0,115,0,111,0,108,0,105,0,100,0,32,0,35,0,55,0,50,0,57,0,55,0,97,0,100,0,59,0,98,0,111,0,114,0
.byte 100,0,101,0,114,0,45,0,114,0,97,0,100,0,105,0,117,0,115,0,58,0,52,0,112,0,120,0,59,0,98,0,97,0,99,0,107,0,103,0,114,0,111,0,117,0,110,0,100,0,58,0,35,0,50,0
.byte 51,0,51,0,97,0,52,0,99,0,59,0,99,0,111,0,108,0,111,0,114,0,58,0,35,0,102,0,102,0,102,0,59,0,112,0,97,0,100,0,100,0,105,0,110,0,103,0,58,0,54,0,112,0,120,0
.byte 125,0,99,0,97,0,110,0,118,0,97,0,115,0,123,0,100,0,105,0,115,0,112,0,108,0,97,0,121,0,58,0,98,0,108,0,111,0,99,0,107,0,59,0,119,0,105,0,100,0,116,0,104,0,58,0
.byte 49,0,48,0,48,0,37,0,59,0,104,0,101,0,105,0,103,0,104,0,116,0,58,0,99,0,97,0,108,0,99,0,40,0,49,0,48,0,48,0,118,0,104,0,32,0,45,0,32,0,57,0,48,0,112,0
.byte 120,0,41,0,59,0,109,0,105,0,110,0,45,0,104,0,101,0,105,0,103,0,104,0,116,0,58,0,49,0,54,0,48,0,112,0,120,0,59,0,116,0,111,0,117,0,99,0,104,0,45,0,97,0,99,0
.byte 116,0,105,0,111,0,110,0,58,0,110,0,111,0,110,0,101,0,125,0,102,0,111,0,111,0,116,0,101,0,114,0,123,0,112,0,97,0,100,0,100,0,105,0,110,0,103,0,58,0,56,0,112,0,120,0
.byte 32,0,49,0,50,0,112,0,120,0,59,0,99,0,111,0,108,0,111,0,114,0,58,0,35,0,98,0,102,0,100,0,50,0,100,0,102,0,59,0,102,0,111,0,110,0,116,0,45,0,115,0,105,0,122,0
.byte 101,0,58,0,49,0,50,0,112,0,120,0,125,0,60,0,47,0,115,0,116,0,121,0,108,0,101,0,62,0,10,0,60,0,104,0,101,0,97,0,100,0,101,0,114,0,62,0,60,0,115,0,116,0,114,0
.byte 111,0,110,0,103,0,62,0,69,0,115,0,99,0,101,0,110,0,97,0,32,0,51,0,68,0,60,0,47,0,115,0,116,0,114,0,111,0,110,0,103,0,62,0,60,0,98,0,117,0,116,0,116,0,111,0
.byte 110,0,32,0,105,0,100,0,61,0,34,0,114,0,111,0,116,0,97,0,116,0,101,0,34,0,62,0,80,0,97,0,117,0,115,0,97,0,114,0,60,0,47,0,98,0,117,0,116,0,116,0,111,0,110,0
.byte 62,0,60,0,108,0,97,0,98,0,101,0,108,0,62,0,79,0,98,0,106,0,101,0,116,0,111,0,32,0,60,0,115,0,101,0,108,0,101,0,99,0,116,0,32,0,105,0,100,0,61,0,34,0,115,0
.byte 104,0,97,0,112,0,101,0,34,0,62,0,60,0,111,0,112,0,116,0,105,0,111,0,110,0,32,0,118,0,97,0,108,0,117,0,101,0,61,0,34,0,99,0,117,0,98,0,101,0,34,0,62,0,67,0
.byte 117,0,98,0,111,0,60,0,47,0,111,0,112,0,116,0,105,0,111,0,110,0,62,0,60,0,111,0,112,0,116,0,105,0,111,0,110,0,32,0,118,0,97,0,108,0,117,0,101,0,61,0,34,0,112,0
.byte 121,0,114,0,97,0,109,0,105,0,100,0,34,0,62,0,80,0,105,0,114,0,225,0,109,0,105,0,100,0,101,0,60,0,47,0,111,0,112,0,116,0,105,0,111,0,110,0,62,0,60,0,47,0,115,0
.byte 101,0,108,0,101,0,99,0,116,0,62,0,60,0,47,0,108,0,97,0,98,0,101,0,108,0,62,0,60,0,108,0,97,0,98,0,101,0,108,0,62,0,90,0,111,0,111,0,109,0,32,0,60,0,105,0
.byte 110,0,112,0,117,0,116,0,32,0,105,0,100,0,61,0,34,0,122,0,111,0,111,0,109,0,34,0,32,0,116,0,121,0,112,0,101,0,61,0,34,0,114,0,97,0,110,0,103,0,101,0,34,0,32,0
.byte 109,0,105,0,110,0,61,0,34,0,49,0,34,0,32,0,109,0,97,0,120,0,61,0,34,0,51,0,34,0,32,0,115,0,116,0,101,0,112,0,61,0,34,0,46,0,48,0,53,0,34,0,32,0,118,0
.byte 97,0,108,0,117,0,101,0,61,0,34,0,49,0,46,0,54,0,34,0,62,0,60,0,47,0,108,0,97,0,98,0,101,0,108,0,62,0,60,0,47,0,104,0,101,0,97,0,100,0,101,0,114,0,62,0
.byte 60,0,99,0,97,0,110,0,118,0,97,0,115,0,32,0,105,0,100,0,61,0,34,0,99,0,34,0,62,0,60,0,47,0,99,0,97,0,110,0,118,0,97,0,115,0,62,0,60,0,102,0,111,0,111,0
.byte 116,0,101,0,114,0,62,0,71,0,101,0,111,0,109,0,101,0,116,0,114,0,237,0,97,0,32,0,112,0,114,0,111,0,99,0,101,0,100,0,117,0,114,0,97,0,108,0,44,0,32,0,112,0,114,0
.byte 111,0,121,0,101,0,99,0,99,0,105,0,243,0,110,0,32,0,101,0,110,0,32,0,112,0,101,0,114,0,115,0,112,0,101,0,99,0,116,0,105,0,118,0,97,0,32,0,121,0,32,0,99,0,97,0
.byte 114,0,97,0,115,0,32,0,111,0,114,0,100,0,101,0,110,0,97,0,100,0,97,0,115,0,32,0,112,0,111,0,114,0,32,0,112,0,114,0,111,0,102,0,117,0,110,0,100,0,105,0,100,0,97,0
.byte 100,0,46,0,32,0,65,0,114,0,114,0,97,0,115,0,116,0,114,0,97,0,32,0,112,0,97,0,114,0,97,0,32,0,111,0,114,0,98,0,105,0,116,0,97,0,114,0,46,0,60,0,47,0,102,0
.byte 111,0,111,0,116,0,101,0,114,0,62,0,10,0,60,0,115,0,99,0,114,0,105,0,112,0,116,0,62,0,10,0,99,0,111,0,110,0,115,0,116,0,32,0,99,0,61,0,100,0,111,0,99,0,117,0
.byte 109,0,101,0,110,0,116,0,46,0,113,0,117,0,101,0,114,0,121,0,83,0,101,0,108,0,101,0,99,0,116,0,111,0,114,0,40,0,39,0,35,0,99,0,39,0,41,0,44,0,103,0,61,0,99,0
.byte 46,0,103,0,101,0,116,0,67,0,111,0,110,0,116,0,101,0,120,0,116,0,40,0,39,0,50,0,100,0,39,0,41,0,44,0,115,0,101,0,108,0,61,0,100,0,111,0,99,0,117,0,109,0,101,0
.byte 110,0,116,0,46,0,113,0,117,0,101,0,114,0,121,0,83,0,101,0,108,0,101,0,99,0,116,0,111,0,114,0,40,0,39,0,35,0,115,0,104,0,97,0,112,0,101,0,39,0,41,0,44,0,122,0
.byte 111,0,111,0,109,0,61,0,100,0,111,0,99,0,117,0,109,0,101,0,110,0,116,0,46,0,113,0,117,0,101,0,114,0,121,0,83,0,101,0,108,0,101,0,99,0,116,0,111,0,114,0,40,0,39,0
.byte 35,0,122,0,111,0,111,0,109,0,39,0,41,0,44,0,98,0,117,0,116,0,116,0,111,0,110,0,61,0,100,0,111,0,99,0,117,0,109,0,101,0,110,0,116,0,46,0,113,0,117,0,101,0,114,0
.byte 121,0,83,0,101,0,108,0,101,0,99,0,116,0,111,0,114,0,40,0,39,0,35,0,114,0,111,0,116,0,97,0,116,0,101,0,39,0,41,0,59,0,10,0,108,0,101,0,116,0,32,0,97,0,120,0
.byte 61,0,46,0,52,0,44,0,97,0,121,0,61,0,46,0,54,0,44,0,97,0,117,0,116,0,111,0,61,0,116,0,114,0,117,0,101,0,44,0,100,0,114,0,97,0,103,0,61,0,110,0,117,0,108,0
.byte 108,0,44,0,108,0,97,0,115,0,116,0,61,0,48,0,59,0,10,0,99,0,111,0,110,0,115,0,116,0,32,0,111,0,98,0,106,0,101,0,99,0,116,0,115,0,61,0,123,0,99,0,117,0,98,0
.byte 101,0,58,0,123,0,118,0,58,0,91,0,91,0,45,0,49,0,44,0,45,0,49,0,44,0,45,0,49,0,93,0,44,0,91,0,49,0,44,0,45,0,49,0,44,0,45,0,49,0,93,0,44,0,91,0
.byte 49,0,44,0,49,0,44,0,45,0,49,0,93,0,44,0,91,0,45,0,49,0,44,0,49,0,44,0,45,0,49,0,93,0,44,0,91,0,45,0,49,0,44,0,45,0,49,0,44,0,49,0,93,0,44,0
.byte 91,0,49,0,44,0,45,0,49,0,44,0,49,0,93,0,44,0,91,0,49,0,44,0,49,0,44,0,49,0,93,0,44,0,91,0,45,0,49,0,44,0,49,0,44,0,49,0,93,0,93,0,44,0,102,0
.byte 58,0,91,0,91,0,48,0,44,0,49,0,44,0,50,0,44,0,51,0,93,0,44,0,91,0,52,0,44,0,55,0,44,0,54,0,44,0,53,0,93,0,44,0,91,0,48,0,44,0,52,0,44,0,53,0
.byte 44,0,49,0,93,0,44,0,91,0,51,0,44,0,50,0,44,0,54,0,44,0,55,0,93,0,44,0,91,0,48,0,44,0,51,0,44,0,55,0,44,0,52,0,93,0,44,0,91,0,49,0,44,0,53,0
.byte 44,0,54,0,44,0,50,0,93,0,93,0,125,0,44,0,112,0,121,0,114,0,97,0,109,0,105,0,100,0,58,0,123,0,118,0,58,0,91,0,91,0,45,0,49,0,44,0,45,0,49,0,44,0,45,0
.byte 49,0,93,0,44,0,91,0,49,0,44,0,45,0,49,0,44,0,45,0,49,0,93,0,44,0,91,0,49,0,44,0,45,0,49,0,44,0,49,0,93,0,44,0,91,0,45,0,49,0,44,0,45,0,49,0
.byte 44,0,49,0,93,0,44,0,91,0,48,0,44,0,49,0,46,0,51,0,53,0,44,0,48,0,93,0,93,0,44,0,102,0,58,0,91,0,91,0,48,0,44,0,51,0,44,0,50,0,44,0,49,0,93,0
.byte 44,0,91,0,48,0,44,0,49,0,44,0,52,0,93,0,44,0,91,0,49,0,44,0,50,0,44,0,52,0,93,0,44,0,91,0,50,0,44,0,51,0,44,0,52,0,93,0,44,0,91,0,51,0,44,0
.byte 48,0,44,0,52,0,93,0,93,0,125,0,125,0,59,0,10,0,99,0,111,0,110,0,115,0,116,0,32,0,99,0,111,0,108,0,111,0,114,0,115,0,61,0,91,0,39,0,35,0,53,0,52,0,55,0
.byte 53,0,97,0,102,0,39,0,44,0,39,0,35,0,53,0,52,0,98,0,54,0,99,0,54,0,39,0,44,0,39,0,35,0,51,0,50,0,55,0,54,0,57,0,49,0,39,0,44,0,39,0,35,0,98,0
.byte 52,0,100,0,53,0,100,0,98,0,39,0,44,0,39,0,35,0,52,0,48,0,57,0,52,0,57,0,98,0,39,0,44,0,39,0,35,0,100,0,57,0,97,0,56,0,53,0,98,0,39,0,93,0,59,0
.byte 10,0,102,0,117,0,110,0,99,0,116,0,105,0,111,0,110,0,32,0,114,0,101,0,110,0,100,0,101,0,114,0,40,0,41,0,123,0,108,0,101,0,116,0,32,0,114,0,61,0,99,0,46,0,103,0
.byte 101,0,116,0,66,0,111,0,117,0,110,0,100,0,105,0,110,0,103,0,67,0,108,0,105,0,101,0,110,0,116,0,82,0,101,0,99,0,116,0,40,0,41,0,44,0,100,0,61,0,100,0,101,0,118,0
.byte 105,0,99,0,101,0,80,0,105,0,120,0,101,0,108,0,82,0,97,0,116,0,105,0,111,0,124,0,124,0,49,0,44,0,119,0,61,0,114,0,46,0,119,0,105,0,100,0,116,0,104,0,44,0,104,0
.byte 61,0,114,0,46,0,104,0,101,0,105,0,103,0,104,0,116,0,59,0,105,0,102,0,40,0,99,0,46,0,119,0,105,0,100,0,116,0,104,0,33,0,61,0,61,0,77,0,97,0,116,0,104,0,46,0
.byte 114,0,111,0,117,0,110,0,100,0,40,0,119,0,42,0,100,0,41,0,124,0,124,0,99,0,46,0,104,0,101,0,105,0,103,0,104,0,116,0,33,0,61,0,61,0,77,0,97,0,116,0,104,0,46,0
.byte 114,0,111,0,117,0,110,0,100,0,40,0,104,0,42,0,100,0,41,0,41,0,123,0,99,0,46,0,119,0,105,0,100,0,116,0,104,0,61,0,77,0,97,0,116,0,104,0,46,0,114,0,111,0,117,0
.byte 110,0,100,0,40,0,119,0,42,0,100,0,41,0,59,0,99,0,46,0,104,0,101,0,105,0,103,0,104,0,116,0,61,0,77,0,97,0,116,0,104,0,46,0,114,0,111,0,117,0,110,0,100,0,40,0
.byte 104,0,42,0,100,0,41,0,125,0,103,0,46,0,115,0,101,0,116,0,84,0,114,0,97,0,110,0,115,0,102,0,111,0,114,0,109,0,40,0,100,0,44,0,48,0,44,0,48,0,44,0,100,0,44,0
.byte 48,0,44,0,48,0,41,0,59,0,103,0,46,0,99,0,108,0,101,0,97,0,114,0,82,0,101,0,99,0,116,0,40,0,48,0,44,0,48,0,44,0,119,0,44,0,104,0,41,0,59,0,108,0,101,0
.byte 116,0,32,0,97,0,61,0,77,0,97,0,116,0,104,0,46,0,99,0,111,0,115,0,40,0,97,0,120,0,41,0,44,0,98,0,61,0,77,0,97,0,116,0,104,0,46,0,115,0,105,0,110,0,40,0
.byte 97,0,120,0,41,0,44,0,117,0,61,0,77,0,97,0,116,0,104,0,46,0,99,0,111,0,115,0,40,0,97,0,121,0,41,0,44,0,118,0,61,0,77,0,97,0,116,0,104,0,46,0,115,0,105,0
.byte 110,0,40,0,97,0,121,0,41,0,44,0,115,0,99,0,97,0,108,0,101,0,61,0,77,0,97,0,116,0,104,0,46,0,109,0,105,0,110,0,40,0,119,0,44,0,104,0,41,0,42,0,78,0,117,0
.byte 109,0,98,0,101,0,114,0,40,0,122,0,111,0,111,0,109,0,46,0,118,0,97,0,108,0,117,0,101,0,41,0,42,0,46,0,51,0,52,0,44,0,111,0,61,0,111,0,98,0,106,0,101,0,99,0
.byte 116,0,115,0,91,0,115,0,101,0,108,0,46,0,118,0,97,0,108,0,117,0,101,0,93,0,59,0,10,0,108,0,101,0,116,0,32,0,112,0,61,0,111,0,46,0,118,0,46,0,109,0,97,0,112,0
.byte 40,0,40,0,91,0,120,0,44,0,121,0,44,0,122,0,93,0,41,0,61,0,62,0,123,0,108,0,101,0,116,0,32,0,88,0,61,0,120,0,42,0,117,0,43,0,122,0,42,0,118,0,44,0,90,0
.byte 61,0,122,0,42,0,117,0,45,0,120,0,42,0,118,0,44,0,89,0,61,0,121,0,42,0,97,0,45,0,90,0,42,0,98,0,44,0,68,0,61,0,90,0,42,0,97,0,43,0,121,0,42,0,98,0
.byte 44,0,113,0,61,0,115,0,99,0,97,0,108,0,101,0,47,0,40,0,52,0,45,0,68,0,41,0,59,0,114,0,101,0,116,0,117,0,114,0,110,0,32,0,91,0,119,0,47,0,50,0,43,0,88,0
.byte 42,0,113,0,44,0,104,0,47,0,50,0,45,0,89,0,42,0,113,0,44,0,68,0,93,0,125,0,41,0,59,0,10,0,108,0,101,0,116,0,32,0,102,0,97,0,99,0,101,0,115,0,61,0,111,0
.byte 46,0,102,0,46,0,109,0,97,0,112,0,40,0,40,0,102,0,44,0,105,0,41,0,61,0,62,0,40,0,123,0,102,0,44,0,105,0,44,0,122,0,58,0,102,0,46,0,114,0,101,0,100,0,117,0
.byte 99,0,101,0,40,0,40,0,115,0,44,0,106,0,41,0,61,0,62,0,115,0,43,0,112,0,91,0,106,0,93,0,91,0,50,0,93,0,44,0,48,0,41,0,47,0,102,0,46,0,108,0,101,0,110,0
.byte 103,0,116,0,104,0,125,0,41,0,41,0,46,0,115,0,111,0,114,0,116,0,40,0,40,0,120,0,44,0,121,0,41,0,61,0,62,0,120,0,46,0,122,0,45,0,121,0,46,0,122,0,41,0,59,0
.byte 10,0,102,0,111,0,114,0,40,0,108,0,101,0,116,0,32,0,123,0,102,0,44,0,105,0,125,0,32,0,111,0,102,0,32,0,102,0,97,0,99,0,101,0,115,0,41,0,123,0,103,0,46,0,98,0
.byte 101,0,103,0,105,0,110,0,80,0,97,0,116,0,104,0,40,0,41,0,59,0,102,0,46,0,102,0,111,0,114,0,69,0,97,0,99,0,104,0,40,0,40,0,106,0,44,0,107,0,41,0,61,0,62,0
.byte 107,0,63,0,103,0,46,0,108,0,105,0,110,0,101,0,84,0,111,0,40,0,112,0,91,0,106,0,93,0,91,0,48,0,93,0,44,0,112,0,91,0,106,0,93,0,91,0,49,0,93,0,41,0,58,0
.byte 103,0,46,0,109,0,111,0,118,0,101,0,84,0,111,0,40,0,112,0,91,0,106,0,93,0,91,0,48,0,93,0,44,0,112,0,91,0,106,0,93,0,91,0,49,0,93,0,41,0,41,0,59,0,103,0
.byte 46,0,99,0,108,0,111,0,115,0,101,0,80,0,97,0,116,0,104,0,40,0,41,0,59,0,103,0,46,0,102,0,105,0,108,0,108,0,83,0,116,0,121,0,108,0,101,0,61,0,99,0,111,0,108,0
.byte 111,0,114,0,115,0,91,0,105,0,93,0,59,0,103,0,46,0,102,0,105,0,108,0,108,0,40,0,41,0,59,0,103,0,46,0,115,0,116,0,114,0,111,0,107,0,101,0,83,0,116,0,121,0,108,0
.byte 101,0,61,0,39,0,35,0,101,0,57,0,102,0,50,0,102,0,56,0,39,0,59,0,103,0,46,0,108,0,105,0,110,0,101,0,87,0,105,0,100,0,116,0,104,0,61,0,49,0,46,0,51,0,59,0
.byte 103,0,46,0,115,0,116,0,114,0,111,0,107,0,101,0,40,0,41,0,125,0,125,0,10,0,102,0,117,0,110,0,99,0,116,0,105,0,111,0,110,0,32,0,116,0,105,0,99,0,107,0,40,0,116,0
.byte 41,0,123,0,105,0,102,0,40,0,108,0,97,0,115,0,116,0,38,0,38,0,97,0,117,0,116,0,111,0,38,0,38,0,33,0,100,0,114,0,97,0,103,0,41,0,97,0,121,0,43,0,61,0,77,0
.byte 97,0,116,0,104,0,46,0,109,0,105,0,110,0,40,0,116,0,45,0,108,0,97,0,115,0,116,0,44,0,53,0,48,0,41,0,42,0,46,0,48,0,48,0,48,0,56,0,59,0,108,0,97,0,115,0
.byte 116,0,61,0,116,0,59,0,114,0,101,0,110,0,100,0,101,0,114,0,40,0,41,0,59,0,114,0,101,0,113,0,117,0,101,0,115,0,116,0,65,0,110,0,105,0,109,0,97,0,116,0,105,0,111,0
.byte 110,0,70,0,114,0,97,0,109,0,101,0,40,0,116,0,105,0,99,0,107,0,41,0,125,0,114,0,101,0,113,0,117,0,101,0,115,0,116,0,65,0,110,0,105,0,109,0,97,0,116,0,105,0,111,0
.byte 110,0,70,0,114,0,97,0,109,0,101,0,40,0,116,0,105,0,99,0,107,0,41,0,59,0,10,0,119,0,105,0,110,0,100,0,111,0,119,0,46,0,104,0,114,0,83,0,99,0,101,0,110,0,101,0
.byte 83,0,101,0,116,0,79,0,98,0,106,0,101,0,99,0,116,0,61,0,40,0,110,0,41,0,61,0,62,0,123,0,105,0,102,0,40,0,33,0,79,0,98,0,106,0,101,0,99,0,116,0,46,0,112,0
.byte 114,0,111,0,116,0,111,0,116,0,121,0,112,0,101,0,46,0,104,0,97,0,115,0,79,0,119,0,110,0,80,0,114,0,111,0,112,0,101,0,114,0,116,0,121,0,46,0,99,0,97,0,108,0,108,0
.byte 40,0,111,0,98,0,106,0,101,0,99,0,116,0,115,0,44,0,110,0,41,0,41,0,114,0,101,0,116,0,117,0,114,0,110,0,32,0,102,0,97,0,108,0,115,0,101,0,59,0,115,0,101,0,108,0
.byte 46,0,118,0,97,0,108,0,117,0,101,0,61,0,110,0,59,0,114,0,101,0,116,0,117,0,114,0,110,0,32,0,116,0,114,0,117,0,101,0,125,0,59,0,119,0,105,0,110,0,100,0,111,0,119,0
.byte 46,0,104,0,114,0,83,0,99,0,101,0,110,0,101,0,79,0,114,0,98,0,105,0,116,0,61,0,40,0,120,0,44,0,121,0,41,0,61,0,62,0,123,0,105,0,102,0,40,0,33,0,91,0,120,0
.byte 44,0,121,0,93,0,46,0,101,0,118,0,101,0,114,0,121,0,40,0,78,0,117,0,109,0,98,0,101,0,114,0,46,0,105,0,115,0,70,0,105,0,110,0,105,0,116,0,101,0,41,0,41,0,114,0
.byte 101,0,116,0,117,0,114,0,110,0,32,0,102,0,97,0,108,0,115,0,101,0,59,0,97,0,120,0,61,0,120,0,59,0,97,0,121,0,61,0,121,0,59,0,97,0,117,0,116,0,111,0,61,0,102,0
.byte 97,0,108,0,115,0,101,0,59,0,98,0,117,0,116,0,116,0,111,0,110,0,46,0,116,0,101,0,120,0,116,0,67,0,111,0,110,0,116,0,101,0,110,0,116,0,61,0,39,0,71,0,105,0,114,0
.byte 97,0,114,0,39,0,59,0,114,0,101,0,116,0,117,0,114,0,110,0,32,0,116,0,114,0,117,0,101,0,125,0,59,0,10,0,98,0,117,0,116,0,116,0,111,0,110,0,46,0,111,0,110,0,99,0
.byte 108,0,105,0,99,0,107,0,61,0,40,0,41,0,61,0,62,0,123,0,97,0,117,0,116,0,111,0,61,0,33,0,97,0,117,0,116,0,111,0,59,0,98,0,117,0,116,0,116,0,111,0,110,0,46,0
.byte 116,0,101,0,120,0,116,0,67,0,111,0,110,0,116,0,101,0,110,0,116,0,61,0,97,0,117,0,116,0,111,0,63,0,39,0,80,0,97,0,117,0,115,0,97,0,114,0,39,0,58,0,39,0,71,0
.byte 105,0,114,0,97,0,114,0,39,0,125,0,59,0,99,0,46,0,97,0,100,0,100,0,69,0,118,0,101,0,110,0,116,0,76,0,105,0,115,0,116,0,101,0,110,0,101,0,114,0,40,0,39,0,112,0
.byte 111,0,105,0,110,0,116,0,101,0,114,0,100,0,111,0,119,0,110,0,39,0,44,0,101,0,61,0,62,0,123,0,100,0,114,0,97,0,103,0,61,0,91,0,101,0,46,0,99,0,108,0,105,0,101,0
.byte 110,0,116,0,88,0,44,0,101,0,46,0,99,0,108,0,105,0,101,0,110,0,116,0,89,0,44,0,97,0,120,0,44,0,97,0,121,0,93,0,59,0,99,0,46,0,115,0,101,0,116,0,80,0,111,0
.byte 105,0,110,0,116,0,101,0,114,0,67,0,97,0,112,0,116,0,117,0,114,0,101,0,40,0,101,0,46,0,112,0,111,0,105,0,110,0,116,0,101,0,114,0,73,0,100,0,41,0,125,0,41,0,59,0
.byte 99,0,46,0,97,0,100,0,100,0,69,0,118,0,101,0,110,0,116,0,76,0,105,0,115,0,116,0,101,0,110,0,101,0,114,0,40,0,39,0,112,0,111,0,105,0,110,0,116,0,101,0,114,0,109,0
.byte 111,0,118,0,101,0,39,0,44,0,101,0,61,0,62,0,123,0,105,0,102,0,40,0,33,0,100,0,114,0,97,0,103,0,41,0,114,0,101,0,116,0,117,0,114,0,110,0,59,0,97,0,121,0,61,0
.byte 100,0,114,0,97,0,103,0,91,0,51,0,93,0,43,0,40,0,101,0,46,0,99,0,108,0,105,0,101,0,110,0,116,0,88,0,45,0,100,0,114,0,97,0,103,0,91,0,48,0,93,0,41,0,42,0
.byte 46,0,48,0,49,0,59,0,97,0,120,0,61,0,100,0,114,0,97,0,103,0,91,0,50,0,93,0,43,0,40,0,101,0,46,0,99,0,108,0,105,0,101,0,110,0,116,0,89,0,45,0,100,0,114,0
.byte 97,0,103,0,91,0,49,0,93,0,41,0,42,0,46,0,48,0,49,0,125,0,41,0,59,0,99,0,46,0,97,0,100,0,100,0,69,0,118,0,101,0,110,0,116,0,76,0,105,0,115,0,116,0,101,0
.byte 110,0,101,0,114,0,40,0,39,0,112,0,111,0,105,0,110,0,116,0,101,0,114,0,117,0,112,0,39,0,44,0,40,0,41,0,61,0,62,0,100,0,114,0,97,0,103,0,61,0,110,0,117,0,108,0
.byte 108,0,41,0,59,0,99,0,46,0,97,0,100,0,100,0,69,0,118,0,101,0,110,0,116,0,76,0,105,0,115,0,116,0,101,0,110,0,101,0,114,0,40,0,39,0,112,0,111,0,105,0,110,0,116,0
.byte 101,0,114,0,99,0,97,0,110,0,99,0,101,0,108,0,39,0,44,0,40,0,41,0,61,0,62,0,100,0,114,0,97,0,103,0,61,0,110,0,117,0,108,0,108,0,41,0,10,0,60,0,47,0,115,0
.byte 99,0,114,0,105,0,112,0,116,0,62,0,60,0,47,0,104,0,116,0,109,0,108,0,62,0,10,0,0,0
.align 8
hrgui_web_iid_unknown: .byte 0,0,0,0,0,0,0,0,192,0,0,0,0,0,0,70
hrgui_web_iid_env: .byte 137,51,138,78,216,201,210,75,182,181,18,79,238,108,193,77
hrgui_web_iid_ctrl: .byte 243,25,72,108,183,201,96,66,129,39,201,245,189,231,246,140
hrgui_web_iid_script: .byte 114,17,81,73,103,204,202,75,153,35,19,113,18,244,196,204
.text
hrgui_web_init:
push %rbp
mov %rsp,%rbp
sub $96,%rsp
cmpq $1,hrgui_web_coinitialized(%rip)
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
movq $1,hrgui_web_coinitialized(%rip)
lea hrgui_web_vtbl_env(%rip),%r10
lea hrgui_web_qi(%rip),%rax
mov %rax,0(%r10)
lea hrgui_web_addref(%rip),%rax
mov %rax,8(%r10)
lea hrgui_web_release(%rip),%rax
mov %rax,16(%r10)
lea hrgui_web_env_done(%rip),%rax
mov %rax,24(%r10)
lea hrgui_web_vtbl_ctrl(%rip),%r10
lea hrgui_web_qi(%rip),%rax
mov %rax,0(%r10)
lea hrgui_web_addref(%rip),%rax
mov %rax,8(%r10)
lea hrgui_web_release(%rip),%rax
mov %rax,16(%r10)
lea hrgui_web_ctrl_done(%rip),%rax
mov %rax,24(%r10)
lea hrgui_web_vtbl_script(%rip),%r10
lea hrgui_web_qi(%rip),%rax
mov %rax,0(%r10)
lea hrgui_web_addref(%rip),%rax
mov %rax,8(%r10)
lea hrgui_web_release(%rip),%rax
mov %rax,16(%r10)
lea hrgui_web_script_done(%rip),%rax
mov %rax,24(%r10)
.Lweb_init_ok:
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
ret
hrgui_web_qi:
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
ret
hrgui_web_by_hwnd:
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
ret
hrgui_web_release_record:
push %rbp
mov %rsp,%rbp
sub $64,%rsp
mov %rcx,32(%rsp)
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
ret
hrgui_web_on_destroy:
push %rbp
mov %rsp,%rbp
sub $64,%rsp
call hrgui_web_by_hwnd
test %rax,%rax
jz .Lweb_destroy_done
movq $0,(%rax)
movq $0,8(%rax)
movq $0,96(%rax)
mov %rax,%rcx
call hrgui_web_release_record
.Lweb_destroy_done:
leave
ret
hrgui_web_resize_record:
push %rbp
mov %rsp,%rbp
sub $80,%rsp
mov %rcx,32(%rsp)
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
ret
hrgui_web_on_size:
push %rbp
mov %rsp,%rbp
sub $64,%rsp
call hrgui_web_by_hwnd
test %rax,%rax
jz .Lweb_size_done
cmpq $2,8(%rax)
jne .Lweb_size_done
mov %rax,%rcx
call hrgui_web_resize_record
.Lweb_size_done:
leave
ret
hrgui_web_env_done:
push %rbp
mov %rsp,%rbp
sub $64,%rsp
mov 16(%rcx),%rax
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
ret
hrgui_web_ctrl_done:
push %rbp
mov %rsp,%rbp
sub $80,%rsp
mov 16(%rcx),%rax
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
ret
hbc_fn_hrgui_webviewnew:
push %rbp
mov %rsp,%rbp
sub $224,%rsp
cmpq $16,hrgui_web_count(%rip)
jae .Lgui_fail
call hrgui_web_init
test %rax,%rax
jz .Lgui_fail
mov 96(%rbp),%rax
mov %rax,80(%rsp)
mov 104(%rbp),%rax
mov %rax,88(%rsp)
mov 80(%rbp),%rax
mov %rax,64(%rsp)
mov 88(%rbp),%rax
mov %rax,72(%rsp)
mov 64(%rbp),%rax
mov %rax,48(%rsp)
mov 72(%rbp),%rax
mov %rax,56(%rsp)
mov 48(%rbp),%rax
mov %rax,32(%rsp)
mov 56(%rbp),%rax
mov %rax,40(%rsp)
mov 32(%rbp),%rax
mov %rax,16(%rsp)
mov 40(%rbp),%rax
mov %rax,24(%rsp)
movq $5,(%rsp)
movq $0,8(%rsp)
call hbc_fn_hrgui_panelnew
test %rax,%rax
jnz .Lgui_fail
mov %rdx,112(%rsp)
mov %rdx,%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov hrgui_web_count(%rip),%rdx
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
ret
hbc_fn_hrgui_webviewstatus:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_web_record
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
mov 8(%rax),%rdx
xor %eax,%eax
leave
ret
hbc_fn_hrgui_webviewerror:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_web_record
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
mov 104(%rax),%rdx
xor %eax,%eax
leave
ret
hbc_fn_hrgui_weblasterror:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
mov hrgui_web_error(%rip),%rdx
xor %eax,%eax
leave
ret
hrgui_web_navigate:
push %rbp
mov %rsp,%rbp
sub $64,%rsp
cmpq $1,8(%rcx)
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
ret
hbc_fn_hrgui_webviewload:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_web_record
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
lea 32(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,%rdx
mov $1,%r8d
mov 96(%rsp),%rcx
call hrgui_web_navigate
jmp .Lweb_call_result
hbc_fn_hrgui_webviewloadhtml:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,64(%rbp)
jne .Lgui_fail
mov 72(%rbp),%rdi
call hrgui_web_record
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
lea 32(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
cmpw $0,(%rax)
jne .Lgui_fail
lea 48(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,%rdx
mov $2,%r8d
mov 96(%rsp),%rcx
call hrgui_web_navigate
jmp .Lweb_call_result
hbc_fn_hrgui_webviewdemo:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_web_record
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmp $1,%rax
jl .Lgui_fail
cmp $3,%rax
ja .Lgui_fail
lea 2(%rax),%r8
cmp $1,%rax
je .Lweb_demo_map
cmp $2,%rax
je .Lweb_demo_globe
lea hrgui_web_demo_scene(%rip),%rdx
jmp .Lweb_demo_go
.Lweb_demo_map:
lea hrgui_web_demo_map(%rip),%rdx
jmp .Lweb_demo_go
.Lweb_demo_globe:
lea hrgui_web_demo_globe(%rip),%rdx
.Lweb_demo_go:
mov 96(%rsp),%rcx
call hrgui_web_navigate
jmp .Lweb_call_result
hbc_fn_hrgui_webviewgoback:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_web_record
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
cmpq $2,8(%rax)
jne .Lgui_fail
mov 24(%rax),%rcx
mov (%rcx),%rax
call *320(%rax)
jmp .Lweb_call_result
hbc_fn_hrgui_webviewgoforward:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_web_record
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
cmpq $2,8(%rax)
jne .Lgui_fail
mov 24(%rax),%rcx
mov (%rcx),%rax
call *328(%rax)
jmp .Lweb_call_result
hbc_fn_hrgui_webviewreload:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_web_record
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
cmpq $2,8(%rax)
jne .Lgui_fail
mov 24(%rax),%rcx
mov (%rcx),%rax
call *248(%rax)
jmp .Lweb_call_result
hbc_fn_hrgui_webviewstop:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_web_record
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
cmpq $2,8(%rax)
jne .Lgui_fail
mov 24(%rax),%rcx
mov (%rcx),%rax
call *344(%rax)
jmp .Lweb_call_result
hrgui_web_script_done:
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
ret
hbc_fn_hrgui_webviewevaljs:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_web_record
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
cmpq $2,8(%rax)
jne .Lgui_fail
cmpq $1,8368(%rax)
je .Lgui_fail
lea 32(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov %rax,%rdx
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
jmp .Lweb_call_result
hbc_fn_hrgui_webscriptstatus:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_web_record
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
mov 8368(%rax),%rdx
xor %eax,%eax
leave
ret
hbc_fn_hrgui_webscriptresult:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_web_record
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
cmpq $2,8368(%rax)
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
jmp .Lweb_script_resultcopy
.Lweb_call_result:
test %eax,%eax
jns .Lweb_call_ok
mov 96(%rsp),%rcx
movslq %eax,%rax
mov %rax,104(%rcx)
mov %rax,hrgui_web_error(%rip)
jmp .Lgui_fail
.Lweb_call_ok:
mov 96(%rsp),%rcx
movq $0,104(%rcx)
mov $3,%eax
mov $1,%rdx
leave
ret
hbc_fn_hrgui_webviewcangoback:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_web_record
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
cmpq $2,8(%rax)
jne .Lgui_fail
movq $0,104(%rsp)
mov 24(%rax),%rcx
lea 104(%rsp),%rdx
mov (%rcx),%rax
call *304(%rax)
test %eax,%eax
js .Lgui_fail
xor %edx,%edx
cmpl $0,104(%rsp)
setne %dl
mov $3,%eax
leave
ret
hbc_fn_hrgui_webviewcangoforward:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_web_record
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
cmpq $2,8(%rax)
jne .Lgui_fail
movq $0,104(%rsp)
mov 24(%rax),%rcx
lea 104(%rsp),%rdx
mov (%rcx),%rax
call *312(%rax)
test %eax,%eax
js .Lgui_fail
xor %edx,%edx
cmpl $0,104(%rsp)
setne %dl
mov $3,%eax
leave
ret
hbc_fn_hrgui_webviewgeturl:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_web_record
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
cmpq $2,8(%rax)
jne .Lgui_fail
movq $0,104(%rsp)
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
jmp hrgui_stringout
.data
.align 8
hrgui_theme: .quad 0
hrgui_theme_override: .zero 4096
hrgui_button_styles: .zero 4096
.text
hbc_fn_hrgui_settheme:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $4,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
test %rax,%rax
jz .Lgui_fail
cmpq $7,-8(%rax)
jne .Ltheme_next0
cmpb $67,0(%rax)
jne .Ltheme_next0
cmpb $76,1(%rax)
jne .Ltheme_next0
cmpb $65,2(%rax)
jne .Ltheme_next0
cmpb $83,3(%rax)
jne .Ltheme_next0
cmpb $83,4(%rax)
jne .Ltheme_next0
cmpb $73,5(%rax)
jne .Ltheme_next0
cmpb $67,6(%rax)
jne .Ltheme_next0
movq $0,hrgui_theme(%rip)
jmp .Ltheme_refresh
.Ltheme_next0:
cmpq $6,-8(%rax)
jne .Ltheme_next1
cmpb $77,0(%rax)
jne .Ltheme_next1
cmpb $79,1(%rax)
jne .Ltheme_next1
cmpb $68,2(%rax)
jne .Ltheme_next1
cmpb $69,3(%rax)
jne .Ltheme_next1
cmpb $82,4(%rax)
jne .Ltheme_next1
cmpb $78,5(%rax)
jne .Ltheme_next1
movq $1,hrgui_theme(%rip)
jmp .Ltheme_refresh
.Ltheme_next1:
cmpq $8,-8(%rax)
jne .Ltheme_next2
cmpb $75,0(%rax)
jne .Ltheme_next2
cmpb $77,1(%rax)
jne .Ltheme_next2
cmpb $65,2(%rax)
jne .Ltheme_next2
cmpb $78,3(%rax)
jne .Ltheme_next2
cmpb $65,4(%rax)
jne .Ltheme_next2
cmpb $71,5(%rax)
jne .Ltheme_next2
cmpb $69,6(%rax)
jne .Ltheme_next2
cmpb $82,7(%rax)
jne .Ltheme_next2
movq $2,hrgui_theme(%rip)
jmp .Ltheme_refresh
.Ltheme_next2:
cmpq $4,-8(%rax)
jne .Ltheme_next3
cmpb $68,0(%rax)
jne .Ltheme_next3
cmpb $65,1(%rax)
jne .Ltheme_next3
cmpb $82,2(%rax)
jne .Ltheme_next3
cmpb $75,3(%rax)
jne .Ltheme_next3
movq $3,hrgui_theme(%rip)
jmp .Ltheme_refresh
.Ltheme_next3:
cmpq $6,-8(%rax)
jne .Ltheme_next4
cmpb $83,0(%rax)
jne .Ltheme_next4
cmpb $89,1(%rax)
jne .Ltheme_next4
cmpb $83,2(%rax)
jne .Ltheme_next4
cmpb $84,3(%rax)
jne .Ltheme_next4
cmpb $69,4(%rax)
jne .Ltheme_next4
cmpb $77,5(%rax)
jne .Ltheme_next4
movq $4,hrgui_theme(%rip)
jmp .Ltheme_refresh
.Ltheme_next4:
cmpq $9,-8(%rax)
jne .Ltheme_next5
cmpb $68,0(%rax)
jne .Ltheme_next5
cmpb $65,1(%rax)
jne .Ltheme_next5
cmpb $83,2(%rax)
jne .Ltheme_next5
cmpb $72,3(%rax)
jne .Ltheme_next5
cmpb $66,4(%rax)
jne .Ltheme_next5
cmpb $79,5(%rax)
jne .Ltheme_next5
cmpb $65,6(%rax)
jne .Ltheme_next5
cmpb $82,7(%rax)
jne .Ltheme_next5
cmpb $68,8(%rax)
jne .Ltheme_next5
movq $5,hrgui_theme(%rip)
jmp .Ltheme_refresh
.Ltheme_next5:
jmp .Lgui_fail
hbc_fn_hrgui_formtheme:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rdi,8),%rdi
cmp $0,%rdi
jne .Lgui_fail
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%r10
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmp $-1,%rax
jl .Lgui_fail
cmp $5,%rax
ja .Ltheme_form_check
jmp .Ltheme_form_store
.Ltheme_form_check:
cmp $-1,%rax
jne .Lgui_fail
.Ltheme_form_store:
inc %rax
lea hrgui_theme_override(%rip),%r11
mov %rax,-8(%r11,%r10,8)
.Ltheme_refresh:
movq $1,96(%rsp)
.Ltheme_loop:
mov 96(%rsp),%rcx
cmp hrgui_count(%rip),%rcx
ja .Ltheme_done
call hrgui_theme_apply
incq 96(%rsp)
jmp .Ltheme_loop
.Ltheme_done:
mov $3,%eax
mov $1,%rdx
leave
ret
hrgui_theme_effective:
push %rbp
mov %rsp,%rbp
sub $32,%rsp
mov hrgui_theme(%rip),%rax
.Ltheme_parent:
test %rcx,%rcx
jz .Ltheme_effective_done
lea hrgui_theme_override(%rip),%r10
mov -8(%r10,%rcx,8),%r11
test %r11,%r11
jnz .Ltheme_override_found
lea hrgui_parents(%rip),%r10
mov -8(%r10,%rcx,8),%r11
cmp %rcx,%r11
jae .Ltheme_effective_done
mov %r11,%rcx
jmp .Ltheme_parent
.Ltheme_override_found:
lea -1(%r11),%rax
.Ltheme_effective_done:
leave
ret
hrgui_theme_apply:
push %rbp
mov %rsp,%rbp
sub $80,%rsp
mov %rcx,64(%rsp)
call hrgui_theme_font_apply
mov 64(%rsp),%rcx
lea hrgui_kinds(%rip),%r10
cmpq $4,-8(%r10,%rcx,8)
je hrgui_theme_button_apply
cmpq $6,-8(%r10,%rcx,8)
jne .Ltheme_apply_done
lea hrgui_handles(%rip),%r10
mov -8(%r10,%rcx,8),%rax
test %rax,%rax
jz .Ltheme_apply_done
mov %rax,32(%rsp)
mov %rcx,64(%rsp)
call hrgui_theme_effective
mov %rax,40(%rsp)
cmp $3,%rax
je .Ltheme_dark
movq $0,48(%rsp)
movq $16777215,56(%rsp)
jmp .Ltheme_colors
.Ltheme_dark:
movq $15132390,48(%rsp)
movq $3552037,56(%rsp)
.Ltheme_colors:
mov 32(%rsp),%rcx
mov $4132,%edx
xor %r8d,%r8d
mov 48(%rsp),%r9
call *hrgui_api_SendMessageW(%rip)
mov 32(%rsp),%rcx
mov $4134,%edx
xor %r8d,%r8d
mov 56(%rsp),%r9
call *hrgui_api_SendMessageW(%rip)
mov 32(%rsp),%rcx
mov $4097,%edx
xor %r8d,%r8d
mov 56(%rsp),%r9
call *hrgui_api_SendMessageW(%rip)
xor %r9d,%r9d
cmpq $0,40(%rsp)
je .Ltheme_style
cmpq $4,40(%rsp)
je .Ltheme_style
mov $33,%r9d
.Ltheme_style:
mov 32(%rsp),%rcx
mov $4150,%edx
mov $33,%r8d
call *hrgui_api_SendMessageW(%rip)
cmpq $0,40(%rsp)
je .Lheader_refresh
cmpq $4,40(%rsp)
je .Lheader_refresh
mov 32(%rsp),%rcx
mov 64(%rsp),%rdx
call hrgui_header_install
.Lheader_refresh:
mov 32(%rsp),%rcx
mov $4127,%edx
xor %r8d,%r8d
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
test %rax,%rax
jz .Lheader_refresh_done
mov %rax,%rcx
xor %edx,%edx
mov $1,%r8d
call *hrgui_api_InvalidateRect(%rip)
.Lheader_refresh_done:
mov 32(%rsp),%rcx
mov $4100,%edx
xor %r8d,%r8d
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
test %eax,%eax
jle .Ltheme_update
lea -1(%rax),%r9
mov 32(%rsp),%rcx
mov $4117,%edx
xor %r8d,%r8d
call *hrgui_api_SendMessageW(%rip)
.Ltheme_update:
mov 32(%rsp),%rcx
call *hrgui_api_UpdateWindow(%rip)
.Ltheme_apply_done:
leave
ret
.data
.align 8
hrgui_paint_ready: .quad 0
hrgui_paint_SaveDC: .quad 0
hrgui_paint_RestoreDC: .quad 0
hrgui_paint_GetStockObject: .quad 0
hrgui_paint_SelectObject: .quad 0
hrgui_paint_SetDCBrushColor: .quad 0
hrgui_paint_SetDCPenColor: .quad 0
hrgui_paint_RoundRect: .quad 0
hrgui_paint_SetBkMode: .quad 0
hrgui_paint_SetTextColor: .quad 0
.section .rdata,"r"
hrgui_paint_name_SaveDC: .asciz "SaveDC"
hrgui_paint_name_RestoreDC: .asciz "RestoreDC"
hrgui_paint_name_GetStockObject: .asciz "GetStockObject"
hrgui_paint_name_SelectObject: .asciz "SelectObject"
hrgui_paint_name_SetDCBrushColor: .asciz "SetDCBrushColor"
hrgui_paint_name_SetDCPenColor: .asciz "SetDCPenColor"
hrgui_paint_name_RoundRect: .asciz "RoundRect"
hrgui_paint_name_SetBkMode: .asciz "SetBkMode"
hrgui_paint_name_SetTextColor: .asciz "SetTextColor"
.text
hrgui_paint_init:
push %rbp
mov %rsp,%rbp
sub $48,%rsp
cmpq $1,hrgui_paint_ready(%rip)
je .Lpaint_ready
lea hrgui_gdi(%rip),%rcx
call LoadLibraryA
test %rax,%rax
jz .Lpaint_bad
mov %rax,32(%rsp)
mov 32(%rsp),%rcx
lea hrgui_paint_name_SaveDC(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lpaint_bad
mov %rax,hrgui_paint_SaveDC(%rip)
mov 32(%rsp),%rcx
lea hrgui_paint_name_RestoreDC(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lpaint_bad
mov %rax,hrgui_paint_RestoreDC(%rip)
mov 32(%rsp),%rcx
lea hrgui_paint_name_GetStockObject(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lpaint_bad
mov %rax,hrgui_paint_GetStockObject(%rip)
mov 32(%rsp),%rcx
lea hrgui_paint_name_SelectObject(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lpaint_bad
mov %rax,hrgui_paint_SelectObject(%rip)
mov 32(%rsp),%rcx
lea hrgui_paint_name_SetDCBrushColor(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lpaint_bad
mov %rax,hrgui_paint_SetDCBrushColor(%rip)
mov 32(%rsp),%rcx
lea hrgui_paint_name_SetDCPenColor(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lpaint_bad
mov %rax,hrgui_paint_SetDCPenColor(%rip)
mov 32(%rsp),%rcx
lea hrgui_paint_name_RoundRect(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lpaint_bad
mov %rax,hrgui_paint_RoundRect(%rip)
mov 32(%rsp),%rcx
lea hrgui_paint_name_SetBkMode(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lpaint_bad
mov %rax,hrgui_paint_SetBkMode(%rip)
mov 32(%rsp),%rcx
lea hrgui_paint_name_SetTextColor(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lpaint_bad
mov %rax,hrgui_paint_SetTextColor(%rip)
movq $1,hrgui_paint_ready(%rip)
.Lpaint_ready:
mov $1,%eax
leave
ret
.Lpaint_bad:
xor %eax,%eax
leave
ret
hrgui_theme_button_apply:
mov %rcx,64(%rsp)
lea hrgui_handles(%rip),%r10
mov -8(%r10,%rcx,8),%rax
test %rax,%rax
jz .Lbutton_apply_end
mov %rax,32(%rsp)
call hrgui_theme_effective
mov %rax,40(%rsp)
cmp $1,%rax
je .Lbutton_enable
cmp $2,%rax
je .Lbutton_enable
cmp $5,%rax
je .Lbutton_enable
cmp $3,%rax
jne .Lbutton_classic
.Lbutton_enable:
call hrgui_paint_init
test %eax,%eax
jz .Lbutton_classic
mov $11,%r8d
jmp .Lbutton_style
.Lbutton_classic:
xor %r8d,%r8d
.Lbutton_style:
mov 32(%rsp),%rcx
mov $244,%edx
mov $1,%r9d
call *hrgui_api_SendMessageW(%rip)
mov 32(%rsp),%rcx
xor %edx,%edx
mov $1,%r8d
call *hrgui_api_InvalidateRect(%rip)
.Lbutton_apply_end:
leave
ret
hrgui_theme_paint_button:
push %rbp
mov %rsp,%rbp
sub $640,%rsp
test %rcx,%rcx
jz .Lbutton_bad
cmpl $4,(%rcx)
jne .Lbutton_bad
mov %rcx,80(%rsp)
mov 4(%rcx),%ecx
test %ecx,%ecx
jz .Lbutton_bad
cmp hrgui_count(%rip),%rcx
ja .Lbutton_bad
lea hrgui_kinds(%rip),%r10
cmpq $4,-8(%r10,%rcx,8)
jne .Lbutton_bad
lea hrgui_handles(%rip),%r10
mov 80(%rsp),%rax
mov 24(%rax),%r11
cmp %r11,-8(%r10,%rcx,8)
jne .Lbutton_bad
call hrgui_theme_effective
cmp $1,%rax
jb .Lbutton_bad
cmp $5,%rax
je .Lbutton_theme_ok
cmp $3,%rax
ja .Lbutton_bad
.Lbutton_theme_ok:
mov %rax,88(%rsp)
call hrgui_paint_init
test %eax,%eax
jz .Lbutton_bad
mov 80(%rsp),%rax
mov 32(%rax),%rcx
mov %rcx,96(%rsp)
call *hrgui_paint_SaveDC(%rip)
test %eax,%eax
jz .Lbutton_bad
mov %eax,104(%rsp)
mov $18,%ecx
call *hrgui_paint_GetStockObject(%rip)
mov %rax,%rdx
mov 96(%rsp),%rcx
call *hrgui_paint_SelectObject(%rip)
mov $19,%ecx
call *hrgui_paint_GetStockObject(%rip)
mov %rax,%rdx
mov 96(%rsp),%rcx
call *hrgui_paint_SelectObject(%rip)
mov 80(%rsp),%rax
mov 24(%rax),%rcx
mov $49,%edx
xor %r8d,%r8d
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
test %rax,%rax
jz .Lbutton_font_done
mov %rax,%rdx
mov 96(%rsp),%rcx
call *hrgui_paint_SelectObject(%rip)
.Lbutton_font_done:
cmpq $5,88(%rsp)
jne .Lbutton_legacy_palette
mov 80(%rsp),%rax
mov 4(%rax),%eax
lea hrgui_button_styles(%rip),%r10
mov -8(%r10,%rax,8),%r11
mov $0xe5464f,%edx
movl $0xe5464f,116(%rsp)
movl $0xffffff,120(%rsp)
cmp $1,%r11
je .Ldashboard_soft
cmp $2,%r11
je .Ldashboard_danger
jmp .Ldashboard_state
.Ldashboard_soft:
mov $0xfff2ee,%edx
movl $0xfed2c7,116(%rsp)
movl $0xa33037,120(%rsp)
jmp .Ldashboard_state
.Ldashboard_danger:
mov $0xe2e2fe,%edx
movl $0xcacafe,116(%rsp)
movl $0x1b1b99,120(%rsp)
.Ldashboard_state:
mov 80(%rsp),%rax
testl $4,16(%rax)
jnz .Ldashboard_disabled
testl $1,16(%rax)
jz .Lbutton_color
cmp $1,%r11
je .Ldashboard_soft_press
cmp $2,%r11
je .Ldashboard_danger_press
mov $0xa33037,%edx
mov %edx,116(%rsp)
jmp .Lbutton_color
.Ldashboard_soft_press:
mov $0xfee2c7,%edx
jmp .Lbutton_color
.Ldashboard_danger_press:
mov $0xcacafe,%edx
jmp .Lbutton_color
.Ldashboard_disabled:
mov $0xf0e8e2,%edx
mov %edx,116(%rsp)
movl $0x8b7464,120(%rsp)
jmp .Lbutton_color
.Lbutton_legacy_palette:
mov $0x685343,%edx
mov 80(%rsp),%rax
testl $4,16(%rax)
jnz .Lbutton_disabled
testl $1,16(%rax)
jnz .Lbutton_pressed
cmpq $1,88(%rsp)
jne .Lbutton_color
mov $0xeb6325,%edx
jmp .Lbutton_color
.Lbutton_disabled:
mov $0xbebebe,%edx
jmp .Lbutton_color
.Lbutton_pressed:
mov $0x403020,%edx
.Lbutton_color:
mov %edx,112(%rsp)
mov 96(%rsp),%rcx
call *hrgui_paint_SetDCBrushColor(%rip)
mov 96(%rsp),%rcx
mov 112(%rsp),%edx
cmpq $5,88(%rsp)
jne .Lbutton_pen_ready
mov 116(%rsp),%edx
.Lbutton_pen_ready:
call *hrgui_paint_SetDCPenColor(%rip)
mov 80(%rsp),%rax
mov 96(%rsp),%rcx
mov 40(%rax),%edx
mov 44(%rax),%r8d
mov 48(%rax),%r9d
movslq 52(%rax),%rax
mov %rax,32(%rsp)
movq $12,40(%rsp)
movq $12,48(%rsp)
cmpq $5,88(%rsp)
jne .Lbutton_radius_ready
movq $20,40(%rsp)
movq $20,48(%rsp)
.Lbutton_radius_ready:
call *hrgui_paint_RoundRect(%rip)
mov 96(%rsp),%rcx
mov $1,%edx
call *hrgui_paint_SetBkMode(%rip)
mov 96(%rsp),%rcx
mov $0xffffff,%edx
cmpq $5,88(%rsp)
jne .Lbutton_legacy_text
mov 120(%rsp),%edx
jmp .Lbutton_text_color
.Lbutton_legacy_text:
mov 80(%rsp),%rax
testl $4,16(%rax)
jz .Lbutton_text_color
mov $0x404040,%edx
.Lbutton_text_color:
call *hrgui_paint_SetTextColor(%rip)
mov 80(%rsp),%rax
mov 24(%rax),%rcx
lea 128(%rsp),%rdx
mov $256,%r8d
call *hrgui_api_GetWindowTextW(%rip)
mov 96(%rsp),%rcx
lea 128(%rsp),%rdx
mov %eax,%r8d
mov 80(%rsp),%r9
add $40,%r9
movq $37,32(%rsp)
call *hrgui_api_DrawTextW(%rip)
mov 80(%rsp),%rax
testl $16,16(%rax)
jz .Lbutton_restore
mov 96(%rsp),%rcx
lea 40(%rax),%rdx
cmpq $5,88(%rsp)
jne .Lbutton_focus_ready
mov 40(%rax),%r10
mov 48(%rax),%r11
mov %r10,128(%rsp)
mov %r11,136(%rsp)
addl $4,128(%rsp)
addl $4,132(%rsp)
subl $4,136(%rsp)
subl $4,140(%rsp)
lea 128(%rsp),%rdx
.Lbutton_focus_ready:
call *hrgui_api_DrawFocusRect(%rip)
.Lbutton_restore:
mov 96(%rsp),%rcx
mov 104(%rsp),%edx
call *hrgui_paint_RestoreDC(%rip)
mov $1,%eax
leave
ret
.Lbutton_bad:
xor %eax,%eax
leave
ret
.data
.align 8
hrgui_header_ready: .quad 0
hrgui_header_SetWindowSubclass: .quad 0
hrgui_header_DefSubclassProc: .quad 0
hrgui_header_RemoveWindowSubclass: .quad 0
.section .rdata,"r"
hrgui_header_name_SetWindowSubclass: .asciz "SetWindowSubclass"
hrgui_header_name_DefSubclassProc: .asciz "DefSubclassProc"
hrgui_header_name_RemoveWindowSubclass: .asciz "RemoveWindowSubclass"
.text
hrgui_header_install:
push %rbp
mov %rsp,%rbp
sub $64,%rsp
mov %rcx,40(%rsp)
mov %rdx,48(%rsp)
cmpq $1,hrgui_header_ready(%rip)
je .Lheader_install
lea hrgui_comctl(%rip),%rcx
call LoadLibraryA
test %rax,%rax
jz .Lheader_install_end
mov %rax,56(%rsp)
mov 56(%rsp),%rcx
lea hrgui_header_name_SetWindowSubclass(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lheader_install_end
mov %rax,hrgui_header_SetWindowSubclass(%rip)
mov 56(%rsp),%rcx
lea hrgui_header_name_DefSubclassProc(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lheader_install_end
mov %rax,hrgui_header_DefSubclassProc(%rip)
mov 56(%rsp),%rcx
lea hrgui_header_name_RemoveWindowSubclass(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lheader_install_end
mov %rax,hrgui_header_RemoveWindowSubclass(%rip)
movq $1,hrgui_header_ready(%rip)
.Lheader_install:
mov 40(%rsp),%rcx
lea hrgui_header_proc(%rip),%rdx
mov $7,%r8d
mov 48(%rsp),%r9
call *hrgui_header_SetWindowSubclass(%rip)
.Lheader_install_end:
leave
ret
hrgui_header_proc:
push %rbp
mov %rsp,%rbp
sub $768,%rsp
mov %rcx,64(%rsp)
mov %rdx,72(%rsp)
mov %r8,80(%rsp)
mov %r9,88(%rsp)
mov 48(%rbp),%rax
mov %rax,96(%rsp)
mov 56(%rbp),%rax
mov %rax,104(%rsp)
cmp $130,%edx
jne .Lheader_notify
lea hrgui_header_proc(%rip),%rdx
mov 96(%rsp),%r8
call *hrgui_header_RemoveWindowSubclass(%rip)
jmp .Lheader_default
.Lheader_notify:
cmp $78,%edx
jne .Lheader_default
test %r9,%r9
jz .Lheader_default
cmpl $-12,16(%r9)
jne .Lheader_default
mov $4127,%edx
xor %r8d,%r8d
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
mov 88(%rsp),%r9
cmp (%r9),%rax
jne .Lheader_default
mov %rax,112(%rsp)
mov 104(%rsp),%rcx
call hrgui_theme_effective
cmp $1,%rax
jb .Lheader_default
cmp $5,%rax
je .Lheader_theme_ok
cmp $3,%rax
ja .Lheader_default
.Lheader_theme_ok:
mov %rax,120(%rsp)
mov 88(%rsp),%r9
cmpl $1,24(%r9)
je .Lheader_pre
cmpl $0x10001,24(%r9)
jne .Lheader_default
call hrgui_paint_init
test %eax,%eax
jz .Lheader_default
lea 128(%rsp),%r10
movq $6,(%r10)
lea 224(%rsp),%rax
mov %rax,8(%r10)
movq $0,16(%r10)
movq $256,24(%r10)
movw $0,224(%rsp)
mov 88(%rsp),%rax
mov 56(%rax),%r8
mov 112(%rsp),%rcx
mov $4619,%edx
mov %r10,%r9
call *hrgui_api_SendMessageW(%rip)
test %eax,%eax
jz .Lheader_default
movw $0,734(%rsp)
mov 88(%rsp),%rax
mov 32(%rax),%rcx
mov %rcx,160(%rsp)
call *hrgui_paint_SaveDC(%rip)
test %eax,%eax
jz .Lheader_default
mov %eax,168(%rsp)
mov $18,%ecx
call *hrgui_paint_GetStockObject(%rip)
mov %rax,%rdx
mov 160(%rsp),%rcx
call *hrgui_paint_SelectObject(%rip)
mov $19,%ecx
call *hrgui_paint_GetStockObject(%rip)
mov %rax,%rdx
mov 160(%rsp),%rcx
call *hrgui_paint_SelectObject(%rip)
mov 64(%rsp),%rcx
mov $49,%edx
xor %r8d,%r8d
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
test %rax,%rax
jz .Lheader_font_done
mov %rax,%rdx
mov 160(%rsp),%rcx
call *hrgui_paint_SelectObject(%rip)
.Lheader_font_done:
mov $0xe5464f,%edx
cmpq $5,120(%rsp)
je .Lheader_color
mov $0x8a5228,%edx
cmpq $3,120(%rsp)
jne .Lheader_color
mov $0x504038,%edx
.Lheader_color:
mov %edx,176(%rsp)
mov 160(%rsp),%rcx
call *hrgui_paint_SetDCBrushColor(%rip)
mov 160(%rsp),%rcx
mov 176(%rsp),%edx
call *hrgui_paint_SetDCPenColor(%rip)
mov 88(%rsp),%rax
mov 160(%rsp),%rcx
mov 40(%rax),%edx
mov 44(%rax),%r8d
mov 48(%rax),%r9d
movslq 52(%rax),%rax
mov %rax,32(%rsp)
movq $1,40(%rsp)
movq $1,48(%rsp)
call *hrgui_paint_RoundRect(%rip)
mov 160(%rsp),%rcx
mov $1,%edx
call *hrgui_paint_SetBkMode(%rip)
mov 160(%rsp),%rcx
mov $0xffffff,%edx
call *hrgui_paint_SetTextColor(%rip)
mov 88(%rsp),%rax
mov 40(%rax),%r10
mov %r10,184(%rsp)
mov 48(%rax),%r10
mov %r10,192(%rsp)
addl $5,184(%rsp)
subl $5,192(%rsp)
mov 156(%rsp),%eax
and $3,%eax
cmp $1,%eax
jne .Lheader_align_center
mov $2,%eax
jmp .Lheader_align_done
.Lheader_align_center:
cmp $2,%eax
jne .Lheader_align_done
mov $1,%eax
.Lheader_align_done:
or $0x8824,%eax
mov %rax,32(%rsp)
mov 160(%rsp),%rcx
lea 224(%rsp),%rdx
mov $-1,%r8d
lea 184(%rsp),%r9
call *hrgui_api_DrawTextW(%rip)
mov 160(%rsp),%rcx
mov 168(%rsp),%edx
call *hrgui_paint_RestoreDC(%rip)
mov $4,%eax
leave
ret
.Lheader_pre:
mov $32,%eax
leave
ret
.Lheader_default:
mov 64(%rsp),%rcx
mov 72(%rsp),%rdx
mov 80(%rsp),%r8
mov 88(%rsp),%r9
call *hrgui_header_DefSubclassProc(%rip)
leave
ret
.data
.align 8
hrgui_theme_fonts: .quad 0,0
hrgui_theme_original: .zero 4096
hrgui_theme_font_active: .zero 4096
.section .rdata,"r"
hrgui_theme_face: .byte 83,0,101,0,103,0,111,0,101,0,32,0,85,0,73,0,0,0
.text
hrgui_theme_font_apply:
push %rbp
mov %rsp,%rbp
sub $208,%rsp
mov %rcx,64(%rsp)
lea hrgui_handles(%rip),%r10
mov -8(%r10,%rcx,8),%rax
test %rax,%rax
jz .Ltf_end
mov %rax,72(%rsp)
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rcx,8),%rax
mov %rax,80(%rsp)
cmp $0,%rax
je .Ltf_end
cmp $13,%rax
je .Ltf_end
cmp $17,%rax
je .Ltf_end
cmp $20,%rax
je .Ltf_end
lea hrgui_fonts(%rip),%r10
cmpq $0,-8(%r10,%rcx,8)
jne .Ltf_end
call hrgui_theme_effective
cmp $1,%rax
jb .Ltf_restore
cmp $5,%rax
je .Ltf_modern
cmp $3,%rax
ja .Ltf_restore
.Ltf_modern:
movq $0,88(%rsp)
cmpq $6,80(%rsp)
jne .Ltf_slot
movq $1,88(%rsp)
.Ltf_slot:
lea hrgui_theme_fonts(%rip),%r10
mov 88(%rsp),%rax
mov (%r10,%rax,8),%rax
test %rax,%rax
jnz .Ltf_have
lea hrgui_gdi(%rip),%rcx
call LoadLibraryA
test %rax,%rax
jz .Ltf_end
mov %rax,%rcx
lea hrgui_create_font_name(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Ltf_end
lea 104(%rsp),%r10
movq $0,0(%r10)
movq $0,8(%r10)
movq $0,16(%r10)
movq $0,24(%r10)
movq $0,32(%r10)
movq $0,40(%r10)
movq $0,48(%r10)
movq $0,56(%r10)
movq $0,64(%r10)
movq $0,72(%r10)
movq $0,80(%r10)
movq $0,88(%r10)
movl $-14,(%r10)
cmpq $1,88(%rsp)
jne .Ltf_height
movl $-18,(%r10)
.Ltf_height:
movl $400,16(%r10)
movb $1,23(%r10)
movb $5,26(%r10)
lea hrgui_theme_face(%rip),%r11
mov (%r11),%rdx
mov %rdx,28(%r10)
mov 8(%r11),%rdx
mov %rdx,36(%r10)
mov %r10,%rcx
call *%rax
test %rax,%rax
jz .Ltf_end
lea hrgui_theme_fonts(%rip),%r10
mov 88(%rsp),%rdx
mov %rax,(%r10,%rdx,8)
.Ltf_have:
mov %rax,96(%rsp)
mov 64(%rsp),%rax
lea hrgui_theme_font_active(%rip),%r10
cmpq $0,-8(%r10,%rax,8)
jne .Ltf_send
mov 72(%rsp),%rcx
mov $49,%edx
xor %r8d,%r8d
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
mov 64(%rsp),%rdx
lea hrgui_theme_original(%rip),%r10
mov %rax,-8(%r10,%rdx,8)
lea hrgui_theme_font_active(%rip),%r10
movq $1,-8(%r10,%rdx,8)
jmp .Ltf_send
.Ltf_restore:
mov 64(%rsp),%rdx
lea hrgui_theme_font_active(%rip),%r10
cmpq $0,-8(%r10,%rdx,8)
je .Ltf_end
movq $0,-8(%r10,%rdx,8)
lea hrgui_theme_original(%rip),%r10
mov -8(%r10,%rdx,8),%rax
mov %rax,96(%rsp)
.Ltf_send:
mov 72(%rsp),%rcx
mov $48,%edx
mov 96(%rsp),%r8
mov $1,%r9d
call *hrgui_api_SendMessageW(%rip)
.Ltf_end:
leave
ret

# Window placement and opt-in direct-child layout. Coordinates are in the
# process' Win32 logical coordinate space (the same units as UI_FormNew).
.data
.align 8
hrgui_window_ready: .quad 0
hrgui_window_MonitorFromWindow: .quad 0
hrgui_window_GetMonitorInfoW: .quad 0
hrgui_window_GetClientRect: .quad 0
hrgui_window_GetForegroundWindow: .quad 0
hrgui_label_ready: .quad 0
hrgui_label_GetSysColorBrush: .quad 0
hrgui_label_GetSysColor: .quad 0
hrgui_label_SetBkMode: .quad 0
hrgui_label_SetTextColor: .quad 0
.bss
.align 8
hrgui_show_mode: .zero 4096
hrgui_layout_w: .zero 4096
hrgui_layout_h: .zero 4096
hrgui_layout_saved: .zero 4096
hrgui_layout_rect: .zero 8192
.section .rdata,"r"
hrgui_window_name_MonitorFromWindow: .asciz "MonitorFromWindow"
hrgui_window_name_GetMonitorInfoW: .asciz "GetMonitorInfoW"
hrgui_window_name_GetClientRect: .asciz "GetClientRect"
hrgui_window_name_GetForegroundWindow: .asciz "GetForegroundWindow"
hrgui_label_name_GetSysColorBrush: .asciz "GetSysColorBrush"
hrgui_label_name_GetSysColor: .asciz "GetSysColor"
.text
hrgui_window_init:
push %rbp
mov %rsp,%rbp
sub $48,%rsp
cmpq $1,hrgui_window_ready(%rip)
je .Lwindow_ready
lea hrgui_user32(%rip),%rcx
call LoadLibraryA
test %rax,%rax
jz .Lwindow_bad
mov %rax,32(%rsp)
mov 32(%rsp),%rcx
lea hrgui_window_name_MonitorFromWindow(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lwindow_bad
mov %rax,hrgui_window_MonitorFromWindow(%rip)
mov 32(%rsp),%rcx
lea hrgui_window_name_GetMonitorInfoW(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lwindow_bad
mov %rax,hrgui_window_GetMonitorInfoW(%rip)
mov 32(%rsp),%rcx
lea hrgui_window_name_GetClientRect(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lwindow_bad
mov %rax,hrgui_window_GetClientRect(%rip)
mov 32(%rsp),%rcx
lea hrgui_window_name_GetForegroundWindow(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lwindow_bad
mov %rax,hrgui_window_GetForegroundWindow(%rip)
movq $1,hrgui_window_ready(%rip)
.Lwindow_ready:
mov $1,%eax
leave
ret
.Lwindow_bad:
xor %eax,%eax
leave
ret

# Center relative to the work area of the active parent/foreground monitor.
# Preserve size, activation and z-order; keep oversized dialogs top-left
# within the work area instead of putting their caption off-screen.
hbc_fn_hrgui_formcenter:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
mov 40(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
cmpq $0,-8(%r10,%rdi,8)
jne .Lgui_fail
call hrgui_window_init
test %eax,%eax
jz .Lgui_fail
mov 64(%rsp),%rcx
lea 72(%rsp),%rdx
call *hrgui_api_GetWindowRect(%rip)
test %eax,%eax
jz .Lgui_fail
mov hrgui_running(%rip),%rcx
test %rcx,%rcx
jnz .Lwindow_center_monitor
call *hrgui_window_GetForegroundWindow(%rip)
mov %rax,%rcx
test %rcx,%rcx
jnz .Lwindow_center_monitor
mov 64(%rsp),%rcx
.Lwindow_center_monitor:
mov $2,%edx
call *hrgui_window_MonitorFromWindow(%rip)
test %rax,%rax
jz .Lgui_fail
mov %rax,%rcx
lea 88(%rsp),%rdx
movl $40,88(%rsp)
call *hrgui_window_GetMonitorInfoW(%rip)
test %eax,%eax
jz .Lgui_fail
# rcWork is at MONITORINFO + 20 (left, top, right, bottom).
mov 116(%rsp),%eax
sub 108(%rsp),%eax
sub 80(%rsp),%eax
add 72(%rsp),%eax
jns .Lwindow_center_x
xor %eax,%eax
.Lwindow_center_x:
sar $1,%eax
add 108(%rsp),%eax
movslq %eax,%r8
mov 120(%rsp),%eax
sub 112(%rsp),%eax
sub 84(%rsp),%eax
add 76(%rsp),%eax
jns .Lwindow_center_y
xor %eax,%eax
.Lwindow_center_y:
sar $1,%eax
add 112(%rsp),%eax
movslq %eax,%r9
mov 64(%rsp),%rcx
xor %edx,%edx
movq $0,32(%rsp)
movq $0,40(%rsp)
movq $21,48(%rsp)
call *hrgui_api_SetWindowPos(%rip)
test %eax,%eax
setne %al
movzbl %al,%edx
mov $3,%eax
leave
ret

# Mark for maximized first show; immediately maximize an already-visible form.
hbc_fn_hrgui_formmaximize:
push %rbp
mov %rsp,%rbp
sub $80,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,56(%rsp)
mov 40(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
cmpq $0,-8(%r10,%rdi,8)
jne .Lgui_fail
lea hrgui_show_mode(%rip),%r10
movq $3,-8(%r10,%rdi,8)
mov %rax,%rcx
call *hrgui_api_IsWindowVisible(%rip)
test %eax,%eax
jz .Lwindow_max_done
mov 56(%rsp),%rcx
mov $3,%edx
call *hrgui_api_ShowWindow(%rip)
.Lwindow_max_done:
mov $3,%eax
mov $1,%edx
leave
ret

# UI_FormAutoLayout(form): snapshot current client dimensions and window
# rectangles of its existing direct controls. Future WM_SIZE scales from
# these immutable baselines, avoiding rounding accumulation. Opt-in only.
hbc_fn_hrgui_formautolayout:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,64(%rsp)
mov 40(%rbp),%rdi
lea hrgui_kinds(%rip),%r10
cmpq $0,-8(%r10,%rdi,8)
jne .Lgui_fail
mov %rdi,72(%rsp)
call hrgui_window_init
test %eax,%eax
jz .Lgui_fail
mov 64(%rsp),%rcx
lea 80(%rsp),%rdx
call *hrgui_window_GetClientRect(%rip)
test %eax,%eax
jz .Lgui_fail
movslq 88(%rsp),%rax
test %rax,%rax
jle .Lgui_fail
movslq 92(%rsp),%rdx
test %rdx,%rdx
jle .Lgui_fail
mov 72(%rsp),%r10
lea hrgui_layout_w(%rip),%r11
mov %rax,-8(%r11,%r10,8)
lea hrgui_layout_h(%rip),%r11
mov %rdx,-8(%r11,%r10,8)
movq $1,96(%rsp)
.Llayout_capture:
mov 96(%rsp),%r10
cmp hrgui_count(%rip),%r10
ja .Llayout_capture_done
lea hrgui_parents(%rip),%r11
mov 72(%rsp),%rax
cmp %rax,-8(%r11,%r10,8)
jne .Llayout_capture_next
lea hrgui_layout_saved(%rip),%r11
movq $0,-8(%r11,%r10,8)
lea hrgui_kinds(%rip),%r11
mov -8(%r11,%r10,8),%rax
# Skip logical timers, menus, statusbars and toolbars (their own layout).
cmp $13,%rax
je .Llayout_capture_next
cmp $17,%rax
je .Llayout_capture_next
cmp $18,%rax
je .Llayout_capture_next
lea hrgui_handles(%rip),%r11
mov -8(%r11,%r10,8),%rcx
test %rcx,%rcx
jz .Llayout_capture_next
lea 104(%rsp),%rdx
call *hrgui_api_GetWindowRect(%rip)
test %eax,%eax
jz .Llayout_capture_next
xor %ecx,%ecx
mov 64(%rsp),%rdx
lea 104(%rsp),%r8
mov $2,%r9d
call *hrgui_api_MapWindowPoints(%rip)
mov 104(%rsp),%eax
sub %eax,112(%rsp)
mov 108(%rsp),%eax
sub %eax,116(%rsp)
cmpl $0,112(%rsp)
jle .Llayout_capture_next
cmpl $0,116(%rsp)
jle .Llayout_capture_next
mov 96(%rsp),%r10
lea hrgui_layout_saved(%rip),%r11
movq $1,-8(%r11,%r10,8)
dec %r10
shl $4,%r10
lea hrgui_layout_rect(%rip),%r11
mov 104(%rsp),%rax
mov %rax,0(%r11,%r10)
mov 112(%rsp),%rax
mov %rax,8(%r11,%r10)
.Llayout_capture_next:
incq 96(%rsp)
jmp .Llayout_capture
.Llayout_capture_done:
mov $3,%eax
mov $1,%edx
leave
ret

# rcx = parent HWND; rdx = client width, r8 = client height.
hrgui_layout_size:
push %rbp
mov %rsp,%rbp
sub $144,%rsp
test %rdx,%rdx
jz .Llayout_size_done
test %r8,%r8
jz .Llayout_size_done
mov %rcx,64(%rsp)
mov %rdx,72(%rsp)
mov %r8,80(%rsp)
lea hrgui_handles(%rip),%r10
mov $1,%r11
.Llayout_find:
cmp hrgui_count(%rip),%r11
ja .Llayout_size_done
cmp %rcx,-8(%r10,%r11,8)
je .Llayout_find_ok
inc %r11
jmp .Llayout_find
.Llayout_find_ok:
lea hrgui_layout_w(%rip),%r10
mov -8(%r10,%r11,8),%rax
test %rax,%rax
jz .Llayout_size_done
mov %rax,88(%rsp)
lea hrgui_layout_h(%rip),%r10
mov -8(%r10,%r11,8),%rax
test %rax,%rax
jz .Llayout_size_done
mov %rax,96(%rsp)
mov %r11,104(%rsp)
movq $1,112(%rsp)
.Llayout_resize:
mov 112(%rsp),%r10
cmp hrgui_count(%rip),%r10
ja .Llayout_size_done
lea hrgui_parents(%rip),%r11
mov 104(%rsp),%rax
cmp %rax,-8(%r11,%r10,8)
jne .Llayout_resize_next
lea hrgui_layout_saved(%rip),%r11
cmpq $1,-8(%r11,%r10,8)
jne .Llayout_resize_next
lea hrgui_handles(%rip),%r11
mov -8(%r11,%r10,8),%rax
test %rax,%rax
jz .Llayout_resize_next
mov %rax,120(%rsp)
dec %r10
shl $4,%r10
lea hrgui_layout_rect(%rip),%r11
add %r10,%r11
# signed x/y and positive extents, evaluated from initial rectangles.
movslq 0(%r11),%rax
imul 72(%rsp),%rax
cqo
idivq 88(%rsp)
mov %rax,%r8
movslq 4(%r11),%rax
imul 80(%rsp),%rax
cqo
idivq 96(%rsp)
mov %rax,%r9
movslq 8(%r11),%rax
imul 72(%rsp),%rax
cqo
idivq 88(%rsp)
cmp $1,%rax
jge .Llayout_width
mov $1,%eax
.Llayout_width:
mov %rax,32(%rsp)
movslq 12(%r11),%rax
imul 80(%rsp),%rax
cqo
idivq 96(%rsp)
cmp $1,%rax
jge .Llayout_height
mov $1,%eax
.Llayout_height:
mov %rax,40(%rsp)
mov 120(%rsp),%rcx
xor %edx,%edx
movq $20,48(%rsp)
call *hrgui_api_SetWindowPos(%rip)
.Llayout_resize_next:
incq 112(%rsp)
jmp .Llayout_resize
.Llayout_size_done:
leave
ret

# Label/groupbox background uses the actual class COLOR_WINDOW brush,
# with transparent text, not the default COLOR_BTNFACE rectangle.
hrgui_label_init:
push %rbp
mov %rsp,%rbp
sub $48,%rsp
cmpq $1,hrgui_label_ready(%rip)
je .Llabel_ready
lea hrgui_user32(%rip),%rcx
call LoadLibraryA
test %rax,%rax
jz .Llabel_bad
mov %rax,32(%rsp)
mov 32(%rsp),%rcx
lea hrgui_label_name_GetSysColorBrush(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Llabel_bad
mov %rax,hrgui_label_GetSysColorBrush(%rip)
mov 32(%rsp),%rcx
lea hrgui_label_name_GetSysColor(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Llabel_bad
mov %rax,hrgui_label_GetSysColor(%rip)
lea hrgui_gdi(%rip),%rcx
call LoadLibraryA
test %rax,%rax
jz .Llabel_bad
mov %rax,32(%rsp)
mov 32(%rsp),%rcx
lea hrgui_paint_name_SetBkMode(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Llabel_bad
mov %rax,hrgui_label_SetBkMode(%rip)
mov 32(%rsp),%rcx
lea hrgui_paint_name_SetTextColor(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Llabel_bad
mov %rax,hrgui_label_SetTextColor(%rip)
movq $1,hrgui_label_ready(%rip)
.Llabel_ready:
mov $1,%eax
leave
ret
.Llabel_bad:
xor %eax,%eax
leave
ret

# ODBC discovery. No connection is opened. SQLDriversW / SQLDataSourcesW
# use one ODBC 3 environment per snapshot; the system DLL stays loaded.
# The native GUI runtime is already restricted to single-threaded Windows.
.data
.align 8
hrgui_odbc_module: .quad 0
hrgui_odbc_alloc: .quad 0
hrgui_odbc_attr: .quad 0
hrgui_odbc_free: .quad 0
hrgui_odbc_drivers: .quad 0
hrgui_odbc_sources: .quad 0
hrgui_odbc_drivercount: .quad 0
hrgui_odbc_sourcecount: .quad 0
.bss
.align 8
hrgui_odbc_drivercache: .zero 262144
hrgui_odbc_sourcecache: .zero 262144
hrgui_odbc_namebuf: .zero 1024
hrgui_odbc_attrbuf: .zero 8192
.section .rdata,"r"
hrgui_odbc_dllw: .byte 111,0,100,0,98,0,99,0,51,0,50,0,46,0,100,0,108,0,108,0,0,0
hrgui_odbc_loadex: .asciz "LoadLibraryExW"
hrgui_odbc_allocname: .asciz "SQLAllocHandle"
hrgui_odbc_attrname: .asciz "SQLSetEnvAttr"
hrgui_odbc_freename: .asciz "SQLFreeHandle"
hrgui_odbc_driversname: .asciz "SQLDriversW"
hrgui_odbc_sourcesname: .asciz "SQLDataSourcesW"
.text
# Resolve a trusted system DLL once; no dependency on a shell or DSN login.
hrgui_odbc_load:
push %rbp
mov %rsp,%rbp
sub $48,%rsp
cmpq $0,hrgui_odbc_module(%rip)
jne .Lodbc_resolve
lea hrgui_kernel32(%rip),%rcx
call LoadLibraryA
test %rax,%rax
jz .Lodbc_load_fail
mov %rax,%rcx
lea hrgui_odbc_loadex(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lodbc_load_fail
lea hrgui_odbc_dllw(%rip),%rcx
xor %edx,%edx
mov $2048,%r8d
call *%rax
test %rax,%rax
jz .Lodbc_load_fail
mov %rax,hrgui_odbc_module(%rip)
.Lodbc_resolve:
mov hrgui_odbc_module(%rip),%rcx
lea hrgui_odbc_allocname(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lodbc_load_fail
mov %rax,hrgui_odbc_alloc(%rip)
mov hrgui_odbc_module(%rip),%rcx
lea hrgui_odbc_attrname(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lodbc_load_fail
mov %rax,hrgui_odbc_attr(%rip)
mov hrgui_odbc_module(%rip),%rcx
lea hrgui_odbc_freename(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lodbc_load_fail
mov %rax,hrgui_odbc_free(%rip)
mov hrgui_odbc_module(%rip),%rcx
lea hrgui_odbc_driversname(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lodbc_load_fail
mov %rax,hrgui_odbc_drivers(%rip)
mov hrgui_odbc_module(%rip),%rcx
lea hrgui_odbc_sourcesname(%rip),%rdx
call GetProcAddress
test %rax,%rax
jz .Lodbc_load_fail
mov %rax,hrgui_odbc_sources(%rip)
mov $1,%eax
leave
ret
.Lodbc_load_fail:
xor %eax,%eax
leave
ret

# rdi=0 drivers, 1 data sources. Returns count, or -1 on API/size failure.
# Cache is published only after successful enumeration and handle release.
hrgui_odbc_enum:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
mov %rdi,96(%rsp)
movq $0,104(%rsp)
movq $0,112(%rsp)
movq $-1,136(%rsp)
movq $2,144(%rsp)
test %rdi,%rdi
jnz .Lodbc_sources_cache
lea hrgui_odbc_drivercache(%rip),%rax
movq $0,hrgui_odbc_drivercount(%rip)
jmp .Lodbc_cache_ready
.Lodbc_sources_cache:
lea hrgui_odbc_sourcecache(%rip),%rax
movq $0,hrgui_odbc_sourcecount(%rip)
.Lodbc_cache_ready:
mov %rax,128(%rsp)
call hrgui_odbc_load
test %eax,%eax
jz .Lodbc_enum_exit
mov $1,%ecx
xor %edx,%edx
lea 104(%rsp),%r8
call *hrgui_odbc_alloc(%rip)
cmp $0,%ax
je .Lodbc_alloc_ok
cmp $1,%ax
jne .Lodbc_enum_exit
.Lodbc_alloc_ok:
cmpq $0,104(%rsp)
je .Lodbc_enum_exit
mov 104(%rsp),%rcx
mov $200,%edx
mov $3,%r8d
xor %r9d,%r9d
call *hrgui_odbc_attr(%rip)
cmp $0,%ax
je .Lodbc_attr_ok
cmp $1,%ax
jne .Lodbc_cleanup
.Lodbc_attr_ok:
mov hrgui_odbc_drivers(%rip),%rax
cmpq $0,96(%rsp)
je .Lodbc_api_ready
mov hrgui_odbc_sources(%rip),%rax
.Lodbc_api_ready:
mov %rax,120(%rsp)
.Lodbc_loop:
movw $0,hrgui_odbc_namebuf(%rip)
movw $0,80(%rsp)
movw $0,82(%rsp)
mov 104(%rsp),%rcx
mov 144(%rsp),%rdx
lea hrgui_odbc_namebuf(%rip),%r8
mov $512,%r9d
lea 80(%rsp),%rax
mov %rax,32(%rsp)
lea hrgui_odbc_attrbuf(%rip),%rax
mov %rax,40(%rsp)
movq $4096,48(%rsp)
lea 82(%rsp),%rax
mov %rax,56(%rsp)
call *120(%rsp)
cmp $100,%ax
je .Lodbc_complete
cmp $0,%ax
je .Lodbc_item
cmp $1,%ax
jne .Lodbc_cleanup
.Lodbc_item:
movzwl 80(%rsp),%ecx
test %ecx,%ecx
jz .Lodbc_cleanup
cmp $511,%ecx
ja .Lodbc_cleanup
cmpq $256,112(%rsp)
jae .Lodbc_cleanup
lea hrgui_odbc_namebuf(%rip),%rsi
movw $0,(%rsi,%rcx,2)
mov 112(%rsp),%rax
shl $10,%rax
mov 128(%rsp),%rdi
add %rax,%rdi
inc %ecx
shl $1,%ecx
rep movsb
incq 112(%rsp)
movq $1,144(%rsp)
jmp .Lodbc_loop
.Lodbc_complete:
mov 112(%rsp),%rax
mov %rax,136(%rsp)
.Lodbc_cleanup:
mov $1,%ecx
mov 104(%rsp),%rdx
call *hrgui_odbc_free(%rip)
cmp $0,%ax
je .Lodbc_freed
cmp $1,%ax
je .Lodbc_freed
movq $-1,136(%rsp)
.Lodbc_freed:
mov 136(%rsp),%rax
test %rax,%rax
js .Lodbc_enum_exit
cmpq $0,96(%rsp)
jne .Lodbc_publish_sources
mov %rax,hrgui_odbc_drivercount(%rip)
jmp .Lodbc_enum_exit
.Lodbc_publish_sources:
mov %rax,hrgui_odbc_sourcecount(%rip)
.Lodbc_enum_exit:
mov 136(%rsp),%rax
leave
ret

# Public indexed snapshot helpers. Refresh count first; name index is 1-based.
hbc_fn_hrgui_odbcdrivercount:
xor %edi,%edi
jmp hrgui_odbc_count
hbc_fn_hrgui_odbcdatasourcecount:
mov $1,%edi
hrgui_odbc_count:
push %rbp
mov %rsp,%rbp
call hrgui_odbc_enum
mov %rax,%rdx
xor %eax,%eax
leave
ret

hbc_fn_hrgui_odbcdrivername:
xor %edi,%edi
jmp hrgui_odbc_name
hbc_fn_hrgui_odbcdatasourcename:
mov $1,%edi
hrgui_odbc_name:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmp $1,%rax
jl .Lgui_fail
test %edi,%edi
jnz .Lodbc_source_name
cmp hrgui_odbc_drivercount(%rip),%rax
ja .Lgui_fail
lea hrgui_odbc_drivercache(%rip),%rdi
jmp .Lodbc_name_at
.Lodbc_source_name:
cmp hrgui_odbc_sourcecount(%rip),%rax
ja .Lgui_fail
lea hrgui_odbc_sourcecache(%rip),%rdi
.Lodbc_name_at:
dec %rax
shl $10,%rax
add %rax,%rdi
call hrgui_odbc_copy_name
mov %rax,%rdx
mov $4,%eax
leave
ret

# rdi = cached UTF-16 string; return owned runtime UTF-8 string in rax.
hrgui_odbc_copy_name:
push %rbp
mov %rsp,%rbp
sub $80,%rsp
xor %r9d,%r9d
.Lodbc_length:
cmpw $0,(%rdi,%r9,2)
je .Lodbc_convert
inc %r9d
cmp $512,%r9d
jb .Lodbc_length
xor %r9d,%r9d
.Lodbc_convert:
mov %rdi,%r8
mov $65001,%ecx
xor %edx,%edx
lea hrgui_bytes(%rip),%rax
mov %rax,32(%rsp)
movq $16384,40(%rsp)
movq $0,48(%rsp)
movq $0,56(%rsp)
call WideCharToMultiByte
test %eax,%eax
jns .Lodbc_copy
xor %eax,%eax
.Lodbc_copy:
mov %eax,%esi
lea hrgui_bytes(%rip),%rdi
call hbc_strcpy
leave
ret

# ODBCDrivers() and ODBCDataSources(): independent owned Dyn arrays (tag 8),
# with string cells (tag 4) and count header at data-8.
hbc_fn_hrgui_odbcdrivers:
xor %edi,%edi
jmp hrgui_odbc_array
hbc_fn_hrgui_odbcdatasources:
mov $1,%edi
hrgui_odbc_array:
push %rbp
mov %rsp,%rbp
sub $96,%rsp
mov %rdi,64(%rsp)
call hrgui_odbc_enum
test %rax,%rax
js .Lgui_fail
mov %rax,72(%rsp)
mov %rax,%rdi
shl $4,%rdi
add $8,%rdi
call hbc_alloc
mov 72(%rsp),%rcx
mov %rcx,(%rax)
add $8,%rax
mov %rax,80(%rsp)
movq $0,88(%rsp)
.Lodbc_array_loop:
mov 88(%rsp),%rax
cmp 72(%rsp),%rax
jae .Lodbc_array_done
shl $10,%rax
lea hrgui_odbc_drivercache(%rip),%rdi
cmpq $0,64(%rsp)
je .Lodbc_array_item
lea hrgui_odbc_sourcecache(%rip),%rdi
.Lodbc_array_item:
add %rax,%rdi
call hrgui_odbc_copy_name
mov 88(%rsp),%rcx
shl $4,%rcx
add 80(%rsp),%rcx
movq $4,(%rcx)
mov %rax,8(%rcx)
incq 88(%rsp)
jmp .Lodbc_array_loop
.Lodbc_array_done:
mov 80(%rsp),%rdx
mov $8,%eax
leave
ret

.bss
.align 8
hrgui_remember_buf: .zero 16400
.section .rodata
hrgui_remember_prefix: .byte 123,34,117,115,101,114,95,117,116,102,49,54,34,58,34
hrgui_remember_hex: .ascii "0123456789abcdef"
.text
hbc_fn_hrgui_rememberuser:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lremember_fail
cmpq $0,48(%rbp)
jne .Lremember_fail
mov 40(%rbp),%rax
cmp $2,%rax
ja .Lremember_fail
mov %rax,112(%rsp)
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lremember_fail
mov %rax,96(%rsp)
lea 64(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lremember_fail
cmpw $0,(%rax)
je .Lremember_fail
mov %rax,104(%rsp)
cmpq $2,112(%rsp)
je .Lremember_delete
cmpq $1,112(%rsp)
je .Lremember_save
# Read existing JSON, maximum 1024 UTF16 units.
mov %rax,%rcx
mov $0x80000000,%edx
mov $1,%r8d
xor %r9d,%r9d
movq $3,32(%rsp)
jmp .Lremember_open
.Lremember_save:
mov 96(%rsp),%rcx
lea hrgui_utf_out(%rip),%rdx
mov $1025,%r8d
call *hrgui_api_GetWindowTextW(%rip)
test %eax,%eax
jz .Lremember_delete
mov %eax,120(%rsp)
lea hrgui_remember_buf(%rip),%rdi
lea hrgui_remember_prefix(%rip),%rsi
mov $15,%ecx
rep movsb
lea hrgui_utf_out(%rip),%rsi
lea hrgui_remember_hex(%rip),%r10
xor %r11d,%r11d
.Lremember_encode:
cmp 120(%rsp),%r11d
jae .Lremember_encode_done
movzwl (%rsi,%r11,2),%eax
mov $4,%ecx
.Lremember_nibble:
rolw $4,%ax
mov %eax,%edx
and $15,%edx
mov (%r10,%rdx),%dl
mov %dl,(%rdi)
inc %rdi
dec %ecx
jnz .Lremember_nibble
inc %r11d
jmp .Lremember_encode
.Lremember_encode_done:
movb $34,(%rdi)
movb $125,1(%rdi)
mov 120(%rsp),%eax
lea 17(,%rax,4),%eax
mov %eax,120(%rsp)
mov 104(%rsp),%rcx
mov $0x40000000,%edx
xor %r8d,%r8d
xor %r9d,%r9d
movq $2,32(%rsp)
.Lremember_open:
movq $128,40(%rsp)
movq $0,48(%rsp)
call CreateFileW
cmp $-1,%rax
je .Lremember_fail
mov %rax,128(%rsp)
mov %rax,%rcx
lea hrgui_remember_buf(%rip),%rdx
lea 136(%rsp),%r9
movq $0,32(%rsp)
movl $0,136(%rsp)
cmpq $1,112(%rsp)
je .Lremember_write
mov $4114,%r8d
call ReadFile
jmp .Lremember_io_done
.Lremember_write:
mov 120(%rsp),%r8d
call WriteFile
.Lremember_io_done:
mov %eax,144(%rsp)
mov 128(%rsp),%rcx
call CloseHandle
cmpl $0,144(%rsp)
je .Lremember_fail
cmpq $1,112(%rsp)
jne .Lremember_parse
mov 120(%rsp),%eax
cmp 136(%rsp),%eax
jne .Lremember_fail
jmp .Lremember_ok
.Lremember_parse:
mov 136(%rsp),%eax
cmp $21,%eax
jb .Lremember_fail
cmp $4113,%eax
ja .Lremember_fail
sub $17,%eax
test $3,%eax
jnz .Lremember_fail
shr $2,%eax
mov %eax,120(%rsp)
lea hrgui_remember_buf(%rip),%rsi
lea hrgui_remember_prefix(%rip),%rdi
mov $15,%ecx
.Lremember_prefix_compare:
movzbl (%rsi),%eax
movzbl (%rdi),%edx
cmp %edx,%eax
jne .Lremember_fail
inc %rsi
inc %rdi
dec %ecx
jnz .Lremember_prefix_compare
lea hrgui_utf_out(%rip),%rdi
xor %r11d,%r11d
.Lremember_decode:
cmp 120(%rsp),%r11d
jae .Lremember_decode_done
xor %edx,%edx
mov $4,%ecx
.Lremember_decode_digit:
movzbl (%rsi),%eax
inc %rsi
sub $48,%eax
cmp $9,%eax
jbe .Lremember_digit_ok
sub $49,%eax
cmp $5,%eax
ja .Lremember_fail
add $10,%eax
.Lremember_digit_ok:
shl $4,%edx
or %eax,%edx
dec %ecx
jnz .Lremember_decode_digit
test %edx,%edx
jz .Lremember_fail
mov %dx,(%rdi,%r11,2)
inc %r11d
jmp .Lremember_decode
.Lremember_decode_done:
cmpb $34,(%rsi)
jne .Lremember_fail
cmpb $125,1(%rsi)
jne .Lremember_fail
movw $0,(%rdi,%r11,2)
mov 96(%rsp),%rcx
mov %rdi,%rdx
call *hrgui_api_SetWindowTextW(%rip)
test %eax,%eax
jz .Lremember_fail
jmp .Lremember_ok
.Lremember_delete:
mov 104(%rsp),%rcx
call DeleteFileW
test %eax,%eax
jnz .Lremember_ok
call GetLastError
cmp $2,%eax
je .Lremember_ok
.Lremember_fail:
xor %edx,%edx
xor %eax,%eax
leave
ret
.Lremember_ok:
mov $1,%edx
xor %eax,%eax
leave
ret

# B14D8: native owner-data provider. Only validated HWND/registry IDs
# reach this path. Synchronous callback is separate from deferred ACTION;
# it must be a pure cell reader and may not change GUI or pump messages.
.text
hrgui_virtual_notify:
# rcx=validated registry ID; rdx=NMLVDISPINFOW*. text only.
lea hrgui_virtual_modes(%rip),%rax
cmpq $1,-8(%rax,%rcx,8)
jne .Lvirtual_notify_end
testl $1,24(%rdx)
jz .Lvirtual_notify_end
mov 48(%rdx),%r9
movslq 56(%rdx),%r10
movslq 32(%rdx),%r8
movslq 28(%rdx),%rdx
jmp hrgui_virtual_fill
.Lvirtual_notify_end:
xor %eax,%eax
ret

# Internal ABI rcx=id, rdx=row, r8=col, r9=destination UTF16, r10=capacity.
# Save all Windows nonvolatile registers including SIMD: PRG callbacks
# follow the internal HBC ABI and can otherwise clobber Win64 callers.
hrgui_virtual_fill:
test %r9,%r9
jz .Lvirtual_fill_blank
cmp $-1,%r9
je .Lvirtual_fill_blank
cmp $1,%r10
jl .Lvirtual_fill_blank
movw $0,(%r9)
cmpq $0,hrgui_virtual_active(%rip)
jne .Lvirtual_fill_blank
test %rdx,%rdx
js .Lvirtual_fill_blank
test %r8,%r8
js .Lvirtual_fill_blank
lea hrgui_virtual_counts(%rip),%rax
cmp -8(%rax,%rcx,8),%rdx
jae .Lvirtual_fill_blank
lea hrgui_cols(%rip),%rax
cmp -8(%rax,%rcx,8),%r8
jae .Lvirtual_fill_blank
lea hrgui_virtual_providers(%rip),%rax
mov -8(%rax,%rcx,8),%rax
test %rax,%rax
jz .Lvirtual_fill_blank
mov %rcx,hrgui_virtual_active(%rip)
mov %rdx,hrgui_virtual_row(%rip)
mov %r8,hrgui_virtual_col(%rip)
mov %r9,hrgui_virtual_buffer(%rip)
mov %r10,hrgui_virtual_capacity(%rip)
movq $0,hrgui_virtual_length(%rip)
push %rbp
mov %rsp,%rbp
sub $256,%rsp
mov %rbx,32(%rsp)
mov %rdi,40(%rsp)
mov %rsi,48(%rsp)
mov %r12,56(%rsp)
mov %r13,64(%rsp)
mov %r14,72(%rsp)
mov %r15,80(%rsp)
movdqu %xmm6,96(%rsp)
movdqu %xmm7,112(%rsp)
movdqu %xmm8,128(%rsp)
movdqu %xmm9,144(%rsp)
movdqu %xmm10,160(%rsp)
movdqu %xmm11,176(%rsp)
movdqu %xmm12,192(%rsp)
movdqu %xmm13,208(%rsp)
movdqu %xmm14,224(%rsp)
movdqu %xmm15,240(%rsp)
call hrgui_invoke_event
mov 32(%rsp),%rbx
mov 40(%rsp),%rdi
mov 48(%rsp),%rsi
mov 56(%rsp),%r12
mov 64(%rsp),%r13
mov 72(%rsp),%r14
mov 80(%rsp),%r15
movdqu 96(%rsp),%xmm6
movdqu 112(%rsp),%xmm7
movdqu 128(%rsp),%xmm8
movdqu 144(%rsp),%xmm9
movdqu 160(%rsp),%xmm10
movdqu 176(%rsp),%xmm11
movdqu 192(%rsp),%xmm12
movdqu 208(%rsp),%xmm13
movdqu 224(%rsp),%xmm14
movdqu 240(%rsp),%xmm15
movq $0,hrgui_virtual_active(%rip)
movq $0,hrgui_virtual_buffer(%rip)
movq $0,hrgui_virtual_capacity(%rip)
mov hrgui_virtual_length(%rip),%rax
leave
ret
.Lvirtual_fill_blank:
xor %eax,%eax
ret

# Register one scoped zero-argument codeblock per view. The caller must
# install the literal in the same activation that owns/activates the form.
hbc_fn_hrgui_virtualprovider:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
lea hrgui_virtual_modes(%rip),%r10
cmpq $1,-8(%r10,%rdi,8)
jne .Lgui_fail
cmpq $7,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
test %rax,%rax
jz .Lgui_fail
lea hrgui_virtual_providers(%rip),%r10
mov %rax,-8(%r10,%rdi,8)
mov $3,%eax
mov $1,%edx
leave
ret

hbc_fn_hrgui_virtualmode:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
lea hrgui_virtual_modes(%rip),%r10
mov -8(%r10,%rdi,8),%rdx
mov $3,%eax
leave
ret

hbc_fn_hrgui_virtualcount:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rdi
call hrgui_lookup
test %rax,%rax
jz .Lgui_fail
mov %rax,96(%rsp)
lea hrgui_virtual_modes(%rip),%r10
cmpq $1,-8(%r10,%rdi,8)
jne .Lgui_fail
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%r8
cmp $100000000,%r8
ja .Lgui_fail
test %r8,%r8
jz .Lvirtual_count_send
lea hrgui_virtual_providers(%rip),%r10
cmpq $0,-8(%r10,%rdi,8)
je .Lgui_fail
.Lvirtual_count_send:
lea hrgui_virtual_counts(%rip),%rax
mov %r8,-8(%rax,%rdi,8)
mov 96(%rsp),%rcx
mov $4143,%edx
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
mov 96(%rsp),%rcx
mov $4100,%edx
xor %r8d,%r8d
xor %r9d,%r9d
call *hrgui_api_SendMessageW(%rip)
cmp 40(%rbp),%rax
je .Lvirtual_count_ok
mov 56(%rbp),%rdi
lea hrgui_virtual_counts(%rip),%r10
movq $0,-8(%r10,%rdi,8)
jmp .Lgui_fail
.Lvirtual_count_ok:
mov 96(%rsp),%rcx
xor %edx,%edx
mov $1,%r8d
call *hrgui_api_InvalidateRect(%rip)
mov $3,%eax
mov $1,%edx
leave
ret

hbc_fn_hrgui_virtualrow:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmp hrgui_virtual_active(%rip),%rax
jne .Lvirtual_coord_missing
test %rax,%rax
jz .Lvirtual_coord_missing
mov hrgui_virtual_row(%rip),%rdx
xor %eax,%eax
leave
ret
hbc_fn_hrgui_virtualcol:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,32(%rbp)
jne .Lgui_fail
mov 40(%rbp),%rax
cmp hrgui_virtual_active(%rip),%rax
jne .Lvirtual_coord_missing
test %rax,%rax
jz .Lvirtual_coord_missing
mov hrgui_virtual_col(%rip),%rdx
xor %eax,%eax
leave
ret
.Lvirtual_coord_missing:
mov $-1,%rdx
xor %eax,%eax
leave
ret

hbc_fn_hrgui_virtualtext:
push %rbp
mov %rsp,%rbp
sub $160,%rsp
cmpq $0,48(%rbp)
jne .Lgui_fail
mov 56(%rbp),%rax
cmp hrgui_virtual_active(%rip),%rax
jne .Lgui_fail
test %rax,%rax
jz .Lgui_fail
lea 32(%rbp),%rdi
call hrgui_utf16
test %rax,%rax
jz .Lgui_fail
mov hrgui_virtual_buffer(%rip),%r8
mov hrgui_virtual_capacity(%rip),%r9
dec %r9
xor %ecx,%ecx
.Lvirtual_text_next:
cmp %r9,%rcx
jae .Lvirtual_text_finish
movzwl (%rax,%rcx,2),%edx
test %edx,%edx
jz .Lvirtual_text_finish
mov %dx,(%r8,%rcx,2)
inc %rcx
jmp .Lvirtual_text_next
.Lvirtual_text_finish:
# Never finish with an unmatched high surrogate on truncation.
test %rcx,%rcx
jz .Lvirtual_text_terminate
movzwl -2(%r8,%rcx,2),%edx
cmp $0xd800,%edx
jb .Lvirtual_text_terminate
cmp $0xdbff,%edx
ja .Lvirtual_text_terminate
dec %rcx
.Lvirtual_text_terminate:
movw $0,(%r8,%rcx,2)
mov %rcx,hrgui_virtual_length(%rip)
mov $3,%eax
mov $1,%edx
leave
ret

.text
# B15E: invalidate queued dispatch and tree identities after native teardown.
hrgui_retire_aux:
mov hrgui_click(%rip),%rax
test %rax,%rax
jz .Lretire_nodes
lea hrgui_handles(%rip),%r10
cmpq $0,-8(%r10,%rax,8)
jne .Lretire_nodes
movq $0,hrgui_click(%rip)
.Lretire_nodes:
xor %eax,%eax
lea hrgui_node_owner(%rip),%r10
lea hrgui_nodes(%rip),%r11
lea hrgui_handles(%rip),%r8
.Lretire_node_next:
cmp hrgui_node_count(%rip),%rax
jae .Lretire_aux_done
mov (%r10,%rax,8),%rdx
test %rdx,%rdx
jz .Lretire_node_advance
cmpq $0,-8(%r8,%rdx,8)
jne .Lretire_node_advance
movq $0,(%r11,%rax,8)
movq $0,(%r10,%rax,8)
.Lretire_node_advance:
inc %rax
jmp .Lretire_node_next
.Lretire_aux_done:
ret

# Non-throwing registry validity. Never changes the sticky GUI error.
hbc_fn_hrgui_isalive:
push %rbp
mov %rsp,%rbp
xor %edx,%edx
cmpq $0,32(%rbp)
jne .Lalive_done
mov 40(%rbp),%rdi
call hrgui_lookup
xor %edx,%edx
test %rax,%rax
setne %dl
.Lalive_done:
mov $3,%eax
leave
ret

# Internal library-only API. The caller guarantees no published IDs from
# this private dialog. Verify a closed contiguous tail of one root plus
# up to four plain direct children; reject menus, timers, web, other forms,
# page ownership or any live slot. All public IDs remain monotonic.
# Called AFTER ShowModal returns and its result is captured by the caller.
hbc_fn_hrgui_recycleprivateform:
push %rbp
mov %rsp,%rbp
cmpq $0,32(%rbp)
jne .Lrecycle_no
mov 40(%rbp),%rdi
cmp $1,%rdi
jl .Lrecycle_no
mov hrgui_count(%rip),%r9
cmp %r9,%rdi
ja .Lrecycle_no
mov %r9,%rax
sub %rdi,%rax
cmp $4,%rax
ja .Lrecycle_no
lea hrgui_private_forms(%rip),%r10
cmpq $1,-8(%r10,%rdi,8)
jne .Lrecycle_no
lea hrgui_kinds(%rip),%r10
cmpq $0,-8(%r10,%rdi,8)
jne .Lrecycle_no
lea hrgui_parents(%rip),%r10
cmpq $0,-8(%r10,%rdi,8)
jne .Lrecycle_no
cmpq $0,hrgui_pending_owner(%rip)
jne .Lrecycle_no
# Menu registry may retain historical ownership. Never recycle such IDs.
xor %eax,%eax
lea hrgui_menu_owner(%rip),%r10
.Lrecycle_menus:
cmp hrgui_menu_count(%rip),%rax
jae .Lrecycle_validate_start
cmp %rdi,(%r10,%rax,8)
jae .Lrecycle_no
inc %rax
jmp .Lrecycle_menus
.Lrecycle_validate_start:
mov %rdi,%rcx
.Lrecycle_validate:
cmp %r9,%rcx
ja .Lrecycle_clear_start
lea hrgui_handles(%rip),%r10
cmpq $0,-8(%r10,%rcx,8)
jne .Lrecycle_no
lea hrgui_page_owner(%rip),%r10
cmpq $0,-8(%r10,%rcx,8)
jne .Lrecycle_no
lea hrgui_bitmaps(%rip),%r10
cmpq $0,-8(%r10,%rcx,8)
jne .Lrecycle_no
lea hrgui_fonts(%rip),%r10
cmpq $0,-8(%r10,%rcx,8)
jne .Lrecycle_no
cmp %rdi,%rcx
je .Lrecycle_validate_next
lea hrgui_parents(%rip),%r10
cmp %rdi,-8(%r10,%rcx,8)
jne .Lrecycle_no
lea hrgui_kinds(%rip),%r10
mov -8(%r10,%rcx,8),%rax
cmp $4,%rax
je .Lrecycle_validate_next
cmp $5,%rax
je .Lrecycle_validate_next
cmp $23,%rax
je .Lrecycle_validate_next
cmp $24,%rax
jne .Lrecycle_no
.Lrecycle_validate_next:
inc %rcx
jmp .Lrecycle_validate
.Lrecycle_clear_start:
mov %rdi,%rcx
.Lrecycle_clear:
cmp %r9,%rcx
ja .Lrecycle_commit
lea hrgui_parents(%rip),%r10
movq $0,-8(%r10,%rcx,8)
lea hrgui_kinds(%rip),%r10
movq $0,-8(%r10,%rcx,8)
lea hrgui_blocks(%rip),%r10
movq $0,-8(%r10,%rcx,8)
lea hrgui_changes(%rip),%r10
movq $0,-8(%r10,%rcx,8)
lea hrgui_dblblocks(%rip),%r10
movq $0,-8(%r10,%rcx,8)
lea hrgui_reveal_edits(%rip),%r10
movq $0,-8(%r10,%rcx,8)
lea hrgui_cols(%rip),%r10
movq $0,-8(%r10,%rcx,8)
lea hrgui_browse_updates(%rip),%r10
movq $0,-8(%r10,%rcx,8)
lea hrgui_virtual_modes(%rip),%r10
movq $0,-8(%r10,%rcx,8)
lea hrgui_virtual_counts(%rip),%r10
movq $0,-8(%r10,%rcx,8)
lea hrgui_virtual_providers(%rip),%r10
movq $0,-8(%r10,%rcx,8)
lea hrgui_results(%rip),%r10
movq $0,-8(%r10,%rcx,8)
lea hrgui_dbfields(%rip),%r10
movq $0,-8(%r10,%rcx,8)
lea hrgui_dbmodes(%rip),%r10
movq $0,-8(%r10,%rcx,8)
lea hrgui_dbroots(%rip),%r10
movq $0,-8(%r10,%rcx,8)
lea hrgui_page_owner(%rip),%r10
movq $0,-8(%r10,%rcx,8)
lea hrgui_page_index(%rip),%r10
movq $0,-8(%r10,%rcx,8)
lea hrgui_page_hidden(%rip),%r10
movq $0,-8(%r10,%rcx,8)
lea hrgui_interval(%rip),%r10
movq $0,-8(%r10,%rcx,8)
lea hrgui_timer_on(%rip),%r10
movq $0,-8(%r10,%rcx,8)
lea hrgui_status(%rip),%r10
movq $0,-8(%r10,%rcx,8)
lea hrgui_theme_override(%rip),%r10
movq $0,-8(%r10,%rcx,8)
lea hrgui_button_styles(%rip),%r10
movq $0,-8(%r10,%rcx,8)
lea hrgui_theme_original(%rip),%r10
movq $0,-8(%r10,%rcx,8)
lea hrgui_theme_font_active(%rip),%r10
movq $0,-8(%r10,%rcx,8)
lea hrgui_show_mode(%rip),%r10
movq $0,-8(%r10,%rcx,8)
lea hrgui_layout_w(%rip),%r10
movq $0,-8(%r10,%rcx,8)
lea hrgui_layout_h(%rip),%r10
movq $0,-8(%r10,%rcx,8)
lea hrgui_layout_saved(%rip),%r10
movq $0,-8(%r10,%rcx,8)

lea hrgui_layout_rect(%rip),%r10
mov %rcx,%rax
dec %rax
shl $4,%rax
movq $0,(%r10,%rax)
movq $0,8(%r10,%rax)
inc %rcx
jmp .Lrecycle_clear
.Lrecycle_commit:
lea hrgui_private_forms(%rip),%r10
movq $0,-8(%r10,%rdi,8)
dec %rdi
mov %rdi,hrgui_count(%rip)
mov $3,%eax
mov $1,%edx
leave
ret
.Lrecycle_no:
mov $3,%eax
xor %edx,%edx
leave
ret
