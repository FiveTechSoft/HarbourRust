PROCEDURE Main()
   LOCAL b := {|s| s += "!" }
   ? Eval( b, "hey" )
   RETURN
