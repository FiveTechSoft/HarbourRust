// Windows integration probe: retained ADO Field tracks the current row.
// Uses a disconnected recordset, no DSN, credentials or DB writes.
FUNCTION Main()
   LOCAL rs, fs, fld
   LOCAL aFields := Array(128), nField := 0, nFirst := 0, nSecond := 0
   rs := CreateObject("ADODB.Recordset")
   IF rs == NIL
      MsgStop("FAIL Fix08a: ADODB.Recordset")
      RETURN 1
   ENDIF
   fs := ComGet(rs,"Fields")
   IF fs == NIL
      ComRelease(rs)
      MsgStop("FAIL Fix08a: Fields")
      RETURN 1
   ENDIF
   ComCall(fs,"Append","test_value",3)
   ComSet(rs,"CursorLocation",3)
   ComSet(rs,"CursorType",3)
   ComSet(rs,"LockType",3)
   ComCall(rs,"Open")
   IF Int(ComGet(rs,"State")) != 1
      ComRelease(fs)
      ComRelease(rs)
      MsgStop("FAIL Fix08a: Open disconnected recordset")
      RETURN 1
   ENDIF
   fld := ComGet(fs,"Item",0)
   IF fld == NIL
      ComRelease(fs)
      ComCall(rs,"Close")
      ComRelease(rs)
      MsgStop("FAIL Fix08a: Field")
      RETURN 1
   ENDIF
   aFields[1] := Int(fld)
   nField := Int(aFields[1])
   ComCall(rs,"AddNew")
   ComSet(nField,"Value",11)
   ComCall(rs,"Update")
   ComCall(rs,"AddNew")
   ComSet(nField,"Value",22)
   ComCall(rs,"Update")
   ComCall(rs,"MoveFirst")
   nFirst := Int(ComGet(nField,"Value"))
   ComCall(rs,"MoveNext")
   nSecond := Int(ComGet(nField,"Value"))
   ComRelease(nField)
   ComRelease(fs)
   ComCall(rs,"Close")
   ComRelease(rs)
   IF nFirst == 11 .AND. nSecond == 22
      MsgInfo("PASS Fix08a: Field cache, cursor y liberacion")
      RETURN 0
   ENDIF
   MsgStop("FAIL Fix08a: Field no sigue al cursor")
RETURN 1
