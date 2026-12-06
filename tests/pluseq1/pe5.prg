PROCEDURE Main()
   LOCAL t := 0
   AEval( { 1, 2, 3 }, {|e| t += e } )
   ? t
   RETURN
