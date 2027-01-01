/* B08 shared fixed-width key and comparison runtime gate. */
#include <assert.h>
#include <stddef.h>
#include <stdint.h>
#include <string.h>
#ifdef _WIN32
#define hrdbf_app_open hrdbfw_app_open
#define hrdbf_app_close hrdbfw_app_close
#define hrdbf_app_indexon_opts hrdbfw_app_indexon_opts
#define hrdbf_app_order_add hrdbfw_app_order_add
#define hrdbf_app_indextag_opts hrdbfw_app_indextag_opts
#define hrdbf_app_ordselect hrdbfw_app_ordselect
#define hrdbf_app_top hrdbfw_app_top
#define hrdbf_app_skip hrdbfw_app_skip
#define hrdbf_app_goto hrdbfw_app_goto
#define hrdbf_app_recno hrdbfw_app_recno
#define hrdbf_app_seek hrdbfw_app_seek
#define hrdbf_app_seek_dyn hrdbfw_app_seek_dyn
#define hrdbf_app_fieldput hrdbfw_app_fieldput
#define hrdbf_app_commit hrdbfw_app_commit
#define hrdbf_app_eof hrdbfw_app_eof
#define hrdbf_app_delete hrdbfw_app_delete
#define hrdbf_app_recall hrdbfw_app_recall
#endif
#define S(s) (const unsigned char*)(s),sizeof(s)-1
void hrdbf_app_open(const unsigned char*,size_t,uint64_t,uint64_t,uint64_t);
void hrdbf_app_close(void);
uint64_t hrdbf_app_indexon_opts(const unsigned char*,size_t,const unsigned char*,size_t,const unsigned char*,size_t);
uint64_t hrdbf_app_order_add(const unsigned char*,size_t);
uint64_t hrdbf_app_indextag_opts(const unsigned char*,size_t,const unsigned char*,size_t,const unsigned char*,size_t);
void hrdbf_app_ordselect(int64_t);
void hrdbf_app_top(void);
void hrdbf_app_skip(int64_t);
void hrdbf_app_goto(int64_t);
uint64_t hrdbf_app_recno(void);
uint64_t hrdbf_app_seek(const unsigned char*,size_t,uint64_t,uint64_t);
uint64_t hrdbf_app_seek_dyn(uint64_t,uint64_t,uint64_t,uint64_t);
void hrdbf_app_fieldput(int64_t,uint64_t,uint64_t);
void hrdbf_app_commit(void);
uint64_t hrdbf_app_eof(void);
void hrdbf_app_delete(void);
void hrdbf_app_recall(void);
static void expect(const unsigned *v,unsigned n){
 unsigned i;hrdbf_app_top();for(i=0;i<n;i++){assert(!hrdbf_app_eof());assert(hrdbf_app_recno()==v[i]);hrdbf_app_skip(1);}assert(hrdbf_app_eof());
}

#define KEY "UPPER(NAME)+LEFT(CITY,2)+DTOS(DAY)"
#define PRED "0AMOUNT >= -3.25 .AND. AMOUNT < LIMIT .AND. ACTIVE .AND. .NOT. DELETED()"
static void strput(unsigned r,unsigned f,const char*text){
 struct {uint64_t len;unsigned char text[8];} val={0,{0}};
 val.len=strlen(text);memcpy(val.text,text,val.len);
 hrdbf_app_goto(r);hrdbf_app_fieldput(f,2,(uint64_t)(uintptr_t)val.text);
}
static void numput(unsigned r,unsigned f,int64_t val){
 hrdbf_app_goto(r);hrdbf_app_fieldput(f,12|(2<<8),(uint64_t)val);
}
static void gate(int cdx){
 const unsigned first[]={2,1},slice[]={1,2,3,4},exact[]={2},changed[]={1,2},added[]={1,2,3},removed[]={1,3};
 const char*file=cdx?"cdx.dbf":"ntx.dbf";
 hrdbf_app_open((const unsigned char*)file,7,1,cdx,1);
 if(cdx){
  assert(hrdbf_app_indextag_opts(S(KEY),S("ALIVE"),S(PRED)));
  assert(hrdbf_app_indextag_opts(S("RIGHT(CODE,2)+SUBSTR(NAME,2,3)"),S("BSLICE"),S("0")));
  expect(slice,4);
  assert(hrdbf_app_indextag_opts(S("LOWER(NAME)"),S("CEXACT"),S("0NAME == \"a     \"")));
 }else{
  assert(hrdbf_app_indexon_opts(S(KEY),S("live.ntx"),S(PRED)));
  assert(hrdbf_app_indexon_opts(S("RIGHT(CODE,2)+SUBSTR(NAME,2,3)"),S("slice.ntx"),S("0")));
  expect(slice,4);
  assert(hrdbf_app_indexon_opts(S("LOWER(NAME)"),S("exact.ntx"),S("0NAME == \"a     \"")));
 }
 expect(exact,1);hrdbf_app_ordselect(1);expect(first,2);
 assert(hrdbf_app_seek(S("A     AA20260102"),0,0)&&hrdbf_app_recno()==2);
 strput(1,2,"00");expect(changed,2);
 numput(3,6,2000);expect(added,3);
 hrdbf_app_goto(2);hrdbf_app_delete();expect(removed,2);
 hrdbf_app_goto(2);hrdbf_app_recall();expect(added,3);
 hrdbf_app_commit();hrdbf_app_close();
 hrdbf_app_open((const unsigned char*)file,7,1,cdx,1);
 if(!cdx)assert(hrdbf_app_order_add(S("live.ntx")));
 hrdbf_app_ordselect(1);expect(added,3);
 hrdbf_app_close();
}
int main(int argc,char**argv){
 if(argc==4){
  int cdx=argv[1][0]=='c';
  const char*file=cdx?"cdx.dbf":"ntx.dbf";
  hrdbf_app_open((const unsigned char*)file,7,1,cdx,1);
  if(cdx)hrdbf_app_indextag_opts((const unsigned char*)argv[2],strlen(argv[2]),S("BAD"),(const unsigned char*)argv[3],strlen(argv[3]));
  else hrdbf_app_indexon_opts((const unsigned char*)argv[2],strlen(argv[2]),S("bad.ntx"),(const unsigned char*)argv[3],strlen(argv[3]));
  return 99;
 }
 gate(0);gate(1);return 0;
}
