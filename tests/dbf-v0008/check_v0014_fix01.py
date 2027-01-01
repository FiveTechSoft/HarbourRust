"""Regression of the actual generator transform and Win64 memset ABI.

Runs without MinGW on Linux; Windows additionally checks the real regenerated
blob for CRT symbol leaks. Execution of the full native PE remains in
check_v0014_prg.py.
"""
import ast
import os
from pathlib import Path
import re
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parents[2]
GEN=ROOT/'tests/generate_windows_asm.py'

def main():
    tree=ast.parse(GEN.read_text(encoding='utf-8'))
    node=next(n for n in tree.body if isinstance(n,ast.FunctionDef) and n.name=='_resolve_crt_memset')
    env={'re':re}
    exec(compile(ast.Module(body=[node],type_ignores=[]),str(GEN),'exec'),env)
    resolve=env[node.name]
    raw='\tcall memset\n\tjmp memset\n\tcall hrdbfw_crt_memset\n\tcall memset_other\n'
    fixed=resolve(raw)
    assert fixed.count('hrdbfw_crt_memset:')==1
    assert 'call hrdbfw_crt_memset' in fixed and 'jmp hrdbfw_crt_memset' in fixed
    assert 'call memset_other' in fixed
    assert not re.search(r'\b(?:call|jmp)\s+memset\b',fixed)
    assert resolve(fixed)==fixed
    assert resolve('nop\n')=='nop\n'
    print('PASS CRT memset normalization, call/tail jump, idempotence, no unrelated changes')
    if os.name=='nt':
        s=(ROOT/'generated/hrdbf_windows.s').read_text(encoding='utf-8')
        assert not re.search(r'(?<![A-Za-z0-9_.$])(?:memset|memcpy|memmove|memcmp)(?![A-Za-z0-9_.$])',s)
        if 'hrdbfw_crt_memset' in s:
            assert s.count('hrdbfw_crt_memset:')==1
        print('PASS real generated Windows DBF blob has no naked CRT memory helper')
        return
    # GNU as + GCC call into exactly the emitted code with the MS x64 ABI,
    # even on Linux. Test zero bytes, truncation of int, guards and return.
    with tempfile.TemporaryDirectory(prefix='hr14fix-') as tmp:
        d=Path(tmp)
        asm=resolve('call memset\n').split('.text\n',1)[1]
        (d/'shim.s').write_text('.text\n.globl hrdbfw_crt_memset\n'+asm+'\n.section .note.GNU-stack,"",@progbits\n')
        (d/'test.c').write_text(r"""
#include <stddef.h>
#include <assert.h>
extern void *__attribute__((ms_abi)) hrdbfw_crt_memset(void *, int, size_t);
int main(void) {
    unsigned char a[1026];
    for (size_t i=0;i<sizeof(a);i++) a[i]=0x5a;
    assert(hrdbfw_crt_memset(a+1,0x1ab,0)==a+1);
    for (size_t i=0;i<sizeof(a);i++) assert(a[i]==0x5a);
    assert(hrdbfw_crt_memset(a+1,0x1ab,1024)==a+1);
    assert(a[0]==0x5a && a[1025]==0x5a);
    for (size_t i=1;i<1025;i++) assert(a[i]==0xab);
    assert(hrdbfw_crt_memset(a+15,0,1)==a+15);
    assert(a[14]==0xab && a[15]==0 && a[16]==0xab);
    return 0;
}
""")
        subprocess.run(['gcc','-O2','-Wall','-Wextra','-Werror',str(d/'test.c'),str(d/'shim.s'),'-o',str(d/'test')],check=True)
        subprocess.run([str(d/'test')],check=True)
        print('PASS generated Win64 memset code: actual MS ABI, return pointer, byte truncation, bounds, zero size')

if __name__=='__main__':
    main()
