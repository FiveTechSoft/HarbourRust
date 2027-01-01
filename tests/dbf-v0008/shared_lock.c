#include <stdint.h>
#include <stddef.h>
#include <stdio.h>
#include <assert.h>
#include <string.h>
#ifdef _WIN32
#define hrdbf_app_open hrdbfw_app_open
#define hrdbf_app_close hrdbfw_app_close
#define hrdbf_app_goto hrdbfw_app_goto
#define hrdbf_app_flock hrdbfw_app_flock
#define hrdbf_app_rlock hrdbfw_app_rlock
#define hrdbf_app_unlock hrdbfw_app_unlock
#define hrdbf_app_unlock_all hrdbfw_app_unlock_all
#define hrdbf_app_append hrdbfw_app_append
#define hrdbf_app_fieldput hrdbfw_app_fieldput
#endif
void hrdbf_app_open(const unsigned char*,size_t,uint64_t,uint64_t,uint64_t);
void hrdbf_app_close(void);
void hrdbf_app_goto(int64_t);
uint64_t hrdbf_app_flock(void);
uint64_t hrdbf_app_rlock(void);
void hrdbf_app_unlock(void);
void hrdbf_app_unlock_all(void);
uint64_t hrdbf_app_append(void);
uint64_t hrdbf_app_reccount(void);
void hrdbf_app_fieldput(int64_t,uint64_t,uint64_t);
#define S(s) (const unsigned char*)(s),sizeof(s)-1
int main(int argc,char**argv){
 struct {uint64_t len;unsigned char buf[8];} val={3,"ABC"};
 unsigned mode=argc>1&&strcmp(argv[1],"exclusive")==0?1:3;
 hrdbf_app_open(S("products.dbf"),1,0,mode);
 if(argc>1&&strcmp(argv[1],"unsafe")==0){hrdbf_app_append();return 9;}
 if(argc>1&&strcmp(argv[1],"wrongrecord")==0){assert(hrdbf_app_rlock());hrdbf_app_goto(2);hrdbf_app_fieldput(1,2,(uint64_t)(uintptr_t)val.buf);return 9;}
 if(argc>1&&strcmp(argv[1],"recordappend")==0){assert(hrdbf_app_rlock());hrdbf_app_append();return 9;}
 puts("OPEN");fflush(stdout);
 for(;;){
  int c=getchar();if(c==EOF||c=='q')break;
  if(c=='\n')continue;
  if(c=='f')printf("LOCK %llu\n",(unsigned long long)hrdbf_app_flock());
  if(c=='1'||c=='2'||c=='3'){hrdbf_app_goto(c-'0');puts("GOTO");}
  if(c=='z'){memcpy(val.buf,"XYZ",3);puts("VALUE");}
  if(c=='v'){hrdbf_app_fieldput(1,2,(uint64_t)(uintptr_t)val.buf);puts("WRITE");}
  if(c=='r')printf("LOCK %llu\n",(unsigned long long)hrdbf_app_rlock());
  if(c=='u'){hrdbf_app_unlock();puts("UNLOCK");}
  if(c=='a'){hrdbf_app_unlock_all();puts("UNLOCKALL");}
  if(c=='w'){hrdbf_app_append();hrdbf_app_fieldput(1,2,(uint64_t)(uintptr_t)val.buf);printf("COUNT %llu\n",(unsigned long long)hrdbf_app_reccount());}
  fflush(stdout);
 }
 hrdbf_app_close();return 0;
}
