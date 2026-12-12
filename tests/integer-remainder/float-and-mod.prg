PROC Main()
   LOCAL left := -11.25
   LOCAL right := 4.0
   LOCAL residue
   LOCAL normalized
   SET DECIMALS TO 5
   residue := left % right
   normalized := Mod(left, right)
   ? (residue == -3.25), (normalized == 0.75)
   ? "[" + Str(residue, 10, 2) + "]", "[" + Str(normalized, 10, 2) + "]"
   ? "[" + Str(residue) + "]", "[" + Str(normalized) + "]"
   ? residue, normalized
   ? -11.25 % 4.0, Mod(-11.25, 4.0)
   SET DECIMALS TO 3
   ? residue, normalized
   ? left % right, Mod(left, right)
   SET FIXED ON
   ? residue, normalized
RETURN
