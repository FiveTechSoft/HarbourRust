"""FoxPro 2.x FPT regression using existing PRG probes and independent fixtures."""
import argparse, os, pathlib, struct, subprocess, tempfile
p=argparse.ArgumentParser();p.add_argument('--compiler',type=pathlib.Path,required=True);p.add_argument('--mingw-bin',type=pathlib.Path);a=p.parse_args()
root=pathlib.Path(__file__).resolve().parent; compiler=a.compiler.resolve();env=os.environ.copy()
if a.mingw_bin:
 env['PATH']=str(a.mingw_bin.resolve())+os.pathsep+env.get('PATH','');env['HBC_GCC']=str(a.mingw_bin.resolve()/'gcc.exe')
flags=['--target='+('windows' if os.name=='nt' else 'linux')]+([] if os.name=='nt' else ['--external-as'])
with tempfile.TemporaryDirectory(prefix='hr-v0061a-') as tmp:
 d=pathlib.Path(tmp)
 def run(name,expected=None,reject=False):
  exe=d/(name+('.exe' if os.name=='nt' else ''))
  if not exe.exists(): subprocess.run([str(compiler),str(root/(name+'.prg')),str(exe),*flags],cwd=d,env=env,check=True,timeout=180)
  r=subprocess.run([str(exe)],cwd=d,env=env,capture_output=True,text=True,timeout=60)
  if reject: assert r.returncode!=0,(name,r.stdout,r.stderr)
  else: assert r.returncode==0 and r.stdout.split()==expected.split(),(name,r.returncode,r.stdout,r.stderr,expected)
  print(name, 'OK', flush=True)
 dbf=bytearray(76);dbf[0]=245;dbf[4]=2;dbf[8]=65;dbf[10]=5;dbf[32:36]=b'NOTE';dbf[43]=77;dbf[48]=4;dbf[64]=13;dbf[65]=32;dbf[66]=8;dbf[70]=32;dbf[75]=26
 fpt=bytearray(527);struct.pack_into('>I',fpt,0,9);struct.pack_into('>H',fpt,6,64);struct.pack_into('>II',fpt,512,1,7);fpt[520:]=b'INICIAL'
 table=d/'fpt_win.dbf';memo=d/'fpt_win.fpt';table.write_bytes(dbf);memo.write_bytes(fpt)
 run('fpt_win','INICIAL 7 0 INICIAL');assert table.read_bytes()==dbf and memo.read_bytes()==fpt
 run('fpt_write_win','INICIAL NUEVO 700 NUEVO 700 0')
 written=memo.read_bytes();assert len(written)==1408 and written[3]==22 and written[579]==1 and written[583]==5
 table.write_bytes(dbf);fpt[519]=255;memo.write_bytes(fpt)
 run('fpt_win',reject=True);assert table.read_bytes()==dbf and memo.read_bytes()==fpt
 memo.unlink();run('fpt_win',reject=True);assert table.read_bytes()==dbf and not memo.exists()
 run('fpt_create_win','0 700 NUEVO 0')
 table=d/'fpt_new.dbf';memo=d/'fpt_new.fpt';b=table.read_bytes();m=memo.read_bytes()
 assert b[0]==245 and b[48]==4 and len(m)==1344 and m[3]==21 and m[7]==64 and m[515]==1 and m[518]==2 and m[519]==188
 assert not (d/'fpt_new.dbt').exists()
 run('fpt_create_win',reject=True);assert table.read_bytes()==b and memo.read_bytes()==m
 # A pre-existing DBF alone must survive rollback of a new sidecar.
 memo.unlink()
 run('fpt_create_win',reject=True)
 assert table.read_bytes()==b and not memo.exists()
 # A pre-existing memo alone must never be replaced.
 table.unlink();memo.write_bytes(m)
 run('fpt_create_win',reject=True)
 assert not table.exists() and memo.read_bytes()==m
 print('V0061A PASS')
