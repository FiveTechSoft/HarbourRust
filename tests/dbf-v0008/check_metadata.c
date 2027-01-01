#include <stdio.h>
#include <stdint.h>
#include <assert.h>
#include <string.h>
#include "hrdbf.h"
_Static_assert(offsetof(hrdbf_area,fields)==64 && offsetof(hrdbf_area,nfields)==36 && offsetof(hrdbf_area,open)==40,"hrdbf_area");
_Static_assert(sizeof(hrdbf_field)==16 && offsetof(hrdbf_field,type)==11 && offsetof(hrdbf_field,width)==12 && offsetof(hrdbf_field,decimals)==13,"hrdbf_field");
typedef struct {uintptr_t val; uint64_t len;} result;
extern result hrdbf_app_metadata(int64_t,int);
extern void hrdbf_app_open(const char*,size_t,int,int,int);
extern void hrdbf_app_select(int64_t);
extern void hrdbf_app_close_all(void);
static void str(int64_t p,int op,const char* expected){
 result got=hrdbf_app_metadata(p,op);
 assert(got.len==strlen(expected) && got.val && !memcmp((char*)got.val,expected,got.len));
}
static void num(int64_t p,int op,int expected){
 result got=hrdbf_app_metadata(p,op);assert(got.val==expected && got.len==0);
}
int main(void){
 const char *a="tests/gui-native/products_v3.dbf",*b="tests/gui-native/products_edit_v4.dbf";
 str(1,0,"");num(1,2,0);
 hrdbf_app_open(a,strlen(a),1,0,0);
 str(2,0,"PRODUCTO");str(2,1,"C");num(2,2,20);num(2,3,0);
 hrdbf_app_open(b,strlen(b),1,0,0);
 str(4,0,"ACTIVO");str(4,1,"L");num(4,2,1);num(4,3,0);
 const char *c="tests/dbf/write-corpus/round.dbf";
 hrdbf_app_open(c,strlen(c),1,0,0);
 str(3,0,"X");str(3,1,"N");num(3,2,8);num(3,3,3);
 hrdbf_app_select(1);
 num(4,2,0);str(3,0,"PRECIO");
 str(0,1,"");str(-1,0,"");num(INT64_MIN,2,0);num(INT64_MAX,3,0);
 hrdbf_app_close_all(); num(2,2,0);puts("metadata OK");return 0;
}
