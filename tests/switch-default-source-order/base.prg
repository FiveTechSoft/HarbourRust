PROCEDURE Main()
  Show( 1 )
  Show( 2 )
  Show( 0 )
  RETURN
PROCEDURE Show( k )
  LOCAL n := 0
  IF k == 1
    n := 1
  ELSEIF k == 2
    n := 2
  ENDIF
  ? n
  SWITCH n
  CASE 1
    ? "one"
  OTHERWISE
    ? "default"
  CASE 2
    ? "two"
  ENDSWITCH
  ? "done"
  RETURN
