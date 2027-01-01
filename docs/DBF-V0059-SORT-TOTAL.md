# HarbourRust V0059 — native SORT TO / TOTAL TO
Base: V0056B. This increment is a deliberately bounded native x86-64 implementation; validate against Harbour RDD before claiming full command compatibility.

## Usage
```harbour
USE Sales
SORT TO "ByClient" ON CLIENT/A, AMOUNT/D
SORT TO "CaseFold" ON CLIENT/C
TOTAL TO "Summary" ON CLIENT FIELDS AMOUNT, QTY
CLOSE DATABASES
```
The pathname may be a quoted literal, bare stem or parenthesized character expression. Extension omitted means .dbf. Only a new DBF is created, no indexes. SORT accepts up to 64 literal field keys, optional /A (ascending default), /D (descending), and /C (ASCII case-insensitive comparison of character fields). Numeric/floating decimal fields compare by scaled signed integer, dates by YYYYMMDD, logical by false/true, text by fixed-width bytes. Tie order is stable. TOTAL accepts a single literal field key, then one or more explicit numeric N/F FIELDS (up to 64), copies the first row of each consecutive group and replaces these fields with exact scaled sums. Repeated key groups in an unordered view remain separate: use a correctly ordered current index/view for one result per key.

Native functions return logical (the strict commands above stop execution on rejection):
```harbour
? HrDbSortTo("ByClient.dbf", "CLIENT/A, AMOUNT/D")
? HrDbTotalTo("Summary.dbf", "CLIENT|AMOUNT,QTY")
```
With -DHR_DBF_SORTTOTAL, use the existing TDBFTable:
```harbour
oTabla:SortTo("ByClient.dbf","CLIENT/A, AMOUNT/D")
oTabla:TotalTo("Summary.dbf","CLIENT","AMOUNT,QTY")
```

## Architecture and guards
- Reuses the existing native RDD view (active order, filter and index scope, SET DELETED), transfer plain-table profile, field decoders/encoders, DBF header stamp, validation and exclusive destination file creation. No source navigation or change; new records are active and no structural/index flag is retained. Byte codepage preserved, character collation is unsigned byte or ASCII fold; no conversion.
- Stable iterative merge sort (two arrays of 32-bit record numbers, O(n log n) comparison time), TOTAL linear grouping with checked int64 exact decimal accumulation. A result outside signed int64 or field width rejects before creating a destination. No overwriting, no partially created target reported as success.
- Only native exclusive source DBF v0x03, C/N/F/D/L, no memo, relations, malformed structural index, arbitrary key expressions, extra clauses FOR/WHILE/NEXT/RECORD/REST/ALL, macro, custom collations or external RDD. Existing filters/scope may be set before the command. Each allocated buffer limited to 1 GiB, whole image staged (not an external disk sort).
- New native entries hrdbf_app_sort_to(path,len,spec,len,strict) and hrdbf_app_total_to(...). Windows generator supplies 5-argument SysV-to-Win64 thunks; regenerate Windows DBF ASM before build. No generated Win64 binary shipped.
- Existing application PRGs untouched; new methods use EnterArea and restore prior selected area.

## Windows checks
```powershell
$env:HR_MINGW_CC = 'C:\mingw64\bin\gcc.exe'
$env:Path = "C:\mingw64\bin;$env:Path"
python .\tests\generate_windows_asm.py
$env:RUSTFLAGS = '-A long_running_const_eval'
cargo build --release
if ($LASTEXITCODE -ne 0) { throw 'Cargo failed' }
$hbc = (Resolve-Path .\target\release\hbc.exe).Path
python .\tests\dbf-v0008\check_v0059_win_abi.py --asm
python -u .\tests\dbf-v0008\check_v0059_sort_total.py --compiler $hbc --mingw-bin C:\mingw64\bin
Remove-Item Env:RUSTFLAGS -ErrorAction SilentlyContinue
```

## Isolated development evidence
- Linux generator (GCC warnings-as-errors, no undefined symbols) passed.
- Generated Linux ASM directly linked to a test harness: exact row bytes,
  stable numeric/case-fold sort, totals, non-overwrite and overflow/invalid
  field rejection, cursor/source preservation all passed.
- Windows 5-argument wrapper mock (GCC ms_abi, not PE64) passed.
- Isolated Cargo release compiled with 9 prior warnings, but was started
  before regeneration completed, so that compiler embedded the old blob.
  Diagnostic execution with that compiler's emitted PRG assembly and the
  freshly generated runtime blob (external as/ld) passed the full V0059
  focused script including 2450-row sort, index/filter, exact DBF bytes,
  command syntax/rejections and class methods. This is not an integrated
  release gate; run the focused script again with the fully rebuilt compiler.
- Actual Windows/Harbour RDD oracle, ARM and full compatibility pending.
