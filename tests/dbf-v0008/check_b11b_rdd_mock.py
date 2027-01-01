"""Test only bridge signatures, ownership and array conversion; not Harbour VM."""
from pathlib import Path
import subprocess, tempfile
ROOT=Path(__file__).resolve().parents[2]
src=(ROOT/'runtime/hrharbour_rdd.c').read_text()
bridge=src[src.index('HR_SYSV uint64_t hrdbf_app_rlock_at'):src.index('HR_SYSV uint64_t hrdbf_app_flock')]
mock=r'''
#include <stdint.h>
#include <stddef.h>
#include <stdlib.h>
#include <assert.h>
#include <stdarg.h>
#include <string.h>
#define HR_SYSV __attribute__((sysv_abi))
typedef size_t HB_SIZE;
typedef struct item {int kind;int64_t value;} *PHB_ITEM;
static int live, unlocked;
static PHB_ITEM item(int kind,int64_t value){PHB_ITEM p=malloc(sizeof *p);assert(p);p->kind=kind;p->value=value;live++;return p;}
static PHB_ITEM hb_itemPutNInt(PHB_ITEM p,int64_t n){assert(!p);return item(1,n);}
static void hb_itemRelease(PHB_ITEM p){assert(p);free(p);live--;}
static int hb_itemGetL(PHB_ITEM p){assert(p->kind==2);return p->value!=0;}
#define HB_IS_ARRAY(p) ((p)->kind==3)
static HB_SIZE hb_arrayLen(PHB_ITEM p){assert(HB_IS_ARRAY(p));return 2;}
static int64_t hb_arrayGetNInt(PHB_ITEM p,HB_SIZE i){assert(HB_IS_ARRAY(p)&&i>=1&&i<=2);return i==1?2:300;}
static void hr_fail(const char*s){(void)s;abort();}
static PHB_ITEM hr_doC(const char*name,int n,...){
 va_list a;PHB_ITEM arg;
 if(!strcmp(name,"DBRLOCKLIST")){assert(!n);return item(3,0);}
 assert(n==1);va_start(a,n);arg=va_arg(a,PHB_ITEM);va_end(a);
 assert(arg->kind==1&&arg->value==42);
 if(!strcmp(name,"DBRLOCK"))return item(2,1);
 assert(!strcmp(name,"DBRUNLOCK"));unlocked=1;return item(0,0);
}
static void* HR_SYSV allocate(size_t n){assert(n==40);return malloc(n);}
'''
main=r'''
int main(void){
 uint64_t*p;
 assert(hrdbf_app_rlock_at(42)&&!live);
 hrdbf_app_runlock_at(42);assert(unlocked&&!live);
 p=hrdbf_app_rlock_list(allocate);assert(!live&&p[-1]==2&&p[0]==9&&p[1]==2&&p[2]==9&&p[3]==300);
 free(p-1);return 0;
}
'''
with tempfile.TemporaryDirectory() as t:
    d=Path(t);(d/'mock.c').write_text(mock+bridge+main)
    subprocess.run(['gcc','-std=c99','-Wall','-Wextra','-Werror',str(d/'mock.c'),'-o',str(d/'mock')],check=True)
    subprocess.run([str(d/'mock')],check=True)
print('PASS B11B mocked VM bridge argument, numeric array and item releases')
