FUNCTION helper()
LOCAL t
t := "helper-tag"
HB_SYMBOL_UNUSED( t )
OutStd( "H" )
RETURN 1
PROCEDURE Main()
LOCAL v
v := "main-tag"
HB_SYMBOL_UNUSED( v )
OutStd( "M" )
? helper()
RETURN
