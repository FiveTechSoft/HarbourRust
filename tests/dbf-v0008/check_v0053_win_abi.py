"""Static source mapping; optionally verify freshly generated Win64 ASM."""
import argparse,ast,pathlib,re,subprocess,tempfile
ROOT=pathlib.Path(__file__).resolve().parents[2]
def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--asm',action='store_true',help='verify generated Windows ASM after generator has run')
    parser.add_argument('--mock',action='store_true',help='execute the emitted thunk with GCC ms_abi on Linux')
    args=parser.parse_args()
    generator=(ROOT/'tests/generate_windows_asm.py').read_text()
    tree=ast.parse(generator)
    arity=next(ast.literal_eval(node.value) for node in tree.body if isinstance(node,ast.Assign)
               and any(isinstance(t,ast.Name) and t.id=='arity' for t in node.targets))
    unity=(ROOT/'runtime/hrdbf_embedded_windows.c').read_text()
    for name in arity:
        pattern=r'^#define[ \t]+hrdbf_app_'+re.escape(name)+r'[ \t]+hrdbfw_app_'+re.escape(name)+r'[ \t]*$'
        assert len(re.findall(pattern,unity,re.M))==1, 'missing or duplicate Win64 body mapping: '+name
    print(f'PASS {len(arity)} Win64 unity ABI mappings')
    if args.asm:
        asm=(ROOT/'generated/hrdbf_windows.s').read_text()
        assert '# HRDBF_V0053_IMPORT_FIX01' in asm,'Windows ASM is stale; regenerate first'
        for name in arity:
            for prefix in ('hrdbf_app_','hrdbfw_app_'):
                assert len(re.findall(r'^'+prefix+re.escape(name)+r':[ \t]*$',asm,re.M))==1,'missing or duplicate ASM label: '+prefix+name
            match=re.search(r'^hrdbf_app_'+re.escape(name)+r':\n(.*?)(?=^\S|\Z)',asm,re.M|re.S)
            assert match and re.search(r'^\s+call hrdbfw_app_'+re.escape(name)+r'\s*$',match[1],re.M),'invalid thunk call: '+name
        print(f'PASS {len(arity)} distinct generated Win64 bodies and thunks')
    if args.mock:
        # Same isolated wrapper-generation seam used by the existing B16C
        # tests. No Win32 API calls; check forwarding of all three arguments.
        ns={'s':''}
        exec(generator[generator.index("arity={"):generator.index("s+=\'\'\'")],ns)
        name='hrdbf_app_append_from'
        start=ns['s'].index(name+':\n')
        end=ns['s'].index('\n    ret',start)+len('\n    ret')
        asm='.text\n.globl '+name+'\n'+ns['s'][start:end]+'\n.section .note.GNU-stack,"",@progbits\n'
        c=r"""
#include <stdint.h>
#include <stddef.h>
#include <string.h>
#include <assert.h>
extern uint64_t hrdbf_app_append_from(const unsigned char*,size_t,unsigned);
uint64_t __attribute__((ms_abi)) hrdbfw_app_append_from(const unsigned char*p,size_t n,unsigned strict){
 assert(n==10 && !memcmp(p,"source.dbf",10));
 assert(strict<=1);return strict?19:7;
}
int main(void){
 assert(hrdbf_app_append_from((const unsigned char*)"source.dbf",10,0)==7);
 assert(hrdbf_app_append_from((const unsigned char*)"source.dbf",10,1)==19);
 return 0;
}
"""
        with tempfile.TemporaryDirectory(prefix='hr-v53-win-abi-') as tmp:
            d=pathlib.Path(tmp);(d/'shim.s').write_text(asm);(d/'mock.c').write_text(c)
            exe=d/'test'
            subprocess.run(['gcc','-O2','-Wall','-Wextra','-Werror','-no-pie',str(d/'mock.c'),str(d/'shim.s'),'-o',str(exe)],check=True)
            subprocess.run([str(exe)],check=True)
        print('PASS APPEND FROM SysV -> Win64 argument/return thunk (Linux GCC ms_abi, not PE64)')

if __name__=='__main__':main()
