"""Smoke test Linux x86-64 with the internal ELF assembler."""
import pathlib
import subprocess
import tempfile
import argparse
from check_b08_b09_v0013 import fixture

parser = argparse.ArgumentParser()
parser.add_argument('--compiler',required=True,type=pathlib.Path)
args = parser.parse_args()
with tempfile.TemporaryDirectory(prefix='hr63-') as tmp:
    d = pathlib.Path(tmp)
    data = bytearray(fixture([('NAME','C',2,0)],[(b'O ',),(b'\xa5 ',),(b'N ',)]))
    data[29] = 2
    (d/'sample.dbf').write_bytes(data)
    prg = d/'test.prg'
    prg.write_text('''FUNCTION Main()
 dbUseArea(.T.,"DBFNTX","sample.dbf","SAMPLE",.F.,.F.)
 ? HRDbCodepage(-1),HRDbCodepage(1252)
 OrdCreate("alpha.ntx","ALPHA","HRES1_850(NAME)")
 ? dbSeek(Chr(241)),RecNo()
 dbSkip(1)
 ? RecNo()
 dbCloseAll()
RETURN NIL
''',encoding='ascii')
    exe = d/'test'
    subprocess.run([args.compiler.resolve(),prg,exe,'--target=linux'],cwd=d,check=True,timeout=180)
    assert exe.read_bytes()[:4]==b'\x7fELF'
    r = subprocess.run([exe],cwd=d,check=True,capture_output=True,timeout=30)
    assert r.stdout.split()==b'850 1252 .T. 2 1'.split(),r.stdout
    assert (d/'sample.dbf').read_bytes()==data
    print('V0063 internal ELF PASS')
