#include "hbclass.ch" /* class declarations in both front ends */
PROC Main()
   LOCAL object := TSample():New()
   ? object:RunTest()
RETURN
CLASS TSample
   METHOD RunTest()
ENDCLASS
METHOD RunTest() CLASS TSample
   FIELD country
   MEMVAR observed
RETURN 17
