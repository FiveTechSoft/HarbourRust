PROCEDURE Main()
   dbUseArea(.T.,"DBFNTX","mm.dbf","W",.F.,.T.)
   ? ValType(TAG)
   ? ValType(ID)
   ? ValType(NOTE)
   dbGoTop()
   DO WHILE !Eof()
      ? RecNo(), ValType( NOTE ), Empty( NOTE ), ValType( ID ), ValType( TAG ), "|"
      dbSkip()
   ENDDO
   dbCloseArea()
RETURN
