#ifndef HRDBF_COLLATION_H
#define HRDBF_COLLATION_H
#include "hrdbf_codepage.h"
/* Spanish modern alphabet, primary weights only. Not a persisted index format.
 * Unknown codepages/undefined bytes are rejected before comparing. */
static inline unsigned hrdbf_es_weight(unsigned u) {
 if(u>=65&&u<=90) u+=32;
 switch(u){
 case 0xc1: case 0xe1: u='a'; break;
 case 0xc9: case 0xe9: u='e'; break;
 case 0xcd: case 0xed: u='i'; break;
 case 0xd3: case 0xf3: u='o'; break;
 case 0xda: case 0xfa: case 0xdc: case 0xfc: u='u'; break;
 case 0xd1: case 0xf1: return 2u*'n'+1;
 }
 return 2*u;
}
static inline int hrdbf_es_compare(const unsigned char *a,size_t na,unsigned ca,
 const unsigned char *b,size_t nb,unsigned cb,int *result){
 const uint16_t *ta=hrdbf_cp_table(ca),*tb=hrdbf_cp_table(cb);
 size_t i; int r=0; unsigned x,y;
 if(!ta||!tb||!result||(!a&&na)||(!b&&nb))return 0;
 for(i=0;i<na;i++)if(a[i]>=128&&ta[a[i]-128]==65535)return 0;
 for(i=0;i<nb;i++)if(b[i]>=128&&tb[b[i]-128]==65535)return 0;
 for(i=0;i<na&&i<nb;i++){
 x=hrdbf_es_weight(a[i]<128?a[i]:ta[a[i]-128]);
 y=hrdbf_es_weight(b[i]<128?b[i]:tb[b[i]-128]);
 if(x!=y){r=x<y?-1:1;break;}
 }
 if(!r)r=na<nb?-1:na>nb?1:0;
 *result=r;return 1;
}
#endif
