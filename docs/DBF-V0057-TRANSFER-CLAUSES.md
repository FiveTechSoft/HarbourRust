# V0057 — scoped CSV/SDF transfer clauses

Native x86-64 COPY TO / APPEND FROM accept FIELDS (comma-separated
field identifiers), FOR, WHILE, NEXT, RECORD and REST in conjunction
with DELIMITED or SDF. The clauses may precede or follow the format specifier.

    COPY TO "selected.csv" FIELDS ID,NAME FOR FieldGet(3) > 0 DELIMITED
    COPY TO "current.txt" SDF FIELDS ID,NAME NEXT 20
    APPEND FROM "selected.csv" DELIMITED FIELDS ID,NAME FOR FieldGet(1) > 0

- FIELDS preserves explicit list order; duplicate/unknown names fail; omit
  to transfer every field. Explicit lists support at most 256 names.
  Unlisted imported fields are blank. CSV and SDF continue to use V0055/V0056
  encoding/validation and exact field widths.
- COPY TO walks the existing logical order/filter/scope/deletion view.
  FOR chooses rows; WHILE stops selection at the first false visible row.
  Default starts at top, NEXT/REST/WHILE from current position (an ambiguous
  ordered cursor gap is rejected). NEXT counts visible candidates, not
  FOR matches; RECORD addresses a physical record if visible. Cursor,
  EOF/BOF and source bytes remain unchanged.
- APPEND FROM starts from a newly opened text stream; REST thus starts at
  row 1, NEXT and RECORD use physical source row numbers. FOR/WHILE evaluate
  on read-only tentative destination bytes, with FieldGet reflecting the
  decoded projected fields and omitted fields blank. RecNo in those
  callbacks is the candidate destination record, not a source row number.
  Do not rely on other metadata addressing the staged record. All input is
  decoded and validated before writing, even beyond termination of selection.
- NEXT/RECORD/REST are mutually exclusive; RECORD + WHILE rejected.
  Predicates compile as existing zero-argument capture-free DBF blocks;
  captures, Self, nested blocks and writes/navigation in callback rejected.
  No-clause operations retain existing ABI. New native entry points receive
  three arguments; marker HRDBF_V0057_TRANSFER.
- Current limits: DELIMITED/SDF only, no advanced clauses in plain DBF
  APPEND FROM; no general DBF COPY TO command, arbitrary FIELDS expressions
  or aliases in the list; external Harbour RDD, macros and Android/macOS
  are not implemented. V0055/V0056 import/exclusive plain table constraints
  remain, including unsupported indexed/memo destinations.
- No oracle Harbour run, Windows physical execution pending.

Test python tests/dbf-v0008/check_v0057_transfer.py --compiler target/release/hbc
on Linux, or --compiler target/release/hbc.exe --mingw-bin C:\mingw64\bin
on Windows, after regenerating the runtime assembly and compiling.

Development validation: Linux generated assembly and GCC ms_abi mock PASS.
Initial release build used the previous embedded Linux blob because generation
had not finished at build start; native test with that stale binary failed to
resolve the new entry points. Diagnostic external GNU as/ld run, replacing
only that prior native ASM blob in emitted source with the regenerated
V0057 blob, passed the focused PRG test. Final directly embedded compiler
validation is required by the integrated build; no physical Windows
execution claimed.
