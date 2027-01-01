#include <assert.h>
#include <stdint.h>
#include <stddef.h>
#include <string.h>
#include <stdio.h>
#ifdef _WIN32
#include <windows.h>
#define hrdbf_app_open hrdbfw_app_open
#define hrdbf_app_close_all hrdbfw_app_close_all
#define hrdbf_app_goto hrdbfw_app_goto
#define hrdbf_app_recno hrdbfw_app_recno
#define hrdbf_app_lastrec hrdbfw_app_lastrec
#define hrdbf_app_eof hrdbfw_app_eof
#define hrdbf_app_bof hrdbfw_app_bof
#define hrdbf_app_seek hrdbfw_app_seek
#define hrdbf_app_ordselect hrdbfw_app_ordselect
#define hrdbf_app_indexon_opts hrdbfw_app_indexon_opts
#define hrdbf_app_indextag_opts hrdbfw_app_indextag_opts
#define hrdbf_app_order_add hrdbfw_app_order_add
#define hrdbf_app_order_clear hrdbfw_app_order_clear
#define hrdbf_app_delete hrdbfw_app_delete
#define hrdbf_app_pack hrdbfw_app_pack
#define hrdbf_app_zap hrdbfw_app_zap
#define hrdbf_app_reindex hrdbfw_app_reindex
#define hrdbf_app_filter hrdbfw_app_filter
#define hrdbf_app_flock hrdbfw_app_flock
#define hrdbf_app_append hrdbfw_app_append
#define hrdbf_app_alias_stage hrdbfw_app_alias_stage
#define hrdbf_app_relation hrdbfw_app_relation
#define hrdbf_app_filter_block hrdbfw_app_filter_block
#define hrdbf_app_top hrdbfw_app_top
#define hrdbf_app_select hrdbfw_app_select
#endif
#define S(s) (const unsigned char*)(s),sizeof(s)-1
void hrdbf_app_open(const unsigned char*,size_t,uint64_t,uint64_t,uint64_t);
void hrdbf_app_close_all(void);void hrdbf_app_select(int64_t);
void hrdbf_app_goto(int64_t);void hrdbf_app_ordselect(int64_t);
uint64_t hrdbf_app_recno(void);uint64_t hrdbf_app_lastrec(void);
uint64_t hrdbf_app_eof(void);uint64_t hrdbf_app_bof(void);
uint64_t hrdbf_app_seek(const unsigned char*,size_t,uint64_t,uint64_t);
uint64_t hrdbf_app_indexon_opts(const unsigned char*,size_t,const unsigned char*,size_t,const unsigned char*,size_t);
uint64_t hrdbf_app_indextag_opts(const unsigned char*,size_t,const unsigned char*,size_t,const unsigned char*,size_t);
uint64_t hrdbf_app_order_add(const unsigned char*,size_t);
void hrdbf_app_order_clear(void);void hrdbf_app_delete(void);
void hrdbf_app_pack(void);void hrdbf_app_zap(void);void hrdbf_app_reindex(void);
uint64_t hrdbf_app_filter(const unsigned char*,size_t);
uint64_t hrdbf_app_flock(void);uint64_t hrdbf_app_append(void);
void hrdbf_app_alias_stage(const unsigned char*,size_t);
uint64_t hrdbf_app_relation(const unsigned char*,size_t,const unsigned char*,size_t);
uint64_t hrdbf_app_filter_block(uint64_t);void hrdbf_app_top(void);
static void rec(unsigned n){assert(hrdbf_app_recno()==n);}
static void open_table(const char*path,int cdx,int mode){
 hrdbf_app_open((const unsigned char*)path,strlen(path),1,cdx,mode);
}
static void bags(int cdx,int create){
 if(cdx){
  if(create){
   assert(hrdbf_app_indextag_opts(S("KEY"),S("NORMAL"),S("0")));
   assert(hrdbf_app_indextag_opts(S("KEY"),S("REVERSE"),S("3ACTIVE")));
  }
 }else if(create){
  assert(hrdbf_app_indexon_opts(S("KEY"),S("ntx.ntx"),S("0")));
  assert(hrdbf_app_indexon_opts(S("KEY"),S("unique.ntx"),S("3ACTIVE")));
 }else{
  assert(hrdbf_app_order_add(S("ntx.ntx")));
  assert(hrdbf_app_order_add(S("unique.ntx")));
 }
}
static void verify(void){
 assert(hrdbf_app_lastrec()==3);
 hrdbf_app_ordselect(1);
 assert(hrdbf_app_seek(S("A"),0,0));rec(1);
 assert(hrdbf_app_seek(S("B"),0,0));rec(2);
 assert(hrdbf_app_seek(S("D"),0,0));rec(3);
 assert(!hrdbf_app_seek(S("C"),0,0));
 hrdbf_app_ordselect(2);hrdbf_app_top();rec(3);
 assert(hrdbf_app_seek(S("B"),0,0));rec(2);
 assert(!hrdbf_app_seek(S("A"),0,0));
}
static uint64_t __attribute__((sysv_abi)) callback(void){hrdbf_app_pack();return 1;}
int main(int argc,char**argv){
 const char*phase=argv[1];int cdx=argc>2&&!strcmp(argv[2],"cdx");
 if(!strcmp(phase,"pack")||!strcmp(phase,"reindex")||!strcmp(phase,"zap")||!strcmp(phase,"empty")){
  open_table(cdx?"cdx.dbf":"ntx.dbf",cdx,1);
  bags(cdx,!strcmp(phase,"pack"));
  if(!strcmp(phase,"pack")){
   hrdbf_app_goto(1);hrdbf_app_delete();hrdbf_app_goto(2);hrdbf_app_delete();
   assert(hrdbf_app_filter(S("ACTIVE")));
   hrdbf_app_ordselect(2);hrdbf_app_pack();rec(3);
   assert(hrdbf_app_filter(0,0));verify();
  }else if(!strcmp(phase,"reindex")){
   verify();
#ifdef _WIN32
   /* Reopened index snapshot retains a non-sharing handle. Verify Windows
    * refuses an external writer instead of forcing the runtime to drop it. */
   {
    HANDLE h=CreateFileW(cdx?L"cdx.cdx":L"ntx.ntx",GENERIC_WRITE,
      FILE_SHARE_READ|FILE_SHARE_WRITE,0,OPEN_EXISTING,FILE_ATTRIBUTE_NORMAL,0);
    assert(h==INVALID_HANDLE_VALUE);
    assert(GetLastError()==ERROR_SHARING_VIOLATION);
   }
#else
   /* Linux snapshot has no retained index handle: deliberately damage
    * the disk image, retaining a validated live schema for rebuilding. */
   {
    FILE *f=fopen(cdx?"cdx.cdx":"ntx.ntx","r+b");assert(f);
    assert(fputc(255,f)!=EOF);assert(!fclose(f));
   }
#endif
   hrdbf_app_reindex();rec(3);verify();
  }else if(!strcmp(phase,"zap")){
   verify();hrdbf_app_zap();assert(!hrdbf_app_lastrec());
   assert(hrdbf_app_bof()&&hrdbf_app_eof());rec(1);
  }else{
   assert(!hrdbf_app_lastrec());hrdbf_app_ordselect(1);
   assert(!hrdbf_app_seek(S("B"),0,0));
   hrdbf_app_pack();hrdbf_app_reindex();
   assert(!hrdbf_app_lastrec());assert(hrdbf_app_append());assert(hrdbf_app_lastrec()==1);
  }
 }else if(!strcmp(phase,"memo_pack")||!strcmp(phase,"memo_zap")){
  open_table(argv[2],0,1);
  if(!strcmp(phase,"memo_pack")){
   hrdbf_app_goto(2);hrdbf_app_delete();hrdbf_app_pack();
   assert(hrdbf_app_lastrec()==2);rec(1);
  }else{hrdbf_app_zap();assert(!hrdbf_app_lastrec());}
 }else if(!strcmp(phase,"all_deleted")){
  open_table("plain.dbf",0,1);
  for(int i=1;i<=5;i++){hrdbf_app_goto(i);hrdbf_app_delete();}
  hrdbf_app_pack();assert(!hrdbf_app_lastrec());rec(1);
 }else{
  open_table("guard.dbf",0,!strcmp(phase,"readonly")?0:!strcmp(phase,"shared")?3:1);
  if(!strcmp(phase,"shared"))assert(hrdbf_app_flock());
  if(!strcmp(phase,"closed")){
   assert(hrdbf_app_indexon_opts(S("KEY"),S("closed.ntx"),S("0")));
   hrdbf_app_order_clear();
  }
  if(!strcmp(phase,"missing")){
   assert(hrdbf_app_indexon_opts(S("KEY"),S("missing.ntx"),S("0")));
   assert(!remove("missing.ntx"));
  }
  if(!strcmp(phase,"relation")||!strcmp(phase,"incoming")){
   hrdbf_app_alias_stage(S("OTHER"));open_table("other.dbf",0,1);
   hrdbf_app_select(1);assert(hrdbf_app_relation(S("NUM"),S("OTHER")));
   if(!strcmp(phase,"incoming"))hrdbf_app_select(2);
  }
  if(!strcmp(phase,"callback")){assert(hrdbf_app_filter_block((uint64_t)(uintptr_t)callback));hrdbf_app_top();}
  hrdbf_app_pack();return 99;
 }
 hrdbf_app_close_all();return 0;
}
