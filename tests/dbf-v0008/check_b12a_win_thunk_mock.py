"""Execute generated Win64 struct-return thunks with GCC ms_abi on Linux.
Tests the literal wrapper assembly and register/stack/callback ABI, not PE64."""
from pathlib import Path
import subprocess,tempfile
ROOT=Path(__file__).resolve().parents[2]
src=(ROOT/'tests/generate_windows_asm.py').read_text()
def thunk(name):
    start=src.index(name+':\n')
    end=src.index('\n    ret',start)+len('\n    ret')
    return '.globl '+name+'\n'+src[start:end]+'\n'
# Execute the actual arity-wrapper generator fragment, not a hand-copied ABI.
ns={'s':''}
start=src.index("arity={");end=src.index("s+='''",start)
exec(src[start:end],ns)
wrapper_source=ns['s']
def wrapper(name):
    start=wrapper_source.index(name+':\n')
    end=wrapper_source.index('\n    ret',start)+len('\n    ret')
    return '.globl '+name+'\n'+wrapper_source[start:end]+'\n'
asm='.text\n'+''.join(wrapper(n) for n in ('hrdbf_app_dbstruct','hrdbf_app_rddlist','hrdbf_app_filter_block_text'))+''.join(thunk(n) for n in ('hrdbf_app_ordscope','hrdbf_app_ordname','hrdbf_app_ordmeta','hrdbf_app_dbinfo','hrdbfw_copy_callback'))+'\n.section .note.GNU-stack,"",@progbits\n'
c=r'''
#include <stdint.h>
#include <stddef.h>
#include <stdlib.h>
#include <string.h>
#include <assert.h>
typedef struct {uint64_t tag,payload;} cell;
typedef void *(*sysvcopy)(const void*,size_t);
typedef void *(__attribute__((ms_abi))*wincopy)(const void*,size_t);
typedef void*(*sysalloc)(size_t);
extern void* hrdbf_app_dbstruct(sysalloc,sysvcopy);
extern void* hrdbf_app_rddlist(int64_t,sysalloc,sysvcopy);
extern uint64_t hrdbf_app_filter_block_text(uint64_t,const char*,size_t);
extern cell hrdbf_app_dbinfo(int64_t,sysvcopy);
extern cell hrdbf_app_ordmeta(int64_t,uint64_t,uint64_t,sysvcopy);
extern cell hrdbf_app_ordname(int64_t,sysvcopy);
extern cell hrdbf_app_ordscope(int64_t,uint64_t,uint64_t,uint64_t,sysvcopy);
void *hbc_strcpy(const void *p,size_t n){
 uint64_t *m=malloc(sizeof *m+n+1);assert(m);*m=n;
 memcpy(m+1,p,n);((char*)(m+1))[n]=0;return m+1;
}
cell __attribute__((ms_abi)) hrdbfw_app_ordname(int64_t n,wincopy cp){
 assert(n==11);return (cell){4,(uint64_t)(uintptr_t)cp("NAMED",5)};
}
cell __attribute__((ms_abi)) hrdbfw_app_ordscope(int64_t n,uint64_t set,uint64_t tag,uint64_t data,wincopy cp){
 assert(n==-9&&set==0x123456&&tag==0x11223344&&data==UINT64_C(0xfedcba9876543210));
 return (cell){4,(uint64_t)(uintptr_t)cp("SCOPE",5)};
}
cell __attribute__((ms_abi)) hrdbfw_app_ordmeta(int64_t op,uint64_t tag,uint64_t data,wincopy cp){
 assert(op==-4&&tag==0x11223344&&data==UINT64_C(0xfedcba9876543210));
 return (cell){4,(uint64_t)(uintptr_t)cp("KEY",3)};
}
cell __attribute__((ms_abi)) hrdbfw_app_dbinfo(int64_t n,wincopy cp){
 assert(n==33);return (cell){4,(uint64_t)(uintptr_t)cp("ALIAS",5)};
}
static void* aalloc(size_t n){return malloc(n);}
void* __attribute__((ms_abi)) hrdbfw_app_dbstruct(sysalloc a,sysvcopy cp){
 void*p=a(8);void*q=cp("ROW",3);assert(p&&q);free(p);return q;
}
void* __attribute__((ms_abi)) hrdbfw_app_rddlist(int64_t type,sysalloc a,sysvcopy cp){
 assert(type==2);return hrdbfw_app_dbstruct(a,cp);
}
uint64_t __attribute__((ms_abi)) hrdbfw_app_filter_block_text(uint64_t addr,const char*p,size_t n){
 assert(addr==42&&n==6&&!memcmp(p,"ACTIVE",6));return 1;
}
static void *must_not_call(const void*p,size_t n){(void)p;(void)n;abort();}
static void check(cell c,const char*s){
 assert(c.tag==4&&c.payload&&((uint64_t*)(uintptr_t)c.payload)[-1]==strlen(s));
 assert(!memcmp((const void*)(uintptr_t)c.payload,s,strlen(s)));
 free(((uint64_t*)(uintptr_t)c.payload)-1);
}
int main(void){
 check(hrdbf_app_dbinfo(33,must_not_call),"ALIAS");
 check((cell){4,(uint64_t)(uintptr_t)hrdbf_app_dbstruct(aalloc,hbc_strcpy)},"ROW");
 check((cell){4,(uint64_t)(uintptr_t)hrdbf_app_rddlist(2,aalloc,hbc_strcpy)},"ROW");
 assert(hrdbf_app_filter_block_text(42,"ACTIVE",6)==1);
 check(hrdbf_app_ordmeta(-4,0x11223344,UINT64_C(0xfedcba9876543210),must_not_call),"KEY");
 check(hrdbf_app_ordname(11,must_not_call),"NAMED");
 check(hrdbf_app_ordscope(-9,0x123456,0x11223344,UINT64_C(0xfedcba9876543210),must_not_call),"SCOPE");
 return 0;
}
'''
with tempfile.TemporaryDirectory(prefix='hr-b12a-win-thunk-') as t:
    d=Path(t);(d/'shim.s').write_text(asm);(d/'mock.c').write_text(c)
    subprocess.run(['gcc','-O2','-Wall','-Wextra','-Werror','-no-pie',str(d/'mock.c'),str(d/'shim.s'),'-o',str(d/'test')],check=True)
    subprocess.run([str(d/'test')],check=True)
print('PASS B12A/B12B1/B12B2 Win64 order/DB metadata struct return and copy callback thunks using GCC ms_abi (not PE64)')
