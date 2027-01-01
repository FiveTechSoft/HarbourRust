"""Actual Linux blob / Windows C: multi-area commit, lock ownership, OS sync."""
import argparse, os, pathlib, shutil, struct, subprocess, tempfile, re
from check_b10 import table
P=pathlib.Path(__file__).resolve().parent
ROOT=P.parents[1]
def fixtures(d):
    raw=table([('A',1,True),('B',2,True),('C',3,True)])
    for name in ('ntx','cdx','ro','shared','held'):
        (d/(name+'.dbf')).write_bytes(raw)
    h=bytearray(65);h[0]=0x83
    struct.pack_into('<IHH',h,4,1,65,11)
    h[32:36]=b'NOTE';h[43]=77;h[48]=10;h[64]=13
    (d/'memo.dbf').write_bytes(h+b' '+b' '*10+b'\x1a')
    mh=bytearray(512);struct.pack_into('<I',mh,0,1)
    (d/'memo.dbt').write_bytes(mh)
def number(path,row):
    raw=path.read_bytes()
    header,length=struct.unpack_from('<HH',raw,8)
    return int(raw[header+(row-1)*length+3:header+(row-1)*length+8])
def main():
    p=argparse.ArgumentParser();p.add_argument('--mingw-bin',type=pathlib.Path);a=p.parse_args()
    with tempfile.TemporaryDirectory(prefix='hr-b11-') as t:
        d=pathlib.Path(t);fixtures(d);exe=d/('test.exe' if os.name=='nt' else 'test')
        if os.name=='nt':
            cc=str(a.mingw_bin.resolve()/'gcc.exe') if a.mingw_bin else 'gcc'
            cmd=[cc,'-O2','-std=c99','-fno-builtin',str(P/'b11_commit.c'),str(ROOT/'runtime/hrdbf_embedded_windows.c')]
        else:
            cmd=['gcc','-no-pie',str(P/'b11_commit.c'),str(ROOT/'generated/hrdbf_linux.s')]
        subprocess.run(cmd+['-o',str(exe)],check=True)
        for case,diagnostic in [('callback',b'inside callback'),('busy',b'commit guard failed')]:
            r=subprocess.run([str(exe),case],cwd=d,capture_output=True,timeout=15)
            assert r.returncode==1 and diagnostic in r.stderr,(case,r.returncode,r.stderr)
        before=(d/'ro.dbf').read_bytes()
        trace=shutil.which('strace') if os.name!='nt' else None
        if trace and subprocess.run([trace,"-qq","-e","trace=fsync", "/bin/true"],capture_output=True).returncode!=0:
            trace=None
        command=[str(exe)]
        if trace:
            command=[trace,'-qq','-y','-e','trace=fsync','-o',str(d/'sync.log')]+command
        subprocess.run(command,cwd=d,check=True,timeout=30)
        assert (d/'ro.dbf').read_bytes()==before
        for name,row,value in [('ntx',2,22),('cdx',3,33),('shared',1,12),('held',2,45)]:
            assert number(d/(name+'.dbf'),row)==value
        if trace:
            log=(d/'sync.log').read_text()
            synced=re.findall(r'fsync\(\d+<[^>]*[/\\]([^/\\>]+)>\)\s+= 0',log)
            for name in ('ntx.dbf','cdx.dbf','a.ntx','cdx.cdx','shared.dbf','held.dbf','memo.dbf','memo.dbt'):
                assert synced.count(name)>=2,(name,log)
            assert 'ro.dbf' not in synced,log
            print('PASS actual fsync on all 8 writable DBF/index/memo files, not readonly')
            # Inject an OS error in the first fsync of a fresh run.
            bad=d/'failure';bad.mkdir();fixtures(bad)
            r=subprocess.run([trace,'-qq','-e','trace=fsync','-e','inject=fsync:error=EIO:when=1','-o',str(bad/'trace'),str(exe)],cwd=bad,capture_output=True,timeout=30)
            assert r.returncode==1 and b'commit flush failed' in r.stderr,(r.returncode,r.stderr)
            assert 'EIO' in (bad/'trace').read_text()
            print('PASS injected fsync error reported')
        else:
            print('SKIP OS syscall tracing (not available)')
        if os.name!='nt':
            # Exercise the existing syscall test seam even in a ptrace-restricted
            # sandbox. This is a second build of the same runtime C, not the blob.
            seam=d/'seam'
            subprocess.run(['gcc','-O2','-std=c99','-fno-builtin','-DHRDBF_TEST_SEAMS',
                            str(P/'b11_commit.c'),str(P/'b11_sync_seam.c'),
                            str(ROOT/'runtime/hrdbf_embedded_linux.c'),'-o',str(seam)],check=True)
            probe=d/'probe';probe.mkdir();fixtures(probe)
            subprocess.run([str(seam)],cwd=probe,check=True,timeout=30)
            synced=[pathlib.Path(x).name for x in (probe/'sync-seam.log').read_text().splitlines()]
            for name in ('ntx.dbf','cdx.dbf','a.ntx','cdx.cdx','shared.dbf','held.dbf','memo.dbf','memo.dbt'):
                assert synced.count(name)==2,(name,synced)
            assert len(synced)==16,synced
            bad=d/'seam_failure';bad.mkdir();fixtures(bad)
            r=subprocess.run([str(seam)],cwd=bad,capture_output=True,timeout=30,
                             env=dict(os.environ,HR_B11_INJECT_EIO='1'))
            assert r.returncode==1 and b'commit flush failed' in r.stderr,(r.returncode,r.stderr)
            print('PASS Linux C syscall seam: 16 real fsync calls to 8 files, injected EIO rejected')
        print('PASS B11 commit all: open/closed/readonly areas, cursor, edit, retained RLock/FLock, conflict and callback rejection')
if __name__=='__main__':main()
