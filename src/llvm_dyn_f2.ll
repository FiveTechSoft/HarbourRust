; SPDX-License-Identifier: MIT
; Compare two integers without losing low bits. For mixed/promoted
; operands compare their ordinary binary64 numeric values.
define internal i1 @f2_lt(%f1_cell %a, %f1_cell %b) {
entry:
  %x = extractvalue %f1_cell %a, 0
  %y = extractvalue %f1_cell %b, 0
  %xf = extractvalue %f1_cell %a, 2
  %yf = extractvalue %f1_cell %b, 2
  %mixed = or i1 %xf, %yf
  br i1 %mixed, label %binary64, label %integer
integer:
  %i = icmp slt i64 %x, %y
  ret i1 %i
binary64:
  %xi = sitofp i64 %x to double
  %yi = sitofp i64 %y to double
  %xd = bitcast i64 %x to double
  %yd = bitcast i64 %y to double
  %lhs = select i1 %xf, double %xd, double %xi
  %rhs = select i1 %yf, double %yd, double %yi
  %ordered = fcmp olt double %lhs, %rhs
  ret i1 %ordered
}
