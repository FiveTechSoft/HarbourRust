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
#define hrdbf_app_try_open hrdbfw_app_try_open
#define hrdbf_app_try_append hrdbfw_app_try_append
#define hrdbf_app_neterr hrdbfw_app_neterr
#define hrdbf_app_top hrdbfw_app_top
#define hrdbf_app_bottom hrdbfw_app_bottom
#define hrdbf_app_refresh hrdbfw_app_refresh
#define hrdbf_app_skip hrdbfw_app_skip
#define hrdbf_app_ordcondset hrdbfw_app_ordcondset
#define hrdbf_app_ordkeychange hrdbfw_app_ordkeychange
#define hrdbf_app_orddestroy hrdbfw_app_orddestroy
#define hrdbf_app_orddestroy_last hrdbfw_app_orddestroy_last
#define hrdbf_app_orddescend_set hrdbfw_app_orddescend_set
#define hrdbf_app_ordkeycount_raw hrdbfw_app_ordkeycount_raw
#define hrdbf_app_ordskipunique hrdbfw_app_ordskipunique
#define hrdbf_app_order_add hrdbfw_app_order_add
#define hrdbf_app_createindex hrdbfw_app_createindex
#define hrdbf_app_ordcreate hrdbfw_app_ordcreate
#define hrdbf_app_ordcreate_replace hrdbfw_app_ordcreate_replace
#define hrdbf_app_indextag_opts hrdbfw_app_indextag_opts
#define hrdbf_app_indextag_ex hrdbfw_app_indextag_ex
#define hrdbf_app_indextag hrdbfw_app_indextag
#define hrdbf_app_indexon hrdbfw_app_indexon
#define hrdbf_app_indexon_opts hrdbfw_app_indexon_opts
#define hrdbf_app_order_clear hrdbfw_app_order_clear
#define hrdbf_app_found hrdbfw_app_found
#define hrdbf_app_seek hrdbfw_app_seek
#define hrdbf_app_seek_dyn hrdbfw_app_seek_dyn
#define hrdbf_app_recno hrdbfw_app_recno
#define hrdbf_app_lastrec hrdbfw_app_lastrec
#define hrdbf_app_fcount hrdbfw_app_fcount
#define hrdbf_app_goto hrdbfw_app_goto
#define hrdbf_app_ordselect hrdbfw_app_ordselect
#define hrdbf_app_ordsetfocus hrdbfw_app_ordsetfocus
#define hrdbf_app_ordscope hrdbfw_app_ordscope
#define hrdbf_app_ordkeycount hrdbfw_app_ordkeycount
#define hrdbf_app_ordkeyno hrdbfw_app_ordkeyno
#define hrdbf_app_ordkeygoto hrdbfw_app_ordkeygoto
#define hrdbf_app_ordname hrdbfw_app_ordname
#define hrdbf_app_ordmeta hrdbfw_app_ordmeta
#define hrdbf_app_ordnumber hrdbfw_app_ordnumber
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
#define hrdbf_app_commit_all hrdbfw_app_commit_all
#define hrdbf_app_pack hrdbfw_app_pack
#define hrdbf_app_zap hrdbfw_app_zap
#define hrdbf_app_reindex hrdbfw_app_reindex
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
#define hrdbf_app_rlock hrdbfw_app_rlock
#define hrdbf_app_rlock_at hrdbfw_app_rlock_at
#define hrdbf_app_runlock_at hrdbfw_app_runlock_at
#define hrdbf_app_rlock_list hrdbfw_app_rlock_list
#define hrdbf_app_flock hrdbfw_app_flock
#define hrdbf_app_unlock hrdbfw_app_unlock
#define hrdbf_app_unlock_all hrdbfw_app_unlock_all
#define hrdbf_app_filter_block hrdbfw_app_filter_block
#define hrdbf_app_filter_block_text hrdbfw_app_filter_block_text
#define hrdbf_app_sort_to hrdbfw_app_sort_to
#define hrdbf_app_total_to hrdbfw_app_total_to
#define hrdbf_app_copy_snapshot hrdbfw_app_copy_snapshot
#define hrdbf_app_append_from hrdbfw_app_append_from
#define hrdbf_app_export_text_scope hrdbfw_app_export_text_scope
#define hrdbf_app_import_text_scope hrdbfw_app_import_text_scope
#define hrdbf_app_export_sdf hrdbfw_app_export_sdf
#define hrdbf_app_export_csv hrdbfw_app_export_csv
#define hrdbf_app_import_sdf hrdbfw_app_import_sdf
#define hrdbf_app_import_csv hrdbfw_app_import_csv
#define hrdbf_app_dbstruct hrdbfw_app_dbstruct
#define hrdbf_app_dbinfo hrdbfw_app_dbinfo
#define hrdbf_app_rddinfo hrdbfw_app_rddinfo
#define hrdbf_app_fieldinfo hrdbfw_app_fieldinfo
#define hrdbf_app_recordinfo hrdbfw_app_recordinfo
#define hrdbf_app_rddlist hrdbfw_app_rddlist
#define hrdbf_app_driver_mode hrdbfw_app_driver_mode
#define hrdbf_app_rdddefault hrdbfw_app_rdddefault
#define hrdbf_app_relation_add hrdbfw_app_relation_add
#define hrdbf_app_eval hrdbfw_app_eval
#define hrdbf_app_filter hrdbfw_app_filter
#define hrdbf_app_relation hrdbfw_app_relation
#define hrdbf_app_relmeta hrdbfw_app_relmeta
#define hrdbf_app_codepage hrdbfw_app_codepage
#include "hrdbf_app.c"

/* Compiler metadata ABI: use the actual C layout, never a fixed area stride.
 * The bridge returns the two words in RAX/RDX to the internal caller. */
void hrdbfw_app_metadata(uint64_t out[2], uint64_t ordinal, unsigned operation){
 hrdbf_metadata_pair r=hrdbf_app_fieldmeta(ordinal,operation);
 out[0]=r.value;out[1]=r.len;
}
