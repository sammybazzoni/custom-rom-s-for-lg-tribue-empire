#!/usr/bin/env python3
"""compare.py phone-dir build-out-dir report-dir
phone-dir: output of unpack_boot.py. Needs kallsyms-finder (from vmlinux-to-elf)."""
import os,re,subprocess,sys,zlib
phone,out,rep=sys.argv[1:]; os.makedirs(rep,exist_ok=True)
a_img=open(f'{phone}/Image','rb').read(); b_img=open(f'{out}/arch/arm/boot/Image','rb').read()
def version(i): return re.search(rb'Linux version [^\n\0]*\(.*',i).group(0).split(b'\0')[0].decode()
def config(i):
    j=i.find(b'IKCFG_ST'); t=zlib.decompressobj(31).decompress(i[j+8:]).decode()
    return dict(re.findall(r'^(CONFIG_\w+)=(.*)$',t,re.M))
def funcs(text):
    s=set()
    for l in text.splitlines():
        f=l.split()
        if len(f)==3 and f[1] in 'tT' and not f[2].startswith('$'): s.add(re.sub(r'\.(isra|constprop|part)\.\d+','',f[2]))
    return s
ac,bc=config(a_img),config(b_img)
af=funcs(subprocess.run(['kallsyms-finder',f'{phone}/Image'],capture_output=True,text=True,check=True).stdout)
bf=funcs(open(f'{out}/System.map').read())
for n,v in (('functions-phone-only.txt',af-bf),('functions-build-only.txt',bf-af)):
    open(f'{rep}/{n}','w').write('\n'.join(sorted(v))+'\n')
print('phone:',version(a_img)); print('build:',version(b_img))
print('Image bytes:',len(a_img),len(b_img))
print('options enabled:',len(ac),len(bc),'identical:',sum(bc.get(k)==v for k,v in ac.items()))
print('phone only:',' '.join(sorted(set(ac)-set(bc))))
print('build only:',' '.join(sorted(set(bc)-set(ac))))
print('function names: phone',len(af),'build',len(bf),'shared',len(af&bf),'phone only',len(af-bf),'build only',len(bf-af))
