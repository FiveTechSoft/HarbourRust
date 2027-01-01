#include <assert.h>
#include <stdio.h>
#include <string.h>
#include "../../runtime/hrdbf_embedded_linux.c"
#include "../../runtime/hrdbf_collation.h"
#define S(s) (const unsigned char*)(s),strlen(s)
static void check_ranks(void){
 for(unsigned id=1;id<=3;id++){
  unsigned cp=hrdbf_codepage_ldid(id);
  for(unsigned i=0;i<256;i++)for(unsigned j=0;j<256;j++){
   unsigned char a=i,b=j,u,v;
   int cmp,ok=hrdbf_es_compare(&a,1,cp,&b,1,cp,&cmp);
   assert(ok==(hrdbf_es1_apply(id,&a,&u,1)&&hrdbf_es1_apply(id,&b,&v,1)));
   if(ok)assert(cmp==((u>v)-(u<v)));
  }
 }
}
static void reopen(int cdx){
 hrdbf_app_close_all();
 hrdbf_app_open(S("test.dbf"),1,cdx,1);
 if(!cdx)hrdbf_app_order_add(S("alpha.ntx"));
 hrdbf_app_ordselect(1);
}
int main(int argc,char**argv){
 assert(argc==4);
 int cdx=argv[1][0]=='c',unique=argv[2][0]=='u';
 const char *key=argv[3];
 if(argv[2][0]=='r'){
  reopen(cdx);
  hrdbf_app_struct_check();
  hrdbf_app_close_all();
  return 0;
 }
 check_ranks();
 hrdbf_app_open(S("test.dbf"),1,cdx,1);
 if(unique){
  if(cdx)hrdbf_app_indextag_internal(S(key),S("ALPHA"),0,1,0,0,0,0);
  else hrdbf_app_indexon_internal(S(key),S("alpha.ntx"),0,1,0,0,1);
 }else hrdbf_app_ordcreate(S(cdx?"":"alpha.ntx"),S("ALPHA"),S(key));
 reopen(cdx);
 if(argv[2][0]=='b'){
  assert(hrdbf_app_seek(S("A"),0,0)&&hrdbf_app_recno()==4);
  assert(hrdbf_app_seek(S("a"),0,0)&&hrdbf_app_recno()==6);
  hrdbf_app_close_all();return 0;
 }
 if(argv[2][0]=='m'){
  assert(hrdbf_app_ordkeycount()==1200);
  hrdbf_app_top();
  for(int i=0;i<1200;i++){
   int start[]={4,5,6,3,2,1};
   int expected=i<600?4+i%3+6*(i/3):start[i/200]+6*(i%200);
   assert(hrdbf_app_recno()==(unsigned)expected);
   hrdbf_app_skip(1);
  }
  hrdbf_app_reindex();reopen(cdx);
  assert(hrdbf_app_seek(S("n"),0,1)&&hrdbf_app_recno()==1197);
  hrdbf_app_close_all();return 0;
 }
 assert(hrdbf_app_ordkeycount()==(unique?4:6));
 assert(hrdbf_app_codepage(1252)==1252);
 assert(hrdbf_app_seek(S("\xf1"),0,0)&&hrdbf_app_recno()==2);
 hrdbf_app_skip(1);assert(hrdbf_app_recno()==1);
 assert(hrdbf_app_seek(S("N"),0,0)&&hrdbf_app_recno()==3);
 struct {uint64_t n;unsigned char data[8];} value={1,{0xe1}};
 hrdbf_app_ordscope(2,1,HRV_STR_BORROW,(uintptr_t)value.data,0);
 assert(hrdbf_app_ordkeycount()==(unique?1:3));
 hrdbf_app_ordscope(2,1,HRV_NIL,0,0);
 hrdbf_app_goto(4);value.data[0]='Z';
 hrdbf_app_fieldput(1,HRV_STR_BORROW,(uintptr_t)value.data);
 hrdbf_app_goto(2);hrdbf_app_delete();assert(hrdbf_app_deleted());
 hrdbf_app_reindex();reopen(cdx);
 assert(hrdbf_app_ordkeycount()==(unique?5:6));
 assert(hrdbf_app_seek(S("z"),0,0)&&hrdbf_app_recno()==4);
 assert(hrdbf_app_seek(S("a"),0,0)&&hrdbf_app_recno()==5);
 hrdbf_app_goto(2);assert(hrdbf_app_deleted());hrdbf_app_recall();
 hrdbf_app_close_all();
 return 0;
}
