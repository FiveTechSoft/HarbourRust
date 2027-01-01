"""Run with python3 on Linux, using the actual runtime in a temporary directory."""
import pathlib, subprocess, tempfile
from check_b08_b09_v0013 import fixture

source = pathlib.Path(__file__).resolve().with_name('v0062c3b_linux.c')
with tempfile.TemporaryDirectory() as tmp:
    exe = pathlib.Path(tmp) / 'probe'
    subprocess.run(['gcc','-std=c99','-O1',source,'-o',exe],check=True)
    for ldid, cp in enumerate((437,850,1252),1):
        for ext in ('ntx','cdx'):
            for mode in ('normal','unique','binary','multi'):
                with tempfile.TemporaryDirectory(dir=tmp) as work:
                    dbf = pathlib.Path(work) / 'test.dbf'
                    rows = [(c.encode(f'cp{cp}')+b' ',) for c in 'OÑNAáa']
                    data = bytearray(fixture([('NAME','C',2,0)],rows*(200 if mode=='multi' else 1)))
                    data[29] = ldid
                    dbf.write_bytes(data)
                    key = 'NAME' if mode=='binary' else f'HRES1_{cp}(NAME)'
                    subprocess.run([exe,ext,mode,key],cwd=work,check=True,timeout=60)
                    if mode=='normal':
                        bag = pathlib.Path(work)/('test.cdx' if ext=='cdx' else 'alpha.ntx')
                        before = bag.read_bytes()
                        data = bytearray(dbf.read_bytes())
                        data[29] = ldid%3+1
                        dbf.write_bytes(data)
                        r = subprocess.run([exe,ext,'reopen',key],cwd=work,capture_output=True,timeout=15)
                        assert r.returncode>0 and b'hbc:' in r.stderr+r.stdout, r
                        assert bag.read_bytes()==before and dbf.read_bytes()==data
                    print(cp,ext,mode,'PASS')
print('V0062C3B Linux native PASS')
