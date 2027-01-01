# V0058A – DBF transfer with memo snapshots and maintained indexes

Extends existing TDBFTable methods CopyStructure(), ExportSnapshot(), AppendFrom()
and native HrDbCopyStructure(), HrDbExportSnapshot(), HrDbAppendFrom().
No new class or ABI is needed; the existing opt-in HR_DBF_TRANSFER and
HR_DBF_IMPORT methods call the same runtime.

* Snapshot: DBF v0x83 with DBT decimal 10-byte memo pointers, or v0xF5
  with FPT 4-byte memo pointers; C/N/F/D/L and M profile. Validate allocator,
  all existing block pointers and DBT termination; the already-open runtime
  validates decoded FPT text blocks. Snapshot copies original memo companion
  bytes, including orphaned blocks. CopyStructure creates an empty canonical
  companion. No index is copied; production-index flag is cleared. Both
  paths are exclusive creates; if primary creation fails, remove only the
  new companion. No overwrite of existing files. Creation is not atomic
  across both files against interruption or an uncooperative writer.
* Physical DBF APPEND FROM: permits destination with attached, non-custom
  NTX/CDX indexes and source with structural flag. Every attached bag is
  rebuilt and validated from the prospective DBF image BEFORE physical
  publication. The previous on-disk DBF and bag files remain unchanged
  through this stage. Publish DBF, flush and sync bags via existing
  maintenance, then restore cursor to last imported record (index cursor
  replanted). Declared opened, known closed, unrecognized sibling,
  filtered and shared destinations retain safety guards.
* This A increment does not import DBT/FPT rows (would require remapping
  memo pointers) or support importing CSV/SDF into memo/indexed tables.
  It does not transfer index definitions, custom tags, binary memo values,
  DBF containers, exotic/unsupported DBF types or alternate encodings.
* Multiple files cannot be atomically committed with existing native
  maintenance. Rebuild and preflight errors are fatal; physical
  publication failures are fatal and require a known-good backup.
  Cooperative native exclusive lock only; no external Harbour/RDD lock
  interoperability claims. 1GiB per input/image limit; snapshots in RAM.

Commands: regenerate Windows ASM and run existing ABI verification and
accumulated gate after installation. Focused check:
```powershell
python -u .\tests\dbf-v0008\check_v0058_transfer.py --compiler .\target\release\hbc.exe --mingw-bin C:\mingw64\bin
```
