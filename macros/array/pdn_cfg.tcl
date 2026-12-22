# Power grid of the CLB array: the same as the tile's (src/pdn_cfg.tcl), which
# lies exactly on top. Every column of CLBs (65.28 um) has one VGND and one VPWR
# stripe on Metal4, over the keep-outs that macros/clb/gen_floorplan.py leaves in
# the CLB's routing. The CLBs' own Metal1 rails coincide with the standard cell
# rails of the rows they sit on, so the via stacks between stripes and rails
# power both. gen_array.py removes some of the VPWR ones, to make room for wires.

source $::env(SCRIPTS_DIR)/openroad/common/set_global_connections.tcl
set_global_connections

set_voltage_domain -name CORE -power $::env(VDD_NET) -ground $::env(GND_NET)

define_pdn_grid \
    -name stdcell_grid \
    -starts_with POWER \
    -voltage_domain CORE \
    -pins $::env(PDN_VERTICAL_LAYER)

# Stripe centres relative to the left edge of a column of CLBs
foreach {net offset} "$::env(GND_NET) 4.89 $::env(VDD_NET) 56.73" {
    add_pdn_stripe \
        -grid stdcell_grid \
        -layer $::env(PDN_VERTICAL_LAYER) \
        -nets $net \
        -width $::env(PDN_VWIDTH) \
        -pitch 65.28 \
        -offset $offset \
        -number_of_straps 3 \
        -extend_to_core_ring
}

add_pdn_stripe \
    -grid stdcell_grid \
    -layer $::env(PDN_RAIL_LAYER) \
    -width $::env(PDN_RAIL_WIDTH) \
    -followpins

add_pdn_connect \
    -grid stdcell_grid \
    -layers "$::env(PDN_RAIL_LAYER) $::env(PDN_VERTICAL_LAYER)"
