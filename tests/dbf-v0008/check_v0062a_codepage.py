"""Audit raw legacy text bytes and language-driver preservation (not conversion)."""
import argparse, os, pathlib, subprocess, tempfile
from check_b08_b09_v0013 import fixture

def main():
    p=argparse.ArgumentParser(); p.add_argument('--compiler',type=pathlib.Path,required=True); p.add_argument('--mingw-bin',type=pathlib.Path); a=p.parse_args()
    env=os.environ.copy()
    if a.mingw_bin:
        env['PATH']=str(a.mingw_bin.resolve())+os.pathsep+env.get('PATH',''); env['HBC_GCC']=str(a.mingw_bin.resolve()/'gcc.exe')
    flags=['--target='+('windows' if os.name=='nt' else 'linux')]+([] if os.name=='nt' else ['--external-as'])
    with tempfile.TemporaryDirectory(prefix='hr-v0062a-') as tmp:
        d=pathlib.Path(tmp)
        for i,(mark,codec) in enumerate([(1,'cp437'),(2,'cp850'),(3,'cp1252'),(0,'cp850')],1):
            raw='\u00e1\u00e9\u00ed\u00f3\u00fa\u00f1'.encode(codec)
            original=bytearray(fixture([('NAME','C',6,0)],[(raw,)])); original[29]=mark
            dbf=d/'table.dbf'; dbf.write_bytes(original)
            stem=f'probe_{i:03d}'; prg=d/(stem+'.prg'); exe=d/(stem+('.exe' if os.name=='nt' else ''))
            prg.write_text('FUNCTION Main()\n   dbUseArea(.T.,"DBFNTX","table.dbf","T",.F.,.T.)\n   ? FieldGet(1)\n   dbCloseAll()\nRETURN NIL\n',encoding='ascii')
            subprocess.run([str(a.compiler.resolve()),str(prg),str(exe),*flags],cwd=d,env=env,check=True,timeout=180)
            r=subprocess.run([str(exe)],cwd=d,env=env,capture_output=True,timeout=60)
            assert r.returncode==0,(codec,r.returncode,r.stderr)
            assert r.stdout.strip(b' \r\n\t')==raw,(codec,raw.hex(),r.stdout.hex())
            assert dbf.read_bytes()==original,(codec,'DBF changed')
            print(f'LDID {mark:02X} {codec}: raw bytes preserved')
    print('V0062A PASS')
if __name__=='__main__': main()
