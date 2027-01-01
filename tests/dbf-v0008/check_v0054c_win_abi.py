"""Verify V0054C scalar Win64 bridges and five-argument open forwarding."""
import argparse,pathlib,re,subprocess,tempfile
ROOT=pathlib.Path(__file__).resolve().parents[2]
def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--asm',action='store_true');p.add_argument('--mock',action='store_true');a=p.parse_args()
    source=(ROOT/'tests/generate_windows_asm.py').read_text()
    unity=(ROOT/'runtime/hrdbf_embedded_windows.c').read_text()
    names=('try_open','try_append','neterr')
    for n in names:assert unity.count('#define hrdbf_app_'+n+' hrdbfw_app_'+n)==1
    if a.asm:
        s=(ROOT/'generated/hrdbf_windows.s').read_text()
        assert '# HRDBF_V0054C_NETERR' in s
        for n in names:
            name='hrdbf_app_'+n;body='hrdbfw_app_'+n
            for label in (name,body):assert len(re.findall('^'+label+':$',s,re.M))==1,label
            assert re.search(r'^'+name+r':\n(?:[ \t].*\n)*?\s+call '+body+r'\s*$',s,re.M)
    if a.mock:
        ns={'s':''}
        exec(source[source.index("arity={"):source.index("s+='''")],ns)
        def thunk(n):
            start=ns['s'].index(n+':\n');end=ns['s'].index('\n    ret',start)+len('\n    ret')
            return '.globl '+n+'\n'+ns['s'][start:end]+'\n'
        asm='.text\n'+''.join(thunk('hrdbf_app_'+n) for n in names)+'\n.section .note.GNU-stack,"",@progbits\n'
        c=r"""
#include <stdint.h>
#include <stddef.h>
#include <string.h>
#include <assert.h>
extern uint64_t hrdbf_app_try_open(const char*,size_t,uint64_t,uint64_t,uint64_t);
extern uint64_t hrdbf_app_try_append(void);
extern uint64_t hrdbf_app_neterr(int64_t);
static uint64_t flag;
uint64_t __attribute__((ms_abi)) hrdbfw_app_try_open(const char*p,size_t n,uint64_t fresh,uint64_t driver,uint64_t mode){
 assert(n==9&&!memcmp(p,"first.dbf",9)&&fresh==1&&driver==2&&mode==3);
 return 0;
}
uint64_t __attribute__((ms_abi)) hrdbfw_app_try_append(void){return 1;}
uint64_t __attribute__((ms_abi)) hrdbfw_app_neterr(int64_t mode){uint64_t prev=flag;if(mode>=0)flag=mode!=0;return prev;}
int main(void){
 assert(hrdbf_app_try_open("first.dbf",9,1,2,3)==0);
 assert(hrdbf_app_try_append()==1);
 assert(hrdbf_app_neterr(1)==0&&hrdbf_app_neterr(-1)==1&&hrdbf_app_neterr(0)==1&&hrdbf_app_neterr(-1)==0);
 return 0;
}
"""
        with tempfile.TemporaryDirectory(prefix='hr54c-winabi-') as t:
            d=pathlib.Path(t);(d/'shim.s').write_text(asm);(d/'test.c').write_text(c)
            subprocess.run(['gcc','-Wall','-Wextra','-Werror','-no-pie',str(d/'test.c'),str(d/'shim.s'),'-o',str(d/'test')],check=True)
            subprocess.run([str(d/'test')],check=True)
    print('PASS V0054C Win64 ABI mappings'+(' and GCC ms_abi mock (not PE64)' if a.mock else ' and generated labels'))
if __name__=='__main__':main()
