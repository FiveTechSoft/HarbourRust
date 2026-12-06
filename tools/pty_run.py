#!/usr/bin/env python3
"""Run a program in a pseudo-terminal and print its final screen (rendered with pyte), its exit code and the
files it left in its working directory. Linux only. Requires the python package pyte (pyte==0.8.2 was used).
usage: pty_run.py EXE [KEYSFILE] [--wait SECONDS]
KEYSFILE holds the bytes to type, one per 0.4 s starting 2 s after launch, with \\r \\n \\t \\e \\\\ escapes.
The program gets its own session with the pty as controlling terminal (without it Harbour's terminal driver
never reads the keys). Screen 80x25, TERM=xterm. Trailing blanks are stripped per line."""
import os,sys,pty,select,time,fcntl,termios,struct,subprocess,tempfile,shutil
import pyte
def run(exe,keys=b'',wait=8.0,rows=25,cols=80):
    cwd=tempfile.mkdtemp(prefix='pty')
    m,s=pty.openpty(); fcntl.ioctl(s,termios.TIOCSWINSZ,struct.pack('HHHH',rows,cols,0,0))
    p=subprocess.Popen([os.path.abspath(exe)],stdin=s,stdout=s,stderr=s,cwd=cwd,env=dict(os.environ,TERM='xterm',LINES=str(rows),COLUMNS=str(cols)),
        start_new_session=True,preexec_fn=lambda:fcntl.ioctl(0,termios.TIOCSCTTY,0))
    os.close(s); out=b''; t=time.time(); i=0; nxt=2.0
    while time.time()-t<wait and p.poll() is None:
        r,_,_=select.select([m],[],[],0.1)
        if r:
            try: out+=os.read(m,1<<20)
            except OSError: break
            if len(out)>8<<20: break
        if i<len(keys) and time.time()>t+nxt: os.write(m,keys[i:i+1]); i+=1; nxt+=0.4
    rc=p.poll()
    if rc is None: p.kill(); p.wait(); rc='KILLED'
    class S(pyte.Screen):
        def set_margins(self,*a,**k):
            if k.get('private'): return
            return super().set_margins(*a)
    scr=S(cols,rows); pyte.ByteStream(scr).feed(out)
    screen='\n'.join(l.rstrip() for l in scr.display).rstrip()
    files=[]
    for f in sorted(os.listdir(cwd)):
        fp=os.path.join(cwd,f)
        if os.path.isfile(fp): files.append((f,open(fp,'rb').read()[:2000]))
    shutil.rmtree(cwd,ignore_errors=True)
    return rc,screen,files
def render(rc,screen,files):
    o=screen+'\n--- rc='+str(rc)+'\n'
    for f,b in files: o+='--- file '+f+': '+repr(b)+'\n'
    return o
def unesc(b):
    return b.decode('latin1').replace('\\r','\r').replace('\\n','\n').replace('\\t','\t').replace('\\e','\x1b').replace('\\\\','\\').encode('latin1')
if __name__=='__main__':
    a=sys.argv[1:]; wait=8.0
    if '--wait' in a: k=a.index('--wait'); wait=float(a[k+1]); del a[k:k+2]
    keys=unesc(open(a[1],'rb').read()) if len(a)>1 else b''
    sys.stdout.write(render(*run(a[0],keys,wait)))
