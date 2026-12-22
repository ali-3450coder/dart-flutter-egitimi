from pathlib import Path
import subprocess
import os
import shutil

def _which_dart():
    """PATH'teki dart Windows'ta dart.bat sarmalayıcısı olabilir; zaman aşımında
    sarmalayıcı öldürülse de asıl dart.exe yaşar. Doğrudan dart.exe'yi tercih et."""
    found = shutil.which('dart')
    if found and found.lower().endswith(('.bat', '.cmd')):
        exe = os.path.join(os.path.dirname(found), 'cache', 'dart-sdk', 'bin', 'dart.exe')
        if os.path.isfile(exe):
            return exe
    return found

root=Path(__file__).resolve().parent
sdk=(os.environ.get('DART_BIN') or _which_dart() or 'dart')
tmp=root/'.dart_tool'; tmp.mkdir(exist_ok=True)
p=tmp/'synthetic.jsonl'
clean=b'{"level":"info","message":"x"}\n'
partial=clean+b'{}\n'+b'{"level":"error","message":"x"}\n'
report=b'{"accepted":2,"rejected":1,"matched":2,"levels":{"info":1,"warning":0,"error":1}}\n'
def run(data,args,code,out,err):
 p.write_bytes(data)
 result=subprocess.run([sdk,str(root/'main.dart'),*args],capture_output=True)
 assert (result.returncode,result.stdout,result.stderr)==(code,out,err),(result.returncode,result.stdout,result.stderr)
 return result.stdout
args=['--input',str(p)]
a=run(partial,args,1,report,b'INVALID_RECORD line=2\n')
assert a==run(partial,args,1,report,b'INVALID_RECORD line=2\n')
run(b'',args,0,b'{"accepted":0,"rejected":0,"matched":0,"levels":{"info":0,"warning":0,"error":0}}\n',b'')
run(clean,args,0,b'{"accepted":1,"rejected":0,"matched":1,"levels":{"info":1,"warning":0,"error":0}}\n',b'')
run(partial,args+['--level','error'],1,b'{"accepted":2,"rejected":1,"matched":1,"levels":{"info":0,"warning":0,"error":1}}\n',b'INVALID_RECORD line=2\n')
run(b'{}\n'+bytes([255]),args,3,b'',b'INVALID_RECORD line=1\nENCODING\n')
run(b'{}\n'+b'x'*4097,args,3,b'',b'INVALID_RECORD line=1\nLIMIT\n')
run(clean,['--input',str(p),'--input','SECRET'],2,b'',b'USAGE\n')
run(clean,['--input',str(tmp/'missing')],3,b'',b'IO\n')
run(b'{}\n'*25,args,1,b'{"accepted":0,"rejected":25,"matched":0,"levels":{"info":0,"warning":0,"error":0}}\n',b''.join(f'INVALID_RECORD line={i}\n'.encode() for i in range(1,21))+b'DIAGNOSTICS_TRUNCATED\n')
print('PROCESS: 10 süreç; exit0/1/2/3; determinism; bounded tanı; fatal stdout boş')
