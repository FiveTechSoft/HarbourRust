/* Own MIT unity build, generation only. No C compiler is needed by hbc users.
 * Prefix even internal C names to avoid collisions in a single generated .s.
 * Header is included before macros so field names are never renamed. */
#include "hrdbf_file.h"
#include "hrvalue.h"
#define u16 hrdbf_decode_u16
#define u32 hrdbf_decode_u32
#define blank hrdbf_bytes_blank
#define number hrdbf_parse_numeric
/* function-only date rename is performed in the decoder source to avoid
 * rewriting the hrdbf_value.date field identifier through a macro. */
#define syscall3 hrdbf_os_syscall3
#define open_ro hrdbf_os_open_ro
#define allocate hrdbf_os_allocate
#include "hrdbf.c"
#include "hrvalue.c"
#include "hrdbf_write.c"
#include "hrdbf_file_windows.c"

#include "hrntx.c"
#include "hrcdx.c"
#include "hrntx_file_windows.c"
#define hrdbf_app_close hrdbfw_app_close
#define hrdbf_app_open hrdbfw_app_open
#define hrdbf_app_top hrdbfw_app_top
#define hrdbf_app_bottom hrdbfw_app_bottom
#define hrdbf_app_skip hrdbfw_app_skip
#define hrdbf_app_order_add hrdbfw_app_order_add
#define hrdbf_app_order_clear hrdbfw_app_order_clear
#define hrdbf_app_found hrdbfw_app_found
#define hrdbf_app_seek hrdbfw_app_seek
#define hrdbf_app_seek_dyn hrdbfw_app_seek_dyn
#define hrdbf_app_recno hrdbfw_app_recno
#define hrdbf_app_lastrec hrdbfw_app_lastrec
#define hrdbf_app_fcount hrdbfw_app_fcount
#define hrdbf_app_goto hrdbfw_app_goto
#define hrdbf_app_ordselect hrdbfw_app_ordselect
#define hrdbf_app_bof hrdbfw_app_bof
#define hrdbf_app_eof hrdbfw_app_eof
#define hrdbf_app_deleted hrdbfw_app_deleted
#define hrdbf_app_get hrdbfw_app_get
#define hrdbf_app_get_ord hrdbfw_app_get_ord
#define hrdbf_app_get_name hrdbfw_app_get_name
#define hrdbf_app_fieldput hrdbfw_app_fieldput
#define hrdbf_app_set_name hrdbfw_app_set_name
#define hrdbf_app_append hrdbfw_app_append
#define hrdbf_app_delete hrdbfw_app_delete
#define hrdbf_app_recall hrdbfw_app_recall
#define hrdbf_app_commit hrdbfw_app_commit
#define hrdbf_app_field_missing hrdbfw_app_field_missing
#define hrdbf_app_render hrdbfw_app_render
#define hrdbf_app_integer hrdbfw_app_integer
#define hrdbf_app_equal hrdbfw_app_equal
#define hrdbf_app_compare hrdbfw_app_compare
#define hrdbf_app_empty hrdbfw_app_empty
#define hrdbf_app_arith hrdbfw_app_arith
#define hrdbf_app_unsupported hrdbfw_app_unsupported
#define hrdbf_app_alias_stage hrdbfw_app_alias_stage
#define hrdbf_app_alias hrdbfw_app_alias
#define hrdbf_app_close_all hrdbfw_app_close_all
#define hrdbf_app_fieldpos hrdbfw_app_fieldpos
#define hrdbf_app_select hrdbfw_app_select
#define hrdbf_app_alias_area hrdbfw_app_alias_area
#define hrdbf_app_select_alias hrdbfw_app_select_alias
#define hrdbf_app_alias_enter hrdbfw_app_alias_enter
#define hrdbf_app_selected hrdbfw_app_selected
#define hrdbf_app_used hrdbfw_app_used
#include "hrdbf_app.c"
