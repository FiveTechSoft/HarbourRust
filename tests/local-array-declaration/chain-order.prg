procedure MAIN ( )
 LOCAL stamp := 0, grid[SizeSeed( @stamp, 2 )][SizeSeed( @stamp, 3 )]
 ? stamp, Len( grid ), Len( grid[1] )
 RETURN
FUNCTION SizeSeed( stamp, n )
 stamp := stamp * 10 + n
 RETURN n
