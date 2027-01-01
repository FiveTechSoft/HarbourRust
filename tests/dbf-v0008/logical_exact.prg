// Dynamic class property against a logical literal in both orders.
#include "hbclass.ch"

CLASS TLogicalProbe
   DATA lFlag INIT .T.
   METHOD Check()
ENDCLASS

METHOD Check() CLASS TLogicalProbe
   ? ::lFlag == .T.
   ? .F. == ::lFlag
   ::lFlag := .F.
   ? ::lFlag == .T.
   ? .F. == ::lFlag
RETURN NIL

FUNCTION Main()
   LOCAL oProbe := TLogicalProbe():New()
   oProbe:Check()
RETURN NIL
