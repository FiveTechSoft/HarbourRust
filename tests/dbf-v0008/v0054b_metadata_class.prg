#include "dbinfo.ch"
#include "dbstruct.ch"
FUNCTION Main()
   LOCAL oFirst := TDBFTable():New()
   LOCAL oSecond := TDBFTable():New()
   oFirst:cFileName := "first.dbf"
   oFirst:cAlias := "FIRST"
   oFirst:cRDD := "DBFNTX"
   oSecond:cFileName := "second.dbf"
   oSecond:cAlias := "SECOND"
   oSecond:cRDD := "DBFCDX"
   ? "OPEN", oFirst:Open(), oSecond:Open()
   oFirst:GoTo(2)
   dbSelectArea(2)
   ? "CLASS", oFirst:DbFieldInfo(DBS_NAME,2), oFirst:DbRecordInfo(DBRI_DELETED), oFirst:RecSize(), Select(), oFirst:RecNo()
   ? "EXPLICIT", oFirst:DbRecordInfo(DBRI_DELETED,1), oSecond:DbRecordInfo(DBRI_DELETED,NIL), Select()
   oFirst:Close()
   ? "CLOSED", oFirst:DbFieldInfo(DBS_NAME,2)==NIL, oFirst:DbRecordInfo(DBRI_DELETED)==NIL, oFirst:RecSize(), Select()
   oSecond:Close()
RETURN NIL
