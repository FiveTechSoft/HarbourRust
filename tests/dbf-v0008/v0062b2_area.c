#include "../../runtime/hrdbf_codepage_area.h"
#include <assert.h>
#include <stdio.h>
#include <string.h>
int main(void){
 unsigned char b[69]={0},out[2]={0},win[]={0xf1},bad[]={0x80}; hrdbf_area a;
 b[0]=3;b[4]=1;b[8]=65;b[10]=3;b[29]=2;b[32]='X';b[43]='C';b[48]=2;b[64]=13;b[65]=' ';b[66]=0xa4;b[67]=' ';b[68]=26;
 assert(hrdbf_open(&a,b,sizeof b)==HRDBF_OK);assert(hrdbf_top(&a)==HRDBF_OK);
 assert(hrdbf_area_codepage(&a)==850);
 assert(hrdbf_area_get_char_cp(&a,1,1252,out,2)==HRDBF_OK && out[0]==0xf1 && out[1]==' ');
 assert(hrdbf_area_encode_char_cp(&a,1,1252,win,1,out,2)==HRDBF_OK && out[0]==0xa4);
 assert(hrdbf_area_encode_char_cp(&a,1,1252,bad,1,out,2)==HRDBF_DATA && out[0]==0xa4);
 assert(b[66]==0xa4);hrdbf_close(&a);assert(!hrdbf_area_codepage(&a));
 b[29]=0;assert(hrdbf_open(&a,b,sizeof b)==HRDBF_OK);assert(hrdbf_top(&a)==HRDBF_OK);
 assert(hrdbf_area_get_char_cp(&a,1,1252,out,2)==HRDBF_DATA && out[0]==0xa4);
 puts("V0062B2A PASS");return 0;
}
