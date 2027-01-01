"""Exercise the emitted Linux file calls with the real DBF reader and file helpers."""
from pathlib import Path
import subprocess as sp
import tempfile
root=Path(__file__).resolve().parents[2]
def source(name):
    return (root/'src'/name).read_text()
block=source('cg_dbf_result.rs').split('"@dbcreate_rows" => {')[1].split('"dbfcreatewin" =>')[0]
write=block.split('format!(r#"')[1].split('"#')[0].replace('{k}','1')
tail=block.split('format!(r#"')[2].split('"#')[0].replace('{k}','1').replace('{arg}','%rdi').replace('{fail}','hrdbf_app_fail')
asm='''
.text
.globl run
run:
    push %rbp
    mov %rsp,%rbp
    sub $3312,%rsp
    mov %rdx,40(%rsp)
    mov %rcx,48(%rsp)
    lea 64(%rsp),%rdx
    call hrdbf_build_rows
    test %rax,%rax
    jz .Ldbr_error1
    mov %rax,32(%rsp)
    mov 40(%rsp),%rdi
    mov 48(%rsp),%rsi
''' + write + tail + '''
    leave
    ret
hbc_date_today:
    mov $20261227,%eax
    ret
hbc_stralloc:
    mov %rsi,%rdi
    jmp malloc
hbc_freestr:
    jmp free
hrdbf_app_fail:
    jmp abort
''' + source('dbf_rows.s') + source('fnameextset_linux.s') + source('fileio_linux.s').split('# rdi=fd, rsi=positive')[0] + '''
.comm hbc_ferror_value,8,8
hbc_ferror_set_result:
    ret
hbc_type_error:
    jmp abort
'''
memo_source=(root/'runtime/hrdbf_app.c').read_text()
memo_source=memo_source.split('static int hrdbf_app_create_new(',1)[1].split('#endif',1)[0]
memo_source='static int hrdbf_app_create_new('+memo_source
c='''
#define _GNU_SOURCE
#include "hrdbf.h"
#include <assert.h>
#include <stdio.h>
#include <stdint.h>
#include <string.h>
#include <stdlib.h>
#include <unistd.h>
#include <errno.h>
#define HRDBF_APP_PATH_MAX 4096
static long syscall3(long n,long a,long b,long c){long r=syscall(n,a,b,c);return r==-1?-errno:r;}
static void hrdbf_app_fail(const char *msg){fputs(msg,stderr);abort();}
''' + memo_source + '''
extern int run(void*,long,char*,long);
int main(void){
 struct {long len; char s[8];} n={3,"abc"},t={1,"C"};
 uintptr_t field[]={2,(uintptr_t)n.s,2,(uintptr_t)t.s,9,15,9,0};
 uintptr_t row[]={(uintptr_t)field,4};
 assert(run(row,1,"test",4)==1);
 assert(run(row,1,"test.dbf",8)==1);
 unsigned char b[68]; FILE *f=fopen("test.dbf","rb");
 assert(f && fread(b,1,68,f)==67);fclose(f);
 hrdbf_area a={0};assert(hrdbf_open(&a,b,67)==HRDBF_OK);
 assert(a.record==16 && !strcmp((char*)a.fields[0].name,"ABC"));
 assert(b[1]==126 && b[2]==12 && b[3]==27);hrdbf_close(&a);
 t.s[0]='M';field[5]=10;
 assert(run(row,1,"memo",4)==1);
 f=fopen("memo.dbf","rb");assert(f && fread(b,1,68,f)==67);fclose(f);
 assert(b[0]==0x83 && b[1]==126 && b[2]==12 && b[3]==27 && b[48]==10);
 f=fopen("memo.dbt","rb");assert(f);assert(fseek(f,0,SEEK_END)==0 && ftell(f)==512);fclose(f);
 puts("linux plain and paired DBT write OK");
}
'''
with tempfile.TemporaryDirectory() as temp:
    d=Path(temp)
    (d/'test.s').write_text(asm)
    (d/'test.c').write_text(c)
    sp.run(['gcc','-no-pie','-Wl,-z,noexecstack','-I'+str(root/'runtime'),'test.c','test.s',root/'runtime/hrdbf.c','-o','check'],cwd=d,check=True)
    sp.run(['./check'],cwd=d,check=True)
