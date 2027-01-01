"""V0055B scalar CSV import Win64 bridge verification."""
import argparse,pathlib,re,subprocess,tempfile
ROOT=pathlib.Path(__file__).resolve().parents[2]
def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--asm',action='store_true');p.add_argument('--mock',action='store_true');a=p.parse_args()
    source=(ROOT/'tests/generate_windows_asm.py').read_text()
    unity=(ROOT/'runtime/hrdbf_embedded_windows.c').read_text()
    name='hrdbf_app_import_csv';body='hrdbfw_app_import_csv'
    assert unity.count('#define '+name+' '+body)==1
    if a.asm:
        s=(ROOT/'generated/hrdbf_windows.s').read_text()
        assert '# HRDBF_V0055B_CSV_IMPORT' in s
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
extern uint64_t hrdbf_app_import_csv(const char*,size_t,unsigned);
uint64_t __attribute__((ms_abi)) hrdbfw_app_import_csv(const char*p,size_t n,unsigned strict){
 assert(n==9&&!memcmp(p,"first.csv",9)&&strict<=1);return strict?0:1;
}
int main(void){
 assert(hrdbf_app_import_csv("first.csv",9,0)==1);
 assert(hrdbf_app_import_csv("first.csv",9,1)==0);
 return 0;
}
"""
        with tempfile.TemporaryDirectory(prefix='hr55b-winabi-') as t:
            d=pathlib.Path(t);(d/'shim.s').write_text(asm);(d/'test.c').write_text(c)
            subprocess.run(['gcc','-Wall','-Wextra','-Werror','-no-pie',str(d/'test.c'),str(d/'shim.s'),'-o',str(d/'test')],check=True)
            subprocess.run([str(d/'test')],check=True)
    print('PASS V0055B Win64 ABI mappings'+(' and GCC ms_abi mock (not PE64)' if a.mock else ' and generated labels'))
if __name__=='__main__':main()
