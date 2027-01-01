"""Native B08/B09 gate, actual C/ASM and two or three independent OS processes."""
import argparse, os, pathlib, queue, struct, subprocess, tempfile, threading
P=pathlib.Path(__file__).resolve().parent
ROOT=P.parents[1]
def fixture(fields,rows):
    h=bytearray(33+32*len(fields));h[0]=3
    width=1+sum(f[2] for f in fields)
    struct.pack_into('<IHH',h,4,len(rows),len(h),width)
    off=1
    for i,(name,ty,w,dec) in enumerate(fields):
        p=32+i*32;h[p:p+len(name)]=name.encode()
        h[p+11]=ord(ty);struct.pack_into('<I',h,p+12,off)
        h[p+16:p+18]=bytes([w,dec]);off+=w
    h[-1]=13
    return bytes(h)+b''.join(b' '+b''.join(r) for r in rows)+b'\x1a'
def numeric_fixture():
    return fixture([('NAME','C',6,0),('AMOUNT','N',10,2)],
       [(b'A     ', (b' '*10 if x is None else f'{x:10.2f}'.encode())) for x in [-22.5,-3.25,0,12.5,1200,-3.25,None]])
def chars():
    return fixture([('NAME','C',6,0)],[(c.ljust(6),) for c in [b'A',b'B',b'C',b'B']])
def ntx_entries(raw):
    # Independent disk reader: visit entries including actual B-tree separators.
    width=struct.unpack_from('<H',raw,14)[0]
    def walk(p):
        n=struct.unpack_from('<H',raw,p)[0]
        for i in range(n+1):
            at=p+struct.unpack_from('<H',raw,p+2+2*i)[0]
            child,rec=struct.unpack_from('<II',raw,at)
            if child:yield from walk(child)
            if i<n:yield rec,raw[at+8:at+8+width]
    return list(walk(struct.unpack_from('<I',raw,4)[0]))
def main():
    a=argparse.ArgumentParser();a.add_argument('--mingw-bin',type=pathlib.Path)
    args=a.parse_args()
    with tempfile.TemporaryDirectory(prefix='hr-v13-') as tmp:
        d=pathlib.Path(tmp)
        exe=d/('test.exe' if os.name=='nt' else 'test')
        if os.name=='nt':
            cc=str(args.mingw_bin.resolve()/'gcc.exe') if args.mingw_bin else 'gcc'
            command=[cc,'-O2','-std=c99','-fno-builtin',str(P/'b08_b09_v0013.c'),str(ROOT/'runtime/hrdbf_embedded_windows.c')]
        else:
            command=['gcc','-no-pie',str(P/'b08_b09_v0013.c'),str(ROOT/'generated/hrdbf_linux.s')]
        subprocess.run(command+['-o',str(exe)],check=True)
        (d/'numeric.dbf').write_bytes(numeric_fixture())
        for name in ('desc','shared','plain'):(d/(name+'.dbf')).write_bytes(chars())
        subprocess.run([str(exe)],cwd=d,check=True,timeout=60)
        raw=(d/'numeric.ntx').read_bytes()
        assert struct.unpack_from('<HH',raw,14)==(10,2)
        # Independent documented representation: negative digit mapping,
        # zero padding and decimal dot. No reuse of the runtime encoder.
        def key(v):
            t=f'{abs(v):010.2f}'.encode()
            return bytes(92-c if 48<=c<=57 else c for c in t) if v<0 else t
        expected=[(-22.5,1),(-9,6),(-3.25,2),(0,3),(0,7),(12.5,4),(1200,5)]
        assert ntx_entries(raw)==[(i,key(v)) for v,i in expected]
        desc=(d/'numeric_desc.ntx').read_bytes()
        assert ntx_entries(desc)==[(i,key(v)) for v,i in sorted(expected,key=lambda e:(-e[0],e[1]))]
        assert (d/'desc.cdx').read_bytes()[1536+502:1536+504]==b'\x01\x00'
        print('PASS numeric NTX, negative/zero/decimal/duplicate, seek, update, raw layout, descending CDX two tags and reopen')
        before=(d/'shared.dbf').read_bytes()
        p=subprocess.run([str(exe),'unsafe'],cwd=d,capture_output=True,timeout=10)
        assert p.returncode==1 and b'FLock' in p.stderr and (d/'shared.dbf').read_bytes()==before,p
        peers=[]
        def run(mode):
            p=subprocess.Popen([str(exe),mode],cwd=d,stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.PIPE,text=True)
            peers.append(p);assert line(p)=='OPEN';return p
        def line(p):
            q=queue.Queue()
            threading.Thread(target=lambda:q.put(p.stdout.readline().strip()),daemon=True).start()
            try:return q.get(timeout=10)
            except queue.Empty:raise AssertionError('timed out')
        def cmd(p,txt,want):
            p.stdin.write(txt+'\n');p.stdin.flush();got=line(p)
            assert got==want,(txt,got,want)
        try:
            a,b,r=run('writer'),run('writer'),run('reader')
            cmd(a,'r','LOCK 0');cmd(a,'f','LOCK 1');cmd(b,'f','LOCK 0')
            cmd(a,'v','WRITE');cmd(a,'w','APPEND')
            cmd(r,'b','REFRESH 0');cmd(r,'n','COUNT 4')
            cmd(a,'u','UNLOCK')
            cmd(r,'b','REFRESH 1');cmd(r,'n','COUNT 5');cmd(r,'s','SEEK 1 1')
            cmd(b,'f','LOCK 1');cmd(b,'n','COUNT 5');cmd(b,'z','WRITE');cmd(b,'a','UNLOCK')
            cmd(a,'k','SKIP0');cmd(a,'t','REC 2')
            cmd(r,'b','REFRESH 1');cmd(r,'t','REC 2')
            # No dirty indexed image can remain when a cooperating writer
            # has successfully finished its indexed mutation.
            cmd(b,'f','LOCK 1');cmd(b,'w','APPEND');b.kill();b.wait(timeout=10)
            cmd(a,'b','REFRESH 1');cmd(a,'n','COUNT 6')
            cmd(a,'f','LOCK 1');cmd(a,'u','UNLOCK')
            for p in (a,r):
                p.stdin.write('q\n');p.stdin.flush();assert p.wait(timeout=10)==0,p.stderr.read()
            print('PASS shared structural CDX FLock, two writers/reader, refresh contention, both tags, append, unlock-all, completed-write process exit')
            a,b=run('plain'),run('plainreader')
            cmd(a,'f','LOCK 1');cmd(a,'w','APPEND');cmd(b,'b','REFRESH 0');cmd(a,'u','UNLOCK')
            cmd(b,'b','REFRESH 1');cmd(b,'n','COUNT 5')
            print('PASS explicit nonblocking refresh for unindexed shared DBF')
            for p in (a,b):
                p.stdin.write('q\n');p.stdin.flush();assert p.wait(timeout=10)==0,p.stderr.read()
            for version,width,ext in [(0x83,10,'dbt'),(0xf5,4,'fpt')]:
                h=bytearray(65);h[0]=version
                struct.pack_into('<IHH',h,4,1,65,width+1)
                h[32:36]=b'NOTE';h[43]=77;h[48]=width;h[64]=13
                (d/'memo.dbf').write_bytes(h+b' '+(b' '*width if width==10 else bytes(width))+b'\x1a')
                mh=bytearray(512)
                if ext=='dbt':struct.pack_into('<I',mh,0,1)
                else:struct.pack_into('>I',mh,0,8);struct.pack_into('>H',mh,6,64)
                (d/('memo.'+ext)).write_bytes(mh)
                a,b=run('memo'),run('memoreader')
                cmd(a,'f','LOCK 1');cmd(a,'w','APPEND');cmd(b,'b','REFRESH 0');cmd(a,'u','UNLOCK')
                cmd(b,'b','REFRESH 1');cmd(b,'n','COUNT 2')
                for p in (a,b):
                    p.stdin.write('q\n');p.stdin.flush();assert p.wait(timeout=10)==0,p.stderr.read()
                print('PASS shared read-only refresh of '+ext.upper()+' snapshot')
            # Mimic an interrupted DBF/index update. Refuse the stale
            # bag, never overwrite the mismatched pair automatically.
            dbf=d/'shared.dbf';bag=d/'shared.cdx'
            broken=bytearray(dbf.read_bytes());header=struct.unpack_from('<H',broken,8)[0]
            broken[header+1:header+7]=b'Q     ';dbf.write_bytes(broken);oldbag=bag.read_bytes()
            p=subprocess.run([str(exe),'writer'],cwd=d,capture_output=True,timeout=10)
            assert p.returncode==1 and b'invalid or missing' in p.stderr,p
            assert dbf.read_bytes()==broken and bag.read_bytes()==oldbag
            print('PASS refuse inconsistent DBF/CDX after simulated interrupted write')
        finally:
            for p in peers:
                if p.poll() is None:p.kill();p.wait(timeout=10)
if __name__=='__main__':main()
