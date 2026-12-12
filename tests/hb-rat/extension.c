#ifdef ORACLE_WRAP
void __wrap_HB_FUN_HB_RAT(void)
#else
#include "hbhbr.h"
void HBHBR_FN_HB_RAT(void)
#endif
{
    hb_retnl(400 + hb_parnl(1));
}
