"""Test dual-bound OrdScope bridge forwarding, arity and item ownership.
Mock only; a real Harbour VM/RDD is not linked or certified here.
"""
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parents[2]
src=(ROOT/'runtime/hrharbour_rdd.c').read_text()
bridge=src[src.index('HR_SYSV hrv_cell hrdbf_app_ordscope'):src.index('HR_SYSV void hrdbf_app_delete')]
mock=r'''
#include <assert.h>
#include <stdint.h>
#include <stddef.h>
#include <stdlib.h>
#include <string.h>
#define HR_SYSV __attribute__((sysv_abi))
typedef struct{uint64_t tag,payload;} hrv_cell;
typedef void*(__attribute__((sysv_abi))*hr_copy_fn)(const void*,size_t);
typedef hrv_cell *PHB_ITEM;
enum{HRV_I64=0,HRV_NIL=1,HRV_DATE=11};
static hrv_cell edge[2]={{HRV_NIL,0},{HRV_NIL,0}};
static unsigned live, calls;
static PHB_ITEM item(uint64_t tag,uint64_t pay){
 PHB_ITEM p=malloc(sizeof *p);assert(p);p->tag=tag;p->payload=pay;live++;return p;
}
static PHB_ITEM hb_itemPutNInt(PHB_ITEM p,int64_t v){assert(!p);return item(HRV_I64,v);}
static PHB_ITEM hr_item(uint64_t tag,uint64_t pay){return item(tag,pay);}
static void hb_itemRelease(PHB_ITEM p){assert(p&&live);free(p);live--;}
static hrv_cell hr_cell(PHB_ITEM p,hr_copy_fn copy){assert(!copy);return *p;}
static void hr_fail(const char*msg){(void)msg;abort();}
static PHB_ITEM hr_doC(const char*name,int n,PHB_ITEM i,...){
 PHB_ITEM v,r;unsigned side=(unsigned)i->payload;
 assert(!strcmp(name,"ORDSCOPE")&&i->tag==HRV_I64&&side<3);calls++;
 if(side==2){
  assert(n==2); /* not two independent calls, and NIL must be explicit */
  va_list ap;va_start(ap,i);v=va_arg(ap,PHB_ITEM);va_end(ap);
  assert(v&&(v->tag==HRV_DATE||v->tag==HRV_NIL));
  edge[0]=*v;edge[1]=*v;return item(HRV_NIL,0);
 }
 assert(n==1||n==2);
 r=item(edge[side].tag,edge[side].payload);
 if(n==2){va_list ap;va_start(ap,i);v=va_arg(ap,PHB_ITEM);va_end(ap);edge[side]=*v;}
 return r;
}
'''
main=r'''
static void check(hrv_cell c,uint64_t tag,uint64_t pay){assert(c.tag==tag&&c.payload==pay);assert(!live);}
int main(void){
 check(hrdbf_app_ordscope(0,1,HRV_I64,5,0),HRV_NIL,0);
 check(hrdbf_app_ordscope(1,1,HRV_I64,15,0),HRV_NIL,0);
 assert(calls==2);
 check(hrdbf_app_ordscope(2,1,HRV_DATE,20260102,0),HRV_NIL,0);assert(calls==3);
 check(hrdbf_app_ordscope(0,0,HRV_NIL,0,0),HRV_DATE,20260102);
 check(hrdbf_app_ordscope(1,0,HRV_NIL,0,0),HRV_DATE,20260102);
 check(hrdbf_app_ordscope(2,1,HRV_NIL,0,0),HRV_NIL,0);assert(calls==6);
 check(hrdbf_app_ordscope(0,0,HRV_NIL,0,0),HRV_NIL,0);
 check(hrdbf_app_ordscope(1,0,HRV_NIL,0,0),HRV_NIL,0);
 assert(calls==8&&!live);return 0;
}
'''
with tempfile.TemporaryDirectory(prefix='hr-b16b3-rddmock-') as t:
    d=Path(t)
    (d/'mock.c').write_text('#include <stdarg.h>\n'+mock+bridge+main)
    subprocess.run(['gcc','-std=c99','-Wall','-Wextra','-Werror',str(d/'mock.c'),'-o',str(d/'mock')],check=True)
    subprocess.run([str(d/'mock')],check=True)
print('PASS B16B3 mock external RDD: both-bound update/clear forwarded once, explicit NIL and item releases')
