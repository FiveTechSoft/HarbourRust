// HarbourBuilder TDatabase pattern (FiveTech Software, MIT).
// Native HarbourRust ADO/ODBC adapter. Upstream TMySQL uses HBMYSQL_*,
// not ADO; keep the same ownership/Close/IsConnected pattern here.
#include "hbclass.ch"

CLASS TDatabase
   DATA pHandle INIT 0
   METHOD New() CONSTRUCTOR
   METHOD IsConnected() INLINE Int(::pHandle) != 0
ENDCLASS

METHOD New() CLASS TDatabase
RETURN Self

#ifndef HR_DBF_ONLY
CLASS TADOConnection FROM TDatabase
   METHOD OpenConnection(cConn)
   METHOD Adopt(nHandle)
   METHOD Detach()
   METHOD Close()
#ifdef HR_DATASOURCE_UNIVERSAL
   METHOD SnapshotQuery(cSQL,nLimit)
#endif
ENDCLASS

// Return 1 on success; negative status identifies the original error path.
METHOD OpenConnection(cConn) CLASS TADOConnection
   LOCAL oDb, vState
   ::Close()
   oDb := CreateObject("ADODB.Connection")
   IF oDb == NIL
      RETURN -1
   ENDIF
   ComSet(oDb,"ConnectionTimeout",10)
   ComSet(oDb,"CommandTimeout",15)
   ComCall(oDb,"Open",cConn)
   vState := ComGet(oDb,"State")
   IF vState == NIL
      ComRelease(oDb)
      RETURN -2
   ENDIF
   IF Int(vState) != 1
      ComRelease(oDb)
      RETURN -3
   ENDIF
   ::pHandle := Int(oDb)
RETURN 1

METHOD Adopt(nHandle) CLASS TADOConnection
   IF Int(::pHandle) == Int(nHandle)
      RETURN 0
   ENDIF
   ::Close()
   ::pHandle := Int(nHandle)
RETURN 0

METHOD Detach() CLASS TADOConnection
   LOCAL nHandle := Int(::pHandle)
   ::pHandle := 0
RETURN nHandle

METHOD Close() CLASS TADOConnection
   LOCAL nHandle := Int(::pHandle)
   ::pHandle := 0
   IF nHandle != 0
      ComCall(nHandle,"Close")
      ComRelease(nHandle)
   ENDIF
RETURN 0

#ifdef HR_DATASOURCE_UNIVERSAL
// Connection owns the query recordset; the snapshot has no COM handles.
METHOD SnapshotQuery(cSQL,nLimit) CLASS TADOConnection
   LOCAL rs, cData := HB_CStr("")
   IF !::IsConnected() .OR. nLimit < 1 .OR. nLimit > 10000
      RETURN ""
   ENDIF
   IF Upper(SubStr(AllTrim(HB_CStr(cSQL)),1,7)) != "SELECT "
      RETURN ""
   ENDIF
   rs := ComCall(Int(::pHandle),"Execute",HB_CStr(cSQL))
   IF rs == NIL
      RETURN ""
   ENDIF
   cData := HrADOSnapshot(rs,Int(nLimit))
   ComCall(rs,"Close")
   ComRelease(rs)
RETURN cData
#endif

#endif
