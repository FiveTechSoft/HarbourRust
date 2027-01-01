"""Regression for both B16C Win64 callback conventions and relation struct return.
Runs literal generated wrappers under GCC ms_abi on Linux; not a PE64 test.
"""
from pathlib import Path
import subprocess,tempfile
ROOT=Path(__file__).resolve().parents[2]
src=(ROOT/'tests/generate_windows_asm.py').read_text()
def thunk(name,source):
    start=source.index(name+':\n')
    end=source.index('\n    ret',start)+len('\n    ret')
    return '.globl '+name+'\n'+source[start:end]+'\n'
ns={'s':''}
start=src.index("arity={");end=src.index("s+='''",start)
exec(src[start:end],ns)
asm='.text\n'+''.join(thunk(n,ns['s']) for n in ('hrdbf_app_driver_mode','hrdbf_app_rdddefault'))+''.join(thunk(n,src) for n in ('hrdbf_app_relmeta','hrdbfw_copy_callback'))+'\n.section .note.GNU-stack,"",@progbits\n'
c=r"""
#include <stdint.h>
#include <stddef.h>
#include <stdlib.h>
#include <string.h>
#include <assert.h>
typedef struct {uint64_t tag,payload;} cell;
typedef void *(__attribute__((sysv_abi))*sysvcopy)(const void*,size_t);
typedef void *(__attribute__((ms_abi))*wincopy)(const void*,size_t);
extern uint64_t hrdbf_app_driver_mode(const unsigned char*,size_t);
extern void* hrdbf_app_rdddefault(const unsigned char*,size_t,sysvcopy);
extern cell hrdbf_app_relmeta(int64_t,int64_t,sysvcopy);
void *hbc_strcpy(const void *p,size_t n){
 uint64_t *m=malloc(sizeof *m+n+1);assert(m);*m=n;
 memcpy(m+1,p,n);((char*)(m+1))[n]=0;return m+1;
}
uint64_t __attribute__((ms_abi)) hrdbfw_app_driver_mode(const unsigned char*p,size_t n){
 assert(n==6&&!memcmp(p,"dbfcdx",6));return 1;
}
void* __attribute__((ms_abi)) hrdbfw_app_rdddefault(const unsigned char*p,size_t n,sysvcopy cp){
 assert(n==6&&!memcmp(p,"dbfntx",6));return cp("DBFCDX",6);
}
cell __attribute__((ms_abi)) hrdbfw_app_relmeta(int64_t op,int64_t n,wincopy cp){
 assert(n==7);if(op==1)return (cell){9,4};assert(op==0);
 return (cell){4,(uint64_t)(uintptr_t)cp("KEY",3)};
}
static void *must_not_call(const void*p,size_t n){(void)p;(void)n;abort();}
static void check(cell c,const char*s){
 assert(c.tag==4&&c.payload&&((uint64_t*)(uintptr_t)c.payload)[-1]==strlen(s));
 assert(!memcmp((const void*)(uintptr_t)c.payload,s,strlen(s)));
 free(((uint64_t*)(uintptr_t)c.payload)-1);
}
int main(void){
 assert(hrdbf_app_driver_mode((const unsigned char*)"dbfcdx",6)==1);
 check((cell){4,(uint64_t)(uintptr_t)hrdbf_app_rdddefault((const unsigned char*)"dbfntx",6,hbc_strcpy)},"DBFCDX");
 check(hrdbf_app_relmeta(0,7,must_not_call),"KEY");
 cell n=hrdbf_app_relmeta(1,7,must_not_call);assert(n.tag==9&&n.payload==4);
 return 0;
}
"""
with tempfile.TemporaryDirectory(prefix='hr-b16c-win-thunk-') as t:
    d=Path(t);(d/'shim.s').write_text(asm);(d/'mock.c').write_text(c)
    subprocess.run(['gcc','-O2','-Wall','-Wextra','-Werror','-no-pie',str(d/'mock.c'),str(d/'shim.s'),'-o',str(d/'test')],check=True)
    subprocess.run([str(d/'test')],check=True)
print('PASS B16C Win64 driver/default and relation callback thunks (GCC ms_abi, not PE64)')
