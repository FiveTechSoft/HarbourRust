"""V0015B runtime gate, including independent NTX disk traversal."""
import argparse, os, pathlib, struct, subprocess, tempfile
from check_b08_b09_v0013 import fixture, ntx_entries
P=pathlib.Path(__file__).resolve().parent
ROOT=P.parents[1]
def rows():
    return fixture([('NAME','C',6,0),('ACTIVE','L',1,0),('VIP','L',1,0)],[(k.ljust(6),a,v) for k,a,v in [(b'A',b'F',b'F'),(b'B',b'T',b'F'),(b'B',b'F',b'T'),(b'D',b'T',b'T'),(b'E',b'F',b'F')]])
def numeric():
    return fixture([('AMOUNT','N',10,2),('ACTIVE','L',1,0)],[(f'{n:10.2f}'.encode(),a) for n,a in [(-22.5,b'T'),(-3.25,b'T'),(-3.25,b'T'),(12.5,b'T'),(0,b'F')]])
def main():
    p=argparse.ArgumentParser();p.add_argument('--mingw-bin',type=pathlib.Path);a=p.parse_args()
    with tempfile.TemporaryDirectory(prefix='hr15b-') as t:
        d=pathlib.Path(t);exe=d/('test.exe' if os.name=='nt' else 'test')
        if os.name=='nt':
            cc=str(a.mingw_bin.resolve()/'gcc.exe') if a.mingw_bin else 'gcc'
            cmd=[cc,'-O2','-std=c99','-fno-builtin',str(P/'b08_v0015b.c'),str(ROOT/'runtime/hrdbf_embedded_windows.c')]
        else:cmd=['gcc','-no-pie',str(P/'b08_v0015b.c'),str(ROOT/'generated/hrdbf_linux.s')]
        subprocess.run(cmd+['-o',str(exe)],check=True)
        (d/'pred.dbf').write_bytes(rows());(d/'num.dbf').write_bytes(numeric())
        (d/'many.dbf').write_bytes(fixture([('NAME','C',6,0),('ACTIVE','L',1,0)],[(f'{i%200:06d}'.encode(),b'T') for i in range(1200)]))
        for expr in ('0NAME','0ACTIVE .AND.','0DELETED(1)','9ACTIVE'):
            q=subprocess.run([str(exe),expr],cwd=d,capture_output=True,timeout=10)
            assert q.returncode==1 and b'NTX FOR' in q.stderr,q
            assert not (d/'bad.ntx').exists() and (d/'pred.dbf').read_bytes()==rows()
        subprocess.run([str(exe)],cwd=d,check=True,timeout=60)
        for name,flags,unique,desc,expr,recs in (
            ('live',7,0,0,b'(ACTIVE .OR. VIP) .AND. .NOT. DELETED()',[3]),
            ('uniq',6,1,0,b'',[1,2,4,5]),
            ('rev',7,1,1,b'(ACTIVE .OR. VIP) .AND. .NOT. DELETED()',[3]),
            ('num',7,1,1,b'ACTIVE',[4,3,1]),
            ('many',7,1,0,b'ACTIVE',list(range(1,201)))):
            raw=(d/(name+'.ntx')).read_bytes()
            assert struct.unpack_from('<H',raw)[0]==flags
            assert struct.unpack_from('<HH',raw,278)==(unique,desc)
            assert raw[282:538].split(b'\0',1)[0]==expr
            assert [r for r,k in ntx_entries(raw)]==recs,(name,ntx_entries(raw))
        # A valid index with a now-false condition is rejected, not repaired.
        for offset,value in ((282,ord('X')),(278,2),(0,8)):
            raw=bytearray((d/'live.ntx').read_bytes());raw[offset]=value
            (d/'broken.ntx').write_bytes(raw)
            q=subprocess.run([str(exe),'open'],cwd=d,capture_output=True,timeout=10)
            assert q.returncode==1 and b'index read-only open rejected' in q.stderr,q
        print('PASS NTX FOR/UNIQUE, compound predicates, delete/recall, multi-bag maintenance, numeric descending, empty index, multipage, raw format, corruption rejection')
if __name__=='__main__':main()
