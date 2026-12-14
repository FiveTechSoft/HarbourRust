; SPDX-License-Identifier: MIT
; Previous frame, immutable name bytes and length, current source line.
%ll_proc_frame = type { ptr, ptr, i64, i64 }
@ll_proc_top = internal global ptr null
@ll_proc_empty_bytes = private constant [1 x i8] zeroinitializer
@ll_proc_empty = private constant %ll_proc_frame { ptr null, ptr @ll_proc_empty_bytes, i64 0, i64 0 }

@ll_proc_negative_bytes = private constant [8 x i8] c"PROCNAME"
@ll_proc_negative = private constant %ll_proc_frame { ptr null, ptr @ll_proc_negative_bytes, i64 8, i64 0 }

; GTSTD's observed range probe distinguishes signed low 32 bits: -1 and
; 2^31 select the negative-name result, while 2^32 selects the current frame.
define internal ptr @ll_proc_at(i32 %level) {
entry:
  %negative = icmp slt i32 %level, 0
  br i1 %negative, label %below, label %start
start:
  %top = load ptr, ptr @ll_proc_top
  br label %walk
walk:
  %frame = phi ptr [ %top, %start ], [ %previous, %ascend ]
  %remaining = phi i32 [ %level, %start ], [ %step, %ascend ]
  %absent = icmp eq ptr %frame, null
  br i1 %absent, label %missing, label %test
test:
  %here = icmp eq i32 %remaining, 0
  br i1 %here, label %done, label %ascend
ascend:
  %previous = load ptr, ptr %frame
  %step = sub i32 %remaining, 1
  br label %walk
done:
  ret ptr %frame
missing:
  ret ptr @ll_proc_empty
below:
  ret ptr @ll_proc_negative
}
