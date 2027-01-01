"""B16C bridge contract: default driver return, supported-id normalization,
NIL omitted driver, unchanged explicit flags, per-call item ownership.
Mock VM, not a real Harbour SDK link or runtime test.
"""
from pathlib import Path
import subprocess,tempfile,os
ROOT=Path(__file__).resolve().parents[2]
src=(ROOT/'runtime/hrharbour_rdd.c').read_text()
bridge=src[src.index('HR_SYSV uint64_t hrdbf_app_driver_mode'):src.index('HR_SYSV void hrdbf_app_top')]
mock=r'''
#include <stdint.h>
#include <stdio.h>
#include <stddef.h>
#include <stdlib.h>
#include <assert.h>
#include <string.h>
#include <stdarg.h>
#include "hrdbf_drivers.h"
#define HR_SYSV __attribute__((sysv_abi))
typedef void*(__attribute__((sysv_abi))*hr_copy_fn)(const void*,size_t);
typedef struct{char v[20];unsigned kind,l;} Item,*PHB_ITEM;
static unsigned live,sets,queries,opens;
static char current[7]="DBFNTX";
static PHB_ITEM item(unsigned kind){PHB_ITEM i=calloc(1,sizeof *i);assert(i);live++;i->kind=kind;return i;}
static PHB_ITEM hb_itemPutC(PHB_ITEM i,const char*s){assert(!i);i=item(1);assert(strlen(s)<sizeof i->v);strcpy(i->v,s);return i;}
static PHB_ITEM hr_str(const unsigned char*p,size_t len){PHB_ITEM i=item(1);assert(len<sizeof i->v);memcpy(i->v,p,len);return i;}
static PHB_ITEM hb_itemNew(PHB_ITEM p){assert(!p);return item(0);}
static PHB_ITEM hb_itemPutL(PHB_ITEM p,int l){assert(!p);p=item(2);p->l=l;return p;}
static void hb_itemRelease(PHB_ITEM i){assert(i&&live);free(i);live--;}
#define HB_IS_STRING(p) ((p)->kind==1)
#define hb_itemGetCPtr(p) ((p)->v)
#define hb_itemGetCLen(p) strlen((p)->v)
static void hr_fail(const char*s){(void)s;abort();}
static PHB_ITEM hr_doC(const char*name,int n,...){
 va_list ap;va_start(ap,n);
 if(!strcmp(name,"RDDSETDEFAULT")){
   PHB_ITEM r=hb_itemPutC(NULL,current);
   if(n==1){PHB_ITEM v=va_arg(ap,PHB_ITEM);assert(HB_IS_STRING(v));assert(!strcmp(v->v,"DBFCDX")||!strcmp(v->v,"DBFNTX"));strcpy(current,v->v);sets++;}
   else{assert(n==0);queries++;}
   va_end(ap);return r;
 }
 assert(!strcmp(name,"DBUSEAREA")&&n==6);
 PHB_ITEM nw=va_arg(ap,PHB_ITEM),d=va_arg(ap,PHB_ITEM),f=va_arg(ap,PHB_ITEM),a=va_arg(ap,PHB_ITEM),
          sh=va_arg(ap,PHB_ITEM),ro=va_arg(ap,PHB_ITEM);
 va_end(ap);assert(nw->kind==2&&sh->kind==2&&ro->kind==2&&f->kind==1&&!strcmp(f->v,"a.dbf"));
 if(opens==0){assert(nw->l==1&&d->kind==1&&!strcmp(d->v,"DBFNTX")&&a->kind==1&&!strcmp(a->v,"X")&&!sh->l&&ro->l);}
 else if(opens==1){assert(!nw->l&&d->kind==0&&a->kind==0&&sh->l&&ro->l);}
 else{assert(nw->l&&d->kind==1&&!strcmp(d->v,"DBFCDX")&&a->kind==1&&!strcmp(a->v,"X")&&!sh->l&&!ro->l);}
 opens++;return item(0);
}
static void* __attribute__((sysv_abi)) copy(const void*p,size_t n){char*r=calloc(1,n+1);assert(r);memcpy(r,p,n);return r;}
'''
main=r'''
static void check(const char*arg,const char*want){
 char*r=hrdbf_app_rdddefault((const unsigned char*)arg,arg?strlen(arg):0,copy);
 assert(!strcmp(r,want)&&!live);free(r);
}
int main(void){
 check(NULL,"DBFNTX");check("dbfcdx","DBFNTX");
 check("unsupported","DBFCDX");check("","DBFCDX");
 check("dbfntx","DBFCDX");check(NULL,"DBFNTX");
 assert(sets==2&&queries==4);
 assert(hrdbf_app_driver_mode((const unsigned char*)"DbfNtx",6)==0);
 assert(hrdbf_app_driver_mode((const unsigned char*)"dbfcdx",6)==1);
 assert(hrdbf_app_driver_mode(NULL,0)==2);
 hrdbf_app_open6((const unsigned char*)"a.dbf",5,9,(const unsigned char*)"X",1);
 hrdbf_app_open6((const unsigned char*)"a.dbf",5,28,NULL,0);
 hrdbf_app_open6((const unsigned char*)"a.dbf",5,3,(const unsigned char*)"X",1);
 assert(opens==3&&!live);return 0;
}
'''
with tempfile.TemporaryDirectory(prefix='hr-b16c-rddmock-') as t:
    d=Path(t); exe=d/('mock.exe' if os.name=='nt' else 'mock')
    (d/'mock.c').write_text(mock+bridge+main)
    subprocess.run(['gcc','-std=c99','-Wall','-Wextra','-Werror','-I'+str(ROOT/'runtime'),str(d/'mock.c'),'-o',str(exe)],check=True)
    subprocess.run([str(exe)],check=True)
print('PASS B16C mock RDD default setter/getter, omitted driver NIL, explicit open flags, item release')
