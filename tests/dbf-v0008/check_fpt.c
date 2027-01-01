#include <assert.h>
#include <stdio.h>
#include <string.h>
#include "hrdbf_file.h"
#include "hrdbf_write.h"
int main(int argc,char **argv){
 hrdbf_file f={0};hrdbf_value v;assert(argc==5);
 assert(hrdbf_file_open(&f,argv[1],0)==HRDBF_OK);
 assert(hrdbf_get(&f.area,1,&v)==HRDBF_OK && v.len==5 && !memcmp(v.text,"A\032BCD",5));
 assert(hrdbf_skip(&f.area,1)==HRDBF_OK);
 assert(hrdbf_get(&f.area,1,&v)==HRDBF_OK && v.len==0);
 assert(hrdbf_file_close(&f)==HRDBF_OK);
 assert(hrdbf_file_open(&f,argv[1],1)==HRDBF_OK);
 {uint32_t b,n;unsigned char text[700];memset(text,'X',sizeof text);text[5]=26;
 assert(hrdbf_file_write_memo(&f,text,sizeof text,&b)==HRDBF_OK);
 assert(hrdbf_write_memo_ptr(f.owned+f.area.header,&f.area.fields[0],b)==HRDBF_OK);
 assert(hrdbf_file_write_record(&f,1)==HRDBF_OK);
 assert(hrdbf_file_append(&f,&n)==HRDBF_OK&&n==3);
 assert(hrdbf_get(&f.area,1,&v)==HRDBF_OK&&v.len==0);
 assert(hrdbf_file_close(&f)==HRDBF_OK);
 assert(hrdbf_file_open(&f,argv[1],0)==HRDBF_OK);
 assert(hrdbf_get(&f.area,1,&v)==HRDBF_OK&&v.len==700&&!memcmp(v.text,text,700));
 assert(hrdbf_file_close(&f)==HRDBF_OK);
 assert(hrdbf_file_open(&f,argv[1],1)==HRDBF_OK);
 assert(hrdbf_write_memo_ptr(f.owned+f.area.header,&f.area.fields[0],0)==HRDBF_OK);
 assert(hrdbf_file_write_record(&f,1)==HRDBF_OK);
 assert(hrdbf_file_close(&f)==HRDBF_OK);
 assert(hrdbf_file_open(&f,argv[1],0)==HRDBF_OK);
 assert(hrdbf_get(&f.area,1,&v)==HRDBF_OK&&v.len==0);
 assert(hrdbf_file_close(&f)==HRDBF_OK); }
 assert(hrdbf_file_open(&f,argv[2],0)!=HRDBF_OK);
 assert(hrdbf_file_open(&f,argv[3],0)!=HRDBF_OK);
 assert(hrdbf_file_open(&f,argv[4],0)==HRDBF_OK);
 assert(hrdbf_get(&f.area,1,&v)==HRDBF_OK && v.len==3 && !memcmp(v.text,"DBT",3));
 assert(hrdbf_file_close(&f)==HRDBF_OK);puts("FPT/DBT OK");return 0;
}
