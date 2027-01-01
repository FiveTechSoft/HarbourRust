# V0058B — physical DBF APPEND FROM with memo remapping

Extends V0058A without a new compiler symbol or new class. Same existing
HrDbAppendFrom()/APPEND FROM and TDBFTable:AppendFrom() (HR_DBF_IMPORT).
Identical native schema, DBF version and codepage required. Supports DBT
v0x83 with ten-byte decimal memo pointers and FPT v0xF5 text with
four-byte LE pointers. Source memo values are decoded through the existing
runtime. Both DBF and memo destination profiles must validate. Empty
values become empty pointers, nonempty values acquire distinct new
append-only blocks, using the same DBT/FPT allocator rules. Old record
and memo block bytes stay intact, except the memo allocator pointer.
No external source index traversal or implicit codepage conversion.

Entire DBF and memo prospective images (each bounded to 1GiB) are staged
and validated before any write. Index preflight if applicable occurs
before publishing. Publish order: new memo tail, memo allocation pointer,
DBF, then maintained indexes. This is not atomic across files; interruption
or I/O errors after writing require restoring a backup. Affected runtime
operations fail fatally rather than pretending the operation rolled back.
Linux rejects aliased memo inode paths; Windows uses native exclusive
companion handles. Only cooperating native readers/writers are covered.

Tests: compiled Linux native C ABI test (DBT and FPT): source DBF/memo
bytes unchanged, existing destination pointer preserved, new pointer
remapped, values and counts correct after close and reopen.
The integrated PRG check check_v0058_transfer.py exercises these same
profiles using public commands/functions, plus memo snapshots and indexes.
Physical Windows tests remain pending.

Still excluded: CSV/SDF import into an indexed/memo destination, binary
memo blocks, mismatched schemas or DBT↔FPT conversion, custom index tags,
nonexclusive or filtered/related destinations and unknown/unattached
index files. No rollback journal, streaming or external RDD guarantee.
