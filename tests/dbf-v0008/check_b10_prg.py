"""Native PRG and optional Harbour comparison of common commands."""
import argparse,os,subprocess,tempfile,pathlib
from check_b10 import fixtures
P=pathlib.Path(__file__).resolve().parent
def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--compiler',type=pathlib.Path,required=True)
    parser.add_argument('--hbmk2',type=pathlib.Path)
    a=parser.parse_args()
    target='windows' if os.name=='nt' else 'linux'
    with tempfile.TemporaryDirectory(prefix='hr-b10-prg-') as t:
        root=pathlib.Path(t)
        def run(case,engine):
            d=root/(case+'_'+engine);d.mkdir();fixtures(d)
            exe=d/('b10.exe' if os.name=='nt' else 'b10')
            src=P/(case+'.prg')
            cmd=[str(a.compiler.resolve()),str(src),str(exe),'--target='+target] if engine=='native' else [str(a.hbmk2.resolve()),str(src),'-gtstd','-o'+str(exe)]
            subprocess.run(cmd,cwd=d,check=True,timeout=180)
            r=subprocess.run([str(exe)],cwd=d,check=True,capture_output=True,text=True,timeout=30)
            assert not r.stderr,(case,engine,r.stderr)
            return ' '.join(r.stdout.split())
        expected='2 5 5 2 .T. 2 .F. 4 4 1 2 5 1 2 1 .T. 2'
        actual=run('b10_views','native')
        assert actual==expected,(actual,expected)
        print('PASS native B10 PRG')
        common='2 4 5 .T. 2 4 1 2 1 .T.'
        actual=run('b10_oracle','native')
        assert actual==common,(actual,common)
        print('PASS native B10 common command forms')
        if a.hbmk2:
            actual=run('b10_oracle','harbour')
            assert actual==common,(actual,common)
            print('PASS Harbour B10 common command forms')
if __name__=='__main__':main()
