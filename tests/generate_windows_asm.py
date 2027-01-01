#!/usr/bin/env python3
"""Generate independent Windows DBF runtime, developer-only cross GCC step."""
from pathlib import Path
import subprocess,re,json,hashlib,os
root=Path(__file__).resolve().parents[1]
cc=os.environ.get('HR_MINGW_CC','x86_64-w64-mingw32-gcc')
flags=['-std=c99','-O2','-S','-ffreestanding','-fno-builtin','-fno-merge-constants','-fno-stack-protector','-fno-asynchronous-unwind-tables','-fno-unwind-tables','-fno-ident','-mno-red-zone','-fno-jump-tables','-fno-tree-vectorize','-Wall','-Wextra','-Werror','-Wno-misleading-indentation']
raw=root/'generated/hrdbf_windows.raw.s'
subprocess.run([cc,*flags,'runtime/hrdbf_embedded_windows.c','-o',raw],cwd=root,check=True)
s=raw.read_text(encoding='utf-8').replace('\r\n','\n').replace('\r','\n');s=re.sub(r'^\s*\.(file|def)\s+.*\n','',s,flags=re.M)
s=re.sub(r'\.L([A-Za-z0-9_.$]+)',r'.Lhrdbfw_\1',s)
# MinGW dllimport pointers: use ordinary named import thunks, which both the
# native PE writer and development binutils understand.
s=re.sub(r'call\s+\*__imp_(\w+)\(%rip\)',r'call \1',s)
s=re.sub(r'movq\s+__imp_(\w+)\(%rip\),\s*(%\w+)',r'leaq \1(%rip), \2',s)
s=re.sub(r'jmp\s+\*__imp_(\w+)\(%rip\)',r'jmp \1',s)
s=re.sub(r'(?<![A-Za-z0-9_.$])(\d+)\+([A-Za-z_.$][A-Za-z0-9_.$]*)',r'\2+\1',s)
s=re.sub(r'^(\s*(?:sal|sar|shl|shr|rol|ror)[bwlq]?)\s+(%\w+)\s*$',r'\1 $1, \2',s,flags=re.M)

# D5: gcc may label the second half of a 16-byte constant pool entry with
# `.set A,B+8` (rodata.cst16); hbc's assembler takes integer .set only.
# Plant the alias label at its real offset inside the 4x .long body.
def _resolve_set8(s):
    pat=re.compile(r'^\t\.set\t(\.[A-Za-z0-9_.$]+),(\.[A-Za-z0-9_.$]+)\+8\n((?:^\t\.section\t\.rodata\n)?^\t\.align 16\n)(\2:\n(?:\t\.long\t[^\n]+\n){2})((?:\t\.long\t[^\n]+\n){2})',re.M)
    def repl(m):
        return m.group(3)+m.group(4)+m.group(1)+':\n'+m.group(5)
    s2=pat.sub(repl,s)
    # Materialize offset aliases at exact directive boundaries (GCC
    # can merge 4-byte values into a byte pool). No arithmetic .set in hbc.
    offset_alias=re.compile(r'^\s*\.set\s+(\.[\w.$]+),(\.[\w.$]+)\+(\d+)[ \t]*$',re.M)
    while (m:=offset_alias.search(s2)):
        a,b,offset=m.groups();offset=int(offset)
        s2=s2[:m.start()]+s2[m.end():]
        anchor=re.search(r'^'+re.escape(b)+r':\n',s2,re.M)
        assert anchor, b
        pos=anchor.end();remaining=offset
        while remaining:
            line=re.match(r'\s*\.(byte|word|short|long|quad)\s+([^\n]+)\n',s2[pos:])
            assert line, (a,b,remaining)
            size={'byte':1,'word':2,'short':2,'long':4,'quad':8}[line[1]]*len(line[2].split(','))
            assert remaining>=size,(a,b,remaining,size)
            remaining-=size;pos+=line.end()
        s2=s2[:pos]+a+':\n'+s2[pos:]
    alias=re.compile(r'^\s*\.set\s+(\.[\w.$]+),(\.[\w.$]+)[ \t]*$',re.M)
    while (m:=alias.search(s2)):
        a,b=m.groups();s2=s2[:m.start()]+s2[m.end():]
        s2=re.sub(r'(?<![\w.$])'+re.escape(a)+r'(?![\w.$])',b,s2)
    leftover=re.findall(r'^\t\.set\t(\.[A-Za-z0-9_.$]+),(.+)$',s2,re.M)
    bad=[(a,b) for a,b in leftover if not re.fullmatch(r'-?\d+',b.strip())]
    assert not bad,f"unresolved .set expressions: {bad}"
    return s2
s=_resolve_set8(s)
s=re.sub(r'^\s*#?\s*/?(?:NO_)?APP\s*\n','',s,flags=re.M)  # D5: GAS (linux) / GAS-PE (mingw) inline-asm markers
s=re.sub(r'^\s*# \d+ "[^\n]*" \d+\s*\n','',s,flags=re.M)  # and their cpp line markers
s=s.replace('movabsq','movabs')
# movsbw and movzbw are encoded natively by hasm; preserve GCC semantics.
assert '__imp_' not in s
# Normalise BSS and escaped literal bytes without changing bytes/alignments.
s=re.sub(r'^\s*\.lcomm\s+(\S+),(\d+),(\d+)',lambda m: '\n.bss\n.balign '+m[3]+'\n'+m[1]+':\n.zero '+m[2]+'\n.text',s,flags=re.M)
import ast
s=re.sub(r'^\s*\.ascii\s+(".*")\s*$',lambda m: '\n.byte '+','.join(str(ord(c)) for c in ast.literal_eval(m[1])),s,flags=re.M)
for label in re.findall(r'^([A-Za-z_.$][A-Za-z0-9_.$]*):',s,re.M):
 if not label.startswith(('hrdbf_','hrdbfw_','hrv_','hrntx_','hrcdx_','.Lhrdbfw_')):
  s=re.sub(r'(?<![A-Za-z0-9_.$])'+re.escape(label)+r'(?![A-Za-z0-9_.$])','hrdbfw_local_'+label,s)
bad_asm = [line.strip() for line in s.splitlines() if re.search(r'__chkstk|__stack_chk|GOT|PLT|\.seh|\.cfi|\.eh_frame', line)]
assert not bad_asm, 'Unsupported Windows ASM: ' + repr(bad_asm[:12])
# GCC may lower aggregate initialization to a CRT memset even with
# -ffreestanding -fno-builtin (e.g. the enlarged V0014 CDX snapshot).
# Provide a private Win64 ABI implementation in the autonomous blob:
# RCX=destination, EDX=fill byte (low 8 bits), R8=size_t, RAX=destination.
# RDI is nonvolatile on Win64; preserve it. The ABI requires DF clear.
# No kernel32 import or application-level workaround is needed.
def _resolve_crt_memset(asm):
    symbol = r'(?<![A-Za-z0-9_.$])memset(?![A-Za-z0-9_.$])'
    if not re.search(symbol, asm):
        return asm
    asm = re.sub(symbol, 'hrdbfw_crt_memset', asm)
    return asm + """
.text
hrdbfw_crt_memset:
    push %rdi
    mov %rcx, %r9
    mov %rcx, %rdi
    mov %r8, %rcx
    mov %edx, %eax
    rep stosb
    mov %r9, %rax
    pop %rdi
    ret
"""
s=_resolve_crt_memset(s)
# Reject other CRT dependencies at generation rather than linking a PRG.
assert not re.search(r'(?<![A-Za-z0-9_.$])(?:memset|memcpy|memmove|memcmp)(?![A-Za-z0-9_.$])',s), "unresolved CRT memory helper in Windows DBF runtime"

# Export compiler-facing internal ABI wrappers. The C bodies use Win64.
arity={'codepage':1,'sort_to':5,'total_to':5,'export_text_scope':3,'import_text_scope':3,'copy_snapshot':3,'export_sdf':3,'export_csv':3,'import_sdf':3,'import_csv':3,'append_from':3,'filter_block':1,'filter_block_text':3,'dbstruct':2,'rddlist':3,'relation_add':4,'eval':6,'filter':2,'relation':4,'refresh':0,'rlock':0,'rlock_at':1,'runlock_at':1,'rlock_list':1,'flock':0,'unlock':0,'unlock_all':0,'close':0,'open':5,'try_open':5,'try_append':0,'neterr':1,'top':0,'bottom':0,'skip':1,'ordskipunique':1,'orddestroy':4,'orddestroy_last':4,'ordcondset':4,'ordkeychange':3,'orddescend_set':1,'ordkeycount_raw':3,'order_add':2,'createindex':4,'ordcreate':6,'ordcreate_replace':6,'indextag':4,'indextag_ex':5,'indextag_opts':6,'indexon':5,'indexon_opts':6,'order_clear':0,'found':0,'seek':4,'seek_dyn':4,'recno':0,'lastrec':0,'fcount':0,'goto':1,'ordselect':1,'ordkeycount':0,'ordkeyno':0,'ordkeygoto':1,'ordnumber':2,'bof':0,'eof':0,'deleted':0,'fieldput':3,'append':0,'delete':0,'recall':0,'commit':0,'commit_all':0,'pack':0,'zap':0,'reindex':0,'render':3,'integer':2,'equal':4,'compare':4,'empty':2,'unsupported':0,'driver_mode':2,'rdddefault':3,'alias_stage':2,'close_all':0,'fieldpos':2,'select':1,'alias_area':2,'select_alias':2,'alias_enter':2,'selected':0,'used':0}
native_c_asm=s
s+='\n.text\n'
for name,n in arity.items():
 s+='\nhrdbf_app_'+name+':\n    push %rbp\n    mov %rsp, %rbp\n    sub $'+str(48 if n>=5 else 32)+', %rsp\n'
 # Copy from the last source first, so rcx/rdx inputs survive reassignment.
 # The fifth argument arrives in r8 and moves to the Win64 stack slot before
 # r8 is reassigned; 32-byte shadow space plus one 8-byte outgoing slot.
 if n>=6:s+='    mov %r9, 40(%rsp)\n'
 if n>=5:s+='    mov %r8, 32(%rsp)\n'
 if n>=4:s+='    mov %rcx, %r9\n'
 if n>=3:s+='    mov %rdx, %r8\n'
 if n>=2:s+='    mov %rsi, %rdx\n'
 if n>=1:s+='    mov %rdi, %rcx\n'
 s+='    call hrdbfw_app_'+name+'\n    leave\n    ret\n'
s+='''
hrdbf_app_metadata:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    mov %esi, %r8d
    mov %rdi, %rdx
    lea 32(%rsp), %rcx
    call hrdbfw_app_metadata
    mov 32(%rsp), %rax
    mov 40(%rsp), %rdx
    leave
    ret
hrdbf_app_alias:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    mov %rdi, %rdx
    lea 32(%rsp), %rcx
    lea hrdbfw_copy_callback(%rip), %r8
    call hrdbfw_app_alias
    mov 32(%rsp), %rax
    mov 40(%rsp), %rdx
    leave
    ret
hrdbf_app_get:
    push %rbp
    mov %rsp, %rbp
    sub $64, %rsp
    mov %rsi, 48(%rsp)
    mov %rdi, %rdx
    lea 32(%rsp), %rcx
    lea hrdbfw_copy_callback(%rip), %r8
    call hrdbfw_app_get
    mov 32(%rsp), %rax
    mov 40(%rsp), %rdx
    leave
    ret
hrdbf_app_get_name:
    push %rbp
    mov %rsp, %rbp
    sub $64, %rsp
    mov %rdx, 48(%rsp)
    mov %rsi, %r8
    mov %rdi, %rdx
    lea 32(%rsp), %rcx
    lea hrdbfw_copy_callback(%rip), %r9
    call hrdbfw_app_get_name
    mov 32(%rsp), %rax
    mov 40(%rsp), %rdx
    leave
    ret
hrdbf_app_dbinfo:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    mov %rdi, %rdx
    lea 32(%rsp), %rcx
    lea hrdbfw_copy_callback(%rip), %r8
    call hrdbfw_app_dbinfo
    mov 32(%rsp), %rax
    mov 40(%rsp), %rdx
    leave
    ret
hrdbf_app_relmeta:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    mov %rsi, %r8
    mov %rdi, %rdx
    lea 32(%rsp), %rcx
    lea hrdbfw_copy_callback(%rip), %r9
    call hrdbfw_app_relmeta
    mov 32(%rsp), %rax
    mov 40(%rsp), %rdx
    leave
    ret
hrdbf_app_rddinfo:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    mov %rsi, %r8
    mov %rdi, %rdx
    lea 32(%rsp), %rcx
    lea hrdbfw_copy_callback(%rip), %r9
    call hrdbfw_app_rddinfo
    mov 32(%rsp), %rax
    mov 40(%rsp), %rdx
    leave
    ret
hrdbf_app_fieldinfo:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    mov %rsi, %r8
    mov %rdi, %rdx
    lea 32(%rsp), %rcx
    lea hrdbfw_copy_callback(%rip), %r9
    call hrdbfw_app_fieldinfo
    mov 32(%rsp), %rax
    mov 40(%rsp), %rdx
    leave
    ret
hrdbf_app_recordinfo:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    mov %rsi, %r8
    mov %rdi, %rdx
    lea 32(%rsp), %rcx
    lea hrdbfw_copy_callback(%rip), %r9
    call hrdbfw_app_recordinfo
    mov 32(%rsp), %rax
    mov 40(%rsp), %rdx
    leave
    ret
hrdbf_app_ordname:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    mov %rdi, %rdx
    lea 32(%rsp), %rcx
    lea hrdbfw_copy_callback(%rip), %r8
    call hrdbfw_app_ordname
    mov 32(%rsp), %rax
    mov 40(%rsp), %rdx
    leave
    ret
hrdbf_app_ordmeta:
    push %rbp
    mov %rsp, %rbp
    sub $64, %rsp
    lea hrdbfw_copy_callback(%rip), %rax
    mov %rax, 32(%rsp)
    mov %rdx, %r9
    mov %rsi, %r8
    mov %rdi, %rdx
    lea 48(%rsp), %rcx
    call hrdbfw_app_ordmeta
    mov 48(%rsp), %rax
    mov 56(%rsp), %rdx
    leave
    ret
hrdbf_app_ordscope:
    push %rbp
    mov %rsp, %rbp
    sub $64, %rsp
    mov %rcx, 32(%rsp)
    lea hrdbfw_copy_callback(%rip), %rax
    mov %rax, 40(%rsp)
    mov %rdx, %r9
    mov %rsi, %r8
    mov %rdi, %rdx
    lea 48(%rsp), %rcx
    call hrdbfw_app_ordscope
    mov 48(%rsp), %rax
    mov 56(%rsp), %rdx
    leave
    ret
hrdbf_app_ordsetfocus:
    push %rbp
    mov %rsp, %rbp
    sub $64, %rsp
    mov %rdx, 48(%rsp)
    mov %rsi, %r8
    mov %rdi, %rdx
    lea 32(%rsp), %rcx
    lea hrdbfw_copy_callback(%rip), %r9
    call hrdbfw_app_ordsetfocus
    mov 32(%rsp), %rax
    mov 40(%rsp), %rdx
    leave
    ret
hrdbf_app_arith:
    push %rbp
    mov %rsp, %rbp
    sub $64, %rsp
    mov %rcx, 32(%rsp)
    mov %r8, 40(%rsp)
    mov %rdx, %r9
    mov %rsi, %r8
    mov %rdi, %rdx
    lea 48(%rsp), %rcx
    call hrdbfw_app_arith
    mov 48(%rsp), %rax
    mov 56(%rsp), %rdx
    leave
    ret
hrdbfw_copy_callback:
    push %rbp
    mov %rsp, %rbp
    push %rdi
    push %rsi
    sub $192, %rsp
    movdqu %xmm6, 32(%rsp)
    movdqu %xmm7, 48(%rsp)
    movdqu %xmm8, 64(%rsp)
    movdqu %xmm9, 80(%rsp)
    movdqu %xmm10, 96(%rsp)
    movdqu %xmm11, 112(%rsp)
    movdqu %xmm12, 128(%rsp)
    movdqu %xmm13, 144(%rsp)
    movdqu %xmm14, 160(%rsp)
    movdqu %xmm15, 176(%rsp)
    mov %rcx, %rdi
    mov %rdx, %rsi
    call hbc_strcpy
    movdqu 32(%rsp), %xmm6
    movdqu 48(%rsp), %xmm7
    movdqu 64(%rsp), %xmm8
    movdqu 80(%rsp), %xmm9
    movdqu 96(%rsp), %xmm10
    movdqu 112(%rsp), %xmm11
    movdqu 128(%rsp), %xmm12
    movdqu 144(%rsp), %xmm13
    movdqu 160(%rsp), %xmm14
    movdqu 176(%rsp), %xmm15
    add $192, %rsp
    pop %rsi
    pop %rdi
    pop %rbp
    ret
'''
# Every compiler-facing SysV label must be distinct from the Win64 C
# body. A missing unity macro formerly emitted a duplicate public label
# and an unresolved bridge target even though generation succeeded.
for name in [*arity,'rddinfo','fieldinfo','recordinfo']:
 body=re.findall(r'^hrdbfw_app_'+re.escape(name)+r':\s*$',native_c_asm,re.M)
 public=re.findall(r'^hrdbf_app_'+re.escape(name)+r':\s*$',native_c_asm,re.M)
 if len(body)!=1 or public:
  raise RuntimeError(f"Windows DBF ABI mapping {name}: expected exactly one hrdbfw_app_{name} body and no hrdbf_app_{name} before thunk generation; check runtime/hrdbf_embedded_windows.c")
# The only callback passed by the compiler is hbc_strcpy. Its supplied pointer
# is deliberately replaced with the Win64 bridge above; no generic callback API.
s += '\n# HRDBF_B16B1_ORDER_METADATA\n# HRDBF_B16B2_KEY_POSITION\n# HRDBF_B16B3_BOTH_SCOPES\n# HRDBF_B16C_RELATION_META\n# HRDBF_B16C_DEFAULT_DRIVER\n# HRDBF_B16B4_ORDCREATE\n# HRDBF_B16D_EXPORT\n# HRDBF_B16B6_SKIPUNIQUE\n# HRDBF_B16B5_DESTROY\n# HRDBF_B16B6_OPTIONS\n# HRDBF_V0052_CUSTOM\n# HRDBF_V0052B_ORDERS\n# HRDBF_V0053_IMPORT\n# HRDBF_V0053_IMPORT_FIX01\n# HRDBF_V0054A_RDDINFO\n# HRDBF_V0054B_METADATA\n# HRDBF_V0054C_NETERR\n# HRDBF_V0055A_CSV\n# HRDBF_V0055B_CSV_IMPORT\n# HRDBF_V0056A_SDF\n# HRDBF_V0056B_SDF_IMPORT\n# HRDBF_V0057_TRANSFER\n# HRDBF_V0059_SORT_TOTAL\n# HRDBF_V0062B2B_CODEPAGE\n'
(root/'generated/hrdbf_windows.s').write_bytes(s.replace('\r\n','\n').replace('\r','\n').encode('utf-8'))
deps=subprocess.check_output([cc,*flags,'-MM','runtime/hrdbf_embedded_windows.c'],cwd=root,text=True)
paths=sorted(set(deps.replace('\\\n',' ').split(':',1)[1].split()))
ledger=dict(compiler=subprocess.check_output([cc,'--version'],text=True).splitlines()[0],flags=flags,source_dependencies_sha256={x:hashlib.sha256((root/x).read_bytes()).hexdigest() for x in paths},asm_sha256=hashlib.sha256(s.encode()).hexdigest(),notes='Win64 C bodies; explicit internal ABI and copy callback bridges; DLL import pointer references normalised to named thunks')
(root/'generated/windows-recipe.json').write_text(json.dumps(ledger,indent=2)+'\n')
print('generated',len(s),'bytes')
