#include "../../runtime/hrdbf_codepage.h"
#include <assert.h>
#include <stdio.h>
#include <string.h>
int main(void) {
 unsigned char out[6], bad[]={0x81}, euro[]={0x80};
 unsigned char dos[]={0xa0,0x82,0xa1,0xa2,0xa3,0xa4};
 unsigned char win[]={0xe1,0xe9,0xed,0xf3,0xfa,0xf1};
 assert(hrdbf_codepage_ldid(1)==437 && hrdbf_codepage_ldid(2)==850 && hrdbf_codepage_ldid(3)==1252 && !hrdbf_codepage_ldid(0));
 assert(hrdbf_cp_convert(dos,out,6,437,1252)&&!memcmp(out,win,6));
 assert(hrdbf_cp_convert(win,out,6,1252,850)&&!memcmp(out,dos,6));
 assert(hrdbf_cp_convert(out,out,6,850,1252)&&!memcmp(out,win,6));
 assert(!hrdbf_cp_convert(bad,out,1,1252,850)&&!memcmp(out,win,6));
 assert(!hrdbf_cp_convert(euro,out,1,1252,437)&&!memcmp(out,win,6));
 assert(!hrdbf_cp_convert(win,out,6,0,850)&&!memcmp(out,win,6));
 puts("V0062B1 PASS"); return 0;
}
