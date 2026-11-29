#!/usr/bin/env python3
"""usage: exec_compare.py <this directory> <compiler A> <compiler B>. Builds each d1..d5 probe with both compilers, runs them on fresh synthetic fixtures and compares stdout, stderr, exit code and the bytes of the data/index files left behind."""
import os,subprocess,shutil,sys,tempfile
here=os.path.abspath(sys.argv[1]); A=os.path.abspath(sys.argv[2]); B=os.path.abspath(sys.argv[3])
t=tempfile.mkdtemp(); subprocess.run([sys.executable,here+'/mkfix.py',t+'/fx'],check=True,capture_output=True)
same=diff=rej=0
for f in sorted(os.listdir(here+'/probes')):
    if not f.endswith('.prg') or not f[:2] in('d1','d2','d3','d4','d5'): continue
    n=f[:-4]; res=[]
    for tag,c in (('a',A),('b',B)):
        d=f'{t}/{n}.{tag}'; shutil.copytree(t+'/fx',d); shutil.copy(here+'/probes/'+f,d)
        r=subprocess.run([c,f,n+'.s','--target=linux'],cwd=d,capture_output=True)
        if r.returncode: res.append(('REJ',r.stderr)); continue
        subprocess.run(['as',n+'.s','-o',n+'.o'],cwd=d,check=True); subprocess.run(['ld',n+'.o','-o',n+'.x'],cwd=d,check=True)
        p=subprocess.run(['./'+n+'.x'],cwd=d,capture_output=True,stdin=subprocess.DEVNULL,timeout=20)
        files=b''.join(open(f'{d}/{x}','rb').read() for x in sorted(os.listdir(d)) if x.endswith(('.dbf','.cdx','.ntx','.fpt')))
        res.append((p.stdout,p.stderr,p.returncode,files))
    if res[0]==res[1]: same+=1
    else: diff+=1; print('DIFF',n)
print('same',same,'diff',diff)
