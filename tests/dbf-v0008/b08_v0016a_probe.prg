// Harbour 3.0 oracle only. Isolate a single bag/tag in each process.
// No change to native runtime or application code.
REQUEST DBFNTX, DBFCDX
// Explicitly retain functions used through the macro evaluator in index keys.
REQUEST UPPER, LOWER, LEFT, RIGHT, SUBSTR, DTOS, DELETED
FUNCTION Main( cRDD, cOrder )
   LOCAL oErr
   ErrorBlock( {|e| Break(e)} )
   BEGIN SEQUENCE
      ? "TRACE OPEN", cRDD, cOrder
      IF cRDD == "NTX"
         dbUseArea(.T., "DBFNTX", "ntx.dbf", "DATA", .F., .T.)
         ? "TRACE ADD", cOrder
         OrdListAdd(cOrder + ".ntx")
      ELSE
         dbUseArea(.T., "DBFCDX", "cdx.dbf", "DATA", .F., .T.)
         ? "TRACE FOCUS", cOrder
         OrdSetFocus(cOrder)
      ENDIF
      ? "TRACE ORDER"
      ? "TRACE TOP"
      dbGoTop()
      ? "RESULT", RecNo()
      DO CASE
      CASE cOrder == "live" .OR. cOrder == "ALIVE"
         dbSkip(1)
         ? "RESULT", RecNo()
         dbSkip(1)
         ? "RESULT", Eof()
         ? "TRACE SEEK"
         ? "RESULT", dbSeek("A     AA20260102")
      CASE cOrder == "slice" .OR. cOrder == "BSLICE"
         dbSkip(3)
         ? "RESULT", RecNo()
         dbSkip(1)
         ? "RESULT", Eof()
      OTHERWISE
         dbSkip(1)
         ? "RESULT", Eof()
      ENDCASE
      ? "TRACE CLOSE"
      dbCloseArea()
      ? "TRACE DONE"
   RECOVER USING oErr
      ? "HARBOUR ERROR", oErr:SubSystem, oErr:GenCode, oErr:SubCode
      ? "DESCRIPTION", oErr:Description
      ? "OPERATION", oErr:Operation
      ? "FILENAME", oErr:FileName
      ErrorLevel(1)
   END SEQUENCE
RETURN NIL
