#include <stdint.h>
#include <stddef.h>
#include <assert.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#ifdef _WIN32
#define hrdbf_app_open hrdbfw_app_open
#define hrdbf_app_close_all hrdbfw_app_close_all
#define hrdbf_app_select hrdbfw_app_select
#define hrdbf_app_selected hrdbfw_app_selected
#define hrdbf_app_goto hrdbfw_app_goto
#define hrdbf_app_recno hrdbfw_app_recno
#define hrdbf_app_rlock_at hrdbfw_app_rlock_at
#define hrdbf_app_runlock_at hrdbfw_app_runlock_at
#define hrdbf_app_rlock_list hrdbfw_app_rlock_list
#define hrdbf_app_flock hrdbfw_app_flock
#define hrdbf_app_unlock hrdbfw_app_unlock
#define hrdbf_app_unlock_all hrdbfw_app_unlock_all
#define hrdbf_app_append hrdbfw_app_append
#define hrdbf_app_fieldput hrdbfw_app_fieldput
#define hrdbf_app_indextag_opts hrdbfw_app_indextag_opts
#define hrdbf_app_close hrdbfw_app_close
#endif
#define S(s) (const unsigned char*)(s),sizeof(s)-1
typedef void*(__attribute__((sysv_abi)) *allocfn)(size_t);
void hrdbf_app_open(const unsigned char*,size_t,uint64_t,uint64_t,uint64_t);
void hrdbf_app_close_all(void);void hrdbf_app_close(void);
void hrdbf_app_select(int64_t);int64_t hrdbf_app_selected(void);
void hrdbf_app_goto(int64_t);uint64_t hrdbf_app_recno(void);
uint64_t hrdbf_app_rlock_at(int64_t);
void hrdbf_app_runlock_at(int64_t);
uint64_t*hrdbf_app_rlock_list(allocfn);
uint64_t hrdbf_app_flock(void);void hrdbf_app_unlock(void);void hrdbf_app_unlock_all(void);
uint64_t hrdbf_app_append(void);void hrdbf_app_fieldput(int64_t,uint64_t,uint64_t);
uint64_t hrdbf_app_indextag_opts(const unsigned char*,size_t,const unsigned char*,size_t,const unsigned char*,size_t);
static void* __attribute__((sysv_abi)) allocate(size_t n){return malloc(n);}
static void list(size_t n,const uint64_t*expected){
 uint64_t*p=hrdbf_app_rlock_list(allocate);size_t i;
 assert(p[-1]==n);for(i=0;i<n;i++){assert(p[2*i]==9);if(expected)assert(p[2*i+1]==expected[i]);}
 free(p-1);
}
static void local(void){
 const uint64_t order[]={2,1,3},remaining[]={2,3};
 uint64_t*p;unsigned i;
 list(0,0);
 hrdbf_app_open(S("many.dbf"),1,0,3);
 hrdbf_app_goto(300);
 assert(!hrdbf_app_rlock_at(0)&&!hrdbf_app_rlock_at(-1)&&!hrdbf_app_rlock_at(INT64_MAX));
 assert(!hrdbf_app_rlock_at(301));
 assert(hrdbf_app_recno()==300);
 assert(hrdbf_app_rlock_at(2)&&hrdbf_app_rlock_at(1)&&hrdbf_app_rlock_at(3)&&hrdbf_app_rlock_at(2));
 list(3,order);assert(hrdbf_app_recno()==300);
 p=hrdbf_app_rlock_list(allocate);
 p[1]=999;free(p-1);list(3,order);
 hrdbf_app_runlock_at(1);hrdbf_app_runlock_at(1);list(2,remaining);
 hrdbf_app_open(S("other.dbf"),1,0,3);
 assert(hrdbf_app_rlock_at(1));list(1,order+1);
 hrdbf_app_select(1);list(2,remaining);hrdbf_app_unlock_all();list(0,0);
 hrdbf_app_select(2);list(0,0);
 hrdbf_app_select(1);
 for(i=1;i<=256;i++)assert(hrdbf_app_rlock_at(i));
 list(256,0);assert(!hrdbf_app_rlock_at(257));
 hrdbf_app_runlock_at(100);assert(hrdbf_app_rlock_at(257));list(256,0);
 hrdbf_app_unlock();list(0,0);
 assert(hrdbf_app_flock());assert(hrdbf_app_rlock_at(2));list(0,0);
 hrdbf_app_runlock_at(2); /* must not release FLock */
 hrdbf_app_append();hrdbf_app_unlock();
 hrdbf_app_goto(999);assert(hrdbf_app_rlock_at(2));list(1,order);
 hrdbf_app_close_all();list(0,0);
 hrdbf_app_open(S("other.dbf"),1,0,0);
 assert(!hrdbf_app_rlock_at(1));list(0,0);hrdbf_app_close_all();
 hrdbf_app_open(S("indexed.dbf"),1,1,1);
 assert(hrdbf_app_indextag_opts(S("NUM"),S("NUMKEY"),S("0")));
 hrdbf_app_close_all();
 hrdbf_app_open(S("indexed.dbf"),1,1,3);
 assert(!hrdbf_app_rlock_at(2));assert(hrdbf_app_flock());
 assert(hrdbf_app_rlock_at(2));hrdbf_app_runlock_at(2);list(0,0);
 hrdbf_app_goto(2);hrdbf_app_fieldput(2,0,88);
 hrdbf_app_close_all();
}
int main(int argc,char**argv){
 if(argc==1){local();return 0;}
 hrdbf_app_open(S("peer.dbf"),1,0,3);
 hrdbf_app_goto(1);
 if(!strcmp(argv[1],"wrongwrite")){
  assert(hrdbf_app_rlock_at(1)&&hrdbf_app_rlock_at(2));
  hrdbf_app_runlock_at(1);hrdbf_app_fieldput(2,0,999);return 9;
 }
 puts("OPEN");fflush(stdout);
 for(;;){
  char command;long long rec;
  if(scanf(" %c %lld",&command,&rec)!=2||command=='q')break;
  if(command=='r')printf("LOCK %llu\n",(unsigned long long)hrdbf_app_rlock_at(rec));
  if(command=='u'){hrdbf_app_runlock_at(rec);puts("UNLOCK");}
  if(command=='f')printf("LOCK %llu\n",(unsigned long long)hrdbf_app_flock());
  if(command=='a'){hrdbf_app_unlock();puts("ALL");}
  if(command=='g'){hrdbf_app_goto(rec);puts("GOTO");}
  if(command=='w'){hrdbf_app_fieldput(2,0,(uint64_t)rec);puts("WRITE");}
  if(command=='p')printf("REC %llu\n",(unsigned long long)hrdbf_app_recno());
  if(command=='l'){
   uint64_t*p=hrdbf_app_rlock_list(allocate);size_t i;
   printf("LIST");for(i=0;i<p[-1];i++)printf(" %llu",(unsigned long long)p[2*i+1]);
   puts("");free(p-1);
  }
  fflush(stdout);
 }
 hrdbf_app_close_all();return 0;
}
