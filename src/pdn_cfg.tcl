# uFPGA power grid (custom PDN_CFG, see src/config.json)
#
# Metal4 stripes and Metal1 standard cell rails, as in LibreLane's default grid
# for Tiny Tapeout tiles. Every column of CLBs (65.28 um) has one VGND and one
# VPWR stripe. There is no macro grid: the array macro draws the same stripes,
# rails and vias (macros/array/pdn_cfg.tcl), and its LEF leaves room for these.
# PDNGEN silently cuts a stripe over the whole array if anything in that LEF is
# too close to it, and no later check fails: see macros/array/check_stripes.py.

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
