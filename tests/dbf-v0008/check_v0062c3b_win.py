"""Native integration tests for versioned Spanish primary keys."""
import argparse
import os
from pathlib import Path
import subprocess
import tempfile
from check_b08_b09_v0013 import fixture

parser = argparse.ArgumentParser()
parser.add_argument('--compiler', type=Path, required=True)
parser.add_argument('--mingw-bin', type=Path)
args = parser.parse_args()
env = os.environ.copy()
flags = ['--target=windows'] if os.name == 'nt' else ['--target=linux','--external-as']
if args.mingw_bin:
    env['PATH'] = str(args.mingw_bin.resolve()) + os.pathsep + env.get('PATH','')
    env['HBC_GCC'] = str(args.mingw_bin.resolve() / 'gcc.exe')


def test(d, driver, cp, ldid):
    ntx = driver == 'DBFNTX'
    bag = 'alpha.ntx' if ntx else ''
    index = d / (bag or 'test.cdx')
    dbf = d / 'test.dbf'
    rows = [(c.encode(f'cp{cp}') + b' ',) for c in 'OÑNAáa']
    raw = bytearray(fixture([('NAME','C',2,0)], rows))
    raw[29] = ldid
    dbf.write_bytes(raw)
    opening = f'FUNCTION Main()\n dbUseArea(.T.,"{driver}","test.dbf","T",.F.,.F.)\n'
    attach = ' OrdListAdd("alpha.ntx")\n' if ntx else ' OrdSetFocus("ALPHA")\n'

    def run(stage, body, expected):
        prg = d / (stage + '.prg')
        exe = prg.with_suffix('.exe')
        prg.write_text(opening + body + '\n dbCloseAll()\nRETURN NIL\n', encoding='ascii')
        subprocess.run([args.compiler.resolve(),prg,exe,*flags],
                       cwd=d,env=env,check=True,timeout=180)
        r = subprocess.run([exe],cwd=d,env=env,capture_output=True,timeout=60)
        lines = [b' '.join(line.split()) for line in r.stdout.splitlines() if line.strip()]
        if r.returncode or lines != expected:
            raise RuntimeError((driver,cp,stage,r.returncode,lines,r.stderr,expected))

    key = f'HRES1_{cp}(NAME)'
    run('create', f' OrdCreate("{bag}","ALPHA","{key}")', [])
    before = index.read_bytes()
    original = dbf.read_bytes()
    assert key.encode() in before
    run('readback', attach + ''' ? HRDbCodepage(1252)
 ? dbSeek("n"),RecNo()
 dbSkip(1)
 ? RecNo()
 dbSkip(1)
 ? RecNo()
 ? dbSeek(Chr(241)),RecNo()
 ? dbSeek("a"),RecNo()
 ? dbSeek(Chr(225),.F.,.T.),RecNo()
 OrdScope(2,Chr(225))
 ? OrdKeyCount()
 ? OrdScope(0)==Chr(225),OrdScope(1)==Chr(225)
 OrdScope(2,NIL)
 ? HRDbCodepage(0)
 ? dbSeek("a"),RecNo()
''', [b'1252',b'.T. 3',b'2',b'1',b'.T. 2',b'.T. 4',b'.T. 6',
      b'3',b'.T. .T.',b'0',b'.T. 4'])
    assert index.read_bytes()==before and dbf.read_bytes()==original
    run('update', attach + ''' dbGoTo(4)
 FieldPut(1,"Z")
 dbGoTo(2)
 dbDelete()
 ? Deleted()
 dbRecall()
 DbReindex()
''', [b'.T.'])
    run('verify', attach + ''' ? dbSeek("z"),RecNo()
 ? dbSeek("A"),RecNo()
 ? OrdKeyCount()
''', [b'.T. 4',b'.T. 5',b'6'])
    assert index.read_bytes()!=before
    assert dbf.read_bytes()[29]==ldid
    print(driver,cp,'PASS')

for ldid,cp in enumerate((437,850,1252),1):
    for driver in ('DBFNTX','DBFCDX'):
        with tempfile.TemporaryDirectory(prefix='hr-v0062c3b-') as tmp:
            test(Path(tmp),driver,cp,ldid)
print('V0062C3B PASS')
