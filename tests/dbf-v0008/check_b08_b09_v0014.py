"""V0014 native gate; tests generated Linux assembly or Windows C adapter."""
import argparse, os, pathlib, subprocess, tempfile, struct
from check_b08_b09_v0013 import fixture
P=pathlib.Path(__file__).resolve().parent
ROOT=P.parents[1]
def rows():
    return fixture([('NAME','C',6,0),('ACTIVE','L',1,0)],[(k.ljust(6),v) for k,v in [(b'A',b'F'),(b'B',b'T'),(b'B',b'T'),(b'C',b'T'),(b'D',b'F')]])
def main():
    p=argparse.ArgumentParser();p.add_argument('--mingw-bin',type=pathlib.Path);a=p.parse_args()
    with tempfile.TemporaryDirectory(prefix='hr14-') as t:
        d=pathlib.Path(t);exe=d/('test.exe' if os.name=='nt' else 'test')
        if os.name=='nt':
            cc=str(a.mingw_bin.resolve()/'gcc.exe') if a.mingw_bin else 'gcc'
            cmd=[cc,'-O2','-std=c99','-fno-builtin',str(P/'b08_b09_v0014.c'),str(ROOT/'runtime/hrdbf_embedded_windows.c')]
        else:
            cmd=['gcc','-no-pie',str(P/'b08_b09_v0014.c'),str(ROOT/'generated/hrdbf_linux.s')]
        subprocess.run(cmd+['-o',str(exe)],check=True)
        for name in ['filter','unique']:(d/(name+'.dbf')).write_bytes(rows())
        subprocess.run([str(exe)],cwd=d,check=True,timeout=60)
        raw=(d/'filter.cdx').read_bytes()
        for i,flags in enumerate([0x68,0x69]):
            at=1536+1024*i
            assert raw[at+14]==flags
            assert struct.unpack_from('<HHHHH',raw,at+502)==(i,5,7,0,5)
            assert raw[at+512:at+524]==b'NAME\0ACTIVE\0'
        assert (d/'unique.cdx').read_bytes()[1536+14]==0x61
        before=(d/'filter.cdx').read_bytes()
        result=subprocess.run([str(exe),'bad'],cwd=d,capture_output=True,timeout=20)
        assert result.returncode==1 and b'logical field' in result.stderr,result
        assert (d/'filter.cdx').read_bytes()==before
        print('PASS conditional and UNIQUE CDX: duplicates, seek, skip, toggle, empty, multiple tags, reopen, commit, invalid condition')
if __name__=='__main__':main()
