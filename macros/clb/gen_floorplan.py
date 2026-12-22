"""Write macros/clb/config.json and pins.def: the CLB's fixed placement, its Metal4 pins and the power stripe keep-outs."""
import json, os
D=os.path.dirname(os.path.abspath(__file__)); SITE,ROW,W=.48,3.78,136
# Bottom row is flipped (VPWR rail at y = 0 and 7.56, shared VGND rail at 3.78), so a CLB sits on an odd row of the tile.
# (instance, x in um, orientation): found by annealing against Metal3 demand and detailed routing of the candidates.
BOTTOM=[("u_imux1",0,"S"),("u_lut_hi",10.56,"N"),("u_wlb0a",22.08,"FS"),("u_imux3",23.52,"S"),("u_lutmux",34.08,"FS"),("u_imux2",40.32,"FS"),("u_wlb1b",50.88,"FS"),("u_in0b",52.32,"FS"),("u_lut_lo",53.76,"FN")]
TOP=[("u_imux0",0,"FN"),("u_wlb1a",22.56,"N"),("u_wlb2a",24,"N"),("u_wl0",25.44,"FN"),("u_wl2",27.36,"N"),("u_wl1",29.28,"N"),("u_ff",31.2,"FN"),("u_wlb2b",44.16,"N"),("u_omux",45.6,"N"),("u_wlb0b",50.88,"N"),("u_in1b",52.32,"N")]
place={n:{"location":[x,y],"orientation":o} for y,row in((0,BOTTOM),(ROW,TOP)) for n,x,o in row}
# The array (macros/array) wires the CLBs with straight lines only. Its contract with this macro is PINS, LANES and LINES:
# PINS: nets shared by a column of CLBs, as Metal4 lines over the whole height, .24 apart between abutting CLBs. pin -> x
PINS={"u[0]":2.88,"u[1]":1.92,"u[2]":6.72,"u[3]":.96,"u[4]":47.04,"u[5]":48.48,"u[6]":27.36,"u[7]":24.96,
 "d[0]":58.56,"d[1]":60.48,"d[2]":54.24,"d[3]":64.8,"d[4]":17.28,"d[5]":15.36,"d[6]":21.6,"d[7]":11.04,"d8":50.4,
 "word_n[0]":25.92,"word_n[1]":30.72,"word_n[2]":28.8,"clk":37.44,"rst_n":41.28}
# LANES: inputs from the previous CLBs of the chain, as Metal3 bars across free Metal4 tracks: as many as the wire has to pass
# CLBs, so that the same input of all CLBs of a column can take turns. pin -> x of the first track, number of tracks, y
LANES={"c[0]":(9.6,1,4.2),"c[1]":(8.64,2,3.36),"c[2]":(41.76,3,3.36),"c[3]":(31.2,4,3.36),"r[0]":(10.08,1,3.36),"r[1]":(40.32,2,3.36),"r[2]":(33.6,3,3.36)}
# LINES: Metal3 lines over the whole width, on the three tracks that no cell uses. Lanes meet out and q of the CLBs below, above
# the start of the lanes of those CLBs; row_n continues in the next column. pin -> y
LINES={"row_n":2.94,"q":4.62,"out":6.72}
VGND,VPWR=3.84,55.68                                  # left edges of the Metal4 power stripes over the CLB, 2.1 wide
tracks=[round(x/SITE,6) for x in PINS.values()]+[round(x/SITE,6)+i for x,k,_ in LANES.values() for i in range(k)]
assert len(set(tracks))==len(tracks) and all(t==int(t) for t in tracks)
n=lambda v:int(round(v*1000))
o=["VERSION 5.8 ;",'DIVIDERCHAR "/" ;','BUSBITCHARS "[]" ;',"DESIGN tlablab_ufpga_clb ;","UNITS DISTANCE MICRONS 1000 ;",f"DIEAREA ( 0 0 ) ( {n(W*SITE)} {n(2*ROW)} ) ;",f"PINS {len(PINS)+len(LANES)+len(LINES)} ;"]
def pin(p,d,layer,x,y,w,h): return [f"    - {p} + NET {p} + DIRECTION {d} + USE SIGNAL","      + PORT",f"        + LAYER {layer} ( {-n(w/2)} {-n(h/2)} ) ( {n(w/2)} {n(h/2)} )",f"        + PLACED ( {n(x)} {n(y)} ) N ;"]
for p,x in PINS.items(): o+=pin(p,"INPUT","Metal4",x,ROW,.2,2*ROW-.24)
for p,(x,k,y) in LANES.items(): o+=pin(p,"INPUT","Metal3",x+(k-1)*SITE/2,y,max((k-1)*SITE+.4,.72),.2)
for p,y in LINES.items(): o+=pin(p,"INPUT" if p=="row_n" else "OUTPUT","Metal3",W*SITE/2,y,W*SITE-.24,.2)
open(D+"/pins.def","w").write("\n".join(o+["END PINS","END DESIGN"])+"\n")
# keep-outs: the stripes themselves, and Metal2/Metal3 where their via stacks drop onto the rails
obs=[["Metal4",x-.24,0,x+2.34,2*ROW] for x in(VGND,VPWR)]+[[l,x-.24,max(y-.48,0),x+2.34,min(y+.48,2*ROW)] for l in("Metal2","Metal3") for x,y in((VGND,ROW),(VPWR,0),(VPWR,2*ROW))]
# and the lanes
obs+=[["Metal4",x+i*SITE-.1,0,x+i*SITE+.1,2*ROW] for x,k,_ in LANES.values() for i in range(k)]
C="dir::../cells/"; S="pdk_dir::libs.ref/sg13cmos5l_stdcell/lib/sg13cmos5l_stdcell_"
cfg={"//":"LibreLane config to harden one CLB. Written by gen_floorplan.py: edit that, then run harden.sh",
 "meta":{"version":2,"flow":"Classic","substituting_steps":{"OpenROAD.DetailedPlacement":None}},
 "//0":"The placement below is already legal. Detailed placement would undo the mirroring that makes neighbouring cells line up",
 "DESIGN_NAME":"tlablab_ufpga_clb","VERILOG_FILES":["dir::../../src/tlablab_ufpga_clb.sv"],
 "EXTRA_LEFS":[C+"lef/tlablab_ufpga_cells.lef"],"EXTRA_GDS":[C+"gds/tlablab_ufpga_cells.gds"],
 "EXTRA_VERILOG_MODELS":[C+"verilog/tlablab_ufpga_cells.v"],"EXTRA_SPICE_MODELS":[C+"spice/tlablab_ufpga_cells.spice"],
 "//1":"Per corner on purpose: EXTRA_LIBS would load one corner's timing into all of them",
 "CELL_LIBS":{f"*_{k}":[f"{S}{k}.lib",f"{C}lib/tlablab_ufpga_cells_{k}.lib"] for k in("typ_1p20V_25C","slow_1p08V_125C","fast_1p32V_m40C")},
 "CLOCK_PORT":"clk","CLOCK_PERIOD":20,"FP_SIZING":"absolute","DIE_AREA":[0,0,round(W*SITE,3),2*ROW],"FP_FLIP_SITES":["CoreSite"],
 "TOP_MARGIN_MULT":0,"BOTTOM_MARGIN_MULT":0,"LEFT_MARGIN_MULT":0,"RIGHT_MARGIN_MULT":0,
 "//2":"Fixed placement: nothing is moved, resized or buffered","MANUAL_GLOBAL_PLACEMENTS":place,"PL_TARGET_DENSITY_PCT":99,"PL_OPTIMIZE_MIRRORING":False,
 "RUN_CTS":False,"RUN_POST_GPL_DESIGN_REPAIR":False,"RUN_POST_CTS_RESIZER_TIMING":False,"RUN_ANTENNA_REPAIR":False,"DRT_ANTENNA_REPAIR_ITERS":0,"RUN_TAP_ENDCAP_INSERTION":False,
 "DESIGN_REPAIR_BUFFER_INPUT_PORTS":False,"DESIGN_REPAIR_BUFFER_OUTPUT_PORTS":False,
 "FP_DEF_TEMPLATE":"dir::pins.def","RT_MAX_LAYER":"Metal4","GRT_ALLOW_CONGESTION":True,"DRT_OPT_ITERS":64,
 "ROUTING_OBSTRUCTIONS":[[round(v,3) if not isinstance(v,str) else v for v in b] for b in obs],
 "VDD_PIN":"VPWR","GND_PIN":"VGND","PDN_CFG":"dir::pdn_cfg.tcl","RUN_KLAYOUT_XOR":False,"MAGIC_DEF_LABELS":False,"ERROR_ON_PDN_VIOLATIONS":False}
json.dump(cfg,open(D+"/config.json","w"),indent=2)
