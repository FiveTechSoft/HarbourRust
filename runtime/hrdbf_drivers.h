/* Own MIT. Restricted driver identifiers shared by the native and bridge adapters.
 * Mode 0=DBFNTX, 1=DBFCDX, 2=default; -1 denotes an unsupported name. */
#ifndef HRDBF_DRIVERS_H
#define HRDBF_DRIVERS_H
#include <stddef.h>
static int hrdbf_driver_mode(const unsigned char *name,size_t len)
{
 const char *ntx="DBFNTX",*cdx="DBFCDX";
 size_t i;int n=1,c=1;
 if(!len)return 2;
 if(!name||len!=6)return -1;
 for(i=0;i<6;i++){
  unsigned char ch=name[i];
  if(ch>='a'&&ch<='z')ch=(unsigned char)(ch-'a'+'A');
  if(ch!=(unsigned char)ntx[i])n=0;
  if(ch!=(unsigned char)cdx[i])c=0;
 }
 return n?0:c?1:-1;
}
#endif
