"""Actual generated Linux runtime / MinGW C; metadata ownership, isolation."""
import argparse, os, pathlib, subprocess, tempfile
from check_b10 import table
from check_b12a import ROWS
from check_b08_b09_v0013 import fixture
P=pathlib.Path(__file__).resolve().parent
ROOT=P.parents[1]
def main():
    p=argparse.ArgumentParser();p.add_argument('--mingw-bin',type=pathlib.Path);a=p.parse_args()
    with tempfile.TemporaryDirectory(prefix='hr-b12b2-') as t:
        d=pathlib.Path(t);raw=bytearray(table(ROWS));raw[1:4]=bytes([126,12,28]);(d/'meta.dbf').write_bytes(raw)
        (d/'other.dbf').write_bytes(fixture([('AMOUNT','N',10,2),('DAY','D',8,0)],[(b'     12.50',b'20261228')]))
        exe=d/('test.exe' if os.name=='nt' else 'test')
        if os.name=='nt':
            cc=str(a.mingw_bin.resolve()/'gcc.exe') if a.mingw_bin else 'gcc'
            cmd=[cc,'-O2','-std=c99','-fno-builtin',str(P/'b12b2_metainfo.c'),str(ROOT/'runtime/hrdbf_embedded_windows.c')]
        else:cmd=['gcc','-Wall','-Wextra','-Werror','-no-pie',str(P/'b12b2_metainfo.c'),str(ROOT/'generated/hrdbf_linux.s')]
        subprocess.run(cmd+['-o',str(exe)],check=True)
        original={f.name:f.read_bytes() for f in d.glob('*.dbf')}
        subprocess.run([str(exe)],cwd=d,check=True,timeout=30)
        assert original=={f.name:f.read_bytes() for f in d.glob('*.dbf')}
        for case,diagnostic in [('invalid',b'DbInfo unsupported'),('rddtype',b'RddList expects')]:
            r=subprocess.run([str(exe),case],cwd=d,capture_output=True,timeout=15)
            assert r.returncode==1 and diagnostic in r.stderr,(case,r.returncode,r.stderr)
            assert original=={f.name:f.read_bytes() for f in d.glob('*.dbf')}
        print('PASS B12B2 native DbStruct rows and owned strings, DbInfo flags/date/locks, DbFilter owned text/blocks/areas, RddName/RddList, no disk changes')
if __name__=='__main__':main()
