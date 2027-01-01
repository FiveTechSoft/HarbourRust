"""Compile the real B12B2 Harbour bridge against a tiny tree-item VM mock."""
from pathlib import Path
import subprocess,tempfile
ROOT=Path(__file__).resolve().parents[2]
src=(ROOT/'runtime/hrharbour_rdd.c').read_text()
bridge=src[src.index('HR_SYSV uint64_t*hrdbf_app_dbstruct'):src.index('HR_SYSV hrv_cell hrdbf_app_ordscope')]
mock=r'''
#include <stdint.h>
#include <stddef.h>
#include <stdlib.h>
#include <assert.h>
#include <stdarg.h>
#include <string.h>
#include "hrdbf_metainfo.h"
#define HR_SYSV __attribute__((sysv_abi))
typedef size_t HB_SIZE;
typedef struct{uint64_t tag,payload;} hrv_cell;
enum{HRV_I64=0,HRV_NIL=1,HRV_STR_OWN=4};
typedef void* (HR_SYSV *hr_copy_fn)(const void*,size_t);
typedef struct item {int kind;size_t n;uint64_t num;const char*s;struct item**children;} *PHB_ITEM;
#define HB_IS_ARRAY(i) ((i)->kind==8)
#define HB_IS_STRING(i) ((i)->kind==2)
static unsigned live,owned;
static PHB_ITEM make(int kind){PHB_ITEM p=calloc(1,sizeof *p);assert(p);p->kind=kind;live++;return p;}
static PHB_ITEM str(const char*s){PHB_ITEM p=make(2);p->s=s;p->n=strlen(s);return p;}
static PHB_ITEM num(int64_t n){PHB_ITEM p=make(0);p->num=n;return p;}
static PHB_ITEM arr(size_t n){PHB_ITEM p=make(8);p->n=n;if(n){p->children=calloc(n,sizeof *p->children);assert(p->children);}return p;}
static void hb_itemRelease(PHB_ITEM p){size_t j;assert(p&&live);if(HB_IS_ARRAY(p)){for(j=0;j<p->n;j++)hb_itemRelease(p->children[j]);free(p->children);}free(p);live--;}
static PHB_ITEM hb_itemPutNInt(PHB_ITEM p,int64_t n){assert(!p);return num(n);}
static size_t hb_arrayLen(PHB_ITEM p){return HB_IS_ARRAY(p)?p->n:0;}
static PHB_ITEM hb_arrayGetItemPtr(PHB_ITEM p,size_t j){assert(HB_IS_ARRAY(p)&&j&&j<=p->n);return p->children[j-1];}
static int64_t hb_arrayGetNInt(PHB_ITEM p,size_t j){return hb_arrayGetItemPtr(p,j)->num;}
static const char*hb_itemGetCPtr(PHB_ITEM p){return p->s;}
static size_t hb_itemGetCLen(PHB_ITEM p){return p->n;}
static void* HR_SYSV alloc(size_t n){void*p=malloc(n);assert(p);owned++;return p;}
static void* HR_SYSV copy(const void*p,size_t n){uint64_t*m=alloc(8+n+1);*m=n;if(n)memcpy(m+1,p,n);((char*)(m+1))[n]=0;return m+1;}
static hrv_cell hr_cell(PHB_ITEM p,hr_copy_fn cp){if(HB_IS_STRING(p))return (hrv_cell){4,(uint64_t)(uintptr_t)cp(p->s,p->n)};return (hrv_cell){(uint64_t)p->kind,p->num};}
static void hr_fail(const char*s){(void)s;abort();}
static PHB_ITEM hr_doC(const char*name,int n,...){
 va_list ap;PHB_ITEM first=NULL,p,r;
 va_start(ap,n);if(n)first=va_arg(ap,PHB_ITEM);va_end(ap);
 if(!strcmp(name,"DBSTRUCT")){
  assert(n==0);p=arr(2);
  r=p->children[0]=arr(4);r->children[0]=str("KEY");r->children[1]=str("C");r->children[2]=num(2);r->children[3]=num(0);
  r=p->children[1]=arr(4);r->children[0]=str("NUM");r->children[1]=str("N");r->children[2]=num(8);r->children[3]=num(2);return p;
 }
 if(!strcmp(name,"RDDLIST")){
  assert(n==0||(n==1&&first->kind==0&&first->num<=2));if(n&&first->num==2)return arr(0);
  p=arr(2);p->children[0]=str("DBFNTX");p->children[1]=str("DBFCDX");return p;
 }
 if(!strcmp(name,"DBFILTER")){assert(n==0);return str("ACTIVE");}
 if(!strcmp(name,"RDDNAME")){assert(n==0);return str("DBFNTX");}
 assert(!strcmp(name,"DBINFO")&&n==1&&first->num==30);return num(2);
}
static void check(uint64_t p,const char*s){assert(((uint64_t*)(uintptr_t)p)[-1]==strlen(s)&&!strcmp((char*)(uintptr_t)p,s));}
static void drop(uint64_t p){assert(owned);free((uint64_t*)(uintptr_t)p-1);owned--;}
'''
main=r'''
int main(void){
 uint64_t*a,*r;hrv_cell c;size_t j;
 a=hrdbf_app_dbstruct(alloc,copy);assert(a[-1]==2&&!live);
 for(j=0;j<2;j++){r=(uint64_t*)(uintptr_t)a[j*2];assert(r[-1]==4&&a[j*2+1]==4&&r[0]==4&&r[2]==4&&r[4]==9&&r[6]==9);
 check(r[1],j?"NUM":"KEY");check(r[3],j?"N":"C");assert(r[5]==(j?8:2)&&r[7]==(j?2:0));drop(r[1]);drop(r[3]);drop(a[j*2]);}drop((uint64_t)(uintptr_t)a);
 for(j=0;j<3;j++){a=hrdbf_app_rddlist((int64_t)j-1,alloc,copy);assert(a[-1]==2&&!live&&a[0]==2&&a[2]==2);
 check(a[1],"DBFNTX");check(a[3],"DBFCDX");drop(a[1]);drop(a[3]);drop((uint64_t)(uintptr_t)a);}
 a=hrdbf_app_rddlist(2,alloc,copy);assert(!a[-1]&&!live);drop((uint64_t)(uintptr_t)a);
 c=hrdbf_app_dbinfo(-1,copy);assert(c.tag==4&&!live);check(c.payload,"ACTIVE");drop(c.payload);
 c=hrdbf_app_dbinfo(-2,copy);assert(c.tag==4&&!live);check(c.payload,"DBFNTX");drop(c.payload);
 c=hrdbf_app_dbinfo(30,copy);assert(c.tag==0&&c.payload==2&&!live&&!owned);return 0;
}
'''
with tempfile.TemporaryDirectory(prefix='hr-b12b2-rdd-') as t:
    d=Path(t);(d/'mock.c').write_text(mock+bridge+main)
    subprocess.run(['gcc','-I'+str(ROOT/'runtime'),'-std=c99','-Wall','-Wextra','-Werror',str(d/'mock.c'),'-o',str(d/'mock')],check=True)
    subprocess.run([str(d/'mock')],check=True)
print('PASS B12B2 mock Harbour VM DbStruct/RddList item tree, DbInfo/DbFilter/RddName, ownership and release')
