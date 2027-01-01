"""Compiler-level NTX/CDX computed keys and comparisons and optional bidirectional Harbour 3.0 oracle."""
import argparse, os, shutil, subprocess, tempfile, struct
from pathlib import Path
from check_v0016a import rows
from check_b08_b09_v0013 import ntx_entries
HERE=Path(__file__).resolve().parent
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--compiler',type=Path,required=True)
    p.add_argument('--hbmk2',type=Path)
    a=p.parse_args();hbc=a.compiler.resolve();hbmk2=a.hbmk2.resolve() if a.hbmk2 else None
    ext='.exe' if os.name=='nt' else '';target='windows' if os.name=='nt' else 'linux'
    with tempfile.TemporaryDirectory(prefix='hr16a-prg-') as t:
        root=Path(t)
        def run(case,engine,d):
            src=d/(case+'.prg')
            shutil.copyfile(HERE/src.name,src)
            # Harbour links static RTL functions referenced by its PRG.
            # Index expressions are evaluated dynamically when a bag opens;
            # the reader must explicitly retain their function symbols.
            # Do not send these Harbour-only REQUESTs to HarbourRust.
            if engine=='harbour' and case=='b08_v0016a_read':
                src.write_bytes(b'REQUEST UPPER, LOWER, LEFT, RIGHT, SUBSTR, DTOS, DELETED\n'+src.read_bytes())
            exe=d/(engine+'_'+case+ext)
            cmd=[str(hbc),str(src),str(exe),'--target='+target] if engine=='native' else [str(hbmk2),str(src),'-gtstd','-o'+str(exe)]
            subprocess.run(cmd,cwd=d,check=True,timeout=180)
            q=subprocess.run([str(exe)],cwd=d,capture_output=True,text=True,timeout=30)
            assert q.returncode==0 and not q.stderr,(engine,case,q.returncode,q.stdout,q.stderr)
            return ' '.join(q.stdout.split())
        engines=('native','harbour') if hbmk2 else ('native',)
        expected='2 1 .T. .T. 1 4 .T. 2 .T.'
        for producer in engines:
            d=root/producer;d.mkdir()
            for driver in ('ntx','cdx'):(d/(driver+'.dbf')).write_bytes(rows())
            run('b08_v0016a_make',producer,d)
            print('PASS',producer,'creation of both index formats')
        for producer in engines:
            for consumer in engines:
                got=run('b08_v0016a_read',consumer,root/producer)
                assert got==expected+' '+expected,(producer,consumer,got)
                print('PASS',producer,'->',consumer,'NTX/CDX computed keys and comparisons')
if __name__=='__main__':main()
