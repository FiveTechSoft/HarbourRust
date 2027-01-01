"""Compiler-level NTX FOR/UNIQUE and optional bidirectional Harbour 3.0 oracle."""
import argparse, os, shutil, subprocess, tempfile, struct
from pathlib import Path
from check_v0015b import rows
from check_b08_b09_v0013 import ntx_entries
HERE=Path(__file__).resolve().parent
def report_headers(d,engine):
    for n in ('live','uniq','rev'):
        p=d/(n+'.ntx')
        if not p.exists():continue
        raw=p.read_bytes()
        print(engine,n,'signature',raw[:2].hex(),'options',raw[278:282].hex(),
              'condition',repr(raw[282:538].split(b'\0',1)[0]),'meta',raw[538:550].hex(),
              'entries',[(r,k.decode('ascii',errors='replace')) for r,k in ntx_entries(raw)],flush=True)
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--compiler',type=Path,required=True)
    p.add_argument('--hbmk2',type=Path)
    a=p.parse_args();hbc=a.compiler.resolve();hbmk2=a.hbmk2.resolve() if a.hbmk2 else None
    ext='.exe' if os.name=='nt' else '';target='windows' if os.name=='nt' else 'linux'
    with tempfile.TemporaryDirectory(prefix='hr15b-prg-') as t:
        root=Path(t)
        def run(case,engine,d):
            src=d/(case+'.prg');shutil.copyfile(HERE/src.name,src);exe=d/(engine+'_'+case+ext)
            cmd=[str(hbc),str(src),str(exe),'--target='+target] if engine=='native' else [str(hbmk2),str(src),'-gtstd','-o'+str(exe)]
            subprocess.run(cmd,cwd=d,check=True,timeout=180)
            q=subprocess.run([str(exe)],cwd=d,capture_output=True,text=True,timeout=30)
            assert q.returncode==0 and not q.stderr,(engine,case,q.returncode,q.stdout,q.stderr)
            return ' '.join(q.stdout.split())
        engines=('native','harbour') if hbmk2 else ('native',)
        # Produce both fixtures first, so byte evidence is retained in output
        # even if the first consumer rejects the candidate profile.
        for producer in engines:
            d=root/producer;d.mkdir();(d/'pred.dbf').write_bytes(rows())
            run('b08_v0015b_make',producer,d);report_headers(d,producer)
        for producer in engines:
            d=root/producer
            for consumer in engines:
                got=run('b08_v0015b_read',consumer,d)
                assert got=='2 3 4 .T. 1 2 4 5 .T. 4 2 .T.',(producer,consumer,got)
                print('PASS',producer,'->',consumer,'NTX FOR/UNIQUE')
        got=run('b08_v0015b_update','native',root/'native')
        assert got=='.T. 3 .F. .T. 3',got
        print('PASS native NTX updates condition, DELETE/RECALL and commit')
if __name__=='__main__':main()
