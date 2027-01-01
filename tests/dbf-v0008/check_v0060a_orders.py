"""Synthetic independent bag retirement; requires rebuilt hbc."""
import argparse, itertools, os, pathlib, subprocess, tempfile
from check_b16b3_scopes import data, lines
p=argparse.ArgumentParser();p.add_argument('--compiler',type=pathlib.Path,required=True);p.add_argument('--mingw-bin',type=pathlib.Path);a=p.parse_args()
env=os.environ.copy()
if a.mingw_bin:
 env['PATH']=str(a.mingw_bin.resolve())+os.pathsep+env.get('PATH','');env['HBC_GCC']=str(a.mingw_bin.resolve()/'gcc.exe')
with tempfile.TemporaryDirectory(prefix='hr-v0060a-') as tmp:
 cases=itertools.count(1)
 d=pathlib.Path(tmp)
 for driver,ext,tag in [('DBFNTX','ntx','ALPHA'),('DBFCDX','cdx','A')]:
  (d/'table.dbf').write_bytes(data());bag=d/('alpha.'+ext);backup=d/(bag.name+'.hr-last')
  def run(body,expected):
   stem='probe_%03d'%next(cases);prg=d/(stem+'.prg');exe=d/(stem+('.exe' if os.name=='nt' else ''))
   prg.write_text('FUNCTION Main()\n'+body+'\nRETURN NIL\n')
   flags=['--target='+('windows' if os.name=='nt' else 'linux')]+([] if os.name=='nt' else ['--external-as'])
   subprocess.run([str(a.compiler.resolve()),str(prg),str(exe),*flags],cwd=d,env=env,check=True,timeout=180)
   r=subprocess.run([str(exe)],cwd=d,env=env,check=True,capture_output=True,text=True,timeout=60)
   assert lines(r.stdout)==expected,(r.stdout,expected)
  opening=f'   dbUseArea(.T.,"{driver}","table.dbf","T",.F.,.F.)\n'
  run(opening+f'   OrdCreate("{bag.name}","{tag}","KEY")\n   dbCloseAll()',[])
  before=bag.read_bytes();dbf=(d/'table.dbf').read_bytes();backup.write_bytes(b'collision')
  retire=opening+f'   OrdListAdd("{bag.name}")\n   dbGoto(3)\n   ? OrdDestroy("{tag}","alpha",.T.),OrdCount(),RecNo()\n   dbCloseAll()'
  run(retire,['.F. 1 3']);assert bag.read_bytes()==before and backup.read_bytes()==b'collision'
  backup.unlink();run(retire,['.T. 0 3']);assert not bag.exists() and backup.read_bytes()==before
  assert (d/'table.dbf').read_bytes()==dbf
 print('V0060A PASS')
