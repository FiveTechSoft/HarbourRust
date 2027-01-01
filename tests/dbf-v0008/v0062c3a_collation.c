#include "../../runtime/hrdbf_collation.h"
#include <assert.h>
#include <stdio.h>
int main(void){
 unsigned cps[]={437,850,1252}; unsigned i,j,k; int r=99;
 unsigned char chars[]={ 'a',0xe1,'n',0xf1,'o','z' }, enc[3][6];
 int weights[]={0,0,1,2,3,4};
 for(i=0;i<3;i++)assert(hrdbf_cp_convert(chars,enc[i],6,1252,cps[i]));
 for(i=0;i<3;i++)for(j=0;j<3;j++)for(k=0;k<36;k++){
 unsigned a=k/6,b=k%6;
 assert(hrdbf_es_compare(enc[i]+a,1,cps[i],enc[j]+b,1,cps[j],&r));
 assert(r==(weights[a]<weights[b]?-1:weights[a]>weights[b]?1:0));
 }
 assert(hrdbf_es_compare((const unsigned char*)"A",1,437,(const unsigned char*)"a",1,850,&r)&&r==0);
 assert(hrdbf_es_compare((const unsigned char*)"a",1,437,(const unsigned char*)"ab",2,850,&r)&&r==-1);
 r=99;assert(!hrdbf_es_compare((const unsigned char*)"\x81",1,1252,(const unsigned char*)"a",1,850,&r)&&r==99);
 assert(!hrdbf_es_compare(NULL,0,0,NULL,0,850,&r)&&r==99);
 puts("V0062C3A PASS");return 0;
}
