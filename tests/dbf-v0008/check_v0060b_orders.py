"""Explicit NTX replacement, preservation and reopen; native Windows/Linux."""
import argparse, itertools, os, pathlib, subprocess, tempfile
from check_b16b3_scopes import data, lines
p=argparse.ArgumentParser();p.add_argument('--compiler',type=pathlib.Path,required=True);p.add_argument('--mingw-bin',type=pathlib.Path);a=p.parse_args()
env=os.environ.copy()
if a.mingw_bin:
 env['PATH']=str(a.mingw_bin.resolve())+os.pathsep+env.get('PATH','');env['HBC_GCC']=str(a.mingw_bin.resolve()/'gcc.exe')
with tempfile.TemporaryDirectory(prefix='hr-v0060b-') as tmp:
 cases=itertools.count(1)
 d=pathlib.Path(tmp); dbf=d/'table.dbf';dbf.write_bytes(data()); original=dbf.read_bytes()
 bag=d/'alpha.ntx'; backup=d/'alpha.ntx.hr-last';stage=d/'alpha.ntx.hr-new'
 opening='   dbUseArea(.T.,"DBFNTX","table.dbf","T",.F.,.F.)\n'
 def run(body,expected=None,fail=None):
  stem='probe_%03d'%next(cases);prg=d/(stem+'.prg');exe=d/(stem+('.exe' if os.name=='nt' else ''))
  prg.write_text('FUNCTION Main()\n'+opening+body+'\nRETURN NIL\n')
  flags=['--target='+('windows' if os.name=='nt' else 'linux')]+([] if os.name=='nt' else ['--external-as'])
  subprocess.run([str(a.compiler.resolve()),str(prg),str(exe),*flags],cwd=d,env=env,check=True,timeout=180)
  r=subprocess.run([str(exe)],cwd=d,env=env,capture_output=True,text=True,timeout=60)
  if fail:
   assert r.returncode!=0 and fail in r.stdout+r.stderr,(r.returncode,r.stdout,r.stderr)
  else:
   assert r.returncode==0 and lines(r.stdout)==expected,(r.returncode,r.stdout,r.stderr,expected)
  assert dbf.read_bytes()==original
 run('   OrdCreate("alpha.ntx","ALPHA","KEY")\n   OrdCreate("other.ntx","OTHER","DAY")\n   dbCloseAll()',[])
 before=bag.read_bytes();other=(d/'other.ntx').read_bytes()
 attach='   OrdListAdd("alpha.ntx")\n   OrdListAdd("other.ntx")\n   dbGoto(4)\n'
 replace='   OrdCreate("alpha.ntx","ALPHA","NUM",.T.)\n'
 run(attach+'   OrdCreate("alpha.ntx","ALPHA","NOFIELD",.T.)',fail='NTX replacement invalid key')
 assert bag.read_bytes()==before and not backup.exists() and not stage.exists()
 for collision in (backup,stage):
  collision.write_bytes(b'collision');run(attach+replace,fail='backup or staging exists')
  assert bag.read_bytes()==before and collision.read_bytes()==b'collision';collision.unlink()
 run(attach+replace+'   ? OrdName(),OrdKey(),OrdCount(),RecNo()\n   dbGoTop()\n   ? RecNo()\n   dbCloseAll()',['ALPHA NUM 2 4','3'])
 assert backup.read_bytes()==before and bag.read_bytes()!=before and not stage.exists()
 assert (d/'other.ntx').read_bytes()==other
 run('   OrdListAdd("alpha.ntx")\n   ? OrdKey(),RecNo()\n   dbCloseAll()',['NUM 3'])
 print('V0060B PASS')
