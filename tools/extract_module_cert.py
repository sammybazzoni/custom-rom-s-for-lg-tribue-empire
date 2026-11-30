#!/usr/bin/env python3
"""extract_module_cert.py <phone Image> <out.x509>
Copies the public module-signing certificate out of YOUR phone's unpacked kernel (see unpack_boot.py),
so a rebuilt kernel can accept the phone's own signed modules. Needs openssl."""
import re,struct,subprocess,sys
img=open(sys.argv[1],'rb').read(); found=[]
for m in re.finditer(rb'\x30\x82',img):
    o=m.start()
    if o+6>len(img): break
    n=struct.unpack_from('>H',img,o+2)[0]+4
    if not 400<n<3000 or img[o+4:o+6]!=b'\x30\x82': continue
    r=subprocess.run(['openssl','x509','-inform','DER','-noout','-subject'],input=img[o:o+n],capture_output=True)
    if r.returncode==0 and b'Glacier signing key' in r.stdout: found.append(img[o:o+n])
if len(found)!=1: sys.exit(f'expected one module signing certificate, found {len(found)}')
open(sys.argv[2],'wb').write(found[0]); print('wrote',sys.argv[2])
