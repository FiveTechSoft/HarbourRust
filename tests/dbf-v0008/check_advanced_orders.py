"""Native C/assembly gate: deep CDX, typed/computed keys and NTX descending."""
from pathlib import Path
import tempfile
import subprocess
import struct
here=Path(__file__).resolve().parent
root=here.parents[1]
def fixture(count=1200):
    fields=[('NAME','C',20,0),('VALUE','N',8,0),('STAMP','D',8,0)]
    h=bytearray(32+32*len(fields)+1)
    h[0]=3
    struct.pack_into('<IHH',h,4,count,len(h),37)
    off=1
    for i,(name,kind,width,dec) in enumerate(fields):
        p=32+i*32
        h[p:p+len(name)]=name.encode()
        h[p+11]=ord(kind)
        struct.pack_into('<I',h,p+12,off)
        h[p+16:p+18]=bytes([width,dec])
        off+=width
    h[-1]=13
    return bytes(h)+b''.join(b' '+(f'RoW{i+1:04}' if i==0 else f'row{i+1:04}').encode().ljust(20)+f'{i-600:8}'.encode()+b'20260101' for i in range(count))+b'\x1a'
def compound_fixture():
    h=bytearray(97);h[0]=3
    struct.pack_into('<IHH',h,4,3,97,15)
    for i,(name,width,offset) in enumerate([('NAME',10,1),('CODE',4,11)]):
        p=32+i*32;h[p:p+len(name)]=name.encode();h[p+11]=ord('C')
        struct.pack_into('<I',h,p+12,offset);h[p+16]=width
    h[-1]=13
    return bytes(h)+b''.join(b' '+b'ALPHA'.ljust(10)+c.ljust(4) for c in [b'B',b'A',b'C'])+b'\x1a'
if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as tmp:
        d=Path(tmp)
        for name in ('advanced.dbf','ntx.dbf'):
            (d/name).write_bytes(fixture(2400 if name=="ntx.dbf" else 1200))
        (d/'compound.dbf').write_bytes(compound_fixture())
        exe=d/'test'
        subprocess.run(['gcc','-no-pie',str(here/'advanced_orders.c'),str(root/'generated/hrdbf_linux.s'),'-o',str(exe)],check=True)
        subprocess.run([str(exe)],cwd=d,check=True)
        assert (d/'advanced.cdx').stat().st_size>20000
        idx=(d/'desc.ntx').read_bytes()
        page=struct.unpack_from('<I',idx,4)[0]
        depth=0
        while page:
            depth+=1
            assert depth<64 and page%1024==0 and page+1024<=len(idx)
            slot=struct.unpack_from('<H',idx,page+2)[0]
            page=struct.unpack_from('<I',idx,page+slot)[0]
        assert depth>=3,depth
        print('PASS NTX actual tree depth',depth)
        print('PASS deep multi-TAG CDX, UPPER/LOWER, DTOS, composite keys, numeric seek, dates, update/reopen and descending multipage NTX')
