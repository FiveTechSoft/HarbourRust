/* Native runtime gate: independent NTX/CDX fixtures and shared production CDX. */
#include <assert.h>
#include <stdint.h>
#include <stddef.h>
#include <stdio.h>
#include <string.h>
#ifdef _WIN32
#define hrdbf_app_open hrdbfw_app_open
#define hrdbf_app_close hrdbfw_app_close
#define hrdbf_app_indextag hrdbfw_app_indextag
#define hrdbf_app_indextag_ex hrdbfw_app_indextag_ex
#define hrdbf_app_indexon hrdbfw_app_indexon
#define hrdbf_app_order_add hrdbfw_app_order_add
#define hrdbf_app_ordselect hrdbfw_app_ordselect
#define hrdbf_app_top hrdbfw_app_top
#define hrdbf_app_skip hrdbfw_app_skip
#define hrdbf_app_goto hrdbfw_app_goto
#define hrdbf_app_recno hrdbfw_app_recno
#define hrdbf_app_seek hrdbfw_app_seek
#define hrdbf_app_seek_dyn hrdbfw_app_seek_dyn
#define hrdbf_app_fieldput hrdbfw_app_fieldput
#define hrdbf_app_flock hrdbfw_app_flock
#define hrdbf_app_rlock hrdbfw_app_rlock
#define hrdbf_app_unlock hrdbfw_app_unlock
#define hrdbf_app_unlock_all hrdbfw_app_unlock_all
#define hrdbf_app_refresh hrdbfw_app_refresh
#define hrdbf_app_append hrdbfw_app_append
#define hrdbf_app_commit hrdbfw_app_commit
#endif
#define S(s) (const unsigned char*)(s),sizeof(s)-1
void hrdbf_app_open(const unsigned char*,size_t,uint64_t,uint64_t,uint64_t);
void hrdbf_app_close(void);
uint64_t hrdbf_app_indextag(const unsigned char*,size_t,const unsigned char*,size_t);
uint64_t hrdbf_app_indextag_ex(const unsigned char*,size_t,const unsigned char*,size_t,uint64_t);
uint64_t hrdbf_app_indexon(const unsigned char*,size_t,const unsigned char*,size_t,uint64_t);
uint64_t hrdbf_app_order_add(const unsigned char*,size_t);
void hrdbf_app_ordselect(int64_t);
void hrdbf_app_top(void);
void hrdbf_app_skip(int64_t);
void hrdbf_app_goto(int64_t);
uint64_t hrdbf_app_recno(void);
uint64_t hrdbf_app_reccount(void);
uint64_t hrdbf_app_seek(const unsigned char*,size_t,uint64_t,uint64_t);
uint64_t hrdbf_app_seek_dyn(uint64_t,uint64_t,uint64_t,uint64_t);
void hrdbf_app_fieldput(int64_t,uint64_t,uint64_t);
uint64_t hrdbf_app_flock(void);
uint64_t hrdbf_app_rlock(void);
void hrdbf_app_unlock(void);
void hrdbf_app_unlock_all(void);
uint64_t hrdbf_app_refresh(void);
uint64_t hrdbf_app_append(void);
void hrdbf_app_commit(void);
static void change(const char *s){
 struct {uint64_t length;unsigned char text[8];} v={0,{0}};
 v.length=strlen(s);assert(v.length<=sizeof v.text);memcpy(v.text,s,v.length);
 hrdbf_app_fieldput(1,2,(uint64_t)(uintptr_t)v.text);
}
static uint64_t seeknum(int64_t scaled,int soft,int last){
 return hrdbf_app_seek_dyn(12|(2<<8),(uint64_t)scaled,soft,last);
}
static void numeric(void){
 hrdbf_app_open(S("numeric.dbf"),1,0,1);
 assert(hrdbf_app_indexon(S("AMOUNT"),S("numeric.ntx"),0));
 hrdbf_app_top();assert(hrdbf_app_recno()==1);
 hrdbf_app_skip(1);assert(hrdbf_app_recno()==2);
 assert(seeknum(-325,0,0)&&hrdbf_app_recno()==2);
 assert(seeknum(-325,0,1)&&hrdbf_app_recno()==6);
 assert(!hrdbf_app_seek(S("0"),1,0));
 assert(seeknum(0,0,0)&&hrdbf_app_recno()==3);
 assert(seeknum(0,0,1)&&hrdbf_app_recno()==7);
 assert(!seeknum(-400,1,0)&&hrdbf_app_recno()==2);
 assert(!seeknum(12345,1,0)&&hrdbf_app_recno()==5);
 {union{double d;uint64_t u;} z;z.d=12.5;assert(hrdbf_app_seek_dyn(5,z.u,0,0)&&hrdbf_app_recno()==4);}
 assert(hrdbf_app_indexon(S("AMOUNT"),S("numeric_desc.ntx"),1));
 hrdbf_app_top();assert(hrdbf_app_recno()==5);
 assert(seeknum(-325,0,0)&&hrdbf_app_recno()==2);
 hrdbf_app_goto(6);hrdbf_app_fieldput(2,12|(2<<8),(uint64_t)(int64_t)-900);
 assert(seeknum(-900,0,0)&&hrdbf_app_recno()==6);
 hrdbf_app_commit();hrdbf_app_close();
 hrdbf_app_open(S("numeric.dbf"),1,0,0);
 assert(hrdbf_app_order_add(S("numeric.ntx")));
 assert(seeknum(-900,0,0)&&hrdbf_app_recno()==6);
 assert(hrdbf_app_order_add(S("numeric_desc.ntx")));
 assert(seeknum(-325,0,0)&&hrdbf_app_recno()==2);
 hrdbf_app_close();
}
static void makebag(const char* path,int dual){
 uint64_t l=strlen(path);
 hrdbf_app_open((const unsigned char*)path,l,1,1,1);
 assert(hrdbf_app_indextag_ex(S("NAME"),S("DOWN"),1));
 if(dual)assert(hrdbf_app_indextag(S("NAME"),S("UP")));
 hrdbf_app_commit();hrdbf_app_close();
}
static void descending(void){
 makebag("desc.dbf",0);
 hrdbf_app_open(S("desc.dbf"),1,1,1);
 hrdbf_app_ordselect(1);hrdbf_app_top();assert(hrdbf_app_recno()==3);
 assert(hrdbf_app_seek(S("B"),0,0)&&hrdbf_app_recno()==4);
 assert(hrdbf_app_seek(S("B"),0,1)&&hrdbf_app_recno()==2);
 hrdbf_app_goto(2);change("Z");hrdbf_app_top();assert(hrdbf_app_recno()==2);
 assert(hrdbf_app_indextag(S("NAME"),S("UP")));
 hrdbf_app_close();
 hrdbf_app_open(S("desc.dbf"),1,1,0);
 hrdbf_app_ordselect(1);hrdbf_app_top();assert(hrdbf_app_recno()==2);
 hrdbf_app_ordselect(2);hrdbf_app_top();assert(hrdbf_app_recno()==1);
 hrdbf_app_close();
}
int main(int argc,char**argv){
 if(argc<2){numeric();descending();makebag("shared.dbf",1);return 0;}
 int plain=!strncmp(argv[1],"plain",5), mem=!strncmp(argv[1],"memo",4);
 int reader=strstr(argv[1],"reader")!=0;
 const char*path=plain?"plain.dbf":mem?"memo.dbf":"shared.dbf";
 hrdbf_app_open((const unsigned char*)path,strlen(path),1,!(plain||mem),reader?2:3);
 if(!(plain||mem))hrdbf_app_ordselect(1);
 if(!strcmp(argv[1],"unsafe")){change("X");return 9;}

 puts("OPEN");fflush(stdout);
 for(;;){
  int c=getchar();if(c==EOF||c=='q')break;if(c=='\n')continue;
  if(c=='f')printf("LOCK %llu\n",(unsigned long long)hrdbf_app_flock());
  if(c=='r')printf("LOCK %llu\n",(unsigned long long)hrdbf_app_rlock());
  if(c=='u'){hrdbf_app_unlock();puts("UNLOCK");}
  if(c=='a'){hrdbf_app_unlock_all();puts("UNLOCK");}
  if(c=='v'){hrdbf_app_goto(1);change("Y");puts("WRITE");}
  if(c=='z'){hrdbf_app_goto(2);change("Z");puts("WRITE");}
  if(c=='w'){hrdbf_app_append();change("X");puts("APPEND");}
  if(c=='t'){hrdbf_app_top();printf("REC %llu\n",(unsigned long long)hrdbf_app_recno());}
  if(c=='n')printf("COUNT %llu\n",(unsigned long long)hrdbf_app_reccount());
  if(c=='b')printf("REFRESH %llu\n",(unsigned long long)hrdbf_app_refresh());
  if(c=='s'){printf("SEEK %llu ",(unsigned long long)hrdbf_app_seek(S("Y"),0,0));printf("%llu\n",(unsigned long long)hrdbf_app_recno());}
  if(c=='k'){hrdbf_app_skip(0);puts("SKIP0");}
  fflush(stdout);
 }
 hrdbf_app_close();return 0;
}
