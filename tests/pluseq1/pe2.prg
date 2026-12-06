PROCEDURE Main()
   LOCAL b := {|n| n -= 1, n * 10 }
   ? Eval( b, 5 )
   RETURN
