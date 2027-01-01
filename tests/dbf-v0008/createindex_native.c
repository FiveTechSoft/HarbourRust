#include <stdint.h>
#include <stddef.h>
#include <assert.h>
#include <string.h>
void hrdbf_app_open(const unsigned char *,size_t,uint64_t,uint64_t,uint64_t);
void hrdbf_app_createindex(const unsigned char *,size_t,const unsigned char *,size_t);
uint64_t hrdbf_app_order_add(const unsigned char *,size_t);
uint64_t hrdbf_app_seek(const unsigned char *,size_t,uint64_t,uint64_t);
uint64_t hrdbf_app_recno(void);
void hrdbf_app_top(void);
void hrdbf_app_close(void);
uint64_t hrdbf_app_indextag(const unsigned char *,size_t,const unsigned char *,size_t);
uint64_t hrdbf_app_append(void);
void hrdbf_app_fieldput(int64_t,uint64_t,uint64_t);
void hrdbf_app_ordselect(int64_t);
#define S(s) (const unsigned char *)(s),sizeof(s)-1
int main(int argc,char**argv){
 const int mode=argc>1?(argv[1][0]=='a'?10:argv[1][0]=='b'?11:argv[1][0]-'0'):0;
 if(mode==9||mode==10){
  const unsigned char *dbf=(const unsigned char *)(mode==9?"products.dbf":"tagged.dbf");
  struct {uint64_t len; unsigned char buf[8];} value={5,"05.00"};
  hrdbf_app_open(dbf,strlen((const char *)dbf),1,1,1);
  if(mode==9)hrdbf_app_createindex(S("products.cdx"),S("PRECIO"));
  else assert(hrdbf_app_indextag(S("PRECIO"),S("PRICE")));
  assert(hrdbf_app_seek(S("25.00"),0,0)&&hrdbf_app_recno()==1);
  assert(hrdbf_app_append()==4);
  hrdbf_app_fieldput(3,2,(uint64_t)(uintptr_t)value.buf);
  assert(hrdbf_app_seek(S("05.00"),0,0)&&hrdbf_app_recno()==4);
  hrdbf_app_close();
  hrdbf_app_open(dbf,strlen((const char *)dbf),1,1,0);
  hrdbf_app_ordselect(1);
  assert(hrdbf_app_seek(S("05.00"),0,0)&&hrdbf_app_recno()==4);
  hrdbf_app_close();return 0;
 }
 if(mode==11){
  hrdbf_app_open(S("products.dbf"),1,1,1);
  hrdbf_app_createindex(S("products.cdx"),S("PRECIO"));
  return 9;
 }
 int cdx=mode==2||mode>=5;
 hrdbf_app_open(S("products.dbf"),1,cdx,mode!=1);
 if(mode==7){hrdbf_app_createindex(S("./products.cdx"),S("PRECIO"));return 9;}
 if(mode==8){hrdbf_app_createindex(S("another.cdx"),S("MISSING"));return 9;}
 if(mode==3){hrdbf_app_createindex(S("products.dbf"),S("PRECIO"));return 9;}
 if(mode==4){hrdbf_app_createindex(S("bad.ntx"),S("UPPER(A)"));return 9;}
 if(mode>=5)hrdbf_app_createindex(S("created.cdx"),S("PRECIO"));
 else hrdbf_app_createindex(S("created.ntx"),S("PRECIO"));
 assert(!mode||mode==5);
 hrdbf_app_top();assert(hrdbf_app_recno()==3);
 assert(hrdbf_app_seek(S("25.00"),0,0)&&hrdbf_app_recno()==1);
 assert(!hrdbf_app_seek(S("99.99"),0,0));
 hrdbf_app_close();
 hrdbf_app_open(S("products.dbf"),1,cdx,0);
 if(cdx){assert(hrdbf_app_order_add(S("created.cdx")));}
 else {assert(hrdbf_app_order_add(S("created.ntx")));}
 assert(hrdbf_app_seek(S("32.00"),0,0)&&hrdbf_app_recno()==2);
 hrdbf_app_close();return 0;
}
