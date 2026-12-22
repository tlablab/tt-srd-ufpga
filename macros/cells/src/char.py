"""Characterise the custom cells (extracted netlists) with ngspice and write NLDM Liberty files for the 3 signoff corners.
Every deck first writes the config bits through WL/WLB, closes them and inverts the bitlines, so write and hold are exercised too."""
import subprocess, os, re, sys, tempfile
os.environ['OMP_NUM_THREADS']='1'; TMAX='40p'
from concurrent.futures import ThreadPoolExecutor
P=os.path.expanduser('~/.ciel/ciel/ihp-sg13/versions/e73adb4045731ddec21634146d536380057f6a26/ihp-sg13cmos5l')
HERE=os.getcwd(); PFX='tlablab_ufpga_'
CORN={'typ_1p20V_25C':('mos_tt',1.2,25),'slow_1p08V_125C':('mos_ss',1.08,125),'fast_1p32V_m40C':('mos_ff',1.32,-40)}
SL=[.0186,.0966,.3294,.6408,1.263]; LDO=[.0005,.002,.005,.01,.02]; LD={'O0':LDO,'O1':LDO}; OUTS=('O0','O1','Y','YB','X'); LDY=[.001,.005,.0234,.0648,.15]
PORTS={m[0][len(PFX):]:m[1].split() for m in re.findall(r'^\.subckt (\S+) (.*)$',open(HERE+'/pex.spice').read().replace('\n+',' '),re.M)}
AREA={'lut8':11.52*7.56,'imux4':10.56*3.78,'mux4i':6.24*3.78,'omux2':5.28*3.78}
# (cell, related pins, output(s), config, static pins, switching {pin:+1/-1})
A=[]
for hi in(0,1):
    for cfg in(0b1010,0b0101): A.append(('lut8',('S0','S0B'),('O0','O1'),cfg,{'S1':hi,'S1B':1-hi},{'S0':1,'S0B':-1}))
    for cfg in(0b1100,0b0011): A.append(('lut8',('S1','S1B'),('O0','O1'),cfg,{'S0':hi,'S0B':1-hi},{'S1':1,'S1B':-1}))
    for d in(0b1010,0b0101): A.append(('mux4i',('S0','S0B'),('Y',),None,{'S1':hi,'S1B':1-hi,**{f'A{i}':d>>i&1 for i in range(4)}},{'S0':1,'S0B':-1}))
    for d in(0b1100,0b0011): A.append(('mux4i',('S1','S1B'),('Y',),None,{'S0':hi,'S0B':1-hi,**{f'A{i}':d>>i&1 for i in range(4)}},{'S1':1,'S1B':-1}))
for k in range(4):
    for o in(0,1):
        st={f'A{i}':o for i in range(4) if i!=k}
        A.append(('imux4',(f'A{k}',),('Y','YB'),k,st,{f'A{k}':1}))
        A.append(('mux4i',(f'A{k}',),('Y',),None,{**st,'S0':k&1,'S0B':1-(k&1),'S1':k>>1,'S1B':1-(k>>1)},{f'A{k}':1}))
for k in(0,1):
    for o in(0,1): A.append(('omux2',(f'A{k}',),('X',),k,{f'A{1-k}':o},{f'A{k}':1}))
PRE=lambda outs: 2.2 if outs[0]=='O0' else 7.5   # settle time after the config write
def deck(job):
    (cell,rel,outs,cfg,st,sw),cn,si=job; mc,v,t=CORN[cn]; o=[f'* {cell}',f'.lib {P}/libs.tech/ngspice/models/cornerMOSlv.lib {mc}',f'.temp {t}',f'.include {HERE}/pex.spice',f'VDD VDD 0 {v}']
    wr={'A1':cfg&1,'A0':cfg>>1} if cell=='imux4' else {}         # imux4 is configured through its own data inputs
    for p in PORTS[cell]:
        if p.startswith('WLB'): o.append(f'V{p} {p} 0 pwl(0 {v} .2n {v} .25n 0 1.2n 0 1.25n {v})')
        elif p.startswith('WL'): o.append(f'V{p} {p} 0 pwl(0 0 .2n 0 .25n {v} 1.2n {v} 1.25n 0)')
        elif p.startswith('BL'): b=cfg>>int(p[2:] or 0)&1; o.append(f'V{p} {p} 0 pwl(0 {b*v} 1.5n {b*v} 1.6n {(1-b)*v})')
    for p,b in st.items(): o.append(f'V{p} {p} 0 pwl(0 {wr[p]*v} 1.5n {wr[p]*v} 1.6n {b*v})' if p in wr else f'V{p} {p} 0 {b*v}')
    lds=LD.get(outs[0],LDY); T=SL[si]/.6+(3.0 if outs[0]=='O0' else 5.5)
    for i,s in((si,SL[si]),):
        r=s/.6; pre=PRE(outs)
        for p,d in sw.items(): a,b=(0,v) if d>0 else (v,0); o.append(f'V{p}{i} {p}_{i} 0 pwl({f'0 {wr[p]*v} 1.5n {wr[p]*v} 1.6n {a}' if p in wr else f'0 {a}'} {pre}n {a} {pre+r}n {b} {pre+T}n {b} {pre+T+r}n {a})')
        for j,l in enumerate(lds):
            n=lambda p:'0' if p=='VSS' else 'VDD' if p=='VDD' else f'{p}_{i}' if p in sw else f'{p}_{i}_{j}' if p in OUTS else p
            o.append(f"X{i}_{j} {' '.join(n(p) for p in PORTS[cell])} {PFX}{cell}")
            for q in outs:
                N=f'{q}_{i}_{j}'; o.append(f'C{q}{i}_{j} {N} 0 {l}p')
                for e,t0 in(('r',pre+r/2),('f',pre+T+r/2)):
                    w=(pre-.1,pre+T-.2) if e=='r' else (pre+T-.1,pre+2*T-.2)
                    for de in('rise','fall'):
                        o.append(f'.measure tran d_{q}_{e}_{de}_{i}_{j} when v({N})={v/2} {de}=1 td={w[0]}n')
                        x,y=(.2,.8) if de=='rise' else (.8,.2)
                        o.append(f'.measure tran s_{q}_{e}_{de}_{i}_{j} trig v({N}) val={x*v} {de}=1 td={w[0]}n targ v({N}) val={y*v} {de}=1 td={w[0]}n')
    return '\n'.join(o+[f'.tran 10p {PRE(outs)+2*T}n 0 {TMAX}','.end\n']),T
def sim(job):
    txt,T=deck(job); (cell,rel,outs,cfg,st,sw),cn,si=job
    with tempfile.NamedTemporaryFile('w',suffix='.sp',dir=HERE,delete=False) as f: f.write(txt)
    out=subprocess.run(['ngspice','-b',f.name],cwd=HERE,capture_output=True,text=True).stdout; os.remove(f.name)
    m={k:float(x) for k,x in re.findall(r'^([ds]_\S+)\s+=\s+([-\d.e+]+)',out,re.M)}; res={}
    for q in outs:
        for i,s in((si,SL[si]),):
            for j in range(5):
                for e,b in(('r',PRE(outs)+s/1.2),('f',PRE(outs)+T+s/1.2)):
                    hi=(PRE(outs)+T-.1)*1e-9 if e=='r' else (PRE(outs)+2*T)*1e-9
                    for de in('rise','fall'):
                        k=f'{q}_{e}_{de}_{i}_{j}'.lower()
                        if 'd_'+k in m and 's_'+k in m and m['d_'+k]<hi: res[(q,e,de,i,j)]=(m['d_'+k]*1e9-b,m['s_'+k]*1e9)
    return job,res
def caps():
    """input capacitance: charge drawn by a full-swing ramp, worst over the select states"""
    r={}
    v=1.2
    for cell,ports in PORTS.items():
        for p in ports:
            if p in('VDD','VSS',*OUTS): continue
            o=[f'* cap',f'.lib {P}/libs.tech/ngspice/models/cornerMOSlv.lib mos_tt','.temp 25',f'.include {HERE}/pex.spice','VDD VDD 0 1.2',]
            for cfg in range(4):
                w0={'A1':cfg&1,'A0':cfg>>1}.get(p,0) if cell=='imux4' else 0
                n=lambda q:'0' if q=='VSS' else 'VDD' if q=='VDD' else f'p{cfg}' if q==p else f'{q}_{cfg}'
                o.append(f"X{cfg} {' '.join(n(q) for q in ports)} {PFX}{cell}\nVI{cfg} pp{cfg} p{cfg} 0\nVP{cfg} pp{cfg} 0 pwl(0 {v*w0} 1.5n {v*w0} 1.6n 0 4n 0 4.2n {v})\n.measure tran q{cfg} integ i(VI{cfg}) from=3.9n to=7n")
                for q in ports:
                    if q==p or q in('VDD','VSS',*OUTS): continue
                    if cell=='imux4' and q in('A0','A1'): b={'A1':cfg&1,'A0':cfg>>1}[q]; w=f'pwl(0 {v*b} 1.5n {v*b} 1.6n 0)'
                    elif q[:2]=='WL' and q[:3]!='WLB': w=f'pwl(0 0 .2n 0 .25n {v} 1.2n {v} 1.25n 0)' if p[:3]!='WLB' else '0'
                    elif q[:3]=='WLB': w=f'pwl(0 {v} .2n {v} .25n 0 1.2n 0 1.25n {v})' if p[:2]!='WL' or p[:3]=='WLB' else str(v)
                    elif q in('S0','S0B'): w=str(v*((cfg&1)^(q=='S0B')))
                    elif q in('S1','S1B'): w=str(v*((cfg>>1)^(q=='S1B')))
                    elif q.startswith('BL'): w=str(v*(cfg>>int(q[2:] or 0)&1))
                    else: w='0'
                    o.append(f'V{q}{cfg} {q}_{cfg} 0 {w}')
            f=f'{HERE}/cap_{cell}_{p}.sp'; open(f,'w').write('\n'.join(o+['.tran 10p 8n','.end\n']))
            out=subprocess.run(['ngspice','-b',f],cwd=HERE,capture_output=True,text=True).stdout; os.remove(f)
            r[cell,p]=max(abs(float(x)) for x in re.findall(r'^q\d\s+=\s+([-\d.e+]+)',out,re.M))/v*1e12
    return r
def main():
    jobs=[(a,c,i) for c in CORN for a in A for i in range(5)]
    with ThreadPoolExecutor(16) as ex: cap_f=ex.submit(caps); res=list(ex.map(sim,jobs)); cap=cap_f.result()
    print({f'{c}.{p}':round(x*1e3,2) for (c,p),x in cap.items()})
    for cn,(mc,v,t) in CORN.items():
        T={}
        for (a,c,_),r in res:
            if c!=cn: continue
            cell,rel,outs,cfg,st,sw=a
            exp=len(outs)*2*5; assert len(r)>=exp,(cn,a,len(r),exp)          # every edge must have propagated
            for (q,e,de,i,j),(d,s) in r.items():
                for p in rel:
                    pe='rise' if (e=='r')==(sw[p]>0) else 'fall'
                    k=(cell,p,q,de,i,j); o=T.get(k,(0,0)); T[k]=(max(o[0],d),max(o[1],s))
        out=[f'library (tlablab_ufpga_cells_{cn}) {{','  technology (cmos);','  delay_model : table_lookup;','  time_unit : "1ns";','  voltage_unit : "1V";','  current_unit : "1mA";','  pulling_resistance_unit : "1kohm";','  leakage_power_unit : "1pW";','  capacitive_load_unit (1,pf);',
         f'  nom_process : 1;\n  nom_voltage : {v};\n  nom_temperature : {t};',f'  operating_conditions ({cn}) {{ process : 1; voltage : {v}; temperature : {t}; }}',f'  default_operating_conditions : {cn};','  default_max_transition : 2.5;','  default_fanout_load : 1;\n  default_inout_pin_cap : 0;\n  default_input_pin_cap : 0;\n  default_output_pin_cap : 0;',
         *[f'  {a}_threshold_pct_{b} : {x};' for a,x in(('input',50),('output',50),('slew_lower',20),('slew_upper',80)) for b in('rise','fall')],'  slew_derate_from_library : 1;',f'  voltage_map (VDD, {v});\n  voltage_map (VSS, 0);']
        for nm,l in(('tO',LDO),('tY',LDY)): out+=[f'  lu_table_template ({nm}) {{ variable_1 : input_net_transition; variable_2 : total_output_net_capacitance; index_1 ("{", ".join(map(str,SL))}"); index_2 ("{", ".join(map(str,l))}"); }}']
        for cell,ports in PORTS.items():
            out+=[f'  cell ({PFX}{cell}) {{',f'    area : {AREA[cell]:.4f};','    dont_touch : true;','    dont_use : true;','    pg_pin (VDD) { pg_type : primary_power; voltage_name : VDD; }','    pg_pin (VSS) { pg_type : primary_ground; voltage_name : VSS; }']
            for p in ports:
                if p in('VDD','VSS'): continue
                if p not in OUTS: out+=[f'    pin ({p}) {{ direction : input; capacitance : {cap[cell,p]:.6f}; related_power_pin : VDD; related_ground_pin : VSS; }}']; continue
                out+=[f'    pin ({p}) {{ direction : output; max_capacitance : {(LD.get(p,LDY))[-1]}; related_power_pin : VDD; related_ground_pin : VSS;']
                for r in sorted({k[1] for k in T if k[0]==cell and k[2]==p}):
                    sense='non_unate' if r[0]=='S' else 'negative_unate' if (cell,p) in(('imux4','YB'),('mux4i','Y')) else 'positive_unate'
                    out+=[f'      timing () {{ related_pin : "{r}"; timing_sense : {sense}; timing_type : combinational;']
                    for g,x in(('cell_rise',('rise',0)),('cell_fall',('fall',0)),('rise_transition',('rise',1)),('fall_transition',('fall',1))):
                        rows=', '.join('"'+', '.join(f'{T[cell,r,p,x[0],i,j][x[1]]:.5f}' for j in range(5))+'"' for i in range(5))
                        out+=[f'        {g} ({"tO" if p[0]=="O" else "tY"}) {{ values ({rows}); }}']
                    out+=['      }']
                out+=['    }']
            out+=['  }']
        open(f'{HERE}/tlablab_ufpga_cells_{cn}.lib','w').write('\n'.join(out+['}'])+'\n')
        g=lambda c,r,q,j:max(T[c,r,q,e,1,j][0] for e in('rise','fall'))*1e3
        print(cn,'ps: lut8 S0->O(5f) %.0f  S1->O(5f) %.0f  imux A0->Y(23f) %.0f A3->YB(23f) %.0f  mux4i A0->Y(5f) %.0f  omux A0->X(23f) %.0f'%(max(g('lut8','S0',o,2) for o in('O0','O1')),max(g('lut8','S1',o,2) for o in('O0','O1')),g('imux4','A0','Y',2),g('imux4','A3','YB',2),g('mux4i','A0','Y',1),g('omux2','A0','X',2)))
if __name__=='__main__': main()
