PROC Main()
   ? __mvExist("unborn")
   Writer()
   ? __mvExist("unborn")
RETURN
STATIC PROC Writer()
   M->unborn := 43
   ? __mvExist("unborn"), M->unborn
RETURN
