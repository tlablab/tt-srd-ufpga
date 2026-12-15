# Tile macro power grid (custom PDN_CFG, see macros/tile/config.json)
#
# A VPWR/VGND ring in the margin around the standard cells: vertical sides on
# Metal2, horizontal sides on Metal3. The Metal1 cell rails extend sideways
# onto the Metal2 sides, and a pair of horizontal Metal3 straps crosses the
# middle. Everything sits outside the cell rows or on Metal3, so it never
# blocks cell placement.
#
# The Metal3 shapes are the macro's VPWR/VGND pins. The macro uses no Metal4,
# so the tile's vertical Metal4 PDN stripes run straight over it and drop vias
# onto the Metal3 ring sides and straps (see src/pdn_cfg.tcl).

source $::env(SCRIPTS_DIR)/openroad/common/set_global_connections.tcl
set_global_connections

set_voltage_domain -name CORE -power $::env(VDD_NET) -ground $::env(GND_NET)

define_pdn_grid \
    -name stdcell_grid \
    -starts_with POWER \
    -voltage_domain CORE \
    -pins Metal3

add_pdn_ring \
    -grid stdcell_grid \
    -layers "Metal2 Metal3" \
    -widths "1.0 1.0" \
    -spacings "0.6 0.6" \
    -core_offsets "0.6 0.6"

add_pdn_stripe \
    -grid stdcell_grid \
    -layer $::env(PDN_RAIL_LAYER) \
    -width $::env(PDN_RAIL_WIDTH) \
    -followpins \
    -extend_to_core_ring

add_pdn_stripe \
    -grid stdcell_grid \
    -layer Metal3 \
    -width 1.6 \
    -spacing 1.6 \
    -pitch 30 \
    -offset 20 \
    -starts_with POWER \
    -extend_to_core_ring

add_pdn_connect -grid stdcell_grid -layers "Metal1 Metal2"
add_pdn_connect -grid stdcell_grid -layers "Metal2 Metal3"
