#ifdef ORACLE_WRAP
void __wrap_HB_FUN_POSIX_GETPID(void)
#else
#include "hbhbr.h"
void HBHBR_FN_POSIX_GETPID(void)
#endif
{
    hb_retnl(760 + hb_parnl(1));
}
