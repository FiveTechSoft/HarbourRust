"""Audit the two new tagged-cell Win64 metadata bridges; Linux mock or generated ASM."""
import argparse,pathlib,re,subprocess,tempfile
ROOT=pathlib.Path(__file__).resolve().parents[2]
def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--asm',action='store_true');p.add_argument('--mock',action='store_true');a=p.parse_args()
    source=(ROOT/'tests/generate_windows_asm.py').read_text()
    unity=(ROOT/'runtime/hrdbf_embedded_windows.c').read_text()
    names=('fieldinfo','recordinfo')
    for n in names:assert unity.count('#define hrdbf_app_'+n+' hrdbfw_app_'+n)==1
    if a.asm:
        s=(ROOT/'generated/hrdbf_windows.s').read_text()
        assert '# HRDBF_V0054B_METADATA' in s
        for n in names:
            name='hrdbf_app_'+n;body='hrdbfw_app_'+n
            for label in (name,body):assert len(re.findall('^'+label+':$',s,re.M))==1,label
            assert re.search(r'^'+name+r':\n(?:[ \t].*\n)*?\s+call '+body+r'\s*$',s,re.M)
    if a.mock:
        def thunk(n):
            start=source.index(n+':\n');end=source.index('\n    ret',start)+len('\n    ret')
            return '.globl '+n+'\n'+source[start:end]+'\n'
        asm='.text\n'+''.join(thunk('hrdbf_app_'+n) for n in names)+thunk('hrdbfw_copy_callback')+'\n.section .note.GNU-stack,"",@progbits\n'
        c=r"""
#include <stdint.h>
#include <stddef.h>
#include <string.h>
#include <assert.h>
typedef struct {uint64_t tag,payload;} cell;
typedef void *(__attribute__((ms_abi))*wincopy)(const void*,size_t);
extern cell hrdbf_app_fieldinfo(int64_t,int64_t,void*);
extern cell hrdbf_app_recordinfo(int64_t,int64_t,void*);
static char buf[16];
void *hbc_strcpy(const void*p,size_t n){assert(n==3);memcpy(buf,p,n);return buf;}
cell __attribute__((ms_abi)) hrdbfw_app_fieldinfo(int64_t op,int64_t ord,wincopy copy){
 assert(op==1&&ord==2);return (cell){4,(uint64_t)(uintptr_t)copy("NUM",3)};
}
cell __attribute__((ms_abi)) hrdbfw_app_recordinfo(int64_t op,int64_t ord,wincopy copy){
 assert(ord==3);if(op==7)return (cell){4,(uint64_t)(uintptr_t)copy("*AB",3)};
 assert(op==1);return (cell){3,1};
}
int main(void){
 cell c=hrdbf_app_fieldinfo(1,2,0);assert(c.tag==4&&c.payload==(uintptr_t)buf&&!strcmp(buf,"NUM"));
 c=hrdbf_app_recordinfo(7,3,0);assert(c.tag==4&&c.payload==(uintptr_t)buf&&!strcmp(buf,"*AB"));
 c=hrdbf_app_recordinfo(1,3,0);assert(c.tag==3&&c.payload==1);return 0;
}
"""
        with tempfile.TemporaryDirectory(prefix='hr54b-winabi-') as t:
            d=pathlib.Path(t);(d/'shim.s').write_text(asm);(d/'test.c').write_text(c)
            subprocess.run(['gcc','-Wall','-Wextra','-Werror','-no-pie',str(d/'test.c'),str(d/'shim.s'),'-o',str(d/'test')],check=True)
            subprocess.run([str(d/'test')],check=True)
    print('PASS V0054B Win64 ABI mappings'+(' and GCC ms_abi mock (not PE64)' if a.mock else ' and generated labels'))
if __name__=='__main__':main()
