#include <stdint.h>
#include <stddef.h>
#include <assert.h>
#include <string.h>
#include <stdlib.h>
typedef struct {uint64_t tag,payload;} cell;
void hrdbf_app_open(const unsigned char*,size_t,uint64_t,uint64_t,uint64_t);
void hrdbf_app_close(void);
void hrdbf_app_createindex(const unsigned char*,size_t,const unsigned char*,size_t);
uint64_t hrdbf_app_indextag(const unsigned char*,size_t,const unsigned char*,size_t);
uint64_t hrdbf_app_order_add(const unsigned char*,size_t);
void hrdbf_app_ordselect(int64_t);
cell hrdbf_app_ordsetfocus(const unsigned char*,size_t,void*(*)(const void*,size_t));
uint64_t hrdbf_app_seek(const unsigned char*,size_t,uint64_t,uint64_t);
uint64_t hrdbf_app_recno(void);
uint64_t hrdbf_app_append(void);
void hrdbf_app_fieldput(int64_t,uint64_t,uint64_t);
#define S(s) (const unsigned char*)(s),sizeof(s)-1
static void* cp(const void*p,size_t n){char*r=malloc(n+1);assert(r);memcpy(r,p,n);r[n]=0;return r;}
static void tag(const unsigned char*p,size_t n){cell c=hrdbf_app_ordsetfocus(p,n,cp);assert(c.tag==4);free((void*)(uintptr_t)c.payload);}
int main(void){
 struct {uint64_t len;unsigned char buf[8];} value={3,"777"};
 hrdbf_app_open(S("products.dbf"),1,1,1);
 assert(hrdbf_app_indextag(S("PRECIO"),S("PRICE")));
 assert(hrdbf_app_indextag(S("CLAVE"),S("CODE")));
 hrdbf_app_createindex(S("other.cdx"),S("PRODUCTO"));
 hrdbf_app_ordselect(1);assert(hrdbf_app_seek(S("002"),0,0)&&hrdbf_app_recno()==2);
 tag(S("PRICE"));assert(hrdbf_app_seek(S("25.00"),0,0)&&hrdbf_app_recno()==1);
 assert(hrdbf_app_append()==4);
 hrdbf_app_fieldput(1,2,(uint64_t)(uintptr_t)value.buf);
 tag(S("CODE"));assert(hrdbf_app_seek(S("777"),0,0)&&hrdbf_app_recno()==4);
 hrdbf_app_close();
 hrdbf_app_open(S("products.dbf"),1,1,0);
 assert(hrdbf_app_order_add(S("other.cdx")));
 hrdbf_app_ordselect(1);assert(hrdbf_app_seek(S("777"),0,0)&&hrdbf_app_recno()==4);
 hrdbf_app_ordselect(2);assert(hrdbf_app_seek(S("25.00"),0,0)&&hrdbf_app_recno()==1);
 hrdbf_app_ordselect(3);assert(hrdbf_app_seek(S(""),0,0)&&hrdbf_app_recno()==4);
 hrdbf_app_close();
 return 0;
}
