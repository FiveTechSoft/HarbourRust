#ifdef GTINFO_ORACLE
void __wrap_HB_FUN_HB_GTINFO(void)
#else
#include "hbhbr.h"
void HBHBR_FN_HB_GTINFO(void)
#endif
{
    hb_retnl(hb_parnl(1) + 741);
}
