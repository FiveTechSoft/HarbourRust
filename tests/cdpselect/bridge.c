#ifdef CDP_ORACLE
void __wrap_HB_FUN_HB_CDPSELECT(void)
#else
#include "hbhbr.h"
void HBHBR_FN_HB_CDPSELECT(void)
#endif
{
    hb_retc(hb_parclen(1) == 2 ? "EN-from-C" : "unexpected argument");
}
