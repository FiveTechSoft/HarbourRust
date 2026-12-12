#ifdef ORACLE_WRAP
void __wrap_HB_FUN_FT_SETDATE(void)
#else
#include "hbhbr.h"
void HBHBR_FN_FT_SETDATE(void)
#endif
{
    hb_retnl(220 + hb_parnl(1));
}
