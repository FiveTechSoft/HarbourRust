PROCEDURE Main()
LOCAL unused_s, unused_i, live := "x"
live += "y"
OutStd( "1" )
unused_s := "tag"
OutErr( "2" )
unused_i := 45
HB_SYMBOL_UNUSED( unused_s )
HB_SYMBOL_UNUSED( unused_i )
OutStd( live )
RETURN
