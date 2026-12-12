procedure MAIN ( )
 LOCAL cube[2][3][2]
 ? Len( cube ), Len( cube[1] ), Len( cube[1][1] )
 cube[2][3][1] := 42
 cube[1][2][2] := 5
 ? cube[2][3][1], cube[1][2][2], cube[1][1][1]
 RETURN
