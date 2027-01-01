"""Harbour 3.0 captured CDX + optional live Harbour and VFP reference files."""
import argparse
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
WIN = os.name == 'nt'
parser = argparse.ArgumentParser()
parser.add_argument('--compiler', type=Path, default=ROOT/'target/release'/('hbc.exe' if WIN else 'hbc'))
parser.add_argument('--mingw-bin', type=Path)
parser.add_argument('--harbour', type=Path, help='Harbour 3.2 MinGW64 root for live Windows test')
parser.add_argument('--vfp-dir', type=Path, help='Output folder from v0065_fixture.prg in Visual FoxPro')
args = parser.parse_args()
hbc = args.compiler.resolve(strict=True)
env = os.environ.copy()
env.pop('PYTHONOPTIMIZE',None)
gcc = 'gcc'
if args.mingw_bin:
    gcc = str(args.mingw_bin.resolve()/'gcc.exe')
    env['PATH'] = str(args.mingw_bin.resolve())+os.pathsep+env.get('PATH','')
    env['HBC_GCC'] = gcc
flags = ['--target=windows'] if WIN else ['--target=linux','--external-as']

def probe(d, name, source, expected):
    prg = d/(name+'.prg')
    exe = d/(name+('.exe' if WIN else ''))
    prg.write_text('FUNCTION Main()\n'+source+'\n dbCloseAll()\nRETURN NIL\n',encoding='ascii')
    subprocess.run([hbc,prg,exe,*flags],cwd=d,env=env,check=True,timeout=180)
    r = subprocess.run([exe],cwd=d,env=env,capture_output=True,timeout=60)
    if r.returncode or r.stdout.split()!=expected.split():
        raise RuntimeError((name,r.returncode,r.stdout,r.stderr,expected))

subprocess.run([sys.executable,HERE/'check_cdx_legacy.py','--cc',gcc],check=True,env=env,timeout=180)
with tempfile.TemporaryDirectory(prefix='hr65-') as tmp:
    d = Path(tmp)
    for name in ('ixw_cdx.dbf','ixw_tag.cdx'):
        shutil.copyfile(HERE/'fixtures/cdx-hb30'/name,d/name)
    opening = ''' dbUseArea(.T.,"DBFCDX","ixw_cdx.dbf","IXC",.F.,.F.)
 OrdListAdd("ixw_tag.cdx")
'''
    probe(d,'change',opening+''' ? dbSeek("K00003"),RecNo()
 FieldPut(1,"K00009")
 ? dbSeek("K00009"),RecNo()''',b'.T. 3 .T. 3')
    probe(d,'reopen',opening+''' ? dbSeek("K00003")
 ? dbSeek("K00009"),RecNo()
 dbGoBottom()
 ? RecNo(),OrdKeyCount()''',b'.F. .T. 3 3 8')
    print('V0065 Harbour 3.0 captured CDX PASS')
    if args.vfp_dir:
        files = {p.name.lower():p for p in args.vfp_dir.iterdir() if p.is_file()}
        original = {}
        for name in ('hr65.dbf','hr65.fpt'):
            original[name] = files[name].read_bytes()
            (d/name).write_bytes(original[name])
        if original['hr65.dbf'][0] not in (0x30,0x31,0x32):
            raise ValueError('Expected a VFP free table')
        probe(d,'vfp_read',''' dbUseArea(.T.,"DBFCDX","hr65.dbf","HRTEST",.F.,.T.)
 ? LastRec(),FCount()
 dbGoTo(1)
 ? FieldGet(1),FieldGet(2),FieldGet(3)
 dbGoTo(2)
 ? FieldGet(1),FieldGet(2),Len(FieldGet(3))''',b'2 3 ALPHA 42 HELLO BETA -7 700')
        if any((d/n).read_bytes()!=v for n,v in original.items()):
            raise RuntimeError('VFP file changed')
        print('V0065 supplied VFP pair PASS')
    else:
        print('PENDING VFP files from Visual FoxPro')
    if args.harbour:
        if not WIN or not args.mingw_bin:
            parser.error('live Harbour requires Windows and --mingw-bin')
        subprocess.run([sys.executable,ROOT/'tests/dbf/index-write/check_index_write.py',
                        '--compiler',hbc,'--harbour',args.harbour.resolve(strict=True),
                        '--mingw-bin',args.mingw_bin.resolve(),'--output',d/'live'],
                       env=env,check=True,timeout=600)
        print('V0065 live Harbour index comparison PASS')
    else:
        print('PENDING live Harbour comparison')
