"""B10 actual DBF codec/blob tests."""
import argparse, os, pathlib, subprocess, tempfile
from check_b08_b09_v0013 import fixture
P=pathlib.Path(__file__).resolve().parent
ROOT=P.parents[1]
def table(rows):
    return fixture([('KEY','C',2,0),('NUM','N',5,0),('ACTIVE','L',1,0)],
                   [(key.encode().ljust(2),f'{n:5d}'.encode(),b'T' if active else b'F') for key,n,active in rows])
def fixtures(d):
    view=table([('A',1,True),('A',2,True),('B',3,False),('C',4,True),('D',5,True)])
    parent=table([('A',1,True),('B',2,True),('Z',99,True)])
    child=table([('B',2,True),('A',1,True),('C',3,True)])
    for name in ('view_ntx','view_cdx'):(d/(name+'.dbf')).write_bytes(view)
    (d/'parent.dbf').write_bytes(parent)
    for name in ('child_ntx','child_cdx','child_num_ntx','child_num_cdx','other'):(d/(name+'.dbf')).write_bytes(child)
def main():
    a=argparse.ArgumentParser();a.add_argument('--mingw-bin',type=pathlib.Path);args=a.parse_args()
    with tempfile.TemporaryDirectory(prefix='hr-b10-') as t:
        d=pathlib.Path(t);fixtures(d);exe=d/('test.exe' if os.name=='nt' else 'test')
        if os.name=='nt':
            cc=str(args.mingw_bin.resolve()/'gcc.exe') if args.mingw_bin else 'gcc'
            cmd=[cc,'-O2','-std=c99','-fno-builtin',str(P/'b10_views.c'),str(ROOT/'runtime/hrdbf_embedded_windows.c')]
        else:cmd=['gcc','-no-pie',str(P/'b10_views.c'),str(ROOT/'generated/hrdbf_linux.s')]
        subprocess.run(cmd+['-o',str(exe)],check=True)
        original=(d/'view_ntx.dbf').read_bytes()
        for bad in ('invalid','cycle'):
            q=subprocess.run([str(exe),bad],cwd=d,capture_output=True,timeout=10)
            assert q.returncode==1,(bad,q.returncode,q.stderr)
            assert (d/'view_ntx.dbf').read_bytes()==original
        subprocess.run([str(exe)],cwd=d,check=True,timeout=30)
        print('PASS B10 filters natural/NTX/CDX, duplicates, soft SEEK, SET DELETED, descending, EOF/BOF, edits, area-local filters, C/N relations, EOF, close/reuse and rejection')
if __name__=='__main__':main()
