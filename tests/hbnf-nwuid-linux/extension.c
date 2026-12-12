#ifdef ORACLE_WRAP
void __wrap_HB_FUN_FT_NWUID(void)
#else
#include "hbhbr.h"
void HBHBR_FN_FT_NWUID(void)
#endif
{
    hb_retnl(205 + hb_parnl(1));
}
