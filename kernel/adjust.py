#!/usr/bin/env python3
"""adjust.py <phone-config> <kernel-source> <out-config>: drop drivers the source lacks, add options it needs."""
import os,re,sys
cfg,src,out=sys.argv[1:]
s=open(cfg).read()
for key,base in (('CONFIG_CUSTOM_KERNEL_LCM','drivers/misc/mediatek/lcm'),('CONFIG_CUSTOM_KERNEL_IMGSENSOR','drivers/misc/mediatek/imgsensor/src/mt6755')):
    m=re.search(key+r'="([^"]*)"',s); names=m.group(1).split()
    keep=[n for n in names if os.path.exists(os.path.join(src,base,n,'Makefile'))]
    print(key,'left out:',sorted(set(names)-set(keep)))
    s=s.replace(m.group(0),'%s="%s"'%(key,' '.join(keep)))
def setopt(s,k,on):
    s=re.sub(r'^(# )?%s[= ].*\n'%k,'',s,flags=re.M)
    return s+(k+'=y\n' if on else '# %s is not set\n'%k)
for k in ('CONFIG_MODVERSIONS','CONFIG_MTK_GPU_SUPPORT','CONFIG_TRUSTONIC_TEE_SUPPORT'): s=setopt(s,k,False)
for k in ('CONFIG_LGE_PM_CHARGE_SCENARIO_OTP','CONFIG_LGE_PM_CHARGE_SCENARIO_THERMAL','CONFIG_LGE_USE_PANEL_DUALIZATION'): s=setopt(s,k,True)
open(out,'w').write(s)
