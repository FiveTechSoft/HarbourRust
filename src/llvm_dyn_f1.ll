; SPDX-License-Identifier: MIT
; Numeric cell: integer or binary64 bits, field width (0 means derive
; from a promoted value), and a binary64 tag. No address is in the cell.
%f1_cell = type { i64, i8, i1 }

declare {i64, i1} @llvm.sadd.with.overflow.i64(i64, i64)
declare {i64, i1} @llvm.ssub.with.overflow.i64(i64, i64)
declare double @llvm.fabs.f64(double)
declare void @rt_console_begin()
declare void @rt_console_end()
declare void @rt_nl()
declare void @rt_str(ptr, i64)
@hbc_trace_top = external dso_local global ptr
@f1_stars = private constant [20 x i8] c"********************"

; Scalar operands stay exact until the signed i64 operation overflows.
define internal %f1_cell @f1_addsub(%f1_cell %a, %f1_cell %b, i1 %sub) {
entry:
  %ai = extractvalue %f1_cell %a, 0
  %bi = extractvalue %f1_cell %b, 0
  %at = extractvalue %f1_cell %a, 2
  %bt = extractvalue %f1_cell %b, 2
  %any_float = or i1 %at, %bt
  br i1 %any_float, label %promote, label %ints
ints:
  %add = call {i64, i1} @llvm.sadd.with.overflow.i64(i64 %ai, i64 %bi)
  %diff = call {i64, i1} @llvm.ssub.with.overflow.i64(i64 %ai, i64 %bi)
  %ao = extractvalue {i64, i1} %add, 1
  %bo = extractvalue {i64, i1} %diff, 1
  %overflow = select i1 %sub, i1 %bo, i1 %ao
  br i1 %overflow, label %promote, label %exact
exact:
  %ar = extractvalue {i64, i1} %add, 0
  %br = extractvalue {i64, i1} %diff, 0
  %n = select i1 %sub, i64 %br, i64 %ar
  %small_neg = icmp sge i64 %n, -999999999
  %small_pos = icmp sle i64 %n, 9999999999
  %small = and i1 %small_neg, %small_pos
  %width = select i1 %small, i8 10, i8 20
  %iv = insertvalue %f1_cell zeroinitializer, i64 %n, 0
  %iw = insertvalue %f1_cell %iv, i8 %width, 1
  ret %f1_cell %iw
promote:
  %af = sitofp i64 %ai to double
  %bf = sitofp i64 %bi to double
  %abits = bitcast i64 %ai to double
  %bbits = bitcast i64 %bi to double
  %lhs = select i1 %at, double %abits, double %af
  %rhs = select i1 %bt, double %bbits, double %bf
  %sum = fadd double %lhs, %rhs
  %delta = fsub double %lhs, %rhs
  %v = select i1 %sub, double %delta, double %sum
  %bits = bitcast double %v to i64
  %fv = insertvalue %f1_cell {i64 0, i8 0, i1 true}, i64 %bits, 0
  ret %f1_cell %fv
}

; Observed decimal image for the bounded integer-derived binary64 subset.
; Repeated binary64 divisions recover one decimal position at a time. The
; first position omitted from the sixteen-digit image determines the carry.
; The caller admits [1e15, 1e20), so each division result is finite,
; nonnegative and below 2^64 before conversion to its integral part.
; This is deliberately kept separate from the scalar/native formatters.
define internal {i64, i64} @f1_float_digits(double %mag) {
entry:
  br label %extract
extract:
  %x = phi double [%mag, %entry], [%whole, %extract]
  %count = phi i64 [0, %entry], [%count1, %extract]
  %q = fdiv double %x, 1.000000e+01
  %qi = fptoui double %q to i64
  %whole = uitofp i64 %qi to double
  %count1 = add i64 %count, 1
  %more = fcmp oge double %whole, 1.000000e+00
  br i1 %more, label %extract, label %encode
encode:
  ; At exactly sixteen positions, keep every digit but still apply the
  ; last-significant-position rule to the units digit. No carry digit exists.
  %drop = sub i64 %count1, 16
  br label %encode_loop
encode_loop:
  %n = phi double [%mag, %encode], [%w, %encode_loop]
  %pos = phi i64 [0, %encode], [%pos1, %encode_loop]
  %place = phi i64 [1, %encode], [%place1, %encode_loop]
  %acc = phi i64 [0, %encode], [%acc1, %encode_loop]
  %scale = phi i64 [1, %encode], [%scale1, %encode_loop]
  %d = fdiv double %n, 1.000000e+01
  %di = fptoui double %d to i64
  %w = uitofp i64 %di to double
  %fraction = fsub double %d, %w
  %digit = fmul double %fraction, 1.000000e+01
  %nearest = fadd double %digit, 5.000000e-01
  ; At the last kept position, a small offset on the quotient models the
  ; observed binary64 boundary. Adding it after extracting the fraction
  ; gives different results on opposite sides of a quotient binade.
  %nudged = fadd double %d, 1.000000e-02
  %last_fraction = fsub double %nudged, %w
  %last_digit = fmul double %last_fraction, 1.000000e+01
  %above_cut = icmp ugt i64 %pos, %drop
  %as_digit = select i1 %above_cut, double %nearest, double %last_digit
  %whole_digit = fptoui double %as_digit to i64
  %term = mul i64 %whole_digit, %place
  %carry_pos = add i64 %pos, 1
  %is_discarded = icmp ult i64 %pos, %drop
  %round_pos = icmp eq i64 %carry_pos, %drop
  %round_up = fcmp oge double %digit, 5.000000e+00
  %carry = and i1 %round_pos, %round_up
  %carry64 = zext i1 %carry to i64
  %increment = select i1 %is_discarded, i64 %carry64, i64 %term
  %acc1 = add i64 %acc, %increment
  %next_place = mul i64 %place, 10
  %place1 = select i1 %is_discarded, i64 %place, i64 %next_place
  %next_scale = mul i64 %scale, 10
  %scale1 = select i1 %is_discarded, i64 %next_scale, i64 %scale
  %pos1 = add i64 %pos, 1
  %done = icmp eq i64 %pos1, %count1
  br i1 %done, label %return, label %encode_loop
return:
  %res0 = insertvalue {i64,i64} zeroinitializer, i64 %acc1, 0
  %res = insertvalue {i64,i64} %res0, i64 %scale1, 1
  ret {i64,i64} %res
}

define internal void @f1_print(%f1_cell %v) {
entry:
  %buf = alloca [20 x i8], align 8
  %bits = extractvalue %f1_cell %v, 0
  %w = extractvalue %f1_cell %v, 1
  %floating = extractvalue %f1_cell %v, 2
  %isneg = icmp slt i64 %bits, 0
  br i1 %floating, label %float, label %integer
integer:
  %width_i = zext i8 %w to i64
  %minus = sub i64 0, %bits
  %mag_i = select i1 %isneg, i64 %minus, i64 %bits
  br label %digits
float:
  %as_double = bitcast i64 %bits to double
  %abs = call double @llvm.fabs.f64(double %as_double)
  %valid = fcmp olt double %abs, 1.000000e+20
  br i1 %valid, label %within, label %stars_all
within:
  %short = fcmp olt double %abs, 1.000000e+15
  br i1 %short, label %float_small, label %float_large
float_small:
  ; Binary64 integers only. Normalize negative zero and measure width from
  ; the numeric sign and magnitude, rather than from the payload sign bit.
  %mag_s = fptoui double %abs to i64
  %sign_s = fcmp olt double %as_double, 0.000000e+00
  %neg_fit = icmp ult i64 %mag_s, 1000000000
  %pos_fit = icmp ult i64 %mag_s, 10000000000
  %fit = select i1 %sign_s, i1 %neg_fit, i1 %pos_fit
  %width_s = select i1 %fit, i64 10, i64 20
  br label %digits
float_large:
  %shape = call {i64,i64} @f1_float_digits(double %abs)
  %significand = extractvalue {i64,i64} %shape, 0
  %scale = extractvalue {i64,i64} %shape, 1
  br label %digits

digits:
  %first = phi i64 [%mag_i, %integer], [%mag_s, %float_small], [%significand, %float_large]
  %step = phi i64 [1, %integer], [1, %float_small], [%scale, %float_large]
  %negative = phi i1 [%isneg, %integer], [%sign_s, %float_small], [%isneg, %float_large]
  %width = phi i64 [%width_i, %integer], [%width_s, %float_small], [20, %float_large]
  br label %fill
fill:
  %pos = phi i64 [0, %digits], [%next, %advance]
  %mag = phi i64 [%first, %digits], [%nextmag, %advance]
  %zeros = phi i64 [%step, %digits], [%nextzeros, %advance]
  %has_sign = phi i1 [%negative, %digits], [%nextsign, %advance]
  %pending_zero = icmp ugt i64 %zeros, 1
  %rem = urem i64 %mag, 10
  %char64 = add i64 %rem, 48
  %digit = trunc i64 %char64 to i8
  %nonzero = icmp ne i64 %mag, 0
  %first_position = icmp eq i64 %pos, 0
  %digit_needed = or i1 %nonzero, %first_position
  %tail = select i1 %has_sign, i8 45, i8 32
  %content = select i1 %digit_needed, i8 %digit, i8 %tail
  %byte = select i1 %pending_zero, i8 48, i8 %content
  %remaining = sub i64 %width, %pos
  %index = sub i64 %remaining, 1
  %here = getelementptr inbounds [20 x i8], ptr %buf, i64 0, i64 %index
  store i8 %byte, ptr %here
  %next = add i64 %pos, 1
  %done = icmp eq i64 %next, %width
  %quotient = udiv i64 %mag, 10
  %nextmag = select i1 %pending_zero, i64 %mag, i64 %quotient
  %lower = udiv i64 %zeros, 10
  %nextzeros = select i1 %pending_zero, i64 %lower, i64 1
  %consuming_digits = or i1 %pending_zero, %digit_needed
  %nextsign = and i1 %has_sign, %consuming_digits
  br i1 %done, label %check, label %advance
advance:
  br label %fill
check:
  %left = icmp ne i64 %nextmag, 0
  %overflow = or i1 %left, %nextsign
  br i1 %overflow, label %stars, label %write
stars_all:
  br label %stars
stars:
  %stars_width = phi i64 [%width, %check], [20, %stars_all]
  call void @rt_str(ptr @f1_stars, i64 %stars_width)
  ret void
write:
  call void @rt_str(ptr %buf, i64 %width)
  ret void
}
