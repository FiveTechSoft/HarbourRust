PROCEDURE Main()
LOCAL v, cb := {|| v }
v := "x"
HB_SYMBOL_UNUSED( v )
? Eval( cb )
RETURN
