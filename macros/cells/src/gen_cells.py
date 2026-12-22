"""Generate the uFPGA custom leaf cells (GDS). Dimensions in um; rows match sg13cmos5l_stdcell (3.78 um)."""
import sys, klayout.db as db
L=dict(act=(1,0),poly=(5,0),cont=(6,0),m1=(8,0),m1p=(8,2),m1t=(8,25),m2=(10,0),m2p=(10,2),m2t=(10,25),
       m3=(30,0),m3p=(30,2),m3t=(30,25),v1=(19,0),v2=(29,0),psd=(14,0),nw=(31,0),bnd=(189,4))
H=3.78
class Cell:
    def __init__(s,ly,name): s.ly,s.c,s.x0,s.m=ly,ly.create_cell(name),0.0,False; s.k=None; s.reg={k:db.Region() for k in L}; s.txt=[]
    def at(s,x0,m=False): s.x0,s.m=x0,m; return s
    def Y(s,y): return y if s.k is None else H+y if s.k else H-y
    def X(s,x): return s.x0-x if s.m else s.x0+x
    def b(s,l,x1,y1,x2,y2):
        a,c=sorted((s.X(x1),s.X(x2))); y1,y2=sorted((s.Y(y1),s.Y(y2))); n=lambda v:int(round(v*1000))
        bx=db.Box(n(a),n(y1),n(c),n(y2))
        assert all(v%5==0 for v in (bx.left,bx.bottom,bx.right,bx.top)),(l,x1,y1,x2,y2)
        s.reg[l].insert(bx)
    def ct(s,x,y): s.b('cont',x-.08,y-.08,x+.08,y+.08)
    def via(s,l,x,y): s.b(l,x-.095,y-.095,x+.095,y+.095)
    def pin(s,name,layer,x1,y1,x2,y2):
        s.b(layer,x1,y1,x2,y2); s.b(layer+'p',x1,y1,x2,y2)
        s.txt.append((layer+'t',name,(s.X(x1)+s.X(x2))/2,(s.Y(y1)+s.Y(y2))/2))
    def frame(s,w):
        """rails, well taps, well and implant: same as every PDK standard cell"""
        s.at(0); n=round(w/.48); assert abs(n*.48-w)<1e-6
        s.b('act',0,-.15,w,.15); s.b('act',0,3.63,w,3.93)
        s.b('psd',-.07,-.18,w+.07,.18); s.b('psd',-.075,1.76,w+.075,3.6); s.b('nw',-.24,1.75,w+.24,4.17)
        for i in range(n): s.ct(.24+.48*i,0); s.ct(.24+.48*i,3.78)
        s.pin('VSS','m1',0,-.22,w,.22); s.pin('VDD','m1',0,3.56,w,4.0); s.b('bnd',0,0,w,H)
    def done(s):
        for k,r in s.reg.items():
            li=s.ly.layer(*L[k])
            for p in (r if k in('cont','v1','v2') else r.merged()).each(): s.c.shapes(li).insert(p)
        for l,t,x,y in s.txt: s.c.shapes(s.ly.layer(*L[l])).insert(db.Text(t,db.Trans(int(round(x*1000)),int(round(y*1000)))))

YN,YP=.92,2.86            # source/drain contact rows
# Metal3 tracks (0.42 um grid) used inside the cells; .42 .84 2.94 3.36 stay free for the router
T_S0,T_S1B,T_S0B,T_S1=1.26,1.68,2.10,2.52
def bit(c,x0,m,pair,bl,ex):
    """Config bit, BL side at local x=0. TG (WL/WLB) -> Q; fwd inverter -> QB; weak feedback inverter (.15/.25) -> Q.
    ex: where the bitline leaves the cell, 'b'ottom, 't'op, or 'm' (middle only)"""
    c.at(x0,m); e=2.475 if pair else 2.115
    c.b('act',.105,.71,.915,1.13); c.b('act',.905,.71,1.315,.86); c.b('act',1.305,.71,e,1.13)
    c.b('act',.105,2.42,.915,3.06); c.b('act',.905,2.91,1.315,3.06); c.b('act',1.305,2.71,e,3.06)
    c.b('poly',.445,.22,.575,1.31); c.b('poly',.445,2.24,.575,3.56)                        # TG gates
    c.b('poly',.985,.53,1.235,3.25); c.b('poly',.955,1.60,1.255,1.90); c.ct(1.105,1.75)    # feedback gates (= QB)
    c.b('poly',1.645,.53,1.775,3.25); c.b('poly',1.425,1.21,1.775,1.51); c.ct(1.575,1.36)  # forward gates (= Q)
    for x in(.255,.765,1.455,1.965): c.ct(x,YN); c.ct(x,YP)
    if ex=='b': c.b('m1',.11,.40,.40,.61); c.pin(bl,'m1',.175,.40,.335,2.99)
    elif ex=='t': c.b('m1',.11,3.17,.40,3.38); c.pin(bl,'m1',.175,.79,.335,3.38)
    else: c.b('m1',.15,1.6,.36,2.2); (c.pin(bl,'m1',.175,.79,.335,2.99) if bl else c.b('m1',.175,.79,.335,2.99))
    c.b('m1',.685,.79,.845,2.99); c.b('m1',.685,1.28,1.655,1.44); c.b('m1',1.495,1.23,1.655,1.49)   # Q
    c.b('m1',1.375,0,1.535,1.05); c.b('m1',1.375,2.73,1.535,3.78)
    c.b('m1',1.835,.79,1.995,2.99); c.b('m1',1.885,.79,2.045,1.05); c.b('m1',1.885,2.73,2.045,2.99) # QB
    c.b('m1',1.025,1.67,1.995,1.83); c.b('m1',1.025,1.62,1.185,1.88)
def wl_pin(c,x0,m,WL='WL'):           # contact the bottom poly line at a bit's WL column
    c.at(x0,m); c.b('poly',.36,.33,.66,.63); c.ct(.51,.48); c.pin(WL,'m1',.30,.40,1.10,.61)
def wlb_pin(c,x0,m,WLB='WLB'):          # same for WLB at the top
    c.at(x0,m); c.b('poly',.36,3.15,.66,3.45); c.ct(.51,3.30); c.pin(WLB,'m1',.30,3.17,1.10,3.38)
def wl_lines(c,x1,x2):
    c.at(0); c.b('poly',x1,.22,x2,.35); c.b('poly',x1,3.43,x2,3.56)
def sel_straps(c,xc,m,yp=2.865):
    """2:1 TG pair around xc between M1-strapped terminals. s on: local left terminal, sb on: local right.
    s ends on M3 track T_S0 at local -.5, sb on T_S0B at local +.5; N/P outputs on M2 rows .915 / yp"""
    c.at(xc,m)
    c.b('poly',-.32,.53,-.19,2.0); c.b('poly',-.34,1.70,-.04,2.0); c.ct(-.19,1.85)
    c.b('poly',-.32,1.87,.32,2.0); c.b('poly',.19,1.87,.32,3.24)
    c.b('poly',.19,.53,.32,1.5); c.b('poly',.02,1.2,.32,1.5); c.ct(.17,1.35)
    c.b('poly',-.32,2.27,-.19,3.24); c.b('poly',-.32,2.27,-.02,2.57); c.ct(-.17,2.42)
    c.b('m1',-.30,1.555,-.09,1.985); c.via('v1',-.195,1.71)
    c.b('m2',-.645,1.61,-.05,1.81); c.b('m2',-.645,T_S0-.1,-.355,1.81); c.via('v2',-.5,T_S0)
    c.b('m1',.09,1.27,.30,2.325); c.b('m1',.04,1.27,.30,1.43); c.b('m1',-.25,2.165,.30,2.325); c.b('m1',-.25,2.165,-.09,2.55)
    c.via('v1',.195,T_S0B); c.b('m2',.05,T_S0B-.1,.77,T_S0B+.115); c.via('v2',.5,T_S0B)
    for y,v in((YN,.915),(YP,yp)): c.ct(0,y); c.b('m1',-.25,min(y-.08,v-.105),.25,max(y+.08,v+.105)); c.via('v1',0,v); c.b('m2',-.1,v-.145,.1,v+.145)
def sel_free(c,xu,sb='m2',ypr=2.975,s='m3'):
    """2:1 TG pair whose terminals arrive on the M2 rows. s on: left, sb on: right.
    s: M2 pad at +.46 (track T_S1); sb: M2 pad at -.46 (T_S1B), or left on M1 (sb='m1'); output: M2 bar at xu"""
    c.at(xu)
    c.b('act',-.66,.71,.66,1.13); c.b('act',-.66,2.71,.66,3.06)
    c.b('poly',-.32,.53,-.19,1.93); c.b('poly',-.32,1.8,.32,1.93); c.b('poly',.19,1.8,.32,3.24)
    c.b('poly',.12,2.23,.42,2.53); c.ct(.27,2.38)
    c.b('poly',.19,.53,.32,1.5); c.b('poly',.12,1.2,.42,1.5); c.ct(.27,1.35)
    c.b('poly',-.32,2.23,-.19,3.24); c.b('poly',-.41,2.23,-.11,2.53); c.ct(-.26,2.38)
    c.b('m1',-.565,1.27,.40,1.43); c.b('m1',-.565,1.27,-.355,2.46); c.b('m1',-.565,2.30,-.13,2.46)
    if sb=='m2': c.via('v1',-.46,T_S1B); c.b('m2',-.56,T_S1B-.36,-.36,T_S1B+.36)
    c.b('m1',.14,2.30,.565,2.46); c.b('m1',.355,2.24,.565,2.53); c.via('v1',.46,2.385)
    if s=='m3': c.b('m2',.36,1.90,.56,2.62); c.b('m2',.315,2.42,.605,2.62)
    for x in(-.51,0,.51):
        for y,v in((YN,.915),(YP,2.865 if x<0 else ypr if x>0 else 2.90)):
            c.ct(x,y); c.via('v1',x,v); lo,hi=min(y-.08,v-.105),max(y+.08,v+.105)
            if x: c.b('m1',x-(.21 if x<0 else .225),lo,x+(.225 if x<0 else .21),hi); c.b('m2',x-.1,v-.145,x+.1,v+.145)
            elif y<2: c.b('m1',-.105,.60,.105,1.06)
            else: c.b('m1',-.105,2.73,.105,3.20)
    c.b('m2',-.1,.77,.1,3.045)
def terms(c,xc,l,r,inner=1,top=True,pocket=True,outer=True):
    """strapped terminals of a sel_straps pair as M1 pins (l/r in layout order)"""
    c.at(xc); c.b('act',-.66,.71,.66,1.13); c.b('act',-.66,2.71,.66,3.06)
    for sg,n in((-1,l),(1,r)):
        for y in(YN,YP): c.ct(sg*.51,y); c.b('m1',sg*.43,y-.13,sg*.59,y+.13)
        a,b=sorted((sg*.64,sg*.48)); c.pin(n,'m1',a,.79,b,2.99)
        if sg!=inner and outer:                   # outer terminal: landing at the VSS edge, .12 clear of the cell edge
            a,b=sorted((sg*.355,sg*.645)); c.b('m1',a,.40,b,.61); a,b=sorted((sg*.48,sg*.64)); c.b('m1',a,.40,b,.80); c.via('v1',sg*.50,.505)
            a,b=sorted((sg*.23,sg*.645)); c.pin(n,'m2',a,.25,b,.605)
        if sg==inner:                             # inner terminal is boxed in on M2: bring it up to M2 under the free M3 track T_S1B
            if pocket:
                c.b('m1',*sorted((sg*.48,sg*.69))[:1],1.36,max(sg*.48,sg*.69),1.65); c.via('v1',sg*.585,1.505)
                a,b=sorted((sg*.43,sg*.735)); c.pin(n,'m2',a,1.30,b,1.78)
            else: edge_pin(c,sg*.585,False,n,*((.25,.25) if sg>0 else (.22,.30)))
            a,b=sorted((sg*.48,sg*.64)); c.b('m1',a,.40,b,3.38); a,b=sorted((sg*.44,sg*.73)); c.b('m1',a,.40,b,.61); top and c.b('m1',a,3.17,b,3.38)
def inv2(c,xi,mode):
    """two gates sharing the supply contact; input on M2 at (xi-.145,2.385).
    'buf': left strap = !in, right strap = in; 'par': both gates = in, both straps = !in"""
    c.at(xi); c.b('act',-.66,.48,.66,1.13); c.b('act',-.66,2.61,.66,3.30)
    c.b('poly',-.32,.30,-.19,3.48); c.b('poly',.19,.30,.32,3.48)
    c.b('poly',-.32,2.195,-.02,2.495); c.ct(-.17,2.345); c.b('m1',-.25,2.06,-.04,2.49); c.via('v1',-.145,2.345); c.b('m2',-.245,2.20,-.045,2.49)
    for x in(-.51,0,.51):
        for y in(.63,.97,2.80,3.14): c.ct(x,y)
    c.b('m1',-.08,0,.08,1.10); c.b('m1',-.08,2.67,.08,3.78)
    if mode=='par': c.b('poly',-.32,1.62,.32,1.75); c.b('m1',-.59,1.28,.59,1.44)
    else: c.b('poly',.02,1.26,.32,1.56); c.ct(.17,1.41); c.b('m1',-.59,1.33,.25,1.49); c.b('m1',.09,1.28,.25,1.54)
T_Y=3.36                  # track on which imux4 sends out Y; YB leaves on T_S1B
def edge_pin(c,x,top,name,l=.25,r=.25):   # M2 landing over a strap's via pad at the cell edge, reachable from the .42 (3.36) track
    c.via('v1',x,3.275 if top else .505); c.pin(name,'m2',x-l,3.175 if top else .275,x+r,3.505 if top else .605)
def out_pin(c,xi,sg,name):     # inverter output strap as a pin with a via pad at each cell edge
    c.at(xi); a,b=sorted((sg*.43,sg*.59)); c.pin(name,'m1',a,.40,b,3.38)
    w=.145 if sg>0 else .105
    for y in(.40,3.17): c.b('m1',sg*.51-w,y,sg*.51+w,y+.21)
def row(c,y,x1,x2): c.at(0); c.b('m2',min(x1,x2),y-.1,max(x1,x2),y+.1)
def line(c,y,x1,x2,pin=None):
    c.at(0); a,b=min(x1,x2),max(x1,x2)
    c.pin(pin,'m3',a,y-.1,b,y+.1) if pin else c.b('m3',a,y-.1,b,y+.1)
def q_to_m3(c,x0,m):          # a bit's Q strap to track T_S0
    c.at(x0,m); c.b('m1',.635,1.10,.845,1.44); c.via('v1',.74,T_S0); c.b('m2',.64,.90,.84,1.62); c.via('v2',.74,T_S0); return c.X(.74)
def qb_to_m3(c,x0,m):         # a bit's QB strap to track T_S0B
    c.at(x0,m); c.b('m1',1.835,1.95,2.045,2.25); c.via('v1',1.94,T_S0B); c.b('m2',1.32,T_S0B-.1,2.085,T_S0B+.1); c.via('v2',1.94,T_S0B); return c.X(1.94)

def lut8(ly):
    """Two LUT quarters stacked: O0 = !cfg0[{S1,S0}] below, O1 = !cfg1[{S1,S0}] above. Shared bitlines and select lines, own word lines"""
    c=Cell(ly,'tlablab_ufpga_lut8'); W=11.52; p1,xu,p2=.045,5.76,6.525; x1,x2=p1+2.475,p2+2.475; cS0B,cS1,cS1B=.72,1.13,1.54      # M2 columns of the vertical joins
    for k in(0,1):
        c.k=k; c.frame(W); n=str(k)
        bit(c,p1,False,True,'BL3','m'); bit(c,p1+4.95,True,True,'BL2','b'); bit(c,p2,False,True,'BL0','b'); bit(c,p2+4.95,True,True,'BL1','m')
        wl_lines(c,p1+.445,p2+4.505); wl_pin(c,p2+4.95,True,'WL'+n); wlb_pin(c,p2+4.95,True,'WLB'+n)
        sel_straps(c,x1,False); sel_straps(c,x2,True,2.975); sel_free(c,xu)
        c.at(xu); c.via('v2',-.46,T_S1B); c.via('v2',.46,T_S1); c.pin('O'+n,'m2',-.1,.77,.1,3.045)
        ends={'S0':(x1-.645,x2+.645),'S0B':(cS0B-.145,x2-.355),'S1':(cS1-.145,xu+.605),'S1B':(cS1B-.145,xu-.315)}
        for y,m in((T_S0,'S0'),(T_S0B,'S0B'),(T_S1,'S1'),(T_S1B,'S1B')): line(c,y,*((.12,W-.12) if k else ends[m]),m)
        row(c,.915,x1-.1,xu-.41); row(c,2.865,x1-.1,xu-.41); row(c,.915,xu+.41,x2+.1); row(c,2.975,xu+.41,x2+.1)
        if k: line(c,T_Y,.12,cS1+.145,'S1'); c.b('m2',cS1-.1,T_S1,cS1+.1,T_Y+.145); c.via('v2',cS1,T_Y)
        else: line(c,T_Y,.12,x1-.355,'S0'); c.b('m2',x1-.6,T_S0,x1-.4,T_Y+.145); c.via('v2',x1-.5,T_Y); line(c,T_S1B,.12,cS0B+.145,'S0B'); c.via('v2',cS0B,T_S1B)
        # halves of the vertical M2 joins, meeting on the middle rail
        c.at(0); c.b('m2',x1-.6,0,x1-.4,T_S0)
        for x,t in((cS0B,T_S0B),(cS1,T_S1),(cS1B,T_S1B)): c.b('m2',x-.1,0,x+.1,t+.145); c.via('v2',x,t)
        for x,bl in((p1+.255,'BL3'),(p2+4.695,'BL1')): c.via('v1',x,1.9); c.pin(bl,'m2',x-.1,0,x+.1,2.045)
        for x,bl in((p1+4.695,'BL2'),(p2+.255,'BL0')): c.via('v1',x,.505); c.pin(bl,'m2',x-.1,0,x+.1,.605); c.b('m2',x-.145,.36,x+.145,.605)
    c.done()
def imux(ly):
    """2 config bits + 4:1 TG mux + buffer: YB = !A[{b1,b0}], Y = A[{b1,b0}]. A1 is also the bitline of b0, A0 that of b1"""
    c=Cell(ly,'tlablab_ufpga_imux4'); W=10.56; c.frame(W)
    xa=.765; xi=xa+1.53; xc=xi+1.53; b1=xc+.66+.21+2.115; xb=b1-.105+.21+.66; b0=xb+.765
    terms(c,xa,'A3','A2',pocket=False); sel_straps(c,xa,False); terms(c,xb,'A0','A1',-1,outer=False); sel_straps(c,xb,True)
    sel_free(c,xc,'m1',2.865,'row'); inv2(c,xi,'buf'); out_pin(c,xi,-1,'YB'); out_pin(c,xi,1,'Y')
    c.at(xi); c.b('m1',-.615,1.36,-.405,1.65); c.via('v1',-.51,1.505); c.b('m2',-.66,1.30,-.355,1.78); c.via('v2',-.51,T_S1B); line(c,T_S1B,.12,xi-.365,'YB')
    c.at(xi); c.via('v1',.51,3.275); c.b('m2',.26,3.175,.76,3.505); c.via('v2',.51,T_Y); line(c,T_Y,.12,xi+.655,'Y')
    bit(c,b1,True,False,None,'m'); bit(c,b0,False,False,None,'m'); wl_lines(c,b1-.575,b0+.575)
    for x,m in((b1,True),(b0,False)): wl_pin(c,x,m); wlb_pin(c,x,m)
    c.at(xb); c.b('m1',-1.1,1.44,-.48,1.60); c.b('m1',.48,1.44,1.1,1.60)                             # bitlines
    c.at(b1,True); c.b('m1',.635,2.20,.845,2.55); c.via('v1',.74,2.385); row(c,2.385,xc+.315,b1-.595)   # Q1 selects the A3/A2 pair
    c.at(0); c.b('m1',xc+.2,1.27,b1-1.835,1.43)                                                        # QB1 selects A1/A0
    line(c,T_S0,xa-.645,q_to_m3(c,b0,False)+.145); line(c,T_S0B,xa+.355,qb_to_m3(c,b0,False)+.145)
    for y in(.915,2.865): row(c,y,xa-.1,xc-.41); row(c,y,xc+.41,xb+.1)
    row(c,2.385,xi-.245,xc+.1); c.done()
def mux4i(ly):
    """4:1 TG mux + inverter: Y = !A[{S1,S0}]. Sits between two imux4: S1B/S1 meet YB/Y of the left one, S0/S0B meet YB/Y of the right one"""
    c=Cell(ly,'tlablab_ufpga_mux4i'); W=6.24; c.frame(W); xa=.805; xi=xa+1.53; xc=xi+1.53; xb=xc+1.55
    terms(c,xa,'A3','A2',pocket=False); sel_straps(c,xa,False); terms(c,xb,'A0','A1',-1,False,pocket=False); sel_straps(c,xb,True,2.975)
    sel_free(c,xc); inv2(c,xi,'par'); out_pin(c,xi,1,'Y'); c.b('m1',-.59,.48,-.43,3.30)
    c.at(xi); edge_pin(c,.51,False,'Y'); edge_pin(c,.51,True,'Y')
    c.at(xc); c.via('v2',.46,T_S1); c.via('v2',-.46,T_S1B)
    line(c,T_S1B,.12,xc-.315,'S1B'); line(c,T_S1,.12,xc+.605,'S1'); c.pin('S1','m3',.12,T_S1-.1,.32,T_Y+.1)
    line(c,T_S0,xa-.645,W-.12,'S0'); c.pin('S0','m3',W-.32,T_S0-.1,W-.12,T_S1B+.1); line(c,T_S0B,xa+.355,W-.12,'S0B'); c.pin('S0B','m3',W-.32,T_S0B-.1,W-.12,T_Y+.1)
    for y in(.915,2.865): row(c,y,xa-.1,xc-.41)
    row(c,.915,xc+.41,xb+.1); row(c,2.975,xc+.41,xb+.1); row(c,2.385,xi-.245,xc+.1); c.done()
def omux(ly):
    """1 config bit + 2:1 TG mux + buffer: X = b ? A1 : A0"""
    c=Cell(ly,'tlablab_ufpga_omux2'); W=5.28; c.frame(W); xa=.765; xi=xa+1.53; b=xi+.66+.21+2.115
    terms(c,xa,'A1','A0',pocket=False); sel_straps(c,xa,False); inv2(c,xi,'buf'); bit(c,b,True,False,'BL','m'); wl_lines(c,b-.575,b-.36)
    c.at(xi); c.b('m1',-.59,.48,-.43,3.30); out_pin(c,xi,1,'X')
    line(c,T_S0,xa-.645,q_to_m3(c,b,True)+.145); line(c,T_S0B,xa+.355,qb_to_m3(c,b,True)+.145)
    for y in(.915,2.865): row(c,y,xa-.1,xi-.045)
    c.at(xi); c.b('m2',-.245,.815,-.045,2.965); wl_pin(c,b,True); wlb_pin(c,b,True); c.done()
if __name__=='__main__':
    ly=db.Layout(); ly.dbu=.001
    for f in(lut8,imux,mux4i,omux): f(ly)
    ly.write(sys.argv[1])
