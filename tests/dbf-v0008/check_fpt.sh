#!/bin/sh
set -eu
cd "$(dirname "$0")/../.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
python3 - "$tmp" <<'PY'
import struct,sys
from pathlib import Path
p=Path(sys.argv[1])
def table(name,version,width,rows):
 h=bytearray(65);h[0]=version;struct.pack_into('<IHH',h,4,len(rows),65,width+1)
 h[32:36]=b'NOTE';h[43]=77;h[48]=width;h[64]=13
 (p/(name+'.dbf')).write_bytes(h+b''.join(b' '+r for r in rows)+b'\x1a')
for name in ('good','bad','missing'):
 table(name,0xf5,4,[struct.pack('<I',8),bytes(4)])
 if name=='missing':continue
 h=bytearray(512);struct.pack_into('>I',h,0,9);struct.pack_into('>H',h,6,64)
 (p/(name+'.fpt')).write_bytes(h+struct.pack('>II',1,5 if name=='good' else 999)+b'A\x1aBCD')
table('legacy',0x83,10,[b'         1'])
(p/'legacy.dbt').write_bytes(bytes(512)+b'DBT\x1a\x1a')
PY
gcc -no-pie -Iruntime generated/hrdbf_linux.s tests/dbf-v0008/check_fpt.c -o "$tmp/check"
"$tmp/check" "$tmp/good.dbf" "$tmp/bad.dbf" "$tmp/missing.dbf" "$tmp/legacy.dbf"
