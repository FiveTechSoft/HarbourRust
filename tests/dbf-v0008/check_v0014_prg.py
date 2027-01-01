"""Compiler-level V0014 and optional Harbour oracle for fresh conditional/UNIQUE tags."""
import argparse, os, shutil, subprocess, tempfile
from pathlib import Path
from check_b08_b09_v0014 import rows
HERE=Path(__file__).resolve().parent
def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--compiler',type=Path,required=True);p.add_argument('--hbmk2',type=Path);a=p.parse_args()
    hbc=a.compiler.resolve();hbmk2=a.hbmk2.resolve() if a.hbmk2 else None
    ext='.exe' if os.name=='nt' else '';target='windows' if os.name=='nt' else 'linux'
    with tempfile.TemporaryDirectory(prefix='hr14-prg-') as t:
        root=Path(t)
        def run(case,engine,d):
            src=d/(case+'.prg');shutil.copyfile(HERE/src.name,src);exe=d/(engine+'_'+case+ext)
            cmd=[str(hbc),str(src),str(exe),'--target='+target] if engine=='native' else [str(hbmk2),str(src),'-gtstd','-o'+str(exe)]
            subprocess.run(cmd,cwd=d,check=True,timeout=180)
            q=subprocess.run([str(exe)],cwd=d,capture_output=True,text=True,timeout=30)
            assert q.returncode==0 and not q.stderr,(q.returncode,q.stdout,q.stderr)
            return ' '.join(q.stdout.split())
        engines=('native','harbour') if hbmk2 else ('native',)
        for producer in engines:
            d=root/producer;d.mkdir();(d/'filter.dbf').write_bytes(rows())
            run('b08_v0014_make',producer,d)
            for consumer in engines:
                got=run('b08_v0014_read',consumer,d)
                # Oracle comparison deliberately tests duplicate representative as well.
                assert got=='2 3 4 .F. 4 2 .T.',(producer,consumer,got)
                print('PASS',producer,'->',consumer,'conditional/UNIQUE CDX')
            if producer=='native':
                got=run('b08_v0014_update','native',d)
                assert got=='.T. 1 .T. 3',got
                print('PASS native PRG updates condition and commits')
if __name__=='__main__':main()
