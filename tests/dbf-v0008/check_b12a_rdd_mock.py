"""Compile the B12A bridge functions against a tiny mock VM item API.
Checks ABI-facing arity/argument and ownership; not a real Harbour oracle."""
from pathlib import Path
import subprocess,tempfile
ROOT=Path(__file__).resolve().parents[2]
src=(ROOT/'runtime/hrharbour_rdd.c').read_text()
bridge=src[src.index('HR_SYSV uint64_t hrdbf_app_ordkeycount'):src.index('HR_SYSV uint64_t*hrdbf_app_dbstruct')]+src[src.index('HR_SYSV hrv_cell hrdbf_app_ordscope'):src.index('HR_SYSV void hrdbf_app_delete')]
mock=r'''
#include <stdint.h>
#include <stddef.h>
#include <stdlib.h>
#include <assert.h>
#include <stdarg.h>
#include <string.h>
#include "hrdbf_ordmeta.h"
#define HR_SYSV __attribute__((sysv_abi))
typedef struct {uint64_t tag,payload;} hrv_cell;
enum { HRV_I64=0,HRV_NIL=1,HRV_STR_BORROW=2,HRV_LOGICAL=3,HRV_STR_OWN=4,HRV_I64_LITERAL=9,HRV_DATE=11 };
typedef void*(__attribute__((sysv_abi))*hr_copy_fn)(const void*,size_t);
typedef struct item {uint64_t kind,value;size_t len;char s[16];} *PHB_ITEM;
static int live;
static struct item scope={HRV_NIL,0,0,{0}};
static PHB_ITEM item(uint64_t kind,uint64_t value){
 PHB_ITEM i=calloc(1,sizeof *i);assert(i);i->kind=kind;i->value=value;live++;return i;
}
static PHB_ITEM hb_itemPutNInt(PHB_ITEM p,int64_t n){assert(!p);return item(HRV_I64,(uint64_t)n);}
static void hb_itemRelease(PHB_ITEM p){assert(p);free(p);live--;}
static int hb_itemGetL(PHB_ITEM p){assert(p->kind==HRV_LOGICAL);return p->value!=0;}
static int64_t hb_itemGetNInt(PHB_ITEM p){assert(p->kind==HRV_I64);return (int64_t)p->value;}
static PHB_ITEM hr_str(const unsigned char*p,size_t n){
 PHB_ITEM i=item(HRV_STR_BORROW,0);assert(n<=sizeof i->s);i->len=n;if(n)memcpy(i->s,p,n);return i;
}
static PHB_ITEM hr_item(uint64_t tag,uint64_t pay){
 if(tag==HRV_STR_BORROW||tag==HRV_STR_OWN){const uint64_t*p=(const uint64_t*)(uintptr_t)pay;return hr_str((const unsigned char*)p,p[-1]);}
 return item(tag,pay);
}
static hrv_cell hr_cell(PHB_ITEM i,hr_copy_fn cp){
 hrv_cell c={i->kind,i->value};
 if(c.tag==HRV_STR_BORROW){c.tag=HRV_STR_OWN;c.payload=(uint64_t)(uintptr_t)cp(i->s,i->len);}
 return c;
}
static void hr_fail(const char*s){(void)s;abort();}
static uint64_t hr_num0(const char*name){
 if(!strcmp(name,"ORDKEYCOUNT"))return 8;
 assert(!strcmp(name,"ORDKEYNO"));return 3;
}
static PHB_ITEM hr_doC(const char*name,int n,...){
 va_list a;PHB_ITEM first=NULL,second=NULL,result;
 va_start(a,n);if(n)first=va_arg(a,PHB_ITEM);if(n>1)second=va_arg(a,PHB_ITEM);va_end(a);
 if(!strcmp(name,"ORDBAGNAME")){
  assert(n==1&&first->kind==HRV_I64&&first->value==2);
  return hr_str((const unsigned char*)"bag",3);
 }
 if(!strcmp(name,"ORDBAGEXT")){assert(n==0);return hr_str((const unsigned char*)".ntx",4);}
 if(!strcmp(name,"ORDCOUNT")){assert(n==1&&first->kind==HRV_STR_BORROW&&first->len==3&&!memcmp(first->s,"bag",3));return item(HRV_I64,2);}
 if(!strcmp(name,"ORDKEY")){assert(n==0||(n==1&&first->kind==HRV_I64&&first->value==2));return hr_str((const unsigned char*)"KEY",3);}
 if(!strcmp(name,"ORDFOR")){assert(n==1&&first->kind==HRV_I64&&first->value==2);return hr_str((const unsigned char*)"ACTIVE",6);}
 if(!strcmp(name,"ORDISUNIQUE")){assert(n==0);return item(HRV_LOGICAL,1);}
 if(!strcmp(name,"ORDDESCEND")){assert(n==1&&first->kind==HRV_I64&&first->value==2);return item(HRV_LOGICAL,0);}
 if(!strcmp(name,"ORDKEYVAL")){assert(n==0);return item(HRV_DATE,20261230);}
 if(!strcmp(name,"DBORDERINFO")){assert(n==1&&first->kind==HRV_I64&&first->value==12);return item(HRV_LOGICAL,1);}
 if(!strcmp(name,"ORDNUMBER")){
  assert((n==0)||(n==1&&first->kind==HRV_STR_BORROW&&first->len==4&&!memcmp(first->s,"MAIN",4)));
  return item(HRV_I64,1);
 }
 if(!strcmp(name,"ORDNAME")){
  assert(n==0||(n==1&&first->kind==HRV_I64));
  if(n&&first->value==99)return item(HRV_NIL,0);
  if(n)assert(first->value==1);
  return hr_str((const unsigned char*)"MAIN",4);
 }
 if(!strcmp(name,"ORDKEYCOUNT")||!strcmp(name,"ORDKEYNO")){
  assert(n==0||(n==1&&first->kind==HRV_I64&&first->value==2)||
         (n==1&&first->kind==HRV_STR_BORROW&&first->len==4&&!memcmp(first->s,"MAIN",4)));
  return item(HRV_I64,!strcmp(name,"ORDKEYCOUNT")?8:3);
 }
 if(!strcmp(name,"ORDSKIPUNIQUE")){
  assert(n==1&&first->kind==HRV_I64&&((int64_t)first->value==1||(int64_t)first->value==-1));
  return item(HRV_LOGICAL,first->value==1);
 }
 if(!strcmp(name,"ORDKEYGOTO")){
  assert(n==1&&first->kind==HRV_I64&&first->value==2);
  return item(HRV_LOGICAL,1);
 }
 assert(!strcmp(name,"ORDSCOPE"));assert((n==1||n==2)&&first->kind==HRV_I64&&first->value==0);
 result=item(scope.kind,scope.value);*result=scope;
 if(second)scope=*second;
 return result;
}
static void* HR_SYSV copy(const void*p,size_t n){
 uint64_t*m=malloc(sizeof *m+n+1);assert(m);*m=n;
 if(n)memcpy(m+1,p,n);
 ((char*)(m+1))[n]=0;return m+1;
}
static void is_text(hrv_cell c,const char*s){
 assert(c.tag==HRV_STR_OWN&&c.payload&&((uint64_t*)(uintptr_t)c.payload)[-1]==strlen(s));
 assert(!memcmp((const void*)(uintptr_t)c.payload,s,strlen(s)));free(((uint64_t*)(uintptr_t)c.payload)-1);
}
static void is_nil(hrv_cell c){assert(c.tag==HRV_NIL&&c.payload==0);}
'''
main=r'''
int main(void){
 hrv_cell c;void*p;
 is_text(hrdbf_app_ordmeta(-1,HRV_I64,2,copy),"bag");
 is_text(hrdbf_app_ordmeta(-2,HRV_NIL,0,copy),".ntx");
 p=copy("bag",3);c=hrdbf_app_ordmeta(-3,HRV_STR_BORROW,(uint64_t)(uintptr_t)p,copy);
 assert(c.tag==HRV_I64&&c.payload==2);free(((uint64_t*)p)-1);
 is_text(hrdbf_app_ordmeta(-4,HRV_NIL,0,copy),"KEY");
 is_text(hrdbf_app_ordmeta(-5,HRV_I64,2,copy),"KEY");
 is_text(hrdbf_app_ordmeta(-6,HRV_I64,2,copy),"ACTIVE");
 c=hrdbf_app_ordmeta(-7,HRV_NIL,0,copy);assert(c.tag==HRV_LOGICAL&&c.payload==1);
 c=hrdbf_app_ordmeta(-8,HRV_I64,2,copy);assert(c.tag==HRV_LOGICAL&&c.payload==0);
 c=hrdbf_app_ordmeta(-9,HRV_NIL,0,copy);assert(c.tag==HRV_DATE&&c.payload==20261230&&!live);
 c=hrdbf_app_ordmeta(12,HRV_NIL,0,copy);assert(c.tag==HRV_LOGICAL&&c.payload==1&&!live);
 assert(hrdbf_app_ordkeycount()==8&&hrdbf_app_ordkeyno()==3&&!live);
 c=hrdbf_app_ordmeta(HRORD_KEYCOUNT,HRV_I64,2,copy);assert(c.tag==HRV_I64&&c.payload==8&&!live);
 p=copy("MAIN",4);c=hrdbf_app_ordmeta(HRORD_KEYNO,HRV_STR_BORROW,(uint64_t)(uintptr_t)p,copy);
 assert(c.tag==HRV_I64&&c.payload==3&&!live);free(((uint64_t*)p)-1);
 c=hrdbf_app_ordmeta(HRORD_KEYCOUNT,HRV_NIL,0,copy);assert(c.tag==HRV_I64&&c.payload==8&&!live);
 c=hrdbf_app_ordmeta(HRORD_KEYNO,HRV_I64,0,copy);assert(c.tag==HRV_I64&&c.payload==3&&!live);
 assert(hrdbf_app_ordkeygoto(2)&&!live);
 assert(hrdbf_app_ordskipunique(1)&&!live);
 assert(!hrdbf_app_ordskipunique(-1)&&!live);
 assert(hrdbf_app_ordskipunique(5)&&!live);
 assert(!hrdbf_app_ordskipunique(0)&&!live);
 assert(hrdbf_app_ordnumber(NULL,0)==1&&hrdbf_app_ordnumber((const unsigned char*)"MAIN",4)==1&&!live);
 is_text(hrdbf_app_ordname(0,copy),"MAIN");is_text(hrdbf_app_ordname(1,copy),"MAIN");
 is_text(hrdbf_app_ordname(99,copy),"");assert(!live);
 is_nil(hrdbf_app_ordscope(0,0,HRV_NIL,0,copy));assert(!live);
 p=copy("B",1);is_nil(hrdbf_app_ordscope(0,1,HRV_STR_BORROW,(uint64_t)(uintptr_t)p,copy));free(((uint64_t*)p)-1);
 is_text(hrdbf_app_ordscope(0,0,HRV_NIL,0,copy),"B");
 is_text(hrdbf_app_ordscope(0,1,HRV_DATE,20260101,copy),"B");
 c=hrdbf_app_ordscope(0,0,HRV_NIL,0,copy);assert(c.tag==HRV_DATE&&c.payload==20260101);
 c=hrdbf_app_ordscope(0,1,HRV_NIL,0,copy);assert(c.tag==HRV_DATE&&c.payload==20260101);
 is_nil(hrdbf_app_ordscope(0,0,HRV_NIL,0,copy));assert(!live);return 0;
}
'''
with tempfile.TemporaryDirectory(prefix='hr-b12a-rdd-mock-') as t:
    d=Path(t);(d/'mock.c').write_text(mock+bridge+main)
    subprocess.run(['gcc','-I'+str(ROOT/'runtime'),'-std=c99','-Wall','-Wextra','-Werror',str(d/'mock.c'),'-o',str(d/'mock')],check=True)
    subprocess.run([str(d/'mock')],check=True)
print('PASS B12A/B12B1/B16B2 mocked VM bridge result/arity/args, scope query/set/clear, string/date return and item releases')
