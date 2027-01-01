"""Independent processes and coordinated lock contention on native Linux or Windows (MinGW runtime C gate)."""
from pathlib import Path
import tempfile
import subprocess
import shutil
import os
import argparse
import queue
import threading
ap=argparse.ArgumentParser()
ap.add_argument("--mingw-bin",type=Path)
a=ap.parse_args()
here=Path(__file__).resolve().parent
root=here.parents[1]
with tempfile.TemporaryDirectory() as tmp:
    d=Path(tmp)
    dbf=d/'products.dbf'
    shutil.copyfile(root/'tests/gui-native/products_v3.dbf',dbf)
    before=dbf.read_bytes()
    exe=d/('test.exe' if os.name=='nt' else 'test')
    if os.name=='nt':
        cc=str(a.mingw_bin.resolve()/'gcc.exe') if a.mingw_bin else 'gcc'
        subprocess.run([cc,'-O2','-std=c99','-fno-builtin',str(here/'shared_lock.c'),str(root/'runtime/hrdbf_embedded_windows.c'),'-o',str(exe)],check=True)
    else:
        subprocess.run(['gcc','-no-pie',str(here/'shared_lock.c'),str(root/'generated/hrdbf_linux.s'),'-o',str(exe)],check=True)
    def run(*args):
        return subprocess.Popen([str(exe),*args],cwd=d,stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.PIPE,text=True)
    def line(p):
        q=queue.Queue()
        threading.Thread(target=lambda:q.put(p.stdout.readline()),daemon=True).start()
        try:return q.get(timeout=10).strip()
        except queue.Empty:
            p.kill();p.wait(timeout=10)
            raise AssertionError('lock response timed out')
    def cmd(p,ch,expected):
        p.stdin.write(ch+'\n');p.stdin.flush()
        assert line(p)==expected,(ch,expected)
    def close(p):
        p.stdin.write('q\n');p.stdin.flush()
        assert p.wait(timeout=10)==0,p.stderr.read()
    p=run('unsafe')
    assert p.wait(timeout=10)==1 and 'requires RLock/FLock' in p.stderr.read()
    assert dbf.read_bytes()==before
    for case,diagnostic in [('wrongrecord','requires RLock/FLock'),('recordappend','requires FLock')]:
        p=run(case)
        assert p.wait(timeout=10)==1 and diagnostic in p.stderr.read()
        assert dbf.read_bytes()==before
    a,b=run(),run()
    try:
        assert line(a)==line(b)=='OPEN'
        ex=run('exclusive')
        assert ex.wait(timeout=10)==1
        err=ex.stderr.read();assert 'lock conflict' in err or 'OS open failed' in err,err
        cmd(a,'r','LOCK 1');cmd(b,'f','LOCK 0')
        cmd(b,'r','LOCK 0')
        cmd(b,'2','GOTO');cmd(b,'r','LOCK 1')
        cmd(a,'v','WRITE');cmd(b,'v','WRITE')
        cmd(a,'2','GOTO');cmd(a,'r','LOCK 0')
        cmd(a,'1','GOTO');cmd(a,'r','LOCK 1')
        cmd(a,'u','UNLOCK');cmd(a,'f','LOCK 0')
        cmd(b,'u','UNLOCK')
        cmd(a,'1','GOTO');cmd(a,'r','LOCK 1')
        cmd(a,'2','GOTO');cmd(a,'r','LOCK 1')
        cmd(a,'f','LOCK 0')
        cmd(b,'1','GOTO');cmd(b,'r','LOCK 0')
        cmd(b,'2','GOTO');cmd(b,'r','LOCK 0')
        cmd(b,'3','GOTO');cmd(b,'r','LOCK 1')
        cmd(a,'v','WRITE');cmd(a,'1','GOTO');cmd(a,'v','WRITE')
        cmd(a,'a','UNLOCKALL')
        cmd(b,'1','GOTO');cmd(b,'r','LOCK 1')
        cmd(b,'2','GOTO');cmd(b,'r','LOCK 1')
        cmd(b,'u','UNLOCK')
        cmd(a,'f','LOCK 1');cmd(a,'w','COUNT 4');cmd(a,'u','UNLOCK')
        cmd(b,'f','LOCK 1');cmd(b,'w','COUNT 5')
        cmd(b,'a','UNLOCKALL')
        cmd(a,'f','LOCK 1');cmd(a,'w','COUNT 6')
        a.kill();a.wait(timeout=10)
        cmd(b,'f','LOCK 1');cmd(b,'w','COUNT 7')
        cmd(b,'u','UNLOCK')
        close(b)
        ex=run('exclusive')
        assert line(ex)=='OPEN'
        peer=run()
        assert peer.wait(timeout=10)==1
        err=peer.stderr.read();assert 'lock conflict' in err or 'OS open failed' in err,err
        close(ex)
    finally:
        for p in (a,b):
            if p.poll() is None:
                p.kill();p.wait()
    data=dbf.read_bytes()
    assert int.from_bytes(data[4:8],'little')==7
    h=int.from_bytes(data[8:10],'little');w=int.from_bytes(data[10:12],'little')
    assert data[h+2*w:h+3*w]==before[h+2*w:h+3*w]
    for i in range(2):
        assert data[h+i*w+1:h+i*w+7]==b'ABC   '
        assert data[h+i*w+7:h+(i+1)*w]==before[h+i*w+7:h+(i+1)*w]
    assert all(data[h+i*w+1:h+i*w+7]==b'ABC   ' for i in range(3,7))
    # a sibling bag disables native shared writes before any mutation
    (d/'products.ntx').write_bytes(b'placeholder')
    p=run()
    assert p.wait(timeout=10)==1 and 'sibling NTX' in p.stderr.read()
    assert dbf.read_bytes()==data
    print('PASS unlocked write refusal, same-record contention, independent and multiple record locks, refresh, append without lost records, unlock-all, process termination, exclusive conflict, index guard')

    # Two independent processes append DBT/FPT values under FLock.
    # Header flags and any associated bag are intentionally absent.
    (d/'products.ntx').unlink()
    import struct
    for version,width,ext in [(0x83,10,'dbt'),(0xf5,4,'fpt')]:
        h=bytearray(65);h[0]=version
        struct.pack_into('<IHH',h,4,1,65,width+1)
        h[32:36]=b'NOTE';h[43]=77;h[48]=width;h[64]=13
        dbf.write_bytes(h+b' '+(b' '*width if width==10 else bytes(width))+b'\x1a')
        memo=d/('products.'+ext)
        mh=bytearray(512)
        if ext=='dbt':struct.pack_into('<I',mh,0,1)
        else:struct.pack_into('>I',mh,0,8);struct.pack_into('>H',mh,6,64)
        memo.write_bytes(mh)
        a,b=run(),run()
        try:
            assert line(a)==line(b)=='OPEN'
            cmd(a,'r','LOCK 1');cmd(b,'r','LOCK 0')
            cmd(a,'u','UNLOCK')
            cmd(a,'f','LOCK 1');cmd(b,'f','LOCK 0')
            cmd(a,'w','COUNT 2');cmd(a,'u','UNLOCK')
            cmd(b,'z','VALUE');cmd(b,'f','LOCK 1');cmd(b,'w','COUNT 3')
            cmd(b,'u','UNLOCK')
            close(a);close(b)
        finally:
            for p in (a,b):
                if p.poll() is None:p.kill();p.wait()
        raw=dbf.read_bytes();mr=memo.read_bytes()
        assert int.from_bytes(raw[4:8],'little')==3
        for i,val in [(1,b'ABC'),(2,b'XYZ')]:
            off=65+i*(width+1)+1
            key=raw[off:off+width]
            if ext=='dbt':
                block=int(key);assert mr[block*512:block*512+5]==val+b'\x1a\x1a'
            else:
                block=int.from_bytes(key,'little')
                assert mr[block*64:block*64+11]==struct.pack('>II',1,3)+val
            assert block==(i if ext=='dbt' else i+7)
        assert int.from_bytes(mr[:4],'little' if ext=='dbt' else 'big')==(3 if ext=='dbt' else 10)
        print('PASS',ext,'independent processes, FLock refresh, preserved memo blocks')
        # Both peers acquire locks before either appends a memo. The
        # writer must refresh the allocator under a separate guard (the
        # two peers initially own the same stale next-block snapshot).
        a,b=run(),run()
        try:
            assert line(a)==line(b)=='OPEN'
            cmd(a,'r','LOCK 1');cmd(b,'r','LOCK 0')
            cmd(b,'2','GOTO');cmd(b,'r','LOCK 1')
            cmd(a,'f','LOCK 0');cmd(b,'f','LOCK 0')
            cmd(b,'z','VALUE')
            for p in (a,b):
                p.stdin.write('v\n');p.stdin.flush()
            assert line(a)==line(b)=='WRITE'
            cmd(a,'z','VALUE');cmd(a,'v','WRITE')
            cmd(a,'u','UNLOCK');cmd(b,'u','UNLOCK')
            close(a);close(b)
        finally:
            for p in (a,b):
                if p.poll() is None:p.kill();p.wait()
        final=dbf.read_bytes();mf=memo.read_bytes()
        assert int.from_bytes(final[4:8],'little')==3
        # Record 3 was never locked or written.
        assert final[65+2*(width+1):]==raw[65+2*(width+1):]
        # Original blocks must survive (allocation header alone changes).
        assert mf[4:len(mr)]==mr[4:]
        blocks=[]
        for i in (0,1):
            off=65+i*(width+1)+1
            key=final[off:off+width]
            block=int(key) if ext=='dbt' else int.from_bytes(key,'little')
            blocks.append(block)
            if ext=='dbt':assert mf[block*512:block*512+5]==b'XYZ\x1a\x1a'
            else:assert mf[block*64:block*64+11]==struct.pack('>II',1,3)+b'XYZ'
        first=3 if ext=='dbt' else 10
        assert blocks[0]==first+2 and blocks[1] in (first,first+1)
        assert int.from_bytes(mf[:4],'little' if ext=='dbt' else 'big')==first+3
        # A locked record must not authorize writes to another record.
        p=run('wrongrecord')
        assert p.wait(timeout=10)==1 and 'requires RLock/FLock' in p.stderr.read()
        assert dbf.read_bytes()==final and memo.read_bytes()==mf
        p=run()
        assert line(p)=='OPEN';close(p)
        print('PASS',ext,'record locks, concurrent allocation, same-record conflict, repeat write, unchanged other record, reopened')
        memo.unlink()
