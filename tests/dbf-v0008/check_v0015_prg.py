"""Compile the predicate command using the native compiler, optionally Harbour."""
import argparse, os, shutil, subprocess, tempfile
from pathlib import Path
from check_v0015 import rows
HERE=Path(__file__).resolve().parent
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--compiler',type=Path,required=True)
    p.add_argument('--hbmk2',type=Path)
    a=p.parse_args();hbc=a.compiler.resolve()
    hbmk2=a.hbmk2.resolve() if a.hbmk2 else None
    ext='.exe' if os.name=='nt' else '';target='windows' if os.name=='nt' else 'linux'
    with tempfile.TemporaryDirectory(prefix='hr15-prg-') as t:
        for engine in ('native','harbour') if hbmk2 else ('native',):
            d=Path(t)/engine;d.mkdir();(d/'pred.dbf').write_bytes(rows())
            src=d/'b08_v0015_predicate.prg';shutil.copyfile(HERE/src.name,src)
            exe=d/('test'+ext)
            cmd=[str(hbc),str(src),str(exe),'--target='+target] if engine=='native' else [str(hbmk2),str(src),'-gtstd','-o'+str(exe)]
            subprocess.run(cmd,cwd=d,check=True,timeout=180)
            r=subprocess.run([str(exe)],cwd=d,capture_output=True,text=True,timeout=30)
            assert r.returncode==0 and not r.stderr,(r.returncode,r.stdout,r.stderr)
            assert ' '.join(r.stdout.split())=='2 .T. 1 .F. .T. 1 4 1',r.stdout
            print('PASS',engine,'PRG boolean CDX predicate, DELETE/RECALL, reopen')
if __name__=='__main__':main()
