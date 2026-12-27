# uFPGA power grid (custom PDN_CFG, see src/config.json)
#
# Metal4 stripes and Metal1 standard cell rails, as in LibreLane's default grid
# for Tiny Tapeout tiles. There is no grid for the macros (the default one would
# connect them through TopMetal1, which tiles may not use): the groups draw the
# same stripes, rails and vias themselves, and their LEF leaves room for these.
# PDNGEN silently cuts a stripe if anything in that LEF is too close to it, and
# no later check fails: see macros/group/check_stripes.py.

source $::env(SCRIPTS_DIR)/openroad/common/set_global_connections.tcl
set_global_connections

set_voltage_domain -name CORE -power $::env(VDD_NET) -ground $::env(GND_NET)

define_pdn_grid \
    -name stdcell_grid \
    -starts_with POWER \
    -voltage_domain CORE \
    -pins $::env(PDN_VERTICAL_LAYER)

add_pdn_stripe \
    -grid stdcell_grid \
    -layer $::env(PDN_VERTICAL_LAYER) \
    -width $::env(PDN_VWIDTH) \
    -pitch $::env(PDN_VPITCH) \
    -offset $::env(PDN_VOFFSET) \
    -spacing $::env(PDN_VSPACING) \
    -starts_with POWER \
    -extend_to_core_ring

add_pdn_stripe \
    -grid stdcell_grid \
    -layer $::env(PDN_RAIL_LAYER) \
    -width $::env(PDN_RAIL_WIDTH) \
    -followpins

add_pdn_connect \
    -grid stdcell_grid \
    -layers "$::env(PDN_RAIL_LAYER) $::env(PDN_VERTICAL_LAYER)"
