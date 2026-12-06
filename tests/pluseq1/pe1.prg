PROCEDURE Main()
   LOCAL b := {|n| n += 2, n }
   ? Eval( b, 5 )
   RETURN
