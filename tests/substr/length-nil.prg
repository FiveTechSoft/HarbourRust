function Main()
local r
BEGIN SEQUENCE WITH {|e| Break(e)}
   r := SubStr("ABC",1,NIL)
   ? "value", ValType(r), "[" + r + "]"
RECOVER USING r
   ? "caught"
END SEQUENCE
? "after"
return nil
