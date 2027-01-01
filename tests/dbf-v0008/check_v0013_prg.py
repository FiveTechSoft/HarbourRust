"""Compiler-level V0013 gate and optional bidirectional official Harbour interchange."""
import argparse, os, shutil, subprocess, tempfile
from pathlib import Path
from check_b08_b09_v0013 import numeric_fixture, chars
HERE=Path(__file__).resolve().parent
def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--compiler',required=True,type=Path)
    ap.add_argument('--hbmk2',type=Path,help='optional real Harbour build tool')
    a=ap.parse_args()
    hbc=a.compiler.resolve()
    hbmk2=a.hbmk2.resolve() if a.hbmk2 else None
    ext='.exe' if os.name=='nt' else ''
    target='windows' if os.name=='nt' else 'linux'
    with tempfile.TemporaryDirectory(prefix='hr13-prg-') as tmp:
        root=Path(tmp)
        def execute(exe,cwd):
            p=subprocess.run([str(exe)],cwd=cwd,capture_output=True,text=True,timeout=30)
            assert p.returncode==0 and not p.stderr,(exe,p.returncode,p.stdout,p.stderr)
            return ' '.join(p.stdout.split())
        def build(case,engine,folder):
            src=folder/(case+'.prg')
            shutil.copyfile(HERE/src.name,src)
            exe=folder/(engine+'_'+case+ext)
            if engine=='native':
                subprocess.run([str(hbc),str(src),str(exe),'--target='+target],cwd=folder,check=True,timeout=180)
            else:
                subprocess.run([str(hbmk2),str(src),'-gtstd','-o'+str(exe)],cwd=folder,check=True,timeout=180)
            return exe
        for producer in ('native','harbour') if hbmk2 else ('native',):
            folder=root/producer;folder.mkdir()
            (folder/'numeric.dbf').write_bytes(numeric_fixture())
            (folder/'desc.dbf').write_bytes(chars())
            result=execute(build('b08_v0013_make',producer,folder),folder)
            assert result=='.T. 2 3',(producer,result)
            for consumer in ('native','harbour') if hbmk2 else ('native',):
                result=execute(build('b08_v0013_read',consumer,folder),folder)
                # Descending duplicate-order convention is also part of the
                # real-Harbour comparison; any mismatch must be investigated.
                assert result=='1 .T. 2 .T. 4 3 4',(producer,consumer,result)
                print('PASS',producer,'->',consumer,'NTX/CDX exchange')
        folder=root/'refresh';folder.mkdir()
        (folder/'plain.dbf').write_bytes(chars())
        result=execute(build('b09_v0013_refresh','native',folder),folder)
        assert result=='.T. 4 .F.',result
        print('PASS dbRefresh() native PRG')
if __name__=='__main__':main()
