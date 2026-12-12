#ifdef ORACLE_WRAP
void __wrap_HB_FUN_FT_SLEEP(void)
#else
#include "hbhbr.h"
void HBHBR_FN_FT_SLEEP(void)
#endif
{
    hb_retnl(240 + hb_parnl(1));
}
