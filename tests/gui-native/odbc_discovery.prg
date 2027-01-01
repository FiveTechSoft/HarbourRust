// No server connection, login or database changes.
FUNCTION Main()
   LOCAL aDrivers := ODBCDrivers()
   LOCAL aSources := ODBCDataSources()
   LOCAL n := 0, i := 0, cName := ""
   IF ValType(aDrivers) == "A"
      ? "Controladores (array):", Len(aDrivers)
   ELSE
      ? "No se pudieron enumerar los controladores."
   ENDIF
   IF ValType(aSources) == "A"
      ? "DSN (array):", Len(aSources)
   ELSE
      ? "No se pudieron enumerar los DSN."
   ENDIF
   n := Int(ODBCDriverCount())
   ? "Controladores disponibles:", n
   FOR i := 1 TO n
      cName := HB_CStr(ODBCDriverName(i))
      ? cName
   NEXT
   n := Int(ODBCDataSourceCount())
   ? "DSN registrados:", n
   FOR i := 1 TO n
      cName := HB_CStr(ODBCDataSourceName(i))
      ? cName
   NEXT
RETURN NIL
