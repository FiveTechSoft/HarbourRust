"""Runtime tests, independent peer processes plus lock-list/capacity checks."""
import argparse, os, pathlib, subprocess, tempfile, queue, threading
from check_b10 import table
from check_b11 import number
P=pathlib.Path(__file__).resolve().parent
ROOT=P.parents[1]
def fixtures(d):
    raw=table([('A',1,True),('B',2,True),('C',3,True)])
    for name in ('peer','other','indexed'):(d/(name+'.dbf')).write_bytes(raw)
    (d/'many.dbf').write_bytes(table([('A',i,True) for i in range(1,301)]))
def main():
    p=argparse.ArgumentParser();p.add_argument('--mingw-bin',type=pathlib.Path);a=p.parse_args()
    with tempfile.TemporaryDirectory(prefix='hr-b11b-') as t:
        d=pathlib.Path(t);fixtures(d);exe=d/('test.exe' if os.name=='nt' else 'test')
        if os.name=='nt':
            cc=str(a.mingw_bin.resolve()/'gcc.exe') if a.mingw_bin else 'gcc'
            cmd=[cc,'-O2','-std=c99','-fno-builtin',str(P/'b11b_locks.c'),str(ROOT/'runtime/hrdbf_embedded_windows.c')]
        else:cmd=['gcc','-no-pie',str(P/'b11b_locks.c'),str(ROOT/'generated/hrdbf_linux.s')]
        subprocess.run(cmd+['-o',str(exe)],check=True)
        subprocess.run([str(exe)],cwd=d,check=True,timeout=30)
        assert number(d/'indexed.dbf',2)==88
        before=(d/'peer.dbf').read_bytes()
        r=subprocess.run([str(exe),'wrongwrite'],cwd=d,capture_output=True,timeout=15)
        assert r.returncode==1 and b'requires RLock/FLock' in r.stderr,(r.returncode,r.stderr)
        assert (d/'peer.dbf').read_bytes()==before
        def run():return subprocess.Popen([str(exe),'peer'],cwd=d,stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.PIPE,text=True)
        def line(p):
            q=queue.Queue()
            threading.Thread(target=lambda:q.put(p.stdout.readline()),daemon=True).start()
            try:return q.get(timeout=10).strip()
            except queue.Empty:raise AssertionError('peer timeout')
        def ask(p,command,expected):
            p.stdin.write(command+'\n');p.stdin.flush()
            assert line(p)==expected,(command,expected)
        x,y=run(),run()
        try:
            assert line(x)==line(y)=='OPEN'
            ask(x,'r 2','LOCK 1');ask(x,'r 3','LOCK 1');ask(x,'p 0','REC 1')
            ask(x,'l 0','LIST 2 3')
            ask(y,'r 2','LOCK 0');ask(y,'r 3','LOCK 0')
            ask(y,'u 2','UNLOCK');ask(y,'r 2','LOCK 0')
            ask(x,'u 2','UNLOCK');ask(x,'l 0','LIST 3')
            ask(y,'r 2','LOCK 1');ask(y,'r 3','LOCK 0')
            ask(y,'g 2','GOTO');ask(y,'w 77','WRITE')
            ask(x,'g 3','GOTO');ask(x,'w 99','WRITE')
            ask(x,'a 0','ALL');ask(y,'r 3','LOCK 1')
            ask(y,'a 0','ALL');ask(x,'f 0','LOCK 1')
            ask(x,'u 2','UNLOCK');ask(y,'r 2','LOCK 0')
            ask(x,'a 0','ALL');ask(y,'r 2','LOCK 1')
            y.kill();y.wait(timeout=10)
            ask(x,'r 2','LOCK 1');x.stdin.write('q 0\n');x.stdin.flush()
            assert x.wait(timeout=10)==0,x.stderr.read()
        finally:
            for p in (x,y):
                if p.poll() is None:p.kill();p.wait(timeout=10)
        assert number(d/'peer.dbf',2)==77 and number(d/'peer.dbf',3)==99
        print('PASS B11B explicit locks, individual unlock, owned list, per-area state, 256 limit, cursor/EOF, read-only/indexed, peer contention, process exit, unchanged FLock')
if __name__=='__main__':main()
