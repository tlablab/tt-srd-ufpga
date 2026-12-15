# uFPGA power grid (custom PDN_CFG, see src/config.json)
#
# The same grid as LibreLane's default for Tiny Tapeout tiles (vertical Metal4
# stripes plus Metal1 standard cell rails), with a different macro grid: the
# default one connects macros through TopMetal1, which tiles may not use.
#
# The tile macros (macros/tile) use no Metal4, so the tile's Metal4 stripes run
# straight over them. Their VPWR/VGND pins are horizontal Metal3 shapes, and
# the macro grid drops Metal3-Metal4 vias wherever a stripe crosses one.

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

define_pdn_grid \
    -macro \
    -cells tlablab_ufpga_tile \
    -name tile_grid \
    -starts_with POWER \
    -halo "$::env(PDN_HORIZONTAL_HALO) $::env(PDN_VERTICAL_HALO)"

add_pdn_connect \
    -grid tile_grid \
    -layers "Metal3 $::env(PDN_VERTICAL_LAYER)"
