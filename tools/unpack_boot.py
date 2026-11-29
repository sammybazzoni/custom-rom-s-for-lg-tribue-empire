#!/usr/bin/env python3
"""unpack_boot.py boot.bin outdir : extract zImage, appended DTB, raw Image and kernel config. Needs the lz4 tool.
The kernel is LZ4 compressed, not encrypted."""
import os,struct,subprocess,sys,zlib
d=open(sys.argv[1],'rb').read(); out=sys.argv[2]; os.makedirs(out,exist_ok=True)
if d[:8]!=b'ANDROID!': sys.exit('not an Android boot image')
ks=struct.unpack('<I',d[8:12])[0]; page=struct.unpack('<I',d[36:40])[0]
k=d[page:page+ks]
if k[:4]==bytes.fromhex('88168858'): k=k[512:]   # MediaTek header
start,end=struct.unpack('<II',k[0x28:0x30]); zsize=end-start
def save(n,b): open(os.path.join(out,n),'wb').write(b); print(n,len(b))
save('zImage',k[:zsize]); save('dtb',k[zsize:])
i=k.find(b'\x02\x21\x4c\x18')
if i<0: sys.exit('LZ4 legacy stream not found')
# lz4 may report the data that follows the stream, so check the result instead of its exit code
img=subprocess.run(['lz4','-d','-c'],input=k[i:zsize],capture_output=True).stdout
if b'Linux version' not in img: sys.exit('decompression failed')
save('Image',img)
j=img.find(b'IKCFG_ST')
if j>=0: save('config',zlib.decompressobj(31).decompress(img[j+8:]))
