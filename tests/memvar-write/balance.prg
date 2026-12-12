PROC Main()
   LOCAL counter
   FOR counter := 1 TO 149
      SetTemporary(counter)
   NEXT
   ? __mvExist("memo")
RETURN
STATIC PROC SetTemporary(counter)
   LOCAL chunk := Chr(0) + Replicate("turn", counter)
   M->memo := chunk
   M->memo := "reset"
   MEMVAR->memo := NIL
RETURN
