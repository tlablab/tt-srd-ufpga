"""Intended (schematic) transistor netlists of the custom cells, written independently of the layout generator."""
import sys
N,Pm='sg13_lv_nmos','sg13_lv_pmos'
class S:
    def __init__(s): s.o=[]; s.n=0
    def m(s,t,d,g,src,w,l=.13):
        s.n+=1; s.o.append(f"M{s.n} {d} {g} {src} {'VSS' if t==N else 'VDD'} {t} w={w}u l={l}u")
    def bit(s,i,bl,w=''):
        q,qb=f'q{i}',f'qb{i}'
        s.m(N,bl,'WL'+w,q,.42); s.m(Pm,bl,'WLB'+w,q,.64); s.m(N,q,qb,'VSS',.15,.25); s.m(Pm,q,qb,'VDD',.15,.25)
        s.m(N,qb,q,'VSS',.42); s.m(Pm,qb,q,'VDD',.35); return q,qb
    def sel(s,a1,a0,sel,selb,on,op):   # a1 = (nmos-side net, pmos-side net) picked when sel=1
        s.m(N,a1[0],sel,on,.42); s.m(Pm,a1[1],selb,op,.35); s.m(N,a0[0],selb,on,.42); s.m(Pm,a0[1],sel,op,.35)
    def inv(s,a,y): s.m(N,y,a,'VSS',.65); s.m(Pm,y,a,'VDD',.69)
    def mux4(s,d3,d2,d1,d0,s0,s0b,s1,s1b,o,k=''):
        t=lambda x:x if isinstance(x,tuple) else (x,x)
        a,b=(f'na{k}_n',f'na{k}_p'),(f'nb{k}_n',f'nb{k}_p'); s.sel(t(d3),t(d2),s0,s0b,*a); s.sel(t(d1),t(d0),s0,s0b,*b); s.sel(a,b,s1,s1b,o,o)
    def out(s,name,ports): return f".subckt {name} {ports} VDD VSS\n"+"\n".join(s.o)+"\n.ends\n"
def all():
    r={}
    s=S()
    for w in'01': qb=[s.bit(f'{w}{i}',f'BL{i}',w)[1] for i in range(4)]; s.mux4(qb[3],qb[2],qb[1],qb[0],'S0','S0B','S1','S1B','O'+w,w)
    r['tlablab_ufpga_lut8']=s.out('tlablab_ufpga_lut8','O0 O1 BL0 BL1 BL2 BL3 WL0 WLB0 WL1 WLB1 S0 S0B S1 S1B')
    s=S(); q0,qb0=s.bit(0,'A1'); q1,qb1=s.bit(1,'A0'); s.mux4('A3','A2','A1','A0',q0,qb0,q1,qb1,'o'); s.inv('o','YB'); s.inv('YB','Y'); r['tlablab_ufpga_imux4']=s.out('tlablab_ufpga_imux4','Y YB A0 A1 A2 A3 WL WLB')
    s=S(); s.mux4('A3','A2','A1','A0','S0','S0B','S1','S1B','o'); s.inv('o','Y'); s.inv('o','Y'); r['tlablab_ufpga_mux4i']=s.out('tlablab_ufpga_mux4i','Y A0 A1 A2 A3 S0 S0B S1 S1B')
    s=S(); q,qb=s.bit(0,'BL'); s.sel(('A1','A1'),('A0','A0'),q,qb,'o','o'); s.inv('o','xb'); s.inv('xb','X'); r['tlablab_ufpga_omux2']=s.out('tlablab_ufpga_omux2','X A0 A1 BL WL WLB')
    return r
if __name__=='__main__': open(sys.argv[1],'w').write('* uFPGA custom cells\n'+''.join(all().values()))
