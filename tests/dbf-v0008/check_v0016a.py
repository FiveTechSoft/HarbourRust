"""V0016A: shared bounded index keys, comparisons and field dependencies."""
import argparse, os, pathlib, subprocess, tempfile
from check_b08_b09_v0013 import fixture, ntx_entries
P=pathlib.Path(__file__).resolve().parent
ROOT=P.parents[1]
KEY=b'UPPER(NAME)+LEFT(CITY,2)+DTOS(DAY)'
def rows():
    return fixture([('NAME','C',6,0),('CITY','C',5,0),('CODE','C',3,0),('DAY','D',8,0),
                    ('AMOUNT','N',10,2),('LIMIT','N',10,2),('ACTIVE','L',1,0)],
        [(n.ljust(6),c.ljust(5),k,d,f'{a:10.2f}'.encode(),f'{l:10.2f}'.encode(),active)
         for n,c,k,d,a,l,active in [
          (b'A',b'ZZ',b'X01',b'20260101',-3.25,1,b'T'),
          (b'a',b'AA',b'X02',b'20260102',0,1,b'T'),
          (b'B',b'BB',b'X03',b'20260103',12,10,b'T'),
          (b'C',b'CC',b'X04',b'20260104',-3.26,0,b'T')]])
def main():
    p=argparse.ArgumentParser();p.add_argument('--mingw-bin',type=pathlib.Path);a=p.parse_args()
    with tempfile.TemporaryDirectory(prefix='hr16a-') as t:
        d=pathlib.Path(t);exe=d/('test.exe' if os.name=='nt' else 'test')
        if os.name=='nt':
            cc=str(a.mingw_bin.resolve()/'gcc.exe') if a.mingw_bin else 'gcc'
            cmd=[cc,'-O2','-std=c99','-fno-builtin',str(P/'b08_v0016a.c'),str(ROOT/'runtime/hrdbf_embedded_windows.c')]
        else:cmd=['gcc','-no-pie',str(P/'b08_v0016a.c'),str(ROOT/'generated/hrdbf_linux.s')]
        subprocess.run(cmd+['-o',str(exe)],check=True)
        for driver in ('ntx','cdx'):
            (d/(driver+'.dbf')).write_bytes(rows())
            for key,pred in [('UPPER(AMOUNT)','0'),('SUBSTR(NAME,0,1)','0'),('NAME','0AMOUNT >= 1.234'),
                             ('NAME','0AMOUNT < CITY'),('NAME','0NAME = "a"'),('NAME','0AMOUNT >')]:
                q=subprocess.run([str(exe),driver,key,pred],cwd=d,capture_output=True,timeout=10)
                assert q.returncode==1,(driver,key,pred,q.returncode,q.stderr)
                assert (d/(driver+'.dbf')).read_bytes()==rows()
        subprocess.run([str(exe)],cwd=d,check=True,timeout=30)
        raw=(d/'live.ntx').read_bytes()
        assert KEY in raw[:278]
        assert ntx_entries(raw)==[(1,b'A     0020260101'),(2,b'A     AA20260102'),(3,b'B     BB20260103')]
        assert KEY in (d/'cdx.cdx').read_bytes()
        print('PASS NTX/CDX fixed-width expressions, numeric FOR, exact string FOR, dependency changes, DELETE/RECALL, reopen, invalid grammar and persisted key bytes')
if __name__=='__main__':main()
