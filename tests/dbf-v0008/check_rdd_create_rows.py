"""Host-side ABI/descriptor test for B01's Harbour adapter, with mock VM items.

Runs the actual row-builder ASM and extracted bridge function. No Harbour
VM or RDD is used; check_b07_b09_windows.py verifies the real RDD modes.
"""
from pathlib import Path
import subprocess
import tempfile
root=Path(__file__).resolve().parents[2]
src=(root/'runtime/hrharbour_rdd.c').read_text()
bridge=src[src.index('HR_SYSV void hrdbf_app_create_rows_rdd_mode('):src.index('/* dbCreateIndex(cFile,cKey)')]
mock=r'''
#include <assert.h>
#include <stdint.h>
#include <stdlib.h>
#include <stdarg.h>
#include <string.h>
#include <stdio.h>
#define HR_SYSV
typedef size_t HB_SIZE;
typedef struct node {int refs, kind, number; size_t n; char text[260]; struct node **a;} *PHB_ITEM;
static int live, calls, mode, extended, plain;
static PHB_ITEM make(int kind){PHB_ITEM p=calloc(1,sizeof *p);assert(p);p->kind=kind;p->refs=1;live++;return p;}
static PHB_ITEM hb_itemArrayNew(HB_SIZE n){PHB_ITEM p=make(1);p->n=n;p->a=calloc(n,sizeof *p->a);assert(p->a);return p;}
static PHB_ITEM hr_str(const unsigned char *s,size_t n){PHB_ITEM p=make(2);assert(n<sizeof p->text);memcpy(p->text,s,n);return p;}
static PHB_ITEM hb_itemPutNI(PHB_ITEM p,int n){assert(!p);p=make(3);p->number=n;return p;}
static void hb_itemRelease(PHB_ITEM p){size_t i;if(!p||--p->refs)return;if(p->kind==1){for(i=0;i<p->n;i++)hb_itemRelease(p->a[i]);free(p->a);}free(p);live--;}
static int hb_arraySet(PHB_ITEM a,HB_SIZE i,PHB_ITEM v){assert(a->kind==1&&i&&i<=a->n);hb_itemRelease(a->a[i-1]);a->a[i-1]=v;v->refs++;return 1;}
static void hr_fail(const char *msg){assert(strstr(msg,"dbCreate failed"));assert(!calls&&!live);exit(42);}
static PHB_ITEM hr_doC(const char *s,unsigned n,...){
 va_list ap; PHB_ITEM file,arr,r1,r2;
 assert(!strcmp(s,"DBCREATE")&&n==(mode?3:2));va_start(ap,n);file=va_arg(ap,PHB_ITEM);arr=va_arg(ap,PHB_ITEM);
 if(mode){PHB_ITEM driver=va_arg(ap,PHB_ITEM);assert(!strcmp(driver->text,mode==1?"DBFCDX":"DBFNTX"));}
 va_end(ap);
 assert(!strcmp(file->text,"example.dbf")&&arr->n==2);
 r1=arr->a[0];r2=arr->a[1];
 assert(r1->n==4&&!strcmp(r1->a[0]->text,"CLAVE")&&!strcmp(r1->a[1]->text,"C")&&r1->a[2]->number==10&&r1->a[3]->number==0);
 assert(r2->n==4&&!strcmp(r2->a[0]->text,"PRECIO")&&!strcmp(r2->a[1]->text,extended?"I":mode&&!plain?"M":"N")&&r2->a[2]->number==(extended?8:plain?12:mode==1?4:mode==2?10:12)&&r2->a[3]->number==(extended?4:mode&&!plain?0:2));
 calls++;return make(0);
}
'''
main=r'''
extern size_t hrdbf_build_rows(void*,size_t,unsigned char*);
extern size_t hrdbf_build_rows_mode(void*,size_t,unsigned char*,uint64_t);
typedef struct {uint64_t n; char s[16];} text;
typedef struct {uint64_t type,value;} cell;
typedef struct {cell*p;uint64_t n;} row;
int main(int argc,char**argv){
 text a={5,"clave"},b={1,"c"},c={6,"precio"},d={1,"n"};
 cell x[]={{4,(uintptr_t)a.s},{4,(uintptr_t)b.s},{0,10},{0,0}};
 cell y[]={{4,(uintptr_t)c.s},{4,(uintptr_t)d.s},{0,12},{0,2}};
 row rows[]={{x,4},{y,4}};unsigned char image[3235];
 if(argc>1&&!strcmp(argv[1],"duplicate"))y[0].value=x[0].value;
 if(argc>1&&!strcmp(argv[1],"fpt"))mode=1;
 if(argc>1&&!strcmp(argv[1],"dbt"))mode=2;
 if(argc>1&&!strcmp(argv[1],"extended"))extended=1;
 if(argc>1&&!strcmp(argv[1],"plain_cdx")){plain=1;mode=1;}
 if(mode&&!plain){d.s[0]='m';y[2].value=mode==1?4:10;y[3].value=0;}
 if(extended){d.s[0]='i';y[2].value=8;y[3].value=4;}
 size_t size=hrdbf_build_rows_mode(rows,2,image,mode);
 if(argc>1&&!strcmp(argv[1],"invalid_path"))hrdbf_app_create_rows_rdd((const unsigned char*)"x/",2,image,size);
 if(argc>1&&!strcmp(argv[1],"bad_image"))image[0]=0;
 if(mode)hrdbf_app_create_rows_rdd_mode((const unsigned char*)"example.dbf",11,image,size,mode);
 else hrdbf_app_create_rows_rdd((const unsigned char*)"example.dbf",11,image,size);
 assert(calls==1&&live==0);puts("PASS real field builder -> mock Harbour DBCREATE args; items released");
 return 0;
}
'''
with tempfile.TemporaryDirectory() as tmp:
    d=Path(tmp); (d/'mock.c').write_text(mock+bridge+main)
    (d/'rows.s').write_text('.globl hrdbf_build_rows,hrdbf_build_rows_mode\n'+(root/'src/dbf_rows.s').read_text())
    exe=d/'test'
    subprocess.run(['gcc','-std=c99','-Wall','-Wextra','-Werror','-Wl,-z,noexecstack','-no-pie',str(d/'mock.c'),str(d/'rows.s'),'-o',str(exe)],check=True)
    subprocess.run([str(exe)],check=True)
    for case in ('dbt','fpt','extended','plain_cdx'):
        subprocess.run([str(exe),case],check=True)
    for case in ('duplicate','invalid_path','bad_image'):
        assert subprocess.run([str(exe),case]).returncode==42,case
    print('PASS invalid row/path/header rejected before VM allocation or call')
