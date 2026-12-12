#ifdef ORACLE_WRAP
void __wrap_HB_FUN_FT_SETTIME(void)
#else
#include "hbhbr.h"
void HBHBR_FN_FT_SETTIME(void)
#endif
{
    hb_retnl(360 + hb_parnl(1));
}
