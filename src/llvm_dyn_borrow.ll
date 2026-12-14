; SPDX-License-Identifier: MIT
%borrow_text = type { ptr, i64 }
declare void @rt_sep()

define internal void @borrow_print_text(%borrow_text %value) {
entry:
  %data = extractvalue %borrow_text %value, 0
  %length = extractvalue %borrow_text %value, 1
  call void @rt_str(ptr %data, i64 %length)
  ret void
}

define internal i1 @borrow_text_eq(%borrow_text %a, %borrow_text %b) {
entry:
  %alen = extractvalue %borrow_text %a, 1
  %blen = extractvalue %borrow_text %b, 1
  %width_match = icmp eq i64 %alen, %blen
  br i1 %width_match, label %prepare, label %unequal
prepare:
  %ap = extractvalue %borrow_text %a, 0
  %bp = extractvalue %borrow_text %b, 0
  br label %check
check:
  %offset = phi i64 [0, %prepare], [%next, %same_byte]
  %done = icmp eq i64 %offset, %alen
  br i1 %done, label %equal, label %read
read:
  %p = getelementptr i8, ptr %ap, i64 %offset
  %q = getelementptr i8, ptr %bp, i64 %offset
  %av = load i8, ptr %p
  %bv = load i8, ptr %q
  %same = icmp eq i8 %av, %bv
  br i1 %same, label %same_byte, label %unequal
same_byte:
  %next = add i64 %offset, 1
  br label %check
equal:
  ret i1 true
unequal:
  ret i1 false
}

define internal i1 @borrow_number_eq(%f1_cell %a, %f1_cell %b) {
entry:
  %ai = extractvalue %f1_cell %a, 0
  %bi = extractvalue %f1_cell %b, 0
  %at = extractvalue %f1_cell %a, 2
  %bt = extractvalue %f1_cell %b, 2
  %any_float = or i1 %at, %bt
  br i1 %any_float, label %floating, label %integer
integer:
  %same_int = icmp eq i64 %ai, %bi
  ret i1 %same_int
floating:
  %af = sitofp i64 %ai to double
  %bf = sitofp i64 %bi to double
  %ad = bitcast i64 %ai to double
  %bd = bitcast i64 %bi to double
  %left = select i1 %at, double %ad, double %af
  %right = select i1 %bt, double %bd, double %bf
  %same_double = fcmp oeq double %left, %right
  ret i1 %same_double
}
