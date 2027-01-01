"""V7 foundation: theme registry and native list-view palettes."""
def emit_v7(g):
    emit,pro,win,number,ret,call=g['emit'],g['pro'],g['win'],g['number'],g['ret'],g['call']
    emit('.data\n.align 8\nhrgui_theme: .quad 0\nhrgui_theme_override: .zero 4096\nhrgui_button_styles: .zero 4096\n.text')
    # IDs: classic, modern, kmanager, dark, system. Overrides store ID+1.
    win('settheme')
    a=g['arg'](1,1)
    emit(f'cmpq $4,{a}(%rbp)\njne .Lgui_fail\nmov {a+8}(%rbp),%rax\ntest %rax,%rax\njz .Lgui_fail')
    for i,name in enumerate(('CLASSIC','MODERN','KMANAGER','DARK','SYSTEM','DASHBOARD')):
        emit(f'cmpq ${len(name)},-8(%rax)\njne .Ltheme_next{i}')
        for j,c in enumerate(name): emit(f'cmpb ${ord(c)},{j}(%rax)\njne .Ltheme_next{i}')
        emit(f'movq ${i},hrgui_theme(%rip)\njmp .Ltheme_refresh\n.Ltheme_next{i}:')
    emit('jmp .Lgui_fail')
    win('formtheme');g['get'](2);number(2,1,'%r10');number(2,2,'%rax')
    emit('cmp $-1,%rax\njl .Lgui_fail\ncmp $5,%rax\nja .Ltheme_form_check\njmp .Ltheme_form_store\n.Ltheme_form_check:\ncmp $-1,%rax\njne .Lgui_fail\n.Ltheme_form_store:\ninc %rax\nlea hrgui_theme_override(%rip),%r11\nmov %rax,-8(%r11,%r10,8)')
    emit('.Ltheme_refresh:\nmovq $1,96(%rsp)\n.Ltheme_loop:\nmov 96(%rsp),%rcx\ncmp hrgui_count(%rip),%rcx\nja .Ltheme_done\ncall hrgui_theme_apply\nincq 96(%rsp)\njmp .Ltheme_loop\n.Ltheme_done:');ret(3,'1')
    # effective theme from registry parent chain (parents always precede children)
    pro('hrgui_theme_effective',32)
    emit('mov hrgui_theme(%rip),%rax\n.Ltheme_parent:\ntest %rcx,%rcx\njz .Ltheme_effective_done\nlea hrgui_theme_override(%rip),%r10\nmov -8(%r10,%rcx,8),%r11\ntest %r11,%r11\njnz .Ltheme_override_found\nlea hrgui_parents(%rip),%r10\nmov -8(%r10,%rcx,8),%r11\ncmp %rcx,%r11\njae .Ltheme_effective_done\nmov %r11,%rcx\njmp .Ltheme_parent\n.Ltheme_override_found:\nlea -1(%r11),%rax\n.Ltheme_effective_done:\nleave\nret')
    pro('hrgui_theme_apply',80)
    emit('mov %rcx,64(%rsp)\ncall hrgui_theme_font_apply\nmov 64(%rsp),%rcx')
    emit('lea hrgui_kinds(%rip),%r10\ncmpq $4,-8(%r10,%rcx,8)\nje hrgui_theme_button_apply\ncmpq $6,-8(%r10,%rcx,8)\njne .Ltheme_apply_done\nlea hrgui_handles(%rip),%r10\nmov -8(%r10,%rcx,8),%rax\ntest %rax,%rax\njz .Ltheme_apply_done\nmov %rax,32(%rsp)\nmov %rcx,64(%rsp)\ncall hrgui_theme_effective\nmov %rax,40(%rsp)\ncmp $3,%rax\nje .Ltheme_dark\nmovq $0,48(%rsp)\nmovq $16777215,56(%rsp)\njmp .Ltheme_colors\n.Ltheme_dark:\nmovq $15132390,48(%rsp)\nmovq $3552037,56(%rsp)\n.Ltheme_colors:')
    for msg,slot in [(4132,48),(4134,56),(4097,56)]:
        emit(f'mov 32(%rsp),%rcx\nmov ${msg},%edx\nxor %r8d,%r8d\nmov {slot}(%rsp),%r9');call('SendMessageW')
    emit('xor %r9d,%r9d\ncmpq $0,40(%rsp)\nje .Ltheme_style\ncmpq $4,40(%rsp)\nje .Ltheme_style\nmov $33,%r9d\n.Ltheme_style:\nmov 32(%rsp),%rcx\nmov $4150,%edx\nmov $33,%r8d');call('SendMessageW')
    emit('cmpq $0,40(%rsp)\nje .Lheader_refresh\ncmpq $4,40(%rsp)\nje .Lheader_refresh\nmov 32(%rsp),%rcx\nmov 64(%rsp),%rdx\ncall hrgui_header_install\n.Lheader_refresh:\nmov 32(%rsp),%rcx\nmov $4127,%edx\nxor %r8d,%r8d\nxor %r9d,%r9d');call('SendMessageW')
    emit('test %rax,%rax\njz .Lheader_refresh_done\nmov %rax,%rcx\nxor %edx,%edx\nmov $1,%r8d');call('InvalidateRect');emit('.Lheader_refresh_done:')
    # Redraw existing items after palette changes; empty lists need no item redraw.
    emit('mov 32(%rsp),%rcx\nmov $4100,%edx\nxor %r8d,%r8d\nxor %r9d,%r9d');call('SendMessageW')
    emit('test %eax,%eax\njle .Ltheme_update\nlea -1(%rax),%r9\nmov 32(%rsp),%rcx\nmov $4117,%edx\nxor %r8d,%r8d');call('SendMessageW')
    emit('.Ltheme_update:\nmov 32(%rsp),%rcx');call('UpdateWindow')
    emit('.Ltheme_apply_done:\nleave\nret')
