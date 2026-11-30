PROCEDURE Main()
   LOCAL blk := {| k | k + 1 }, i := 4
   ? Eval( blk, 5 ), Eval( blk, i ), Eval( {| a, b | a * b }, 6, 7 )
RETURN
