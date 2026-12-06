PROCEDURE Main()
   ? SideA()
   ? SideB()
   ? SideA()
RETURN
FUNCTION SideA()
   THREAD STATIC na := 10
   na := na + 1
RETURN na
FUNCTION SideB()
   THREAD STATIC nb := 20
   nb := nb + 2
RETURN nb
