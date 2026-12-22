# CLB power: only the Metal1 cell rails. CLBs abut, so the rails join up, and the
# tile's Metal4 stripes drop via stacks onto them (keep-outs in gen_floorplan.py).
source $::env(SCRIPTS_DIR)/openroad/common/set_global_connections.tcl
set_global_connections
set_voltage_domain -name CORE -power $::env(VDD_NET) -ground $::env(GND_NET)
define_pdn_grid -name stdcell_grid -starts_with POWER -voltage_domain CORE -pins $::env(PDN_RAIL_LAYER)
add_pdn_stripe -grid stdcell_grid -layer $::env(PDN_RAIL_LAYER) -width $::env(PDN_RAIL_WIDTH) -followpins
