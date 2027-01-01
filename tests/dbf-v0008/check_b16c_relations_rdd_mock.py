"""Check relation-query forwarding, ordinal, result ownership; not real Harbour."""
from pathlib import Path
import subprocess,tempfile

ROOT=Path(__file__).resolve().parents[2]
src=(ROOT/'runtime/hrharbour_rdd.c').read_text()
bridge=src[src.index('HR_SYSV hrv_cell hrdbf_app_relmeta'):src.index('HR_SYSV hrv_cell hrdbf_app_ordscope')]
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
enum{HRV_I64=0,HRV_NIL=1,HRV_STR_OWN=4};
static unsigned live,calls,allocs;
static PHB_ITEM item(uint64_t tag,uint64_t pay){
 PHB_ITEM p=malloc(sizeof *p);assert(p);p->tag=tag;p->payload=pay;live++;return p;
}
static PHB_ITEM hb_itemPutNInt(PHB_ITEM p,int64_t v){assert(!p);return item(HRV_I64,v);}
static int64_t hb_itemGetNInt(PHB_ITEM p){assert(p->tag==HRV_I64);return p->payload;}
static void hb_itemRelease(PHB_ITEM p){assert(p&&live);free(p);live--;}
static hrv_cell hr_cell(PHB_ITEM p,hr_copy_fn copy){
 if(p->tag==HRV_STR_OWN)return (hrv_cell){HRV_STR_OWN,(uint64_t)copy((const char*)p->payload,3)};
 return *p;
}
static void hr_fail(const char*msg){(void)msg;abort();}
static PHB_ITEM hr_doC(const char*name,int n,PHB_ITEM i){
 assert(n==1&&i->tag==HRV_I64&&i->payload>0&&i->payload<=65535);calls++;
 if(!strcmp(name,"DBRELATION"))return i->payload==2?item(HRV_STR_OWN,(uint64_t)"KEY"):item(HRV_NIL,0);
 assert(!strcmp(name,"DBRSELECT"));return item(HRV_I64,i->payload==2?7:0);
}
static void* HR_SYSV copy(const void*p,size_t n){char*d=malloc(n+1);assert(d);memcpy(d,p,n);d[n]=0;allocs++;return d;}
static void checkstr(hrv_cell c,const char*expected){assert(c.tag==HRV_STR_OWN&&!live);assert(!strcmp((const char*)c.payload,expected));free((void*)c.payload);allocs--;}
static void checknum(hrv_cell c,uint64_t expected){assert(c.tag==HRV_I64&&c.payload==expected&&!live);}
'''
main=r'''
int main(void){
 checkstr(hrdbf_app_relmeta(0,2,copy),"KEY");
 checknum(hrdbf_app_relmeta(1,2,copy),7);
 checkstr(hrdbf_app_relmeta(0,1,copy),"");
 checknum(hrdbf_app_relmeta(1,1,copy),0);
 assert(calls==4);
 checkstr(hrdbf_app_relmeta(0,-1,copy),"");
 checknum(hrdbf_app_relmeta(1,0,copy),0);
 checkstr(hrdbf_app_relmeta(0,65536,copy),"");
 checknum(hrdbf_app_relmeta(1,INT64_MAX,copy),0);
 assert(calls==4&&!live&&!allocs);return 0;
}
'''
with tempfile.TemporaryDirectory(prefix='hr-b16c-relmock-') as t:
 d=Path(t);(d/'mock.c').write_text(mock+bridge+main)
 subprocess.run(['gcc','-std=c99','-Wall','-Wextra','-Werror',str(d/'mock.c'),'-o',str(d/'mock')],check=True)
 subprocess.run([str(d/'mock')],check=True)
print('PASS B16C relations mock: forwarding, ordinal bounds, copied text, VM item ownership')
