"""check_stripes.py <tile.def>: every power stripe of the tile has to run from bottom to top in one piece.

PDNGEN cuts stripes where a macro is in the way, and nothing in the flow reports that: the thin rails still connect all."""
import re,sys,collections
t=open(sys.argv[1]).read(); s=t[t.index("SPECIALNETS"):t.index("END SPECIALNETS")]; bad=0; N=0
for net in("VGND","VPWR"):
    b=re.search(r"- "+net+r" .*?;",s,re.S).group(0); seg=collections.defaultdict(list); via=collections.Counter()
    for x1,y1,x2,y2 in re.findall(r"Metal4 2100 (?:\+ SHAPE \w+ )?\( (\d+) (\d+) (?:\d+ )?\) \( (\d+|\*) (\d+|\*) (?:\d+ )?\)",b): 
        if x2 in("*",x1): seg[int(x1)].append((int(y1)/1000,int(y2)/1000))
    for x,y,v in re.findall(r"Metal\d 0 (?:\+ SHAPE \w+ )?\( (\d+) (\d+) \) (\S*via3\S*)",b): via[int(x)]+=1
    for x,l in sorted(seg.items()): print(net,x/1000,sorted(l),'via3:',via.get(x,0),'' if len(l)==1 and l[0][0]<4 and l[0][1]>151 else '   <-- CUT'); ok=len(l)==1 and l[0][0]<4 and l[0][1]>151; bad+=not ok; N+=ok
print('whole stripes:',N,'of 6'); sys.exit(N!=6 or bad)
