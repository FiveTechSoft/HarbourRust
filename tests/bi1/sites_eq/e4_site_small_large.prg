FUNCTION Id( x )
RETURN x
PROCEDURE Main()
   LOCAL a := { 4000000000000001, 7 }, h := { "k" => 1000000000000003 }
   LOCAL x := 3, y := 4000000000000001, z := -5, t
   // site 23723: array element compound
   a[1] *= x;  ? a[1]
   a[2] := 1000000000000003;  a[2] *= x;  ? a[2]
   a[2] := -1000000000000003;  a[2] *= z;  ? a[2]
   // site imm rhs
   ? y * 3, y * -3, 3 * y
   // site scalar slot rhs
   t := y * x;  ? t, t + 1
   t := x * y;  ? t, t + 1
   // generic site: call on the rhs
   t := y * Id( 3 );  ? t
   t := Id( 3 ) * y;  ? t
   // Dyn*Dyn site
   ? h["k"] * x, x * h["k"], h["k"] * z
   // boundary: exactly -2^63 and +2^63-ish
   t := 4294967296 * -2147483648;  ? t
   x := 4294967296; z := -2147483648
   t := x * z;  ? t
   t := z * x;  ? t
   x := 2147483648; z := -4294967296
   t := x * z;  ? t, t + 1
   x := 4294967297; z := -2147483647
   t := x * z;  ? t, t - 1
RETURN
