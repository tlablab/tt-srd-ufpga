# Timing constraints: LibreLane's defaults, and two cuts that timing analysis
# would otherwise make by itself, at random places.
source $::env(SCRIPTS_DIR)/base.sdc

# Configuration bits (tlablab_ufpga_cfg) hold their value in a loop of two gates.
# They do not change while the fabric runs.
set_disable_timing [get_cells -hierarchical {*.u_set *.u_clr}]

# The write pulse is made from clk, but it is no clock: no clock tree behind it.
if {$::env(DESIGN_NAME) eq "tt_um_tlablab_ufpga"} {
    set_sense -type clock -stop_propagation -clocks [get_clocks $::env(CLOCK_PORT)] [get_pins u_pulse/Y]
}

# Exports into the lines of the groups (tlablab_ufpga_group): a configuration can
# lead signals through these any number of times, or in a circle. So the reports
# cover paths up to the exports and from input pins on. docs/info.md has the time
# from an export through a line, for paths that go on in another group.
set_disable_timing [get_cells -hierarchical {*u_low.g_2.g_mux?2?.u_mux *u_low.g_2.g_mux?3?.u_mux *.u_high}]
