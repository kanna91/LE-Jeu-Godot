"""Additionne les résultats des 6 parties du simulateur. Appelé par combats.sh : agreger.py dossier"""
import sys,glob,collections
for lot in ('N','E'):
    d=collections.OrderedDict(); so=set()
    for f in sorted(glob.glob(sys.argv[1]+'/%s_*.txt'%lot)):
        for l in open(f,encoding='utf8',errors='replace'):
            if l.startswith('R;'):
                x=l.strip().split(';'); so.add(x[1]); a=d.setdefault(x[2],[0]*8)
                for i,v in enumerate(x[3:]): a[i]+=float(v)
    print(lot,len(so),'sortes')
    for k,(n,v,t,tv,pv,rec,gel,l2) in d.items(): print('%-13s n=%d vict %5.1f%% tours %.2f gagnes_en %.2f recus %.1f gels %.2f niv2 %.2f'%(k,n,100*v/n,t/n,tv/max(v,1),rec/n,gel/n,l2/n))
