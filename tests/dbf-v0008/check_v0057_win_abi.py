"""V0057 text transfer option pointer Win64 bridge verification."""
import argparse,pathlib,re,subprocess,tempfile
ROOT=pathlib.Path(__file__).resolve().parents[2]
def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--asm',action='store_true');p.add_argument('--mock',action='store_true');a=p.parse_args()
    source=(ROOT/'tests/generate_windows_asm.py').read_text()
    unity=(ROOT/'runtime/hrdbf_embedded_windows.c').read_text()
    names=('export_text_scope','import_text_scope')
    if a.mock:
        ns={'s':''};exec(source[source.index("arity={"):source.index("s+='''")],ns)
    for suffix in names:
        name='hrdbf_app_'+suffix;body='hrdbfw_app_'+suffix
        assert unity.count('#define '+name+' '+body)==1
        if a.asm:
            s=(ROOT/'generated/hrdbf_windows.s').read_text();assert '# HRDBF_V0057_TRANSFER' in s
            for label in (name,body):assert len(re.findall('^'+label+':$',s,re.M))==1,label
            assert re.search(r'^'+name+r':\n(?:[ \t].*\n)*?\s+call '+body+r'\s*$',s,re.M)
        if a.mock:
            start=ns['s'].index(name+':\n');end=ns['s'].index('\n    ret',start)+len('\n    ret')
            asm='.text\n.globl '+name+'\n'+ns['s'][start:end]+'\n.section .note.GNU-stack,"",@progbits\n'
            c=r"""
#include <stdint.h>
#include <stddef.h>
#include <string.h>
#include <assert.h>
typedef struct {const unsigned char *fields;size_t fieldlen;uint64_t pred,wh,scope;int64_t limit;uint64_t sdf;} opts;
extern uint64_t NATIVE(const char*,size_t,const opts*);
uint64_t __attribute__((ms_abi)) BODY(const char*p,size_t n,const opts*o){
 assert(n==9&&!memcmp(p,"first.sdf",9));
 assert(o->fieldlen==3&&!memcmp(o->fields,"A,B",3)&&o->pred==12&&o->wh==34);
 assert(o->scope==1&&o->limit==42&&o->sdf==1);return 123;
}
int main(void){
 opts o={(const unsigned char*)"A,B",3,12,34,1,42,1};
 assert(NATIVE("first.sdf",9,&o)==123);return 0;
}
""".replace('NATIVE',name).replace('BODY',body)
            with tempfile.TemporaryDirectory(prefix='hr57-winabi-') as t:
                d=pathlib.Path(t);(d/'shim.s').write_text(asm);(d/'test.c').write_text(c)
                subprocess.run(['gcc','-Wall','-Wextra','-Werror','-no-pie',str(d/'test.c'),str(d/'shim.s'),'-o',str(d/'test')],check=True)
                subprocess.run([str(d/'test')],check=True)
    print('PASS V0057 Win64 ABI mappings'+(' and GCC ms_abi mock (not PE64)' if a.mock else ' and generated labels'))
if __name__=='__main__':main()
