DESCEND1: Descend(number) width.

Before: a Descend result needing more than 13 printed characters came out as 13 asterisks. The oracle prints it in 23 columns. Measured rule (grids in this directory, fresh oracle captures): 13 columns normally; 23 when the result is below -999999999 or above 9999999999 (strict, so -999999999 and 9999999999 themselves stay at 13; fractions count: -999999999.4 is wide). Seen through ?, Str, Transform, assignment and arithmetic contexts (ctx_*).
grid68: 68 values, 1 to 17 digits, both signs, with and without .5. boundary: values around both limits.
Declared gap: Descend(empty date) gives 3510780 here and 5231808 in the oracle (date option B, julian ints, parked). date_empty.ours pins it.
Beyond 17 digits the existing double digit gap (>= 2^53) applies.
Run: bash tests/descend1/check.sh ./hbc
