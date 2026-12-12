#include "hbclass.ch" // Standard class declarations for the method-only fixture.
CLASS UnitProbe
   METHOD Read()
ENDCLASS
METHOD Read() CLASS UnitProbe
   RETURN 19
