"""Test the actual lf_str macro for large valid blobs and CR rejection."""
import argparse, os, pathlib, subprocess, tempfile
ROOT=pathlib.Path(__file__).resolve().parents[2]
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--rustc',default=os.environ.get('RUSTC','rustc'))
    a=p.parse_args()
    source=(ROOT/'src/hbc.rs').read_text(encoding='utf-8')
    macro=source[source.index('macro_rules! lf_str'):source.index('mod prelude;')]
    with tempfile.TemporaryDirectory(prefix='hr-large-lf-') as td:
        d=pathlib.Path(td)
        (d/'probe.rs').write_text(macro+'\nfn main(){ assert!(lf_str!("blob.txt").len()>700000); }\n',encoding='utf-8')
        (d/'blob.txt').write_bytes(b'A'*850000+b'\n')
        cmd=[a.rustc,'--edition=2021','-D','long_running_const_eval','probe.rs','-o','probe.exe']
        ok=subprocess.run(cmd,cwd=d,capture_output=True,text=True,timeout=120)
        assert ok.returncode==0,ok.stderr
        subprocess.run([str(d/'probe.exe')],cwd=d,check=True,timeout=15)
        (d/'blob.txt').write_bytes(b'A'*850000+b'\r\n')
        bad=subprocess.run(cmd,cwd=d,capture_output=True,text=True,timeout=120)
        assert bad.returncode!=0 and 'text blob contains CR' in bad.stderr,bad.stderr
    print('PASS large LF blob accepted with lint denied; CRLF still rejected')
if __name__=='__main__':main()
