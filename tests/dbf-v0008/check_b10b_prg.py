"""B10B: test actual PRGs with the native compiler; optionally compare Harbour."""
import argparse, os, subprocess, tempfile, pathlib
from check_b10 import fixtures
P=pathlib.Path(__file__).resolve().parent
def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--compiler',type=pathlib.Path,required=True)
    parser.add_argument('--hbmk2',type=pathlib.Path)
    a=parser.parse_args()
    target='windows' if os.name=='nt' else 'linux'
    expected='2 3 4 2 3 4 5 2 3 2 3 4 4 5 1 1 2 2'
    with tempfile.TemporaryDirectory(prefix='hr-b10b-prg-') as t:
        for engine in ('native','harbour') if a.hbmk2 else ('native',):
            d=pathlib.Path(t)/engine;d.mkdir();fixtures(d)
            exe=d/('b10b.exe' if os.name=='nt' else 'b10b')
            src=P/'b10b_callbacks.prg'
            cmd=[str(a.compiler.resolve()),str(src),str(exe),'--target='+target] if engine=='native' else [str(a.hbmk2.resolve()),str(src),'-gtstd','-o'+str(exe)]
            subprocess.run(cmd,cwd=d,check=True,timeout=180)
            r=subprocess.run([str(exe)],cwd=d,capture_output=True,text=True,timeout=30)
            if r.returncode != 0:
                raise AssertionError(f"{engine}: exit={r.returncode}\nstdout: {r.stdout}\nstderr: {r.stderr}")
            assert not r.stderr,(engine,r.stderr)
            actual=' '.join(r.stdout.split())
            assert actual==expected,(engine,actual,expected)
            print('PASS '+engine+' B10B PRG')
if __name__=='__main__':main()
