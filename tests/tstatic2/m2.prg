THREAD STATIC tag := "x"
PROCEDURE Main()
   ? Join2()
   ? Join2()
RETURN
FUNCTION Join2()
   tag := tag + "y"
RETURN tag
