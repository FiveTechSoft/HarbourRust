"""Actual generated Linux runtime / Windows C runtime predicate gate."""
import argparse, os, pathlib, subprocess, tempfile, struct
from check_b08_b09_v0013 import fixture
P=pathlib.Path(__file__).resolve().parent
ROOT=P.parents[1]
def rows():
    return fixture([('NAME','C',6,0),('ACTIVE','L',1,0),('VIP','L',1,0)],
        [(k.ljust(6),a,v) for k,a,v in [(b'A',b'F',b'F'),(b'B',b'T',b'F'),(b'C',b'F',b'T'),(b'D',b'T',b'T'),(b'E',b'F',b'F')]])
def main():
    p=argparse.ArgumentParser();p.add_argument('--mingw-bin',type=pathlib.Path);a=p.parse_args()
    with tempfile.TemporaryDirectory(prefix='hr15-') as t:
        d=pathlib.Path(t);exe=d/('test.exe' if os.name=='nt' else 'test')
        if os.name=='nt':
            cc=str(a.mingw_bin.resolve()/'gcc.exe') if a.mingw_bin else 'gcc'
            cmd=[cc,'-O2','-std=c99','-fno-builtin',str(P/'b08_v0015.c'),str(ROOT/'runtime/hrdbf_embedded_windows.c')]
        else:
            cmd=['gcc','-no-pie',str(P/'b08_v0015.c'),str(ROOT/'generated/hrdbf_linux.s')]
        subprocess.run(cmd+['-o',str(exe)],check=True)
        (d/'pred.dbf').write_bytes(rows())
        for expr in ('0NAME','0ACTIVE .AND.','0ACTIVE .OR. VIP)', '0(ACTIVE','0DELETED(1)','0ACTIVE VIP','0'+'.NOT.'*17+'ACTIVE','0'+'.T..OR.'*32+'.T.'):
            before=(d/'pred.dbf').read_bytes()
            q=subprocess.run([str(exe),expr],cwd=d,capture_output=True,timeout=10)
            assert q.returncode==1 and b'logical field' in q.stderr,q
            assert (d/'pred.dbf').read_bytes()==before and not (d/'pred.cdx').exists()
        subprocess.run([str(exe)],cwd=d,check=True,timeout=60)
        raw=(d/'pred.cdx').read_bytes()
        for i,expr in enumerate((b'(ACTIVE .OR. VIP) .AND. .NOT. DELETED()',b'ACTIVE .OR. VIP .AND. .F. .OR. .NOT. VIP',b'ACTIVE .OR. VIP')):
            at=1536+1024*i
            kl,fl=struct.unpack_from('<HH',raw,at+504)
            assert fl==len(expr)+1 and raw[at+512+kl:at+512+kl+fl]==expr+b'\0'
        print('PASS CDX compound predicates, precedence, field changes, delete/recall, multiple TAG, shared FLock, reopen, invalid expressions and disk format')
if __name__=='__main__':main()
