FUNCTION __hbc_aidx(x)
RETURN x * 100
FUNCTION F()
   LOCAL a := {7, 8, 9}
RETURN a
FUNCTION Main()
   ? __hbc_aidx(2)
   ? F()[2]
   ? F()[3] + __hbc_aidx(1)
RETURN NIL
