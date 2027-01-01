"""V0059 scalar SORT/TOTAL Win64 bridge verification."""
import argparse,pathlib,re,subprocess,tempfile
ROOT=pathlib.Path(__file__).resolve().parents[2]
def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--asm',action='store_true');p.add_argument('--mock',action='store_true');a=p.parse_args()
    source=(ROOT/'tests/generate_windows_asm.py').read_text()
    unity=(ROOT/'runtime/hrdbf_embedded_windows.c').read_text()
    for short in ('sort_to','total_to'):
        name='hrdbf_app_'+short;body='hrdbfw_app_'+short
        assert unity.count('#define '+name+' '+body)==1
        if a.asm:
            s=(ROOT/'generated/hrdbf_windows.s').read_text()
            assert '# HRDBF_V0059_SORT_TOTAL' in s
            for label in (name,body):assert len(re.findall('^'+label+':$',s,re.M))==1,label
            assert re.search(r'^'+name+r':\n(?:[ \t].*\n)*?\s+call '+body+r'\s*$',s,re.M)
        if a.mock:
            ns={'s':''};exec(source[source.index("arity={"):source.index("s+='''")],ns)
            start=ns['s'].index(name+':\n');end=ns['s'].index('\n    ret',start)+len('\n    ret')
            asm='.text\n.globl '+name+'\n'+ns['s'][start:end]+'\n.section .note.GNU-stack,"",@progbits\n'
            c=r"""
#include <stdint.h>
#include <stddef.h>
#include <string.h>
#include <assert.h>
extern uint64_t BODY(const char*,size_t,const char*,size_t,unsigned);
uint64_t __attribute__((ms_abi)) WINBODY(const char*p,size_t n,const char*s,size_t k,unsigned strict){
 assert(n==9&&!memcmp(p,"first.dbf",9)&&k==7&&!memcmp(s,"KEY|NUM",7)&&strict<=1);return strict?0:1;
}
int main(void){
 assert(BODY("first.dbf",9,"KEY|NUM",7,0)==1);
 assert(BODY("first.dbf",9,"KEY|NUM",7,1)==0);
 return 0;
}
""".replace('WINBODY',body).replace('BODY',name)
            with tempfile.TemporaryDirectory(prefix='hr59-winabi-') as t:
                d=pathlib.Path(t);(d/'shim.s').write_text(asm);(d/'test.c').write_text(c)
                subprocess.run(['gcc','-Wall','-Wextra','-Werror','-no-pie',str(d/'test.c'),str(d/'shim.s'),'-o',str(d/'test')],check=True)
                subprocess.run([str(d/'test')],check=True)
    print('PASS V0059 Win64 ABI mappings'+(' and GCC ms_abi mock (not PE64)' if a.mock else ' and generated labels'))
if __name__=='__main__':main()
