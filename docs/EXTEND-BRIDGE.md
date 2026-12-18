# Extend-System bridge (C API) - milestone 1, Linux

HarbourRust calls C extension functions through a thin bridge: the
Harbour side declares the function `EXTERNAL`, the C side defines it
with `HB_FUNC`, and the link joins the hbc-generated object, the
extension object and `hbhbr.o` (the bridge runtime). All of our side is
own MIT code (`extend/hbhbr.h`, `extend/hbhbr.c`, the emitted thunk and
dispatcher); Harbour's hbmk2 is the user's external tool, never copied.

## Harbour side

```
EXTERNAL HBR_ADD, HBR_SHOUT        // file scope, comma-separated list

function main()
   ? hbr_add(20, 3)                // calls the C HBR_ADD
   return nil
```

- Any arity: omitted arguments read NIL in C (`hb_pcount` reports the
  supplied count), like Harbour.
- A name also defined in the file is inert: the Harbour definition wins
  (same rule as `REQUEST` of a local symbol).
- Argument types that marshal: integer, logical, string, NIL, scalar
  f64 (since milestone 2.3, as tag-5 Dyn casillas), Dyn values holding
  one of those, `@` by-reference over a Dyn local (since milestone
  2.2), Dyn-held arrays READ-ONLY (since milestone 2.4), and integer-result
  codeblocks (since milestone 2.5). Statically typed arrays, hashes, other
  codeblocks and dates are rejected at compile time. Dyn-float arithmetic
  in .prg code remains part of the pending
  numeric-tower unification (milestone 2.3 notes).
- Strings cross as owned clones made at the boundary; the C side only
  borrows them during the call. Values returned with `hb_retc`/
  `hb_retclen` arrive as owned strings the Harbour caller releases with
  the usual Dyn discipline: no leaks, no double frees, no aliasing.

## C side

```c
#include "hbhbr.h"

HB_FUNC( HBR_ADD )
{
    hb_retnl( (long) hb_parni( 1 ) + (long) hb_parni( 2 ) );
}
```

`extend/hbhbr.h` declares the bridge's public C interface: argument
readers and masks, scalar returns, item handles, read-only array access,
by-reference stores and integer block calls. Use that header when compiling
an extension for HarbourRust. Shared public names do not imply support for
the complete Extend API or for linking Harbour objects directly to the bridge.

The bridge retains its public names, item-mask values and caller-owned
frame layout. On Linux x86-64, a C probe compiled against each toolchain
matched 17 item masks and the four `hb_eval*` declaration types against
Harbour `694428e1c12f726675b19324d62167fa77d68185`. It also matched the
layout of `HB_EVALINFO`: 88 bytes, 8-byte alignment, a 2-byte counter at
offset 0 and ten pointer slots starting at offset 8. This is not a
validation of every signature or platform.

Use `hb_param(i, HB_IT_ARRAY)` and the array readers for arrays, and
`HB_ISBYREF(i)` to check references. `hb_extIsNil` and one-hop read-through
in the array readers are HarbourRust extensions. `hb_parc` returns a
NUL-terminated scratch copy valid for the C call; `hb_parclen` gives its
byte length even if the string contains an embedded NUL.

Milestone 2.1 (PHB_ITEM item API, 2026-11-13):

- A PHB_ITEM here is a borrowed pointer to an hbc stack casilla (the
  Harbour item ABI is reduced to pointer semantics - named limit).
  `hb_itemNew` copies any source item into a caller-owned casilla
  (freestand alloc); `hb_itemRelease` (HB_BOOL) releases it.
  `hb_itemPut*` overwrite in place, releasing an old owned string;
  `hb_itemGet*` read; `hb_itemType` returns the HB_IT_* type.
  `hb_itemPutL` accepts any nonzero as true. `hb_itemNew(NULL)`
  builds a NIL item.
- ORACLE-PINNED (694428e): `hb_itemReturn` COPIES the value into the
  return channel - the item KEEPS its value and `hb_itemGetC` still
  answers afterwards; it is not destructive. `hb_itemCopyC` copies
  min(len, max) bytes WITHOUT a NUL terminator and returns the count;
  `hb_itemGetCLen` is the one-argument length. `hb_itemGetC` on a
  non-string is NULL, on an empty string a NON-NULL alloc; the
  returned copy is released with `hb_xfree`. `hb_itemPut*` return the
  same PHB_ITEM.
- The return channel frees a previous owned string before each new
  value, so repeated `hb_retc*` calls inside one C function no longer
  leak (peak RSS of a 5M-call loop probe: 68 kB, was ~140 MB before
  this fix).
- Named limits: item identity is borrowed - a casilla may be retyped
  by the runtime; no item locking,
  timestamps or serialization; `hb_itemCopyC`/`hb_itemGetCLen` on a
  non-string are 0; no `hb_itemNew` of an array (needs recursive cell
  alloc) until milestone 2.4's write side lands.
- Probes: extend/demo/apiitem.c + apiitem.prg (KEEP/COPYC/GETCEMPTY/
  LOOPRET exercise the pinned semantics; build like the m1 demo).

Milestone 2.2 (@ by reference, 2026-11-13):

- `@x` crosses when x is a Dyn (NIL-able) local; the C side receives a
  marker casilla whose payload is the ADDRESS of the caller's casilla.
  `@` on a statically-typed local or a non-local stays a named
  compile-time rejection.
- hb_par* read through the reference; hb_parinfo ORs HB_IT_BYREF over
  the referred type; use `HB_ISBYREF(i)` to test it. ORACLE-PINNED
  (694428e): parinfo(@string) = 9216 (HB_IT_BYREF|HB_IT_STRING).
- hb_storc/clen/l/ni/nl/nd write the caller's value through the
  reference (value first, integer status), releasing an old owned string payload first; on a
  non-byref argument they are a no-op. ORACLE-PINNED (694428e):
  hb_storc returns 1 over @s and 0 without byref. Strings stored are
  hbc-owned copies the caller's Dyn discipline releases.
- Named limit: hb_stor* over a @ holding a Dyn ARRAY is a registered
  clean rejection (exit 1, named message) - overwriting would orphan
  the array block and freeing needs a recursive walk. Probe:
  extend/demo/apistorref.c + .prg.
- Demo: extend/demo/apiref.c + apiref.prg.

Milestone 2.3 (f64 at the boundary, 2026-11-13):

- A Harbour float literal or expression crosses as a tag-5 Dyn casilla:
  the historical inline payload is the 8 value bits. Since4.2 new callers
  use an owned heap item; see the protocol section below.
- `hb_parnd(i)` reads integers as (double) and doubles bit-exact; a
  non-numeric argument answers 0.0. `hb_retnd(d)` returns a double.
- `hb_parnl(i)` on a double truncates like Harbour's (long) read.
- `hb_parinfo(i)` on a double answers HB_IT_DOUBLE (16); HB_ISNUM
  therefore covers doubles.
- ValType of a Dyn-held double is "N".
- A C-created double uses two decimal places by default. The bridge sets
  the field width before the decimal point to 20 if the value is greater
  than `9999999999.0` or less than `-999999999.0`, and to 10 otherwise.
  ORACLE-PINNED against real Harbour (pin 694428e,
  2026-11-13), byte-exact: `?` of an hb_retnd double pads to the
  10-column field with dec 2 ("         3.14"), keeps the trailing
  zero ("         3.50"), and the 20-width rule yields exactly 23
  columns for 12340067895.00; hb_parnl truncates toward zero
  (3.14 -> 3, -3.14 -> -3); hb_parinfo answers 16; HB_ISNUM is .T.
- NOT in this slice: Dyn-float arithmetic in .prg code (`p * 2` where p
  holds a C double) still raises the clean type error; that unification
  is the Dyn numeric tower decision (H2 architecture note).
- Demo: extend/demo/apif64.c + apif64.prg (build like the m1 demo).

- A double's DECIMAL COUNT crosses with the value (legacy inline casillas
  put it in the tag high bits; heap casillas retain full F64 metadata, an internal representation
  invisible through the masked hb_* API): echoing a literal 3.5 back
  through hb_itemReturn prints "3.5" byte-exact like the native `?
  3.5`, while a C-constructed double (hb_retnd / hb_itemPutND) keeps
  the dec-2 default. ORACLE-PINNED (694428e, HBR_ECHO row of the
  combined round). Probe: extend/demo/apiecho.c + apiecho.prg.

Milestone 2.4 (arrays, read-only, 2026-11-13):

- A Dyn-held array (tag 8: element count at payload-8, 16-byte
  {tag,payload} cells at payload) crosses as its BORROWED casilla. The
  caller keeps ownership; the C side never frees, resizes or stores.
- `hb_itemType` / `hb_parinfo` report HB_IT_ARRAY ("A");
  `hb_param(i, HB_IT_ARRAY)` is non-NULL, other type masks NULL.
- The canonical Harbour pattern works unchanged: `a = hb_param(i,
  HB_IT_ARRAY)` then `hb_arrayLen(a)` (0 on a non-array, an empty
  array or NULL), `hb_arrayGetNL/L/ND/NI/C/CLen/Type(a, n)` (1-based)
  or `hb_arrayGetItemPtr(a, n)` plus the milestone-2.1 item API -
  NULL on an out-of-range index. `hb_parinfa(i, 0)` is the length and
  `hb_parinfa(i, n)` the element's HB_IT_* type. The `hb_array*`
  readers follow ONE byref hop, so the same code works on `@a`.
- Named limits of 2.4: STATICALLY TYPED arrays (DArr slots keep
  CAPACITY at payload-8, not the count - marshalling them as tag 8
  would lie about the layout) stay compile-time named rejections;
  array mutation, resize, `hb_itemNew` of an array and array return
  values are not in this increment; NESTED Dyn-held arrays cannot be
  built on the .prg side yet (a `{1, {7, 8}}` literal into a Dyn local
  is a named rejection), so the tag-6 subarray recursion of
  `hb_arrayGetItemPtr` shares the verified flat path but has no
  end-to-end probe in this slice.
- Demo: extend/demo/apiarr.c + apiarr.prg (build like the m1 demo).

Milestone 2.5 (callbacks: codeblocks across the bridge, 2026-11-13):

- A codeblock argument whose body returns an INTEGER crosses as a
  tag-7 Dyn casilla {7, codeptr}; hb_itemType / hb_parinfo report
  HB_IT_BLOCK ("B", 0x1000) and HB_ISBLOCK(i) answers true. A
  NIL-returning block is a compile-time named rejection (the C side
  cannot tell a raw i64 from the NIL Dyn pair without compile-time
  knowledge, so the boundary enforces BRet::Int).
- The C caller allocates an `HB_EVALINFO` frame. It holds an argument
  count and ten item-pointer slots: one for the block and up to nine
  for arguments (`HB_EVAL_PARAM_MAX_`). `hb_evalNew(&info, pBlock)`
  returns `HB_BOOL`
  (0 on a non-block item), hb_evalPutParam(&info, pItem) appends one
  INTEGER parameter (anything else is a named rejection with exit 1;
  the tenth parameter returns `HB_FALSE`),
  hb_evalLaunch(&info) runs the block and returns the integer result
  as a NEW OWNED item, hb_evalRelease(&info) clears the frame.
- The block runs through hbc_blk_launch, a standalone asm trampoline
  with an explicit ABI (rdi=codeptr, rsi=value array, rdx=count): it
  pushes the 16-byte {value, meta=0} slots left to right with hbc's
  own block convention (param k of n at 16*(n-k)(%rbp)) and restores
  its rbp-anchored frame BY ADDRESS, so nothing the block clobbers
  can unbalance the caller. Read-only like the rest of the bridge:
  the block runs within the C function's lifetime, no state persists.
- Probes: extend/demo/apieval.c + apieval.prg (2-integer eval round
  trip, parinfo 4096, HB_ISBLOCK), apievalnil.prg (compile-time
  rejection), apievalbad.c + apievalbad.prg (runtime named rejection).

Oracle-pinned semantics (contrast against real Harbour, 2026-11-13):

- `hb_parc`/`hb_parclen` on a non-string argument (number, NIL,
  omitted) return `NULL`/`0` - extension code does compare against
  NULL.
- `hb_param(i, HB_IT_ANY)` is non-NULL for an argument PRESENT with
  value NIL and NULL for an omitted one; `hb_param(i, HB_IT_NIL)` is
  NULL in both (HB_IT_NIL is 0, same as Harbour).
- `hb_retc(NULL)` / `hb_retclen(NULL, 0)` return the EMPTY string
  (ValType "C"), not NIL.
- `hb_parinfo` types a whole number HB_IT_INTEGER inside the 32-bit
  range (42 -> 2, 2147483647 -> 2, -2147483648 -> 2) and HB_IT_LONG
  beyond it (2147483648 -> 8, -2147483649 -> 8).
- `hb_itemType` of a double is HB_IT_DOUBLE (16). A @string argument:
  `hb_parinfo` = 9216 (HB_IT_BYREF | HB_IT_STRING), `hb_itemType` =
  HB_IT_STRING (1024).
- `hb_storc` returns 1 over a byref argument and 0 on a non-byref one
  (the whole hb_stor* family shares the value-first, int-returning
  shape).

Function names are matched case-insensitively (Harbour names are
case-insensitive); write the HB_FUNC name in uppercase by convention.

## Build

```
# bridge runtime (once; freestanding, no libc)
gcc -c -O2 -ffreestanding -fno-stack-protector -Iextend extend/hbhbr.c -o hbhbr.o

# program + extension
hbc app.prg app.s --target=linux
as -o app.o app.s
gcc -c -O2 myext.c -Iextend -o myext.o
ld -o app app.o myext.o hbhbr.o
```

With the official external hbmk2 (verified 2026-11-13 on the pinned
toolchain):

```
hbmk2 myext.c app.o hbhbr.o -nohblib \
      -ldflag=-nostdlib -ldflag=-no-pie -ldflag=-Wl,-e,_start -o app
```

Caution when checking an hbmk2 run: `hbmk2 file.prg` as the FIRST
argument RUNS the file as a script with Harbour and can fake a PASS on
stdout. Always verify the produced binary (existence, format, run),
never the trace alone. `.prg` sources are compiled by `hbc` + `as`
first; hbmk2 receives the resulting `.o` files (also listable in an
official `.hbp`).

### Windows (milestone 2.6)

This C-extension/object-linking recipe needs a C toolchain; it is not a
requirement for native-only `hbc.exe` usage. The ordinary native-only
path writes PE32+ itself without MinGW, an external assembler or linker.

The same sources build for `--target=windows` with a mingw-w64
cross toolchain (no CRT anywhere: hbc emits kernel32 calls and
`hbhbr.o` imports VirtualAlloc/VirtualFree, GetStdHandle+WriteFile and
ExitProcess directly):

```
x86_64-w64-mingw32-gcc -c -O2 -ffreestanding -fno-stack-protector \
    -Iextend extend/hbhbr.c -o hbhbr.o
hbc app.prg app.s --target=windows
x86_64-w64-mingw32-as -o app.o app.s
x86_64-w64-mingw32-gcc -c -O2 myext.c -Iextend -o myext.o
x86_64-w64-mingw32-ld -o app.exe app.o myext.o hbhbr.o \
    -e _start --subsystem console -lkernel32
```

Porting notes an extension author must know: `HB_LONG`/`HB_ULONG`/
`HB_SIZE` are 64-bit on BOTH targets (Windows `long` is 32-bit - LLP64,
so the bridge uses its wider types there); a block
call from C crosses through the Win64 variant of the hbc_blk_launch
trampoline (the C caller's rdi/rsi are saved across the block - hbc
code uses them internally); and the per-symbol thunk keeps the Win64
32-byte shadow space over the two C calls it makes. Behaviour is
byte-identical with the Linux build on the whole extend/demo suite
(each demo's stdout, stderr and exit code compared, CRLF aside).

## Not in milestone 1 (named limits)

- Dates and hashes across the boundary; array mutation, resize and
  array return values; codeblocks with non-integer results and eval
  parameters beyond integers; `hb_errRT` error recovery.
  (Scalar f64 crossed in milestone 2.3; `@` over Dyn locals in 2.2;
  Dyn-held arrays read-only in 2.4; integer-result codeblocks and the
  hb_eval* family in 2.5.)
  Named limit of 2.2: `hb_param` on a byref argument returns the
  MARKER casilla and the item API (`hb_itemType`, `hb_itemNew`, ...)
  is not supported on that handle in this increment - use the
  hb_par*/hb_stor* families, which read and write through. Each fails closed at compile time or as a registered clean
  runtime error.
- Embedded C (`#pragma BEGINDUMP`/`ENDDUMP`): hbc rejects it with an
  explicit diagnostic - hbc has no C stage. Future milestone through
  hbmk2: extract the C block and compile it as a separate unit (the
  flow Harbour users already follow with a C compiler), linking the
  result through this same bridge.
- An extension object that calls libc needs libc at link time; the
  default flow is no-libc, so milestone-1 extensions are freestanding C
  (as is `hbhbr.o`).

## Mechanics (for reviewers)

- hbc marshals each argument to a 16-byte Dyn casilla `{tag, payload}`
  (tags: 0/9 integer, 1 NIL, 2/3/4 borrowed/logical/owned string;
  string payload points at bytes, length word at payload-8), pushes
  them left to right, adds an argc slot and calls a per-symbol thunk
  `hbc_fn_<name>`, which calls `HBHBR_FN_<NAME>` directly (H2.0 decision).
- `HB_FUNC(NAME)` defines the global symbol `HBHBR_FN_<NAME>` and the
  hbc thunk calls it directly (H2.0 decision): a missing C function is
  a LINK error naming the symbol, like Harbour/hbmk2. For
  compatibility, `HB_FUNC` also places a `{name, fnptr}` entry in the
  `hbhbr_funcs` linker section; objects emitted by a pre-2.0 hbc carry
  their own section-walk dispatcher (between the GNU-ld-provided
  `__start_hbhbr_funcs`/`__stop_hbhbr_funcs` bounds) and keep working
  against new hbhbr.o
  with a SysV-aligned stack. An unmatched name is a clean exit-1
  diagnostic (`error: external function not found: NAME` + callstack).
- `hbhbr.o` keeps the bridge state (argc/argv/return slot) and the
  hb_parc scratch arena (freed after each call); `hb_retclen` copies
  through the runtime's own `hbc_strcpy`, so the returned string is an
  ordinary hbc-owned string.

## Heap float protocol (4.2)

The kind remains5 and the casilla remains16bytes. Bit63 marks an owned
16-byte item `{double_bits, f64_metadata}`; unmarked kind5 is still the
legacy inline layout. The new bridge reads both. Bit32 of internal argc
negotiates heap output for that call; count readers mask it and require
count<=INT_MAX. An unflagged old caller receives inline returns/stores.
New heap-producing objects require the rebuilt bridge. New-object/old-
bridge linkage is unsupported. No proxy casillas or copy-back pass is used.
Nested thunks and callbacks preserve argc/capability, argv, return and
scratch scopes. See [the representation and limits](DYN-HEAP-FLOAT-2026-11-15.md).

## macOS (--target=macho-arm64 and --target=macho)

hbc writes the executable itself, so the C side is a dylib loaded next
to it (see docs/ARM64-NATIVE-2026-11-16.md):

    clang -O2 -dynamiclib -undefined dynamic_lookup -Iextend \
          extend/hbhbr.c myext.c -o libhbext.dylib
    hbc extdemo.prg extdemo --target=macho-arm64   # or --target=macho (Intel)
    ./extdemo

`--ext-dylib=NAME` changes the install name (default
`@executable_path/libhbext.dylib`). On Intel the bridge channel words
live in the executable and the dylib resolves them by name.

EXTERNAL with threads (every target): calls into C are serialized by a
recursive lock, so only one thread runs C code at a time; a C function
may evaluate an hbc codeblock that calls EXTERNAL again. A codeblock
evaluated from C must not wait for another thread that needs EXTERNAL
(deadlock). Demo: `extend/demo/apithreads.prg` (C sources apieval.c and
apif64.c).
