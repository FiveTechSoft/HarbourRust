"""B12A native order-navigation suite, actual Linux ASM / Windows C."""
import argparse, os, pathlib, subprocess, tempfile
from check_b10 import table
from check_b08_b09_v0013 import fixture
P=pathlib.Path(__file__).resolve().parent
ROOT=P.parents[1]
ROWS=[('C',30,True),('A',10,True),('B',20,False),('A',11,True),
      ('D',40,True),('E',50,False),('B',21,True),('BC',22,True)]
def fixtures(d):
    for name in ('scope_ntx','scope_cdx','other'):
        (d/(name+'.dbf')).write_bytes(table(ROWS))
    typed=fixture([('AMOUNT','N',10,2),('DAY','D',8,0)],
                  [(f'{x:10.2f}'.encode(),day.encode()) for x,day in [
                      (12.5,'20260103'),(-3.25,'20260101'),(0,'20260102'),
                      (-22.5,'20260104'),(-3.25,'20260102'),(1200,'20260105')]])
    for name in ('typed_ntx','typed_cdx'):
        (d/(name+'.dbf')).write_bytes(typed)
def main():
    p=argparse.ArgumentParser()
    p.add_argument('--mingw-bin',type=pathlib.Path)
    a=p.parse_args()
    with tempfile.TemporaryDirectory(prefix='hr-b12a-') as t:
        d=pathlib.Path(t);fixtures(d)
        exe=d/('test.exe' if os.name=='nt' else 'test')
        if os.name=='nt':
            cc=str(a.mingw_bin.resolve()/'gcc.exe') if a.mingw_bin else 'gcc'
            cmd=[cc,'-O2','-std=c99','-fno-builtin',str(P/'b12a_orders.c'),str(ROOT/'runtime/hrdbf_embedded_windows.c')]
        else:
            cmd=['gcc','-no-pie',str(P/'b12a_orders.c'),str(ROOT/'generated/hrdbf_linux.s')]
        subprocess.run(cmd+['-o',str(exe)],check=True)
        subprocess.run([str(exe)],cwd=d,check=True,timeout=60)
        original=tuple((d/n).read_bytes() for n in ('scope_ntx.dbf','alpha.ntx'))
        for case in ('badside','badtype'):
            r=subprocess.run([str(exe),case],cwd=d,capture_output=True,timeout=15)
            assert r.returncode==1 and b'OrdScope' in r.stderr,(case,r.returncode,r.stderr)
            assert original==tuple((d/n).read_bytes() for n in ('scope_ntx.dbf','alpha.ntx'))
        print('PASS B12A runtime NTX/CDX logical count/no/goto, name/number, inclusive prefix and duplicate scopes, descending, natural order, independent scope per tag/area, tag insertion, seek, filter/deleted, key edits/reopen, numeric and date bounds, invalid bounds rejected without disk changes')
if __name__=='__main__':main()
