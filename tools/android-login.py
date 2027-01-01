"""Restricted TLogin Android preview generator; not a general PRG compiler."""
import argparse, json, pathlib, re, sys

def parse(source):
    lines=[x.strip() for x in source.splitlines() if x.strip() and not x.lstrip().startswith('//')]
    if len(lines)<6 or not re.fullmatch(r'#include\s+"hbbuilder.ch"',lines[0],re.I) or not re.fullmatch(r'FUNCTION\s+Main\(\)',lines[1],re.I): raise ValueError('Expected include and Main()')
    if not re.fullmatch(r'LOCAL\s+oLogin',lines[2],re.I): raise ValueError('Expected LOCAL oLogin')
    m=re.fullmatch(r'DEFINE DIALOG oLogin CLASS TLogin TITLE "([^"\\\r\n]+)"(?: SIZE \d+,\d+)?',lines[3],re.I)
    if not m: raise ValueError('Expected DEFINE DIALOG oLogin CLASS TLogin TITLE')
    cfg={'TITLE':m[1],'SHOW':False,'REMEMBER':False,'RECOVERY':False,'MAX_ATTEMPTS':3}
    names={'lshowpassword':'SHOW','lrememberuser':'REMEMBER','lrecovery':'RECOVERY','nmaxattempts':'MAX_ATTEMPTS'}
    if not re.fullmatch(r'oLogin:Run\(\)',lines[-2],re.I) or not re.fullmatch(r'RETURN NIL',lines[-1],re.I): raise ValueError('Expected Run() and RETURN NIL')
    for line in lines[4:-2]:
        m=re.fullmatch(r'oLogin:(\w+)\s*:=\s*(.+)',line,re.I)
        if not m: raise ValueError('Unsupported statement: '+line)
        k,v=m[1].lower(),m[2].upper()
        if k=='cmode' and v=='"NATIVE"': continue
        if k not in names: raise ValueError('Unsupported property: '+k)
        if k=='nmaxattempts':
            if not re.fullmatch(r'[0-9]{1,3}',v) or not 1<=int(v)<=100: raise ValueError('Invalid attempt limit')
            cfg[names[k]]=int(v)
        else:
            if v not in ('.T.','.F.'): raise ValueError('Expected logical literal')
            cfg[names[k]]=v=='.T.'
    return cfg

def main():
    p=argparse.ArgumentParser(); p.add_argument('prg',type=pathlib.Path); p.add_argument('out',type=pathlib.Path); a=p.parse_args()
    cfg=parse(a.prg.read_text(encoding='utf-8-sig')); a.out.mkdir(parents=True,exist_ok=True)
    root=pathlib.Path(__file__).resolve().parents[1]
    (a.out/'TLogin.java').write_bytes((root/'gui/android/TLogin.java').read_bytes())
    fields=[]
    for k,v in cfg.items():
        typ='boolean' if isinstance(v,bool) else 'int' if isinstance(v,int) else 'String'
        fields.append(f' static final {typ} {k} = {json.dumps(v,ensure_ascii=True)};')
    (a.out/'LoginConfig.java').write_text('package org.harbourrust.login;\nfinal class LoginConfig {\n'+'\n'.join(fields)+'\n}\n',encoding='ascii')
if __name__=='__main__':
    try: main()
    except (ValueError,OSError) as e: sys.exit(str(e))
