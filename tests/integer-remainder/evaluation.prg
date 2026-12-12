PROC Main()
   LOCAL residue := LeftSide() % RightSide()
   ? residue, ValType(residue), Str(residue, 8, 2), 11 % 4
RETURN
STATIC FUNCTION LeftSide()
   ? "left effect"
RETURN 9007199254740997
STATIC FUNCTION RightSide()
   ? "right effect"
RETURN -3
