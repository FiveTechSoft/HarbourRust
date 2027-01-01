"""Real Linux blob / Windows C, physical PACK/ZAP and multi-bag REINDEX."""
import argparse, os, pathlib, struct, subprocess, tempfile
from check_b10 import table
P=pathlib.Path(__file__).resolve().parent
ROOT=P.parents[1]
ROWS=[('C',10,True),('B',20,True),('A',30,False),('B',40,True),('D',50,True)]
def records(raw):
    count,header,width=struct.unpack_from('<IHH',raw,4)
    assert len(raw)==header+count*width+1 and raw[-1]==26
    return [raw[header+i*width:header+(i+1)*width] for i in range(count)]
def memo(d,kind):
    fpt=kind=='fpt';width=4 if fpt else 10
    h=bytearray(65);h[0]=0xf5 if fpt else 0x83
    struct.pack_into('<IHH',h,4,3,65,width+1)
    h[32:36]=b'NOTE';h[43]=77;h[48]=width;h[64]=13
    m=bytearray(11*64 if fpt else 4*512)
    struct.pack_into('>I' if fpt else '<I',m,0,11 if fpt else 4)
    if fpt:struct.pack_into('>H',m,6,64)
    rows=[]
    for i in range(3):
        block=i+(8 if fpt else 1);value=('MEMO '+str(i)).encode()
        if fpt:
            struct.pack_into('>II',m,block*64,1,len(value));m[block*64+8:block*64+8+len(value)]=value
            rows.append(b' '+struct.pack('<I',block))
        else:
            value+=b'\x1a\x1a';m[block*512:block*512+len(value)]=value
            rows.append(b' '+str(block).encode().rjust(10))
    (d/(kind+'.dbf')).write_bytes(h+b''.join(rows)+b'\x1a')
    (d/(kind+'.'+kind)).write_bytes(m)
    return rows,bytes(m)
def main():
    p=argparse.ArgumentParser();p.add_argument('--mingw-bin',type=pathlib.Path);a=p.parse_args()
    with tempfile.TemporaryDirectory(prefix='hr-b11c-') as t:
        d=pathlib.Path(t);exe=d/('test.exe' if os.name=='nt' else 'test')
        if os.name=='nt':
            cc=str(a.mingw_bin.resolve()/'gcc.exe') if a.mingw_bin else 'gcc'
            cmd=[cc,'-O2','-std=c99','-fno-builtin',str(P/'b11c_maintenance.c'),str(ROOT/'runtime/hrdbf_embedded_windows.c')]
        else:cmd=['gcc','-no-pie',str(P/'b11c_maintenance.c'),str(ROOT/'generated/hrdbf_linux.s')]
        subprocess.run(cmd+['-o',str(exe)],check=True)
        def run(*args):subprocess.run([str(exe),*args],cwd=d,check=True,timeout=30)
        raw=table(ROWS);original=records(raw)
        for kind in ('ntx','cdx'):
            path=d/(kind+'.dbf');path.write_bytes(raw)
            run('pack',kind);packed=path.read_bytes()
            assert records(packed)==original[2:]
            bags=[d/'ntx.ntx',d/'unique.ntx'] if kind=='ntx' else [d/'cdx.cdx']
            # Timestamp sentinel demonstrates a physical rewrite of every bag
            # on Windows too, without disabling the exclusive index handle.
            for bag in bags:os.utime(bag,(946684800,946684800))
            stamps=[bag.stat().st_mtime_ns for bag in bags]
            run('reindex',kind);assert path.read_bytes()==packed
            assert all(bag.stat().st_mtime_ns!=stamp for bag,stamp in zip(bags,stamps))
            print('PASS B11C REINDEX rewrite all',kind,'(Windows sharing guard)' if os.name=='nt' else '(Linux damaged image)')
            run('zap',kind);assert records(path.read_bytes())==[]
            run('empty',kind);assert len(records(path.read_bytes()))==1
        for kind in ('dbt','fpt'):
            rows,m=memo(d,kind);path=d/(kind+'.dbf');side=d/(kind+'.'+kind)
            run('memo_pack',path.name)
            assert records(path.read_bytes())==[rows[0],rows[2]] and side.read_bytes()==m
            run('memo_zap',path.name)
            assert records(path.read_bytes())==[] and side.read_bytes()==m
        path=d/'plain.dbf';path.write_bytes(raw);run('all_deleted');assert records(path.read_bytes())==[]
        path=d/'guard.dbf';(d/'other.dbf').write_bytes(raw)
        for case,diagnostic in [('readonly',b'exclusive writable'),('shared',b'exclusive writable'),('sibling',b'unopened sibling'),('closed',b'previously closed'),('callback',b'inside callback'),('missing',b'not writable'),('relation',b'clearing active relations'),('incoming',b'clearing active relations')]:
            path.write_bytes(raw)
            sibling=d/'guard.NtX'
            if case=='sibling':sibling.write_bytes(b'not attached')
            r=subprocess.run([str(exe),case],cwd=d,capture_output=True,timeout=15)
            assert r.returncode==1 and diagnostic in r.stderr,(case,r.returncode,r.stderr)
            assert path.read_bytes()==raw and (d/'other.dbf').read_bytes()==raw
            if sibling.exists():assert sibling.read_bytes()==b'not attached';sibling.unlink()
        print('PASS B11C PACK/ZAP physical DBF and DBT/FPT pointers, two NTX bags, two CDX tags, UNIQUE/FOR/descending, REINDEX, reopen, empty/append, rejection without DBF changes')
if __name__=='__main__':main()
