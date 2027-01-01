#include <stdint.h>
#include <stddef.h>
#include <assert.h>
#include <string.h>
#ifdef _WIN32
#define hrdbf_app_open hrdbfw_app_open
#define hrdbf_app_alias_stage hrdbfw_app_alias_stage
#define hrdbf_app_close_all hrdbfw_app_close_all
#define hrdbf_app_select hrdbfw_app_select
#define hrdbf_app_selected hrdbfw_app_selected
#define hrdbf_app_goto hrdbfw_app_goto
#define hrdbf_app_recno hrdbfw_app_recno
#define hrdbf_app_indexon_opts hrdbfw_app_indexon_opts
#define hrdbf_app_indextag_opts hrdbfw_app_indextag_opts
#define hrdbf_app_fieldput hrdbfw_app_fieldput
#define hrdbf_app_commit_all hrdbfw_app_commit_all
#define hrdbf_app_flock hrdbfw_app_flock
#define hrdbf_app_rlock hrdbfw_app_rlock
#define hrdbf_app_unlock_all hrdbfw_app_unlock_all
#define hrdbf_app_filter_block hrdbfw_app_filter_block
#define hrdbf_app_top hrdbfw_app_top
#endif
#define S(s) (const unsigned char*)(s),sizeof(s)-1
void hrdbf_app_open(const unsigned char*,size_t,uint64_t,uint64_t,uint64_t);
void hrdbf_app_close_all(void);
void hrdbf_app_alias_stage(const unsigned char*,size_t);
void hrdbf_app_select(int64_t);
int64_t hrdbf_app_selected(void);
void hrdbf_app_goto(int64_t);
uint64_t hrdbf_app_recno(void);
uint64_t hrdbf_app_indexon_opts(const unsigned char*,size_t,const unsigned char*,size_t,const unsigned char*,size_t);
uint64_t hrdbf_app_indextag_opts(const unsigned char*,size_t,const unsigned char*,size_t,const unsigned char*,size_t);
void hrdbf_app_fieldput(int64_t,uint64_t,uint64_t);
void hrdbf_app_commit_all(void);
uint64_t hrdbf_app_flock(void);
uint64_t hrdbf_app_rlock(void);
void hrdbf_app_unlock_all(void);
uint64_t hrdbf_app_filter_block(uint64_t);
void hrdbf_app_top(void);
static uint64_t __attribute__((sysv_abi)) forbidden(void){hrdbf_app_commit_all();return 1;}
int main(int argc,char** argv){
 if(argc>1 && !strcmp(argv[1],"busy")){
  hrdbf_app_open(S("shared.dbf"),1,0,3);
  hrdbf_app_alias_stage(S("SECOND"));
  hrdbf_app_open(S("shared.dbf"),1,0,3);
  hrdbf_app_select(1);assert(hrdbf_app_flock());
  hrdbf_app_commit_all();return 9;
 }
 if(argc>1 && !strcmp(argv[1],"callback")){
  hrdbf_app_open(S("ro.dbf"),1,0,0);
  assert(hrdbf_app_filter_block((uintptr_t)forbidden));
  hrdbf_app_top();return 9;
 }
 hrdbf_app_commit_all(); /* all closed */
 hrdbf_app_open(S("ntx.dbf"),1,0,1);
 assert(hrdbf_app_indexon_opts(S("NUM"),S("a.ntx"),S("0")));
 hrdbf_app_goto(2);hrdbf_app_fieldput(2,0,22);
 hrdbf_app_open(S("cdx.dbf"),1,1,1);
 assert(hrdbf_app_indextag_opts(S("NUM"),S("NUMKEY"),S("0")));
 hrdbf_app_goto(3);hrdbf_app_fieldput(2,0,33);
 hrdbf_app_open(S("memo.dbf"),1,0,1);
 hrdbf_app_open(S("ro.dbf"),1,0,0);
 hrdbf_app_open(S("shared.dbf"),1,0,3);
 hrdbf_app_goto(1);assert(hrdbf_app_rlock());
 hrdbf_app_fieldput(2,0,11);
 hrdbf_app_open(S("held.dbf"),1,0,3);
 assert(hrdbf_app_flock());
 hrdbf_app_goto(2);hrdbf_app_fieldput(2,0,44);
 hrdbf_app_select(8); /* non-open selected area */
 hrdbf_app_commit_all();assert(hrdbf_app_selected()==8);
 hrdbf_app_select(1);assert(hrdbf_app_recno()==2);
 hrdbf_app_select(2);assert(hrdbf_app_recno()==3);
 hrdbf_app_select(5);assert(hrdbf_app_recno()==1);
 hrdbf_app_fieldput(2,0,12); /* RLock retained */
 hrdbf_app_select(6);assert(hrdbf_app_recno()==2);
 hrdbf_app_fieldput(2,0,45); /* FLock retained */
 hrdbf_app_commit_all();assert(hrdbf_app_selected()==6);
 hrdbf_app_unlock_all();hrdbf_app_close_all();
 return 0;
}
