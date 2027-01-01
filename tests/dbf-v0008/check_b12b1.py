"""Test native order metadata through real Linux blob / MinGW C runtime."""
import argparse, os, pathlib, subprocess, tempfile
from check_b10 import table
from check_b12a import ROWS
P=pathlib.Path(__file__).resolve().parent
ROOT=P.parents[1]
def main():
    p=argparse.ArgumentParser()
    p.add_argument('--mingw-bin',type=pathlib.Path);a=p.parse_args()
    with tempfile.TemporaryDirectory(prefix='hr-b12b1-') as t:
        d=pathlib.Path(t)
        for kind in ('ntx','cdx'):(d/('meta_'+kind+'.dbf')).write_bytes(table(ROWS))
        exe=d/('test.exe' if os.name=='nt' else 'test')
        if os.name=='nt':
            cc=str(a.mingw_bin.resolve()/'gcc.exe') if a.mingw_bin else 'gcc'
            cmd=[cc,'-O2','-std=c99','-fno-builtin',str(P/'b12b1_metadata.c'),str(ROOT/'runtime/hrdbf_embedded_windows.c')]
        else:cmd=['gcc','-Wall','-Wextra','-Werror','-no-pie',str(P/'b12b1_metadata.c'),str(ROOT/'generated/hrdbf_linux.s')]
        subprocess.run(cmd+['-o',str(exe)],check=True)
        subprocess.run([str(exe)],cwd=d,check=True,timeout=30)
        original={f.name:f.read_bytes() for f in d.iterdir() if f.suffix in ('.dbf','.ntx','.cdx')}
        subprocess.run([str(exe),'inspect'],cwd=d,check=True,timeout=15)
        assert original=={f.name:f.read_bytes() for f in d.iterdir() if f.suffix in ('.dbf','.ntx','.cdx')}
        for case,diagnostic in [('invalid',b'unsupported read-only selector'),('noarea',b'Workarea not in use')]:
            r=subprocess.run([str(exe),case],cwd=d,capture_output=True,timeout=15)
            assert r.returncode==1 and diagnostic in r.stderr,(case,r.returncode,r.stderr)
            assert original=={f.name:f.read_bytes() for f in d.iterdir() if f.suffix in ('.dbf','.ntx','.cdx')}
        print('PASS B12B1 native NTX/CDX bag/name/count, key expressions, flags/types, scopes/logical/raw counts, cursor/ownership/reopen, invalid queries preserve disk')
if __name__=='__main__':main()
