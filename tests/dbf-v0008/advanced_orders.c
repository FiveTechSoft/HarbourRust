#include <stdint.h>
#include <stddef.h>
#include <assert.h>
void hrdbf_app_open(const unsigned char*,size_t,uint64_t,uint64_t,uint64_t);
void hrdbf_app_close(void);
void hrdbf_app_createindex(const unsigned char*,size_t,const unsigned char*,size_t);
uint64_t hrdbf_app_indextag(const unsigned char*,size_t,const unsigned char*,size_t);
uint64_t hrdbf_app_indexon(const unsigned char*,size_t,const unsigned char*,size_t,uint64_t);
void hrdbf_app_ordselect(int64_t);
uint64_t hrdbf_app_order_add(const unsigned char*,size_t);
uint64_t hrdbf_app_seek(const unsigned char*,size_t,uint64_t,uint64_t);
uint64_t hrdbf_app_seek_dyn(uint64_t,uint64_t,uint64_t,uint64_t);
uint64_t hrdbf_app_recno(void);
void hrdbf_app_top(void);
void hrdbf_app_skip(int64_t);
void hrdbf_app_fieldput(int64_t,uint64_t,uint64_t);
#define S(s) (const unsigned char*)(s),sizeof(s)-1
int main(void){
 hrdbf_app_open(S("advanced.dbf"),1,1,1);
 assert(hrdbf_app_indextag(S("UPPER(NAME)"),S("NAME")));
 assert(hrdbf_app_indextag(S("VALUE"),S("VALUE")));
 assert(hrdbf_app_indextag(S("STAMP"),S("DATE")));
 hrdbf_app_ordselect(2);assert(hrdbf_app_seek(S("ROW0001"),0,0)&&hrdbf_app_recno()==1);
 hrdbf_app_ordselect(3);assert(hrdbf_app_seek_dyn(0,(uint64_t)(int64_t)-600,0,0)&&hrdbf_app_recno()==1);
 assert(hrdbf_app_seek_dyn(0,599,0,1)&&hrdbf_app_recno()==1200);
 hrdbf_app_fieldput(2,0,900);
 assert(hrdbf_app_seek_dyn(0,900,0,0)&&hrdbf_app_recno()==1200);
 hrdbf_app_close();
 hrdbf_app_open(S("advanced.dbf"),1,1,0);
 hrdbf_app_ordselect(3);assert(hrdbf_app_seek_dyn(0,900,0,0)&&hrdbf_app_recno()==1200);
 hrdbf_app_ordselect(1);assert(hrdbf_app_seek_dyn(11,20260101,0,0)&&hrdbf_app_recno()==1);
 assert(hrdbf_app_seek_dyn(11,20260101,0,1)&&hrdbf_app_recno()==1200);
 hrdbf_app_close();
 hrdbf_app_open(S("ntx.dbf"),1,0,1);
 assert(hrdbf_app_indexon(S("NAME"),S("desc.ntx"),1));
 hrdbf_app_top();assert(hrdbf_app_recno()==2400);
 hrdbf_app_skip(1);assert(hrdbf_app_recno()==2399);
 hrdbf_app_close();
 hrdbf_app_open(S("ntx.dbf"),1,0,1);
 assert(hrdbf_app_order_add(S("desc.ntx")));
 assert(hrdbf_app_seek(S("row0002"),0,0)&&hrdbf_app_recno()==2);
 {struct {uint64_t len;unsigned char text[8];} val={7,"zzz0001"};
  hrdbf_app_fieldput(1,2,(uint64_t)(uintptr_t)val.text);}
 hrdbf_app_top();assert(hrdbf_app_recno()==2);
 hrdbf_app_close();
 hrdbf_app_open(S("advanced.dbf"),1,1,1);
 assert(hrdbf_app_indextag(S("LOWER(NAME)"),S("LOWNAME")));
 assert(hrdbf_app_indextag(S("DTOS(STAMP)"),S("STAMPSTR")));
 hrdbf_app_close();
 hrdbf_app_open(S("advanced.dbf"),1,1,0);
 /* Alphabetical tag directory: DATE, LOWNAME, NAME, STAMPSTR, VALUE. */
 hrdbf_app_ordselect(2);assert(hrdbf_app_seek(S("row0001"),0,0)&&hrdbf_app_recno()==1);
 hrdbf_app_ordselect(4);assert(hrdbf_app_seek(S("20260101"),0,1)&&hrdbf_app_recno()==1200);
 hrdbf_app_close();
 hrdbf_app_open(S("compound.dbf"),1,1,1);
 assert(hrdbf_app_indextag(S("NAME+CODE"),S("COMPOSITE")));
 hrdbf_app_top();assert(hrdbf_app_recno()==2);
 assert(hrdbf_app_seek(S("ALPHA     B"),0,0)&&hrdbf_app_recno()==1);
 {struct {uint64_t len;unsigned char text[8];} val={1,"Z"};
  hrdbf_app_fieldput(2,2,(uint64_t)(uintptr_t)val.text);}
 assert(hrdbf_app_seek(S("ALPHA     Z"),0,0)&&hrdbf_app_recno()==1);
 assert(!hrdbf_app_seek(S("ALPHA     B"),0,0));
 /* Reopen the single-tag structural CDX before adding a second tag.
    Natural order is intentional until a controlling tag is selected. */
 hrdbf_app_close();
 hrdbf_app_open(S("compound.dbf"),1,1,0);
 hrdbf_app_top();assert(hrdbf_app_recno()==1);
 hrdbf_app_ordselect(1);
 hrdbf_app_top();assert(hrdbf_app_recno()==2);
 assert(hrdbf_app_seek(S("ALPHA     Z"),0,0)&&hrdbf_app_recno()==1);
 assert(!hrdbf_app_seek(S("ALPHA     B"),0,0));
 hrdbf_app_close();
 hrdbf_app_open(S("compound.dbf"),1,1,1);
 assert(hrdbf_app_indextag(S("CODE"),S("CODE")));
 hrdbf_app_close();
 hrdbf_app_open(S("compound.dbf"),1,1,0);
 hrdbf_app_ordselect(2);assert(hrdbf_app_seek(S("ALPHA     Z"),0,0)&&hrdbf_app_recno()==1);
 hrdbf_app_close();return 0;
}
