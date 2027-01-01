"""Windows compiler/runtime gate. Run only after regenerating Windows ASM."""
import argparse
import os
from pathlib import Path
import shutil
import struct
import subprocess
import tempfile
from check_advanced_orders import fixture, compound_fixture
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[1]
def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('--compiler',required=True,type=Path)
    ap.add_argument('--harbour',required=True,type=Path)
    ap.add_argument('--mingw-bin',required=True,type=Path)
    a=ap.parse_args()
    compiler,harbour,mingw=(p.resolve() for p in (a.compiler,a.harbour,a.mingw_bin))
    env=os.environ.copy()
    env['PATH']=str(mingw)+os.pathsep+env.get('PATH','')
    env['HBC_GCC']=str(mingw/'gcc.exe')
    cases=[
      *[('dynamic_structure',mode,'2 CLAVE C PRECIO 2 2 CLAVE NUEVO 15') for mode in ('native','static','dll')],
      *[('b01_create_extended',mode,'2 CLAVE N 2 2 M MEMO DBT 1 M MEMO FPT') for mode in ('native','static','dll')],
      ('memo_record_lock','native','.T. DBT .T. FPT DBT FPT'),
      ('multi_orders','native','.T. 2 .T. 1 .T. 4 .T. 1 .T. 4'),
      ('advanced_orders','native','.T. 1 .T. 1 .T. 1200 .T. 1200 .T. 1200 .T. 1 .T. 1200 .T. 1 .T. 1200 2400 2399 .T. 1 .T. 1 .T. 1'),
      *[('shared_lock',mode,'.T. 4') for mode in ('native','static','dll')]
    ]
    for name,mode,expected in cases:
        with tempfile.TemporaryDirectory(prefix=f'hr-{name}-{mode}-') as tmp:
            d=Path(tmp)
            shutil.copyfile(ROOT/'tests/gui-native/products_v3.dbf',d/'products.dbf')
            if name=='advanced_orders':
                (d/'advanced.dbf').write_bytes(fixture())
                (d/'ntx.dbf').write_bytes(fixture(2400))
                (d/'compound.dbf').write_bytes(compound_fixture())
            if name=='memo_record_lock':
                for version,width,ext in [(0x83,10,'dbt'),(0xf5,4,'fpt')]:
                    h=bytearray(65);h[0]=version
                    struct.pack_into('<IHH',h,4,1,65,width+1)
                    h[32:36]=b'NOTE';h[43]=77;h[48]=width;h[64]=13
                    (d/('shared_'+ext+'.dbf')).write_bytes(h+b' '+(b' '*width if width==10 else bytes(width))+b'\x1a')
                    mh=bytearray(512)
                    if ext=='dbt':struct.pack_into('<I',mh,0,1)
                    else:struct.pack_into('>I',mh,0,8);struct.pack_into('>H',mh,6,64)
                    (d/('shared_'+ext+'.'+ext)).write_bytes(mh)
            exe=d/(name+'.exe')
            command=[str(compiler),str(HERE/(name+'.prg')),str(exe),'--target=windows']
            if mode!='native': command+=['--harbour-rdd','--harbour-dir='+str(harbour)]
            if mode=='dll': command+=['--harbour-dll']
            subprocess.run(command,cwd=d,env=env,check=True,timeout=180)
            p=subprocess.run([str(exe)],cwd=d,env=env,check=False,capture_output=True,timeout=60,text=True)
            if p.returncode:
                raise RuntimeError(f"{name} {mode}: exit {p.returncode}\nSTDOUT:\n{p.stdout}\nSTDERR:\n{p.stderr}")
            observed=' '.join(p.stdout.split())
            assert observed==expected and not p.stderr,(name,mode,observed,expected,p.stderr)
            if name=='b01_create_extended':
                assert (d/'memo_dbt.dbt').is_file() and (d/'memo_fpt.fpt').is_file(),(name,mode,'memo sidecar missing')
                assert not (d/'memo_dbt.fpt').exists() and not (d/'memo_fpt.dbt').exists(),(name,mode,'wrong memo format')
            print('PASS',name,mode)
    print(f'{len(cases)}/{len(cases)} Windows cases passed')
if __name__=='__main__': main()
