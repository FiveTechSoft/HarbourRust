#command DECLSTAT <x> => STATIC <x>
DECLSTAT uC
PROCEDURE C_Show()
   uC := "mac"
   ? ValType( uC ), "[" + uC + "]"
   RETURN
